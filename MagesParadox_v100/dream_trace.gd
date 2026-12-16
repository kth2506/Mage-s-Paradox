extends RefCounted


const INK: = Color("211934")
const LILAC: = Color("d1a5ff")
const MINT: = Color("94ffe0")
var point: = Vector2.ZERO
var other: = Vector2.ZERO
var remaining: = 0.0
var duration: = 0.0
var step: = -1
var line: = false
var leaf: = -1

func clear():
	remaining = 0
	leaf = -1
	step = -1

func active(c) -> bool:
	return remaining > 0 and (step == c.count or (leaf >= 0 and c.count <= leaf))

func tick(c, dt: float):
	if not active(c): clear()
	else: remaining = maxf(0, remaining - dt)

func remember(g, c, p: Vector2, q: Vector2, seconds: float, thread: = false, index: = -1):
	point = p
	other = q
	step = c.count
	duration = seconds
	remaining = seconds
	line = thread
	leaf = index
	g.add_spell_visual(p, 5, "cast", 38, 0.36)

func record(g, c, origin: Vector2):
	if not g.seal_locked or g.phase_guard > 0 or not g.double_active: return
	var end: Vector2 = g.player
	if origin.distance_to(end) < 60: return
	if c == g.sovereign:
		var t = c.trial
		match c.key:
			15:
				var j: = floori(t.elapsed / 0.85)
				if j >= c.count and j < 3 and minf(origin.distance_to(t.path[j]), end.distance_to(t.path[j])) < 53:
					remember(g, c, t.path[j], end, 4.5, false, j)
			16:
				if not active(c) and t.lasso.fits(origin, end):
					remember(g, c, origin, end, 0.74, true)
			17:
				if g.pads.fits(origin, end, t.a, t.b, 47, 46):
					remember(g, c, t.a, t.b, 1.1, true)
			18:
				if origin.distance_to(t.hub) > 125 and end.distance_to(t.hub) > 177 and g.boss_link.spans(origin, end, t.hub, 58):
					remember(g, c, t.hub, end, 1.2)
			19:
				if not active(c) and t.moon.ready(t, origin, end):
					remember(g, c, origin, end, 1.75, true)
		return
	match c.id:
		0:
			if origin.distance_to(c.target) < 68 and end.distance_to(c.target) > 95:
				remember(g, c, c.target, end, 1.9)
		1, 3, 4: c.games.swap(g, c, origin)
		2:
			var boss: Dictionary = g.mirror.boss(g)
			if not active(c) and not boss.is_empty() and c.moon_line(g, boss.p, origin, end):
				remember(g, c, origin, end, 1.5, true)

func draw(g, c):
	if not active(c): return
	var d = g.draw_target
	if line:
		d.draw_dashed_line(point, other, INK, 7, 10)
		d.draw_dashed_line(point, other, LILAC, 3, 10)
		for i in 4:
			var pos: = point.lerp(other, fposmod(i * 0.25 + g.anim_time * 0.64, 1))
			d.draw_rect(Rect2(pos - Vector2(3, 3), Vector2(6, 6)), MINT)
	var offset: = Vector2.UP * 94
	for option in [Vector2.UP, Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN]:
		var screen: Vector2 = g.cues.screen(g, point + option * 94)
		if not g.compass.covered(screen) and not g.compass.covered(screen + option * 24):
			offset = option * 94
			break
	var p: = point + offset + Vector2(0, 3 * sin(g.anim_time * 4))
	var axis: = point.direction_to(p)
	d.draw_dashed_line(point + axis * 8, p - axis * 22, LILAC, 2, 5)
	d.draw_circle(p, 23, INK)
	d.draw_arc(p, 21, - PI / 2, - PI / 2 + TAU * remaining / duration, 32, MINT, 3)
	if leaf >= 0:
		g.text_center_fit(p + Vector2(0, 7), str(leaf + 1), 34, 21, MINT)
	else:
		d.draw_circle(p, 13, LILAC)
		d.draw_circle(p + Vector2(5, -4), 11, INK)
		d.draw_rect(Rect2(p + Vector2(4, -6), Vector2(4, 12)), MINT)
		d.draw_rect(Rect2(p + Vector2(0, -2), Vector2(12, 4)), MINT)
