extends RefCounted

const INK: = Color("211836")
const GOLD: = Color("ffdf88")
const MINT: = Color("82ffdb")
const SKY: = Color("91ddff")
const ROSE: = Color("ff8f97")
const VIOLET: = Color("c099ff")
const PAPER: = Color("fff6d4")
const BLOT: = [
	".....ppp......",
	"...ppvlvp.....",
	"...pvwwvpp..p.",
	".pppvllvvpp.p.",
	".pvvvppppppp..",
	"pppwwpppwwppp.",
	"pppwwpdpwwppp.",
	".pprrdddrrpp..",
	".pppppppppppp.",
	"..ddppppdd..p.",
	".p..dddd..p..."]
const CRANE: = [
	".........rr....",
	".w......raws...",
	".ww....aww...ww",
	".wlw..aww..wwwl",
	".wlwwaww.wwwll.",
	"..wlwwwwwwll...",
	"..vllwwwllv..w.",
	"...vllwllwwwl..",
	".....vlllv.....",
	".......v......."]
const WICK: = [
	".....d.....",
	"....gdg....",
	"...gwwww...",
	"...wllllg..",
	"...wwgwwa..",
	"...wglwla..",
	"...wllwla..",
	"...wllllo..",
	"..oaaagao..",
	".agwwgwgga.",
	"..ooooooo.."]
const FLAME: = [
	"....g....",
	"...gw....",
	"...awa.a.",
	".aagwgaa.",
	".agwwwwa.",
	"agwwwwwga",
	"agwgwgwga",
	".agwwgga.",
	"..aaaaa.."]
const PEN: = [
	".......www",
	".....wwwlw",
	"....wwlbll",
	"...wwlbl.l",
	"..wwlblvl.",
	"..wlblvl..",
	".wllvvl...",
	".lglll....",
	".g........",
	"o........."]
const ORB: = [
	"....bbbb.....",
	"..bbwwwwbb...",
	".bwwm....mb..",
	".bwm.lll..b..",
	"bw..lwwwl..b.",
	"bm.lwwwlvl.b.",
	"b..lwllvvv.b.",
	"b..lvvvvpv.b.",
	".b..vpppv.mb.",
	".mb..ppp.mb..",
	"..bmm..mbb...",
	"....bbbb....."]
const SPOOL: = [
	"..ggwwwwwgg..",
	".gaaaaaaaaag.",
	"..oorrsssoo..",
	"..sllrrrsss..",
	"..rrsssllrr..",
	"..sllrrrsss..",
	"..rrsssllrr..",
	"..sllrrrsss..",
	"..rrsssllrr..",
	"..oosrrrsoo..",
	".gwwwaaaaagg.",
	"..ooooooooo.."]
const TOME: = [
	"..pp.......pp..",
	".pvvpp...ppvvp.",
	".pvvvvp.pvvvvp.",
	".pvvvvlplvvvvp.",
	".pvwwwwwwwwwvp.",
	".pwwddwdddwwwp.",
	".pvwddbddddwvp.",
	".pvvwdbdddwvvp.",
	".ppvvwwwwwvvpp.",
	".gppvvvlvvvppg.",
	".aggppplpppgga.",
	"..oogggrrggoo..",
	".......rs......",
	".......r......."]
const CLOSED: = [
	"..pp.......pp..",
	".pvvpp...ppvvp.",
	".pvvvvp.pvvvvp.",
	".pvvvvlplvvvvp.",
	".pvvvvlplvvvvp.",
	".pvvvvlplvvvvp.",
	".pwvvvvvvvvvwp.",
	".pvwwwwwwwwwvp.",
	".ppvvvvvvvvvpp.",
	".gppvvvlvvvppg.",
	".aggppplpppgga.",
	"..oogggrrggoo..",
	".......rs......",
	".......r......."]
const GLASS: = [
	".aggwwwwwgga.",
	".aoooooooooa.",
	"..b.......b..",
	"..bw.....mb..",
	"..mbgggggbm..",
	"...mbagabm...",
	"....mbgbm....",
	".....bgb.....",
	"....mbgbm....",
	"...mb.g.bm...",
	"..mb..g..bm..",
	"..b..gga..b..",
	"..bwgggaamb..",
	".aggwwwwwgga.",
	".aoooooooooa."]
const RIBBON: = [
	".agggga.",
	"agwwwwga",
	".arssra.",
	".arrrra.",
	".arwwra.",
	".arrrra.",
	".arrrra.",
	".ar..ra.",
	".a....a."]
const STAR: = [
	"......w......",
	".....gwg.....",
	".....gwg.....",
	"....gwwwg....",
	".gggwwwwwggg.",
	"wggwwwwwwwggw",
	".agwwwwwwwga.",
	"...gwwwwwg...",
	"...gggwggg...",
	"..agggaggga..",
	"..aga...aga..",
	".aa.......aa."]
const RUNES: = [
	["...w...", "..www..", ".ww.ww.", "ww...ww", "wwwwwww", "ww...ww", "ww...ww"],
	["ww...ww", "ww...ww", "wwwwwww", "ww...ww", "ww...ww", "ww...ww", ".wwwww."],
	["wwwwwww", "..www..", "...w...", "...w...", "...w...", "..www..", "wwwwwww"]]

func rune(g, d, at: Vector2, symbol: int, scale: float, lit: bool):
	var color: Color = [ROSE, MINT, GOLD][symbol]
	var edge: = scale * 5
	var box: = Rect2(at - Vector2.ONE * edge, Vector2.ONE * edge * 2)
	d.draw_rect(box.grow(6), INK)
	d.draw_rect(box.grow(3), PAPER if lit else color)
	d.draw_rect(box, Color("364459") if lit else INK)
	g.seal_art.tile(d, "type%d" % symbol, RUNES[symbol], at, scale, color)

func sheet(d, points: PackedVector2Array, color: Color):
	d.draw_colored_polygon(points, color)
	points.append(points[0])
	d.draw_polyline(points, INK, 6)
	d.draw_polyline(points, PAPER, 2)

func origami(g, c, s, p: Vector2, q: Vector2):
	var d = g.draw_target
	var u: Vector2 = c.direction
	var v: = u.orthogonal()
	var mid: Vector2 = c.center
	var hit: bool = s.fold(c, p, q)
	var paint: = MINT if hit else GOLD
	for side: float in [-1, 1]:
		var width: = 143.0
		if c.passed and side > 0: width *= cos(PI * (1 - s.flight / 0.48))
		if absf(width) < 1: continue
		var wing: = v * side * width
		sheet(d, PackedVector2Array([mid - u * 120, mid + wing * 0.88 - u * 62, mid + wing + u * 128, mid + u * 77]), Color(paint if side > 0 else SKY, 0.31))
		d.draw_line(mid + wing * 0.88 - u * 62, mid + u * 77, Color(PAPER, 0.52), 2)
	c.sky_art.dash(d, mid - u * 156, mid + u * 143, paint)
	if not hit and not c.passed:
		var ghost: Vector2 = s.reflection(c, p)
		if ghost.distance_to(mid) < 186 and ghost.distance_to(p) > 115:
			g.seal_art.socket(g, ghost, false)
			c.sky_art.dash(d, p, ghost, SKY)

func constellation(g, c, s, live: bool):
	var d = g.draw_target
	var complete: bool = c.passed and c.count + 1 == c.goal
	var fraction: float = 1.0 - s.flight / (0.62 if complete else 0.26)
	for i in c.goal:
		var a: Vector2 = s.star(c, i)
		var b: Vector2 = s.star(c, i + 1)
		if i < c.count:
			c.sky_art.ray(d, a, b, PAPER if complete else MINT)
		elif i == c.count:
			c.sky_art.dash(d, a, b, MINT if live else GOLD)
			var writing: = a.lerp(b, fraction if c.passed else fposmod(g.anim_time, 1))
			if c.passed: c.sky_art.ray(d, a, writing, MINT)
			g.MoonUI.glint(g, writing, 11, PAPER)
		else:
			d.draw_line(a, b, Color(VIOLET, 0.47), 2)
	for i in c.goal:
		var point: Vector2 = s.star(c, i)
		var focus: bool = point.is_equal_approx(c.start) or point.is_equal_approx(c.target)
		var tint: = MINT if complete or (focus and live) else PAPER if focus else SKY if i <= c.count else VIOLET
		var size: = 4.6 if focus else 3.4 if i <= c.count else 2.2
		if focus or complete:
			g.seal_art.glow(g, point, tint, 82)
			if c.turn < 0 and not c.passed:
				for j in 4:
					var tail: Vector2 = c.center + (point - c.center).rotated(-0.19 - j * 0.075)
					d.draw_circle(tail, 4 - j * 0.65, Color(tint, 0.79 - j * 0.15))
		if c.count == i and not c.passed:
			var dir: Vector2 = c.center.direction_to(point)
			c.badge.arrow(d, point + dir * (46 + 4 * sin(5 * g.anim_time)), - dir, GOLD)
		g.seal_art.tile(d, "archive_star", STAR, point, size, tint)

func floor_marks(g, c, s):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var h: Vector2 = c.center
	var ok: bool = s.preview(g, c, p, q)
	if not g.swap_path.aiming:
		if c.k == 12: ok = s.lit(c, p, q)
		elif c.k in [17, 18]: ok = s.fits(g, c, p, q)
	var tint: = MINT if ok else SKY
	match c.k:
		10:
			for i in c.goal:
				var pos: Vector2 = s.stain(c, i)
				if s.erased & (1 << i):
					g.seal_art.check(d, pos, MINT)
					continue
				for n in 5:
					var drop: = pos + Vector2.from_angle(n * TAU / 5.0 + i) * (35 + 6 * sin(i + n))
					d.draw_rect(Rect2(drop, Vector2(9, 9)), VIOLET)
				g.seal_art.tile(d, "archive_blot", BLOT, pos, 4.4, MINT if s.wipes(c, p, q, i) else Color.WHITE)
		11: origami(g, c, s, p, q)
		12:
			c.sky_art.dash(d, c.start, s.wick(c), GOLD)
			for point: Vector2 in [c.start, s.wick(c)]:
				g.seal_art.tile(d, "archive_wick", WICK, point, 4.2)
		13:
			if c.armed:
				var first: Vector2 = c.ink_axis * 158
				c.sky_art.ray(d, h - first, h + first, VIOLET)
			var tip: Vector2 = c.stroke_axis() * 144
			c.sky_art.dash(d, h - tip, h + tip, tint if ok else GOLD)
			g.seal_art.tile(d, "archive_pen", PEN, h + tip, 4.6)
			g.seal_art.tile(d, "archive_pen", PEN, h - tip, 4.6)
		14:
			var axis: Vector2 = s.net_axis(c)
			for n in 12:
				var t: = fposmod(c.timer / s.BUBBLE_PERIOD - n / 12.0, 1.0)
				var pos: Vector2 = s.stream(c, t)
				d.draw_arc(pos, 4 + n % 3, 0, TAU, 10, Color(SKY, 0.74), 2)
			if not s.stretched(c, p, q):
				var crossbar: Vector2 = s.pearl(c)
				c.sky_art.dash(d, crossbar - axis * 86, crossbar + axis * 86, GOLD)
			else:
				var net: = PackedVector2Array()
				for j in 15:
					var t: = j / 14.0
					var top: = p.lerp(q, t)
					var knot: = top + axis.orthogonal() * (30 if j % 2 else 19) * sin(t * PI)
					net.append(knot)
					d.draw_line(top, knot, SKY, 2)
				d.draw_polyline(net, SKY, 3)
		15:
			c.socket(g, h, s.SPINDLE_RADIUS)
			var left: Vector2 = s.peg(c, 1)
			var right: Vector2 = s.peg(c, 0)
			var middle: = left.lerp(right, 0.5)
			var goal: Vector2 = s.peg(c, s.shuttle)
			for j in 9:
				var warp: = left.lerp(right, j / 8.0)
				d.draw_line(h, warp, Color(VIOLET, 0.57), 3)
			for j in s.shuttle:
				var row: = Vector2(0, -14 - 12 * j)
				d.draw_line(left + row, right + row, MINT, 5)
			d.draw_line(left, right, INK, 14)
			d.draw_line(left, right, GOLD, 4)
			for post in [left, right]:
				d.draw_rect(Rect2(post - Vector2(10, 35), Vector2(20, 70)), INK)
				d.draw_rect(Rect2(post - Vector2(6, 31), Vector2(12, 62)), GOLD if post == goal else VIOLET)
			g.seal_art.arrows(d, middle, goal, MINT, fposmod(g.anim_time * 2, 1))
			if s.shuttle > 0 and not s.crossed: g.MoonUI.glint(g, middle, 12, PAPER)
			g.seal_art.glow(g, goal, GOLD, 70)
			g.seal_art.tile(d, "archive_spool", SPOOL, goal, 4)
		16:
			for i in 3:
				var pos: Vector2 = s.rune(c, i)
				var occupied: bool = minf(p.distance_to(pos), q.distance_to(pos)) <= s.TYPE_RADIUS
				rune(g, d, pos, s.symbol(c, i), 4.5, i == 0 and occupied)
				if occupied and i != 0:
					d.draw_rect(Rect2(pos - Vector2.ONE * 29, Vector2.ONE * 58), ROSE, false, 3)
			rune(g, d, h, s.symbol(c, 0), 6, minf(p.distance_to(h), q.distance_to(h)) <= s.TYPE_RADIUS)
			if ok: d.draw_dashed_line(h + c.direction * 39, s.rune(c, 0) - c.direction * 30, MINT, 4, 9)
		17:
			if s.sleeping(c): c.sky_art.dash(d, c.start, c.target, MINT)
		18:
			if c.armed:
				var tip: Vector2 = c.ink_axis * 136
				c.sky_art.dash(d, h - tip, h + tip, GOLD)
				var t: float = clampf(c.timer / s.SAND_START, 0, 1)
				for side in [-1, 1]:
					g.MoonUI.glint(g, h + tip * side * (1.0 - t), 14, GOLD)
		19: constellation(g, c, s, ok)
	if not g.swap_path.aiming: g.seal_art.thread(g, p, q, tint)

func draw(g, c, s):
	var d = g.draw_target
	var h: Vector2 = c.center
	var time: float = g.anim_time
	var icon: = h
	match c.k:
		11:
			var lift: float = 1 - s.flight / 0.48 if c.passed else 0
			g.seal_art.tile(d, "archive_crane", CRANE, h - Vector2(0, 58 + lift * 108 + 4 * sin(5 * time)), 4.3)
		12:
			var flame: Vector2 = c.start.lerp(s.wick(c), s.progress)
			flame.y -= 39 + sin(s.progress * PI) * 29 + 3 * sin(time * 8)
			g.seal_art.glow(g, flame, GOLD, 108)
			g.seal_art.tile(d, "archive_flame", FLAME, flame, 4.3)
			if s.progress > 0: g.seal_art.progress(d, h + Vector2(0, 37), s.progress, GOLD)
		14:
			var pos: Vector2 = s.pearl(c)
			g.seal_art.glow(g, pos, SKY, 83)
			g.seal_art.tile(d, "archive_pearl", ORB, pos, 4.6)
		15:
			if s.spooling(c, g.player, g.double_position):
				g.seal_art.tile(d, "archive_spool", SPOOL, h - Vector2(0, 71), 3.8)
			g.seal_art.progress(d, h + Vector2(0, 44), s.progress, MINT)
		16:
			icon = s.rune(c, 0) + Vector2.UP * 49
			g.MoonUI.glint(g, h - Vector2(0, 48), 8, GOLD)
		17:
			var sleeping: bool = s.sleeping(c) or c.passed
			if c.passed:
				var t: float = 1 - s.flight / s.STEAL_TIME
				g.seal_art.tile(d, "archive_page", RIBBON, c.start.lerp(s.escape, t) - Vector2(0, 41 + sin(PI * t) * 83), 4.8)
			var pos: Vector2 = c.start + Vector2(0, -60 + 4 * sin(time * 3))
			var ratio: float = fposmod(c.timer, s.EYE_PERIOD) / s.EYE_PERIOD
			if sleeping:
				g.seal_art.tile(d, "archive_sleep", CLOSED, pos, 4.2)
				for i in 3:
					g.MoonUI.glint(g, pos + Vector2(34 + i * 10, -19 - i * 9 + 4 * sin(time * 4 + i)), 6 - i, MINT)
			else: g.seal_art.tile(d, "archive_watch", TOME, pos, 4.2)
			if not c.passed: g.seal_art.progress(d, pos + Vector2(0, 42), ratio, MINT if sleeping else ROSE)
			icon = c.start.lerp(c.target, 0.38)
		18:
			g.seal_art.tile(d, "archive_sand", GLASS, h, 4.4, MINT if s.rewind(c) else Color.WHITE)
			icon = h + Vector2(0, 67)
			if c.armed:
				var ratio: float = c.timer / s.SAND_END
				g.seal_art.progress(d, h + Vector2(0, -47), ratio, MINT if s.rewind(c) else GOLD)
		19:
			icon = c.start.lerp(c.target, 0.5)
			if c.passed and c.count + 1 == c.goal:
				var t: float = 1.0 - s.flight / 0.62
				g.seal_art.glow(g, h, PAPER, 182)
				g.seal_art.tile(d, "archive_star", STAR, h, 4.0 + 3.2 * sin(t * PI))
				for n in 12:
					var dir: = Vector2.from_angle(n * TAU / 12)
					g.MoonUI.glint(g, h + dir * (41 + 137 * t), 9 * (1 - t) + 3, MINT if n % 2 else GOLD)
	if c.ready(g): g.seal_art.swap_signal(g, icon)
