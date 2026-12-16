extends RefCounted



const REACH: = 143.0
const RADIUS: = 64.0
const HOLD: = 0.45
const WARNING: = 0.76
const ARC: = 0.495
const INNER: = 36.0
const OUTER: = 240.0
const INK: = Color("17152f")
const WATER: = Color("72dbff")
const FOAM: = Color("e1ffff")
const HOT: = Color("ff7050")
const DROP: = [
	".....w.....", "....wbw....", "....wbb....", "...wwbbb...", "..wwbbbbb..",
	".wwbbbbbbb.", ".wbbbbbbbt.", "wbbbbbbbbbt", "bbdbbbbbdbt", "bbdbbbbbdbt",
	".bbbbbbbbt.", ".tbbbbbttt.", "..ttttttt..", "....ttt...."]
const CRATER: = [
	"...oggaaggo...", "..ogwwggwwgo..", ".pvorggggrovl.",
	".vpprrgrrppvv.", ".ldvlrarvldvp.", "pvppvropdpvpvp",
	"dpvdpprpvlpppd", "ddppppdpvppddd", ".dddddddddddd."]
const MINT: = Color("80ffce")
var center: = Vector2.ZERO
var angle: = 0.0
var spin: = 1.0
var age: = 0.0
var charge: = 0.0
var second: = false

func start(hub: Vector2, bearing: float, turn: int, step: int):
	center = hub
	second = step > 0

	angle = bearing if step == 0 else angle + turn * PI / 2
	spin = turn if step == 0 else - turn
	age = 0
	charge = 0

func spring(side: = 1) -> Vector2:
	return center + Vector2.from_angle(angle) * REACH * side

func jet() -> Vector2:
	return Vector2.from_angle(angle).orthogonal()

func in_fire(p: Vector2) -> bool:
	var v: = p - center
	return age >= WARNING and v.length() >= INNER and v.length() <= OUTER and v.normalized().dot(jet()) >= cos(ARC)

func linked(g) -> bool:
	return g.pads.pair(g, spring(), spring(-1), RADIUS, RADIUS)

func tick(g, dt: float, pace: float) -> float:
	age += dt
	if linked(g):
		charge = minf(1.0, charge + dt / HOLD)
	else:
		var caught: bool = g.pads.occupied(g, spring(), RADIUS) or g.pads.occupied(g, spring(-1), RADIUS)
		angle += dt * pace * spin * 1.02 * (0.52 if caught else 1.0)
		if in_fire(g.player): g.take_boss_hit(10)
	return charge

func active(g) -> bool:
	return g.seal_locked and g.crown == g.sovereign and g.sovereign.key == 2

func partner(g) -> Vector2:
	for side in [1, -1]:
		if g.player.distance_to(spring(side)) <= RADIUS: return spring( - side)
	return Vector2.INF

func would_link(g, pos: Vector2) -> bool:
	var other: = partner(g)
	return other.is_finite() and pos.distance_squared_to(other) <= RADIUS * RADIUS

func snap(g, pos: Vector2) -> Vector2:
	for side in [1, -1]:
		var p: = spring(side)
		if pos.distance_to(p) <= RADIUS and g.player.distance_to(p) <= g.swap_path.RANGE: return p
	return pos

func draw_jet(g):
	var d = g.draw_target
	var axis: = jet()
	var hot: = age >= WARNING
	var tint: = HOT if hot else Color("ffbc7c")
	var cone: = PackedVector2Array()
	for j in 17: cone.append(center + axis.rotated(ARC * (j / 8.0 - 1)) * OUTER)
	for j in range(16, -1, -1): cone.append(center + axis.rotated(ARC * (j / 8.0 - 1)) * INNER)
	d.draw_colored_polygon(cone, Color(tint, 0.22 if hot else 0.07))
	for side in [-1, 1]:
		var edge: = axis.rotated(ARC * side)
		var a: = center + edge * INNER
		var b: = center + edge * OUTER
		if hot: d.draw_line(a, b, tint, 3)
		else: d.draw_dashed_line(a, b, tint, 2, 10)

	var rim: = PackedVector2Array()
	var width: = ARC * minf(1, age / WARNING)
	for j in 17: rim.append(center + axis.rotated(width * (j / 8.0 - 1)) * OUTER)
	if age > 0: d.draw_polyline(rim, tint, 4)
	if not hot: return
	for j in range(-1, 2):
		var dir: = axis.rotated(0.31 * j)
		var plume: = PackedVector2Array()
		var length: = OUTER - 47 - 28 * absi(j) + sin(age * 14 + j * 2) * 13
		for k in 11:
			var offset: = sin(k * 1.4 - age * 15 + j) * k * 0.98
			var v: = dir * lerpf(INNER, length, k / 10.0) + dir.orthogonal() * offset
			plume.append((center + v).snapped(Vector2(4, 4)))
		d.draw_polyline(plume, Color("952139"), 27)
		d.draw_polyline(plume, Color("fa5037"), 20)
		d.draw_polyline(plume, Color("ffbb51"), 11)
		d.draw_polyline(plume.slice(0, 6), Color("fff5aa"), 6)
		for i in 3:
			var t: = fposmod(age * 1.45 + i / 3.0 + j * 0.21, 1)
			var p: = center + dir * lerpf(INNER + 15, OUTER - 10, t)
			var r: = lerpf(9, 3, t)
			var box: = Rect2((p - Vector2.ONE * r).round(), Vector2.ONE * r * 2)
			d.draw_rect(box.grow(3), HOT)
			d.draw_rect(box, Color("fff189"))

func well(g, p: Vector2, lit: bool, aim: bool):
	var d = g.draw_target
	var color: = MINT if lit else FOAM if aim else WATER
	var rim: = PackedVector2Array()
	for i in 17: rim.append((p + Vector2.from_angle(i * TAU / 16) * RADIUS).round())
	d.draw_colored_polygon(rim.slice(0, 16), Color("116877dd") if lit else Color("192f53ee"))
	d.draw_polyline(rim, INK, 13)
	d.draw_polyline(rim, Color("247389"), 8)
	d.draw_polyline(rim, color, 4)
	if lit or aim: g.seal_art.glow(g, p, color, 80)
	for k in 2:
		var t: = fposmod(age * 0.85 + k * 0.5, 1.0)
		var r: = 28 + 30 * t
		d.draw_arc(p, r, 0, TAU, 16, Color(color, (1 - t) * 0.68), 3)
	if lit:
		for side in [-1, 1]:
			g.twin.star(d, p + Vector2(49 * side, 0), 9, MINT)
		g.seal_art.check(d, p + Vector2.DOWN * 45, MINT)
	else:
		var bounce: = sin(age * 5.5) * 4
		g.seal_art.tile(d, "spring_drop", DROP, p + Vector2(0, bounce - 6), 4.2 if aim else 3.5)
		d.draw_line(p + Vector2(-14, 26), p + Vector2(14, 26), WATER, 3)

func splash(g, from: Vector2, to: Vector2, t: float):
	var d = g.draw_target
	var tip: = from.lerp(to, t) + Vector2.UP * 68 * sin(PI * t)
	for i in [3, 2, 1]:
		var u: = maxf(0, t - i * 0.055)
		var bead: = from.lerp(to, u) + Vector2.UP * 68 * sin(PI * u)
		d.draw_rect(Rect2(bead - Vector2.ONE * (10 - 2 * i), Vector2.ONE * (20 - 4 * i)), WATER)
	g.seal_art.glow(g, tip, WATER, 57)
	g.seal_art.tile(d, "spring_drop", DROP, tip, 3.5)
	g.twin.star(d, tip + Vector2(22, -12), 7, FOAM)

func draw_floor(g):
	var d = g.draw_target
	var both: = linked(g)
	if not both: draw_jet(g)
	var preview: bool = g.options84.hints and g.swap_path.aiming and not g.swap_path.danger
	for side in [1, -1]:
		var p: = spring(side)
		var lit: bool = g.pads.occupied(g, p, RADIUS)
		var aim: bool = preview and not lit and p.distance_to(g.swap_path.target) <= RADIUS
		var dir: = p.direction_to(center)
		var start: = p + dir * RADIUS
		d.draw_line(start, center, INK, 15)
		d.draw_line(start, center, Color("40436d"), 9)
		if lit:
			d.draw_line(start, center, WATER, 10)
			for i in 3:
				var bead: = start.lerp(center, fposmod(age * 1.8 + i / 3.0, 1))
				d.draw_rect(Rect2(bead.round() - Vector2(4, 4), Vector2.ONE * 8), FOAM)
		else:
			g.sovereign.trial.arrow(d, start.lerp(center, 0.38), dir, WATER)
		well(g, p, lit, aim)
		if not both:
			var tangent: = dir.orthogonal() * spin
			g.sovereign.trial.arrow(d, p + tangent * (RADIUS + 14), tangent, MINT if lit else WATER)
	g.seal_art.tile(d, "lava_crater", CRATER, center + Vector2(0, 8), 4.4, Color("90eaff") if both else Color.WHITE)
	if both:
		for i in 4:
			var t: = fposmod(age * 2 + i * 0.25, 1)
			var puff: = center + Vector2((i - 1.5) * 10, -21 - 38 * t)
			d.draw_rect(Rect2(puff.round(), Vector2.ONE * (8 + 5 * t)), Color(FOAM, 1 - t))
		g.seal_art.tile(d, "spring_drop", DROP, center - Vector2(0, 16), 1.5 + charge * 2.5)
	else:
		g.battle_art.stamp(g, 0, center - Vector2(0, 17), 57 + sin(age * 10) * 4, 1.0)
	if charge > 0:
		g.meter(Rect2(center + Vector2(-37, 36), Vector2(74, 7)), charge, WATER)
	if second and age < 0.32 and g.options84.skill_fx and g.boss_release.lock_point.is_finite():
		splash(g, center, g.boss_release.lock_point, age / 0.32)
