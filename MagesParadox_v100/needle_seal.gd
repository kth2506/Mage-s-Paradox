extends RefCounted


const REACH: = 80.0
const MIN_SPAN: = 96.0
const HALF_TRACK: = 196.0
const SPOOL_OFFSET: = 69.0
const OFFSET: = 102.0
const CLEARANCE: = 310.0
const LEAD: = 1.05
const FLIGHT: = 2.15
const RETURN: = 0.42
const INK: = Color("191634")
const GOLD: = Color("ffd072")
const MINT: = Color("84ffce")
const SILK: = Color("9ddfff")
const SPOOL: = [
	".agggggggga.", "agwwwwggggao", ".oooooooooo.",
	"..svvvllvs..", "..sllvvvps..", "..svvppvls..",
	"..sppvllvs..", "..svllvvps..", "..sllvvvps..",
	".oooooooooo.", "agwwwwggggao", ".aaaaaaaaao."]
const KNOT: = [
	"...w...w...", "..bwb.bwb..", ".bmmb.bmmb.",
	"..bmtwtmb..", "...twwwt...", "..bmtwtmb..",
	".bmmb.bmmb.", "..bwb.bwb..", "...w...w..."]
var start: = Vector2.ZERO
var finish: = Vector2.ZERO
var age: = 0.0
var caught: = Vector2.INF
var return_age: = 0.0



func axis(g, step: int) -> Vector2:
	var dir: = Vector2.RIGHT if step == 0 else Vector2.DOWN
	return dir.rotated(0.37 if g.tower_floor() > 180 else 0.0)

func track_center(g, hub: Vector2, step: int) -> Vector2:
	return hub + axis(g, step).orthogonal() * OFFSET

func clear_track(g, hub: Vector2) -> bool:
	for step in 2:
		var dir: = axis(g, step)
		var center: = track_center(g, hub, step)
		if not g.on_floor(center - dir * (HALF_TRACK + SPOOL_OFFSET), 26): return false
		if not g.on_floor(center - dir * (HALF_TRACK + SPOOL_OFFSET * 0.5), 16): return false
		for i in range(-5, 6):
			if not g.on_floor(center + dir * (HALF_TRACK * i / 5), 23): return false
	return true

func begin(g, c, hub: Vector2):
	var dir: = axis(g, c.count)
	var center: = track_center(g, hub, c.count)
	start = center - dir * HALF_TRACK
	finish = center + dir * HALF_TRACK
	age = 0
	caught = Vector2.INF
	return_age = 0

func tip() -> Vector2:
	if caught.is_finite(): return caught
	return start.lerp(finish, clampf((age - LEAD) / FLIGHT, 0, 1))



func contact(p: Vector2, q: Vector2, from: Vector2, to: Vector2) -> Vector2:
	var span: = q - p
	var length: = span.length()
	if length < MIN_SPAN: return Vector2.INF
	var axis: = span / length
	var local: = from - p
	var x: = axis.dot(local)
	if (local - axis * clampf(x, 0, length)).length_squared() <= REACH * REACH: return from
	var path: = to - from
	var distance: = path.length()
	if is_zero_approx(distance): return Vector2.INF
	var dir: = path / distance
	var y: = axis.cross(local)
	var slope: = axis.cross(dir)
	if absf(y) > REACH and y * slope < 0:
		var enter: = (signf(y) * REACH - y) / slope
		if enter > distance: return Vector2.INF
		var along: = x + enter * dir.dot(axis)
		if along >= 0 and along <= length: return from + dir * enter

	var first: = INF
	for end: Vector2 in [p, q]:
		var v: = end - from
		var forward: = dir.dot(v)
		if forward <= 0: continue
		var across: = dir.cross(v)
		var depth: = REACH * REACH - across * across
		if depth >= 0: first = minf(first, forward - sqrt(depth))
	return from + dir * maxf(first, 0) if first <= distance else Vector2.INF

func reaches(p: Vector2, q: Vector2, from: Vector2, to: Vector2) -> bool:
	return contact(p, q, from, to).is_finite()


func assist(g, pos: Vector2) -> Vector2:
	var span: Vector2 = pos - g.player
	var dist: = span.length()
	if caught.is_finite() or dist < MIN_SPAN - 15 or dist >= MIN_SPAN: return pos
	var end: Vector2 = g.player + span.normalized() * (MIN_SPAN + 3)
	return end if g.on_floor(end, 14) and reaches(g.player, end, tip(), finish) else pos

func tick(g, dt: float, pace: float) -> bool:
	if caught.is_finite():
		return_age += dt
		return return_age >= RETURN
	var prev: = tip()
	age += dt * pace
	if age < LEAD: return false
	if g.double_active: caught = contact(g.player, g.double_position, prev, tip())
	if caught.is_finite():
		g.burst(caught, 41, MINT)
		g.sfx("snap")
	elif age >= LEAD + FLIGHT:
		g.seal_pressure.miss(g)
		age = 0
	return false

func bobbin() -> Vector2:
	return start - start.direction_to(finish) * SPOOL_OFFSET

func track(g, t, dir: Vector2):
	var d = g.draw_target
	var p: = tip()

	var spool: = bobbin()
	g.seal_art.tile(d, "silk_spool", SPOOL, spool, 3.6)
	if not p.is_equal_approx(finish):
		d.draw_line(p, finish, Color("20162fb0"), 12)
		d.draw_dashed_line(p, finish, GOLD, 4, 12)
	for i in 3:
		var at: = start.lerp(finish, 0.26 + 0.28 * i)
		if (at - p).dot(dir) > 46: t.arrow(d, at, dir, GOLD)
	var side: = dir.orthogonal() * 11
	for i in [-1, 1]:
		d.draw_line(finish + side * i - dir * 11, finish - side * i + dir * 11, INK, 9)
		d.draw_line(finish + side * i - dir * 11, finish - side * i + dir * 11, GOLD, 4)

func draw_floor(g, t):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var dir: = start.direction_to(finish)
	if not caught.is_finite(): track(g, t, dir)
	if not g.double_active: return
	var aim: bool = g.swap_path.aiming and g.options84.hints
	var hit: = contact(p, q, tip(), finish) if not caught.is_finite() else Vector2.INF
	var tint: Color = g.swap_path.seal_color(hit.is_finite() or caught.is_finite(), SILK)
	if p.distance_to(q) < MIN_SPAN:
		if not p.is_equal_approx(q): d.draw_dashed_line(p, q, SILK, 3, 8)
		for sign_y: float in [-1, 1]:
			var away: = dir.orthogonal() * sign_y
			t.arrow(d, p.lerp(q, 0.5) + away * (55 + 8 * sin(g.anim_time * 6)), away, GOLD)
		return
	var side: = p.direction_to(q).orthogonal()
	var span: = mini(42, ceili(p.distance_to(q) / 12))
	var wash: = Color(tint, 0.12 if aim else 0.07)
	d.draw_line(p, q, wash, REACH * 2)
	for pt: Vector2 in [p, q]:
		var angle: float = side.angle() + PI if pt == p else side.angle()
		var cap: = PackedVector2Array()
		for j in 17: cap.append(pt + Vector2.from_angle(angle + j * PI / 16) * REACH)
		d.draw_colored_polygon(cap, wash)
		d.draw_polyline(cap, Color(tint, 0.55), 2)
	for k in [-1, 1]:
		var strand: = PackedVector2Array()
		for j in range(span + 1):
			var u: = float(j) / span
			var snap: = 24 * sin(return_age * 33) * (1 - minf(1, return_age / RETURN))
			var wave: float = k * 7 * sin(u * TAU * 3 + g.anim_time * 6) + snap
			strand.append(p.lerp(q, u) + side * wave * sin(u * PI))
		d.draw_polyline(strand, INK, 8)
		d.draw_polyline(strand, tint, 4)
		d.draw_line(p + side * k * REACH, q + side * k * REACH, Color(tint, 0.52), 2)
	if hit.is_finite():
		var join: = Geometry2D.get_closest_point_to_segment(hit, p, q)
		if join.distance_to(hit) > 10:
			d.draw_line(join, hit, INK, 8)
			d.draw_dashed_line(join, hit, tint, 4, 7)
		g.seal_art.glow(g, hit, tint, 50)
		if aim:
			for i in 4:
				var ray: = Vector2.from_angle(PI / 4 + i * PI / 2)
				t.arrow(d, hit + ray * 21, - ray, tint)
		else:
			g.seal_art.tile(d, "silk_knot", KNOT, hit, 3.0)

func draw(g, boss: Vector2):
	var d = g.draw_target
	var dir: = start.direction_to(finish)
	var p: = tip()
	var tint: = GOLD
	if caught.is_finite():
		var t: = clampf(return_age / RETURN, 0, 1)
		var end: Vector2 = g.boss_release.lock_point
		if not end.is_finite(): end = boss - Vector2(0, 67)
		var u: = smoothstep(0.14, 0.94, t)
		var lift: = Vector2.UP * 44
		dir = (end - caught + lift * (4 - 8 * u)).normalized()
		if dir.is_zero_approx(): dir = Vector2.UP
		p = caught.lerp(end, u) + lift * 4 * u * (1 - u)
		tint = MINT
		g.seal_art.tile(d, "silk_knot", KNOT, caught, 3.5 - 2.5 * t)
		if g.options84.skill_fx:
			var arc: = PackedVector2Array()
			for k in 11:
				var v: = u * k / 10.0
				arc.append(caught.lerp(end, v) + lift * 4 * v * (1 - v))
			if u > 0: d.draw_polyline(arc, Color(MINT, 0.75), 4)
			if t > 0.85: g.MoonUI.glint(g, end, 22, MINT)
	var side: = dir.orthogonal()
	var tail: = p - dir * 50
	var length: = minf(78, 12 + p.distance_to(start) * 0.68)
	var ribbon: = PackedVector2Array()
	for j in 13:
		var u: = j / 12.0
		ribbon.append(tail - dir * u * length + side * 11 * sin(u * 8 + g.anim_time * 8) * u)
	d.draw_polyline(ribbon, INK, 10)
	d.draw_polyline(ribbon, Color("ebb2ff") if not caught.is_finite() else MINT, 5)
	var pts: = PackedVector2Array([p, tail + side * 9, tail - dir * 10 + side * 6, tail - dir * 10 - side * 6, tail - side * 9, p])
	d.draw_polyline(pts, INK, 8)
	d.draw_colored_polygon(pts.slice(0, 5), tint)
	d.draw_line(p - dir * 8, tail + side * 3 + dir * 8, Color.WHITE, 4)
	d.draw_circle(tail, 5, INK)
	d.draw_circle(tail, 2, Color("eebfff"))
	g.seal_art.glow(g, p, tint, 34)
	g.MoonUI.glint(g, p, 10, tint)
	if age < LEAD:
		g.meter(Rect2(p - Vector2(29, 27), Vector2(58, 6)), age / LEAD, GOLD)
