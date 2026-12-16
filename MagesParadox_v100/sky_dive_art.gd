extends RefCounted

const INK: = Color("211735")
const HOT: = Color("ff5667")
const GOLD: = Color("ffdc88")
const MINT: = Color("76ffda")
const PEARL: = Color("fff5dd")

func arrow(d, p: Vector2, axis: Vector2, color: Color, length: = 10.0):
	var wing: = axis.orthogonal() * length * 0.76
	var v: = PackedVector2Array([p + wing - axis * length, p, p - wing - axis * length])
	d.draw_polyline(v, INK, 7)
	d.draw_polyline(v, color, 3)



func guide(g, s, m: Dictionary):
	if m.hit: return
	var d = g.draw_target
	var clock = g.seal_pressure.sweeps
	var t: float = maxf(0, clock.age(m))
	var path: PackedVector2Array = m.route.sweep
	var step: float = m.art_span / (path.size() - 1)
	var start: = floori(t / step) + 1
	var end: = path.size() - 1
	var pass_time: float = s.next_pass(m, t)
	if pass_time < INF: end = roundi(pass_time / step)
	var color: = HOT if m.locked else GOLD


	var body: = Rect2(m.pos - Vector2(65, 142 + lift(s, m)), Vector2(130, 131))
	if m.locked:
		for i in range(end + 2, path.size(), 3):
			var dot: Vector2 = m.target + path[i]
			if not body.has_point(dot):
				d.draw_rect(Rect2(dot - Vector2(2, 2), Vector2(5, 5)), Color(HOT, 0.74))
	var line: = PackedVector2Array([m.target + clock.sample(m.route, t)])
	for i in range(start, end + 1):
		var point: Vector2 = m.target + path[i]
		if body.has_point(point):
			if not line.is_empty():
				segment(g, line, color)
				line.clear()
		else: line.append(point)
	segment(g, line, color)

func segment(g, line: PackedVector2Array, color: Color):
	var d = g.draw_target
	if line.size() < 2: return
	d.draw_polyline(line, Color(INK, 0.7), 11)
	d.draw_polyline(line, Color(color, 0.95), 5)
	d.draw_polyline(line, Color(PEARL, 0.84), 1)
	var dist: = fposmod(g.anim_time * 96, 58)
	for i in range(1, line.size()):
		var length: = line[i - 1].distance_to(line[i])
		if dist < length:
			arrow(d, line[i - 1].move_toward(line[i], dist), line[i - 1].direction_to(line[i]), PEARL)
			dist += 58
		dist -= length

func lift(s, m: Dictionary) -> float:
	if m.active: return 1.0
	if m.locked: return 1 + 12 * clampf(m.warning / s.LOCK, 0, 1)
	return 13 + sin(PI * smoothstep(s.LOCK, s.TRACK + s.LOCK, m.warning)) * 39

func trail(g, m: Dictionary, size: float, tint: Color):
	if not m.active or not g.options84.skill_fx: return
	var s = g.seal_pressure.sweeps
	var now: float = s.age(m)
	var d = g.draw_target
	for j in [3, 2, 1]:
		if now < j * 0.045: continue
		var past: Vector2 = m.target + s.sample(m.route, now - j * 0.045)
		if past.distance_squared_to(m.pos) < 81: continue
		var p: = past - Vector2(0, 0.43 * size)
		var c: = Color(tint, 0.35 - j * 0.07)
		d.draw_texture_rect(g.upper.art.sprite(m.dive), Rect2(p - Vector2.ONE * size / 2, Vector2.ONE * size), false, c)
		for side in [-1, 1]:
			var base: = past + Vector2(0, -44 + side * (19 + 5 * j))
			d.draw_line(base, base + past.direction_to(m.pos) * 26, Color(tint, 0.86), 4)

func dizzy(g, p: Vector2):
	var d = g.draw_target
	for j in 3:
		var a: float = g.anim_time * 4 + TAU * j / 3
		var center: Vector2 = (p + Vector2(45 * cos(a), 9 * sin(a))).round()
		for radius in [8, 6]:
			var color: = INK if radius == 8 else GOLD if j != 1 else MINT
			d.draw_rect(Rect2(center - Vector2(radius, 3), Vector2(radius * 2, 6)), color)
			d.draw_rect(Rect2(center - Vector2(3, radius), Vector2(6, radius * 2)), color)
		d.draw_rect(Rect2(center - Vector2(2, 2), Vector2(4, 4)), PEARL)



func foreground(g, s):
	var m: Dictionary = g.boss_counter_regions[0]
	if m.hit: return
	var d = g.draw_target
	var now: float = g.seal_pressure.sweeps.age(m)
	if m.active:
		d.draw_arc(m.pos, m.radius, -0.25, PI + 0.25, 22, INK, 9)
		d.draw_arc(m.pos, m.radius, -0.25, PI + 0.25, 22, HOT, 5)
		d.draw_arc(m.pos, m.radius - 3, 0.15, PI - 0.15, 22, PEARL, 2)
	if s.next_pass(m, now) == INF: return
	var p: Vector2 = m.target
	var set_up: bool = m.locked and g.double_active and s.in_target(m, g.double_position) and s.hazard(g, m, g.player, 0, m.art_span) == INF
	var color: = MINT if set_up else HOT if m.locked else GOLD
	var r: float = s.LURE_RADIUS + 24 * clampf((m.warning - s.LOCK) / s.TRACK, 0, 1)
	for side in [-1, 1]:
		var base: = p + Vector2(side * r, 0)
		for i in 3:
			var a: = base + Vector2(side * 5, 10 * i - 9)
			var b: = a + Vector2(side * (24 - 6 * i), -10)
			d.draw_line(a, b, INK, 9)
			d.draw_line(a, b, color, 5)
		arrow(d, base - Vector2(side * 6, 1), Vector2( - side, 0), color, 14)
	var root: = p + Vector2(0, 35)
	g.battle_art.patterns.stamp(g, 40 + m.dive, root, 34, 1)
	if m.locked and not m.active:
		for side in [-1, 1]:
			var a: = root + Vector2(side * 53, 0)
			d.draw_line(a, root + Vector2(side * 20, 0), INK, 8)
			d.draw_line(a, a - Vector2(side * 33 * (1 - m.warning / s.LOCK), 0), color, 4)
