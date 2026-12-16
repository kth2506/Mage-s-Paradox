extends RefCounted

const INK: = Color("1d1832")
const GOLD: = Color("ffe18c")
const MINT: = Color("88ffcb")
const SKY: = Color("99e3ff")
const ROSE: = Color("ff879d")
const WHITE: = Color("fff9de")
const SPECTRUM: = [ROSE, SKY, GOLD]

const LAMB: = [
	".....www..ww.....",
	"...wwwwwwwwww....",
	"..wllwwwwwwwlw...",
	".wwoowwwwwwwoow..",
	".wloggwwwwwggolw.",
	"wwlooppvvvppoolww",
	"wwwwvddvvvddvwwww",
	"lwwwvdwvvvdwvwwwl",
	".lwwvrrwwwrrvwwl.",
	"..lllvvwddvvlll..",
	"...pwwlppplwwp...",
	"...vplllllllpv...",
	"...dd.......dd..."]
const FENCE: = [
	"..ga.....g.....ag..",
	".gwwg...gwg...gwwg.",
	"..gw...ggwgg...wg..",
	"..aa.....a.....aa..",
	"ggggggggggggggggggg",
	"aaaoaaaaaoaaaaaoaaa",
	"..ao.....o.....oa..",
	"..ao.....o.....oa..",
	"ggggggggggggggggggg",
	"ooaooooooaooooooaoo",
	".tam...mtam...mtam."]
const LETTER: = [
	"ggggggggggggg",
	"gawwwwwwwwwag",
	"gwawwwwwwwawg",
	"gwwawwwwwawwg",
	"gwwwarrrwawwg",
	"gwwarrrrrawwg",
	"gwawwrgrwwawg",
	"gawwwwrwwwwag",
	"ggggggggggggg"]
const MAILBOX: = [
	".....rrrrrrr....",
	"...rwwwrrrrrs...",
	"..rwwrrrrrrrrs..",
	"..rdddddddddrrs.",
	"..rdddddddddrrs.",
	"..rrrrrrrrrrrrs.",
	"..rwwrrrrrwwrrs.",
	"..rwdrwwwrddrrs.",
	"..rrrggaaggrrrs.",
	"..rssssssssssss.",
	"....oagagago....",
	"......oago......",
	"......oago......",
	".....aaaaaa....."]
const CLOUD: = [
	"........wwwww.........",
	".......wwwwwwb........",
	"......wwwwwwwbb.......",
	"...wwwwwwwwwwbbbbb....",
	"..wwwwwwwwwwwwwwbbb...",
	".wwwwwwwwwwwwwwwwbbb..",
	"wwwwwwdwwwwwwdwwwwbbl.",
	"bwwwwwdwwwwwwdwwwbbbl.",
	"bbwwrrwwwwwwwwwrrbbll.",
	".bbwwwwwdwwdwwwwbblll.",
	".lbbbbbbbddbbbbbblllv.",
	"..vlllllllllllllllv...",
	"....vvv..vvv..vvv....."]
const BIRD: = [
	"......gg.....",
	".....gggag...",
	"...ggwwwggg..",
	"..gwwwwwwggg.",
	"..gwgdgggdgg.",
	".aggddgggddga",
	"gggrrgaaggrrg",
	"aggwwwowwwwga",
	".aagwwwwwgga.",
	"...aaggggaa..",
	"....oo..oo..."]
const BLOOM: = [
	"....lll....",
	"...lwwll...",
	".llvlllvll.",
	"lwwlggglwwl",
	"llvgwwggvll",
	".vlggdgglv.",
	"llvgggggvll",
	"lwwvlllvwwl",
	".llvlwlvll.",
	"...llwll...",
	"....vvv...."]
const AIRSHIP: = [
	".........g.........",
	"........gwg........",
	"....ggggggggggg....",
	"..agwwwgwggbgggga..",
	".agwwblgwwbgblggga.",
	"agwwbblgbbbgblbblga",
	"gwbblplgblbgpllblpg",
	"gtbblplgblbgpllblpg",
	"agpplplgpllgplpppga",
	".agppvlgvllgvlppga.",
	"..aaggpgpppgpggga..",
	"....oaaagaaaaao....",
	"....o....o....o....",
	".....o...o...o.....",
	"...aggggggggggga...",
	"....aoobgagbooa....",
	".....aoooaoooa.....",
	".......ooooo......."]
const ROD: = [
	"....gg....",
	"...gwwg...",
	"..ggwwgg..",
	".agggggga.",
	"....ag....",
	"...gwwg...",
	"..agbbga..",
	".agwbbwga.",
	".agwttwga.",
	"..agggga..",
	"...oago...",
	"..aaggaa..",
	".oaaaaaao."]

func dash(d, a: Vector2, b: Vector2, col: Color):
	if a.distance_to(b) < 2: return
	d.draw_dashed_line(a, b, INK, 7, 9)
	d.draw_dashed_line(a, b, col, 3, 9)

func ray(d, a: Vector2, b: Vector2, col: Color):
	d.draw_line(a, b, INK, 9)
	d.draw_line(a, b, col, 4)
	d.draw_line(a, b, Color(WHITE, 0.69), 1.3)

func facet(d, p: Vector2, i: int, scale: float):
	var sides: int = [4, 6, 3][i]
	var vertices: = PackedVector2Array()
	for j in sides: vertices.append(p + Vector2.UP.rotated(j * TAU / sides) * scale)
	d.draw_colored_polygon(vertices, SPECTRUM[i])
	vertices.append(vertices[0])
	d.draw_polyline(vertices, INK, 6)
	d.draw_polyline(vertices, WHITE, 2)
	d.draw_circle(p + Vector2(-2, -3), scale * 0.22, WHITE)


func canopy_base(left: Vector2, right: Vector2, bird_x: float) -> Vector2:
	var fraction: = minf(0.5, 139.0 / left.distance_to(right))
	var t: = clampf((bird_x - left.x) / (right.x - left.x), fraction, 1.0 - fraction)
	return left.lerp(right, t)

func canopy(d, p: Vector2, q: Vector2, bird_x: float, col: Color):
	if absf(p.x - q.x) < 102: return
	var left: = p if p.x < q.x else q
	var right: = q if p.x < q.x else p
	var base: = canopy_base(left, right, bird_x)
	var half: = (right - left).limit_length(278) * 0.5
	var arc: = PackedVector2Array()
	for i in 19:
		var t: = i / 9.0 - 1.0
		arc.append(base + half * t - Vector2(0, 38 * (1 - t * t)))
	for j in 6:
		var a: = base + half * (j / 3.0 - 1.0)
		var b: = base + half * ((j + 1) / 3.0 - 1.0)
		var panel: = arc.slice(j * 3, j * 3 + 4)
		var scallop: = a.lerp(b, 0.5) + Vector2.DOWN * 9
		if j != 5: panel.append(b)
		panel.append(scallop)
		if j != 0: panel.append(a)
		d.draw_colored_polygon(panel, Color(col if j % 2 else WHITE, 0.83))
		if j != 0: d.draw_line(arc[j * 3], a, Color(INK, 0.6), 2)
		d.draw_polyline(PackedVector2Array([a, scallop, b]), INK, 3)
	d.draw_polyline(arc, INK, 6)
	d.draw_polyline(arc, col, 3)
	d.draw_circle(arc[9] - Vector2(0, 4), 6, GOLD)

func floor_marks(g, c, s):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var hub: Vector2 = c.center
	var col: = SKY
	match c.k:
		0:
			dash(d, s.sheep(c), c.target, GOLD)
			g.seal_art.tile(d, "sky_fence", FENCE, c.target, 4)
			if s.herd(c, p, q): col = MINT
		1:
			for j in 4:
				var v: Vector2 = ((c.start if c.armed else c.moving()) - hub).rotated(PI / 2 * j)
				var blade: = PackedVector2Array([hub + v * 0.15, hub + v * 0.43 + v.orthogonal() * 0.24, hub + v, hub + v * 0.74 - v.orthogonal() * 0.11])
				d.draw_colored_polygon(blade, Color(GOLD if j == 0 else SKY, 0.48 if j == 0 else 0.16))
				ray(d, hub + v * 0.15, hub + v, GOLD if j == 0 else Color(SKY, 0.62))
			d.draw_circle(hub, 16, INK)
			d.draw_circle(hub, 11, GOLD)
			if c.armed:
				ray(d, c.start, c.target, GOLD)
				c.socket(g, c.start, s.VANE)
				c.socket(g, c.target, s.VANE)
			if s.grips(c, p, q): col = MINT
		2:
			if not c.armed: dash(d, c.start, c.target, GOLD)
			elif s.flight == 0: dash(d, s.letter(c, p, q), c.target, GOLD)
			g.seal_art.tile(d, "sky_post", MAILBOX, c.target, 4)
			if s.fits(c, p, q): col = MINT
		3:
			var bird: Vector2 = s.chick(c)
			col = MINT if s.roof(c, p, q) else SKY
			var y: = bird + Vector2.UP * 76
			if col != MINT: dash(d, y - Vector2(102, 0), y + Vector2(102, 0), GOLD)
			canopy(d, p, q, bird.x, col)
		4: col = MINT if s.gauge(c, p, q) else SKY
		5:
			g.seal_art.tile(d, "sky_flower", BLOOM, c.start, 4, MINT if c.armed else WHITE)
			if s.near_line(p, q, c.moving(), 56) and c.armed: col = MINT
		6:
			c.socket(g, hub, c.SUN_RADIUS)
			if c.charge > 0: col = MINT
		7:
			g.seal_art.tile(d, "sky_rod", ROD, c.start, 4)
			if s.fits(c, p, q): col = MINT
		8:
			for i in 3:
				var v: Vector2 = c.direction.rotated((i - c.count) * TAU / 3)
				var mark: = hub + v * 139
				if i == c.count: dash(d, hub - v * 135, mark, SPECTRUM[i])
				else: d.draw_line(hub, mark, Color(SPECTRUM[i], 0.38), 3)
				facet(d, mark, i, 25 if i == c.count else 15)
			if s.prism(c, p, q): col = MINT
		9:
			var hit: int = s.cuts(c, p, q)
			for i in c.goal:
				if s.cut & (1 << i): continue
				var a: Vector2 = s.ship(c, i)
				var b: Vector2 = s.ship(c, i + 1)
				var live: bool = hit & (1 << i) != 0
				var cord: = MINT if live else GOLD
				ray(d, a, b, cord)
				if live: col = MINT
				for j in range(1, 12):
					var knot: = a.lerp(b, j / 12.0)
					d.draw_rect(Rect2(knot - Vector2(3, 3), Vector2(6, 6)), cord)
				var mid: = a.lerp(b, 0.5)
				d.draw_circle(mid, 14, INK)
				g.seal_art.exchange(d, mid, cord)
	if not g.swap_path.aiming: g.seal_art.thread(g, p, q, col)

func draw(g, c, s):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var hub: Vector2 = c.center
	var time: float = g.anim_time
	match c.k:
		0:
			var wool: Vector2 = s.sheep(c)
			var live: bool = s.herd(c, p, q)
			var at: Vector2 = s.behind(c)
			c.badge.arrow(d, at + c.direction * (sin(time * 6) * 8), c.direction, MINT if live else GOLD)
			d.draw_circle(wool + Vector2(0, 10), 20, Color(INK, 0.5))
			g.seal_art.tile(d, "sky_lamb", LAMB, wool - Vector2(0, absf(sin(time * 11)) * 9 if live else 3), 3.6)
		1:
			var tip: Vector2 = c.target if c.armed else c.moving()
			g.seal_art.glow(g, tip, GOLD, 67)
			d.draw_circle(tip, 19, INK)
			g.MoonUI.glint(g, tip, 16, GOLD)
			g.seal_art.progress(d, tip + Vector2(0, 33), s.progress, MINT)
		2:
			var at: Vector2 = s.letter(c, p, q)
			if s.flight > 0:
				var t: float = 1 - s.flight / s.POST_TIME
				at = s.sent_from.lerp(c.target, t) - Vector2(0, 86 * sin(PI * t))
			g.seal_art.tile(d, "sky_letter", LETTER, at + Vector2(0, 4 * sin(time * 5)), 3.6)
			if c.ready(g): g.seal_art.swap_signal(g, c.target - Vector2(0, 63))
		3:
			var bird: Vector2 = s.chick(c)
			var protected: bool = s.roof(c, p, q)
			var t: float = clampf(c.timer / s.downpour(c), 0, 1)
			var cloud: = bird - Vector2(0, 177)
			g.seal_art.tile(d, "sky_cloud", CLOUD, cloud, 4.5, WHITE if protected else Color("d2bcff"))
			for j in 7:
				var fall: = fposmod(2 * t + j * 0.41, 1)
				var at: = cloud + Vector2((j - 3) * 11, 31 + 102 * fall)
				if protected:
					var y: = lerpf(p.y, q.y, clampf((at.x - p.x) / (q.x - p.x), 0, 1))
					if at.y > y - 36: continue
				d.draw_line(at, at + Vector2(-2, 9), SKY, 4)
				d.draw_circle(at + Vector2(-2, 9), 3, SKY)
			g.seal_art.tile(d, "sky_chick", BIRD, bird, 4)
			g.seal_art.progress(d, cloud + Vector2(0, -40), t, MINT if protected else GOLD)
			if protected: g.seal_art.check(d, bird + Vector2(40, 0), MINT)
		4:
			var at: Vector2 = p - Vector2(0, 102)
			var live: bool = s.gauge(c, p, q)
			var meter: = Rect2(at - Vector2(111, 25), Vector2(222, 50))
			g.cute_panel(meter, INK, MINT if live else GOLD, 12, 3)
			var origin: = at - Vector2(96, 0)
			d.draw_rect(Rect2(origin - Vector2(0, 8), Vector2(192, 16)), Color("534b75"))
			d.draw_rect(Rect2(origin + Vector2((s.pressure(c) - s.PRESSURE_BAND) / 2, -8), Vector2(s.PRESSURE_BAND, 16)), MINT)
			for i in 17:
				var mark: = origin + Vector2(i * 12, 0)
				d.draw_line(mark, mark + Vector2(0, 5), INK, 2)
			var needle: = origin + Vector2(minf(192, p.distance_to(q) / 2), 0)
			d.draw_line(needle - Vector2(0, 13), needle + Vector2(0, 13), INK, 9)
			d.draw_line(needle - Vector2(0, 13), needle + Vector2(0, 13), WHITE, 5)
			if live: g.seal_art.check(d, at + Vector2(0, -37), MINT)
			else:
				var dir: = 1 if p.distance_to(q) < s.pressure(c) else -1
				c.badge.arrow(d, at + Vector2(0, -39), Vector2.RIGHT * dir, GOLD)
		5:
			var bloom: Vector2 = c.moving()
			g.seal_art.tile(d, "sky_flower", BLOOM, bloom, 4, WHITE if c.armed else Color("928dbe"))
			if c.armed:
				for j in 12:
					var a: = p.lerp(q, fposmod(j / 12.0 + time * 0.7, 1))
					d.draw_circle(a + Vector2(0, 5 * sin(j + time * 5)), 3, GOLD)
		6: g.seal_art.sun(g, c)
		7:
			var at: Vector2 = c.start
			var t: float = c.timer / s.strike_time(c)
			var bolt: = at - Vector2(0, 133 - 105 * t)
			var live: bool = c.ready(g)
			g.seal_art.glow(g, bolt, GOLD, 53)
			g.seal_art.tile(d, "sky_spark", g.seal_art.SPARK, bolt, 3.4)
			g.seal_art.progress(d, at + Vector2(0, 38), t, MINT if live else GOLD)
			if live: g.seal_art.swap_signal(g, at + Vector2(48, -32))
		8:
			var hue: Color = SPECTRUM[c.count]
			if s.prism(c, p, q): ray(d, hub, c.target, hue)
			g.seal_art.glow(g, hub, hue, 64)
			facet(d, hub, c.count, 28)
			g.seal_art.progress(d, hub + Vector2(0, 39), s.progress, MINT)
		9:
			for i in c.goal:
				var at: Vector2 = s.ship(c, i)
				if s.cut & (1 << i) and s.cut & (1 << posmod(i - 1, c.goal)): continue
				d.draw_circle(at + Vector2(0, 15), 19, Color(INK, 0.65))
				g.seal_art.tile(d, "sky_ship", AIRSHIP, at - Vector2(0, 14 + 4 * sin(i + time * 3)), 3.3)
			if c.ready(g): g.seal_art.swap_signal(g, hub)
			if s.flash > 0:
				for at in s.slashes:
					var span: float = 34 * s.flash / 0.38
					for v in [Vector2(1, 1), Vector2(1, -1)]:
						d.draw_line(at - v * span, at + v * span, WHITE, 5)
