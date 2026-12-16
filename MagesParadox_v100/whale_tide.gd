extends RefCounted


const DEPTH: = 100.0
const WIDTH: = 88.0
const LIMIT: = 460.0
const BRACE: = 0.2
const BREAK: = 0.48
const SEA: = Color("3877cf")
const FOAM: = Color("bbf9ff")
const MINT: = Color("7fffc7")
const INK: = Color("15203d")
const GOLD: = Color("ffd887")
var braced: = 0.0
var foam_left: = 0.0
var split: = Vector2.ZERO
var outward: = Vector2.ZERO

func reset():
	braced = 0
	foam_left = 0

func axis(c) -> Vector2:

	if c.turn > 0: return [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT][c.count % 3]
	return Vector2.from_angle( - PI / 4 + PI / 4 * c.count)

func period(c) -> float:
	return 2.6 if c.turn > 0 else 2.3

func aligned(c, p: Vector2, q: Vector2) -> bool:
	var dir: = axis(c)
	var between: = q - p
	return absf(between.dot(dir)) >= DEPTH and absf(between.cross(dir)) <= WIDTH and between.length() <= LIMIT

func lead(c, p: Vector2, q: Vector2) -> Vector2:
	return p if (q - p).dot(axis(c)) >= 0 or p.distance_to(q) > LIMIT else q

func tick(g, c, dt: float) -> bool:
	foam_left = maxf(0, foam_left - dt)
	braced = minf(braced + dt, BRACE) if aligned(c, g.player, g.double_position) else 0
	if c.pulse < period(c): return false
	c.pulse = 0
	if braced < BRACE:
		g.seal_pressure.miss(g)
		c.strike(g, g.player, 1.1)
		return false
	braced = 0
	split = lead(c, g.player, g.double_position)
	outward = axis(c)
	foam_left = BREAK
	g.double_recharge = minf(g.double_recharge, 0.35)
	return true

func foam(d, points: PackedVector2Array):
	d.draw_polyline(points, INK, 28)
	d.draw_polyline(points, SEA, 21)
	d.draw_polyline(points, Color("58d6f1"), 12)
	d.draw_polyline(points, FOAM, 4)
	for i in range(1, points.size(), 3):
		d.draw_rect(Rect2(points[i].round() - Vector2(4, 4), Vector2(8, 8)), Color.WHITE)

func draw_floor(g, c):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var dir: = axis(c)
	var side: = dir.orthogonal()
	var front: = lead(c, p, q)
	var tint: = MINT if aligned(c, p, q) else GOLD

	var a: = front + dir * DEPTH
	var b: = front + dir * clampf(p.distance_to(q) + 36, 245, 445)
	var zone: = PackedVector2Array([front, a - side * WIDTH, b - side * WIDTH, b + side * WIDTH, a + side * WIDTH, front])
	d.draw_colored_polygon(zone.slice(0, 5), Color(tint, 0.11))
	d.draw_polyline(zone, Color(tint, 0.68), 3)
	for i in 3:
		c.trial.arrow(d, front + dir * (72 + i * 53 + 8 * sin(g.anim_time * 5)), dir, tint)
	g.seal_art.thread(g, p, q, tint)
	var t: = clampf(c.pulse / period(c), 0, 1)
	var crest: = front - dir * ((1 - t) * (277 - 98 * absf(dir.y)) + 30)
	var points: = PackedVector2Array()
	for i in range(-20, 21):
		var pos: = crest + side * i * 11 + dir * 8 * sin(g.anim_time * 6 + i * 0.76)
		points.append(pos)
		if i % 4 == 0:
			var spray: = pos - dir * (20 + fposmod(i * 13.4 + g.anim_time * 64, 36))
			d.draw_rect(Rect2(spray.round(), Vector2(6, 6)), FOAM)

	for layer in [2, 1]:
		var water: = PackedVector2Array()
		for i in points.size():
			water.append(points[i] - dir * (layer * 34 + 8 * sin(i * 0.5 + g.anim_time * 4)))
		var band: = points.duplicate()
		water.reverse()
		band.append_array(water)
		d.draw_colored_polygon(band, Color(SEA, 0.21))
		d.draw_polyline(water, Color(FOAM, 0.54), 3)
	foam(d, points)
	for k in 6:
		var wavelet: = points[3 + k * 7]
		for sign_y: float in [-1, 1]:
			var s: = side * sign_y
			var curl: = PackedVector2Array([wavelet - dir * 20 + s * 25, wavelet - dir * 8 + s * 16, wavelet + s * 13, wavelet + dir * 4 + s * 4])
			d.draw_polyline(curl, FOAM, 6)
		d.draw_rect(Rect2((wavelet - dir * 12).round() - Vector2(5, 5), Vector2(10, 10)), Color.WHITE)
	for i in [-1, 0, 1]:
		c.trial.arrow(d, crest + side * 133 * i + dir * 35, dir, FOAM)
	if foam_left <= 0: return
	var spread: = 1.0 - foam_left / BREAK
	for sign_y: float in [-1, 1]:
		var arm: = PackedVector2Array()
		for j in 13:
			var u: = j / 12.0
			arm.append(split + outward * (spread * 224 - 76 * u) + outward.orthogonal() * sign_y * (43 + spread * 135 + 42 * sin(PI * u)))
		foam(d, arm)

func draw(g, c):
	var d = g.draw_target
	var q: Vector2 = g.swap_path.seal_target(g)
	var front: = lead(c, g.player, q)
	var ready: = aligned(c, g.player, q)
	var hue: = MINT if ready else GOLD
	var dir: = axis(c)
	var edge: = PackedVector2Array()
	for i in range(-6, 7):
		edge.append(front - dir.rotated(i * 0.16) * 63)
	d.draw_polyline(edge, INK, 13)
	d.draw_polyline(edge, hue, 7)
	g.seal_art.progress(d, front + Vector2(0, 41), c.pulse / period(c), hue)
	if ready: g.MoonUI.glint(g, front - dir * 63, 12, MINT)
