extends RefCounted



const INK: = Color("221633")
const RED: = Color("ff696b")
const GOLD: = Color("ffcf62")
const MINT: = Color("71ffce")
const PALETTE: = [["cc79ff", "633f92"], ["50dff1", "3561cf"], ["ffe47b", "b44755"], ["ffdd95", "a352c9"], ["8ed6ff", "4e5cc4"], ["d99cff", "6b44b0"]]
const CUTOUTS: = [

	[".....ggg.....", "....gwyyg....", "...gw...yg...", "...gg...yg...", "...gg...yg...",
	"ggyyyyyyyyygg", "gwwwwgggggggy", "gawaaaiaaaaby", "gaaaaiiiaaaby", "ybaaaiaiaabby",
	".ybaaiiiaaby.", ".ybbbbbbbbby.", "..yyyyyyyyy.."],

	[".............", "......wwww...", "....wwwaaaw..", "...wwaaaaaaw.", "...waabbbbaaw",
	"..waab....baw", "..waab..w..b.", ".waabb..aw...", "wwaabb..aaww.", "aaabbaa.aaaaa",
	".bbabbbbaabb.", "..bbbbbbbbb..", "............."],

	[".....ggg.....", "..g..ygy..g..", ".ggggyyygggg.", ".gygiiwiigyg.", "..giiiwiiiig.",
	"gyyiiiwiiiiyg", "ggyiiawggiiyg", "gyyiiiaiiiiyg", "..giiiiiiiig.", ".gygiiiiigyg.",
	".ggggyyygggg.", "..g..ygy..g..", ".....ggg....."],

	[".....aaaa....", "...awwaa.....", "..awwaa...g..", ".awwaa...gwg.", ".awaa.....g..",
	"awaab........", "awaab........", "awaabb.......", ".aaabbb.....a", ".baaabbb..aa.",
	"..baaaaaaaa..", "...bbaaaab...", ".....bbbb...."],

	[".............", "w.....g.....w", "aw...gyg...wa", "aaw..gwg..waa", "baaw.gwg.waab",
	".baggywyggab.", ".aabgywygbaa.", "..baggwggab..", "..abbgygbba..", "...b.gyg.b...",
	".....ggg.....", "......g......", "............."],

	[".......ggg...", "......gwwyg..", ".....ggwwyyg.", "....gwggyyyg.", "....gwwggyg..",
	"...gwaaagg...", "..gwaaiaag...", ".gwaaiiibg...", ".gaaiiabg....", ".gaiabbgg....",
	"gaiaggg......", "gggg.........", "g............"]]
var cache: = {}

func icon(kind: int) -> Texture2D:
	if cache.has(kind): return cache[kind]
	var sprite: = Image.create(15, 15, false, Image.FORMAT_RGBA8)
	var colors: = {"w": Color("fffcee"), "a": Color(PALETTE[kind - 1][0]), "b": Color(PALETTE[kind - 1][1]),
		"g": GOLD, "y": Color("e3823b"), "i": INK}
	var rows: Array = CUTOUTS[kind - 1]
	for outline in [true, false]:
		for y in rows.size():
			for x in rows[y].length():
				var code: String = rows[y][x]
				if code == ".": continue
				if outline: sprite.fill_rect(Rect2i(x, y, 3, 3), INK)
				else: sprite.set_pixel(x + 1, y + 1, colors[code])
	cache[kind] = ImageTexture.create_from_image(sprite)
	return cache[kind]



var stops: = {}
var clears: = {}

func predict(g):
	stops.clear()
	clears.clear()
	if g.swap_path.aiming: g.royal.predict(g, g.swap_path.target, stops, clears)
	elif g.double_active: g.royal.predict(g, g.double_position, stops, clears)

func track(g, m: Dictionary, now: float):
	var d = g.draw_target
	var s = g.seal_pressure.sweeps
	var alpha: = 0.96 - 0.48 * smoothstep(0, 1.6, m.warning)
	var cut: = stops.has(m.order)
	var clearing: = clears.has(m.order)
	var stop: float = stops.get(m.order, m.art_span)
	if clearing: stop = now + clears[m.order]
	if stop <= maxf(0, now) + 0.002: return


	if m.royal == g.royal.SCRIPT and not m.leader and not m.active and not cut: return
	var path: PackedVector2Array = m.sweep
	var step: float = m.art_span / (path.size() - 1)
	var strong: bool = m.leader or cut
	var line: = PackedVector2Array([m.pos])
	for j in range(1, path.size() - 1):
		if j * step > now and j * step < stop: line.append(path[j])
	var tip: Vector2 = s.sample(m, stop)
	line.append(tip)
	if strong:
		d.draw_polyline(line, Color(INK, alpha), 9, true)
		d.draw_polyline(line, Color(RED, alpha), 4, true)
		d.draw_polyline(line, Color(GOLD, alpha * 0.64), 1.6, true)
	else:
		d.draw_polyline(line, Color(INK, alpha * 0.8), 5, true)
		d.draw_polyline(line, Color(RED, alpha * 0.85), 2, true)


	var limit: = stop
	if m.royal == g.royal.TIDE and path.size() == 9 and now < 4 * step and stop > 4 * step:
		limit = 4 * step
		var at: = path[4]
		var v: = path[3].direction_to(at) * 11
		var side: = v.orthogonal()
		var hook: = PackedVector2Array([at - v, at + v, at + v + side, at - v + side])
		for sign_y in [-1, 1]:
			hook.append(at + side * (1 + sign_y * 0.55))
			hook.append(at - v + side)
		d.draw_polyline(hook, INK, 7)
		d.draw_polyline(hook, GOLD if strong else RED, 3)
	var gap: = 0.29 if strong else 0.54
	var t: = maxf(0, now) + fposmod(now * 0.65, gap)
	while t < limit:
		var pos: Vector2 = s.sample(m, t)
		if pos.distance_squared_to(m.pos) > 39 * 39:
			var face: Vector2 = s.sample(m, t - 0.018).direction_to(s.sample(m, t + 0.018))
			var wing: = face.orthogonal() * (6 if strong else 3)
			var arrow: = PackedVector2Array([pos - face * 6 + wing, pos + face * 2, pos - face * 6 - wing])
			d.draw_polyline(arrow, Color(INK, alpha), 5)
			d.draw_polyline(arrow, Color(GOLD if strong else RED, alpha), 2.5)
		t += gap
	if m.has("hub") and m.leader:
		d.draw_line(m.hub, m.pos, INK, 8)
		d.draw_line(m.hub, m.pos, GOLD, 4)
		d.draw_rect(Rect2(m.hub - Vector2(8, 8), Vector2(16, 16)), INK)
		d.draw_rect(Rect2(m.hub - Vector2(5, 5), Vector2(10, 10)), GOLD)
	if cut and g.options84.hints: s.shield(d, tip, 1.0)

func head(g, m: Dictionary, power: float):
	var d = g.draw_target
	var p: Vector2 = m.pos
	var t: = clampf(1.0 - m.warning / m.tell, 0.0, 1.0)
	var large: bool = m.leader
	var extent: = 60.0 if large else 43.0
	var pulse: = sin(t * PI)
	var size: = Vector2.ONE * (extent * (0.88 + power * 0.12) + pulse * 4)
	var alpha: = 0.72 + 0.28 * power
	var clearing: = clears.has(m.order)
	if clearing: alpha *= 0.57
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(p - size, size * 2), false, Color(RED, 0.5 + power * 0.38))
	d.draw_texture_rect(icon(m.royal), Rect2((p - size * 0.5).round(), size.round()), false, Color(Color.WHITE, alpha))
	if large:
		for side in [-1, 1]:
			var point: = p + Vector2((32 + 13 * (1 - power)) * side, 0)
			var mark: = PackedVector2Array([point + Vector2(side * 7, -10), point, point + Vector2(side * 7, 10)])
			d.draw_polyline(mark, INK, 8)
			d.draw_polyline(mark, GOLD, 4)
	if clearing and g.options84.hints:
		d.draw_rect(Rect2(p - Vector2(11, 11), Vector2(22, 22)), INK)
		for side in [-1, 1]:
			var arm: = Vector2(7, 7 * side)
			d.draw_line(p - arm, p + arm, MINT, 4)
	elif not m.active:
		var w: = 40 if large else 26
		var y: float = p.y + size.y * 0.5 + 3
		d.draw_rect(Rect2(p.x - w / 2 - 2, y - 2, w + 4, 7), INK)
		d.draw_rect(Rect2(p.x - w / 2, y, w * t, 3), GOLD if large else RED)

func shatter(g, m: Dictionary):
	var t: float = m.duration / 0.26
	for i in 6:
		var pos: Vector2 = m.pos + Vector2.from_angle(TAU * i / 6) * (36 - 24 * t)
		var size: = Vector2.ONE * roundf(3 + 6 * t)
		g.draw_target.draw_rect(Rect2((pos - size * 0.5).round(), size), Color(MINT if i % 2 else Color.WHITE, t))
