extends RefCounted

const BUNNY: = [
	"....gg.....gg....",
	"...gwwg...gwwg...",
	"...gwwg...gwwg...",
	"...gwwgggggwwg...",
	"..ggwwwwwwwwwgg..",
	".gwwwwwwwwwwwwgg.",
	".gwwwwwwwwwwwwwg.",
	"gwwwwwwwwwwwwwwgg",
	"gwwwwddwwwddwwwgg",
	"gwwwwddwwwddwwwgg",
	"gwwrrwwwwwwwrrggg",
	"ggwwwwwdddwwwggga",
	".ggwwwwwwwwwggga.",
	".agggwwwwwggggaa.",
	"..aagggggggggaa..",
	"....aaaaaaaaa...."]
const DROP: = 2.12
const RETURN: = 0.54
const EARLY: = 0.82
const LATE: = 0.42
const OFFSETS: = [Vector2(-108, 48), Vector2(106, -54), Vector2(45, 102), Vector2(-89, -75)]
var landing: = Vector2.ZERO
var bounce: = 0.0

func reset(c, t):
	landing = t.hub + OFFSETS[c.count] * c.turn
	bounce = 0

func spans(p: Vector2, q: Vector2) -> bool:
	if p.distance_to(q) < 100: return false
	var contact: = Geometry2D.get_closest_point_to_segment(landing, p, q)
	return contact.distance_to(landing) <= 68 and minf(p.distance_to(contact), q.distance_to(contact)) >= 18

func window(t) -> bool:
	return bounce == 0 and t.elapsed >= DROP - EARLY and t.elapsed <= DROP + LATE

func ready(t, p: Vector2, q: Vector2) -> bool:
	return window(t) and spans(p, q)

func tick(g, c, t, dt: float) -> bool:

	if bounce > 0:
		bounce += dt
		t.progress = clampf(bounce / RETURN, 0, 1)
		return bounce >= RETURN
	if t.elapsed >= DROP and c.trace.active(c):
		bounce = dt
		g.burst(landing, 54, t.GREEN)
		g.sfx("snap")
	elif t.elapsed > DROP + LATE:
		g.burst(landing, 45, t.RED)
		t.elapsed = 0
		g.seal_pressure.miss(g)
		g.double_recharge = minf(g.double_recharge, 0.45)
	return false

func floor_line(g, c, t):
	if bounce > 0: return
	var d = g.draw_target
	var held: bool = c.trace.active(c)
	var p: Vector2 = c.trace.point if held else g.player
	var q: Vector2 = c.trace.other if held else g.swap_path.seal_target(g)
	var color: Color = t.GREEN if held or ready(t, p, q) else t.GOLD if spans(p, q) else t.BLUE
	if not held: g.seal_art.thread(g, p, q, color)
	d.draw_circle(landing, 45, Color(color, 0.16))
	for i in 4:
		var ray: = Vector2.from_angle(PI / 4 + i * PI / 2)
		var p1: = landing + ray * 46
		d.draw_line(p1 + ray.rotated(PI / 4) * 14, p1 - ray * 5, color, 4)
		d.draw_line(p1 + ray.rotated( - PI / 4) * 14, p1 - ray * 5, color, 4)
	var r: float = 43 + 48 * maxf(0, 1 - t.elapsed / DROP)
	d.draw_arc(landing, r, 0, TAU, 52, t.INK, 5)
	d.draw_arc(landing, r, 0, TAU, 52, color, 2)

func arc(start: Vector2, ratio: float) -> Vector2:
	var f: = clampf(ratio, 0, 1)
	var base: = landing.lerp(start, f) if bounce > 0 else start.lerp(landing, f)
	return base - Vector2(0, (145 if bounce > 0 else 108) * 4 * f * (1 - f))

func draw(g, c, t):
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return
	var start: Vector2 = boss.p + Vector2(0, -54)
	var ratio: float = bounce / RETURN if bounce > 0 else minf(1, t.elapsed / DROP)
	var hue: Color = t.GREEN if bounce > 0 or c.trace.active(c) else t.GOLD
	var d = g.draw_target
	for i in range(1, 17):
		var f: = i / 16.0
		if f <= ratio: continue
		d.draw_circle(arc(start, f), 3, Color(hue, 0.7))
	var p: = arc(start, ratio)
	for i in range(4, 0, -1):
		d.draw_circle(arc(start, ratio - i * 0.035), 22 - i * 3, Color(hue, 0.14))
	d.draw_circle(p, 33, Color(hue, 0.28))
	g.seal_art.tile(d, "volley_bunny", BUNNY, p, 3)
	if c.trace.active(c): return
	if ready(t, g.player, g.double_position):
		g.seal_art.swap_signal(g, landing + Vector2(0, 68))
