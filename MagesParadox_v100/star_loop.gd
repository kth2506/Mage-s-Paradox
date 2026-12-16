extends RefCounted


const STEP: = 32.0
const MAX_POINTS: = 26
const MINT: = Color("68ffe2")
const GOLD: = Color("ffe094")
const LIFE: = 0.52
var imprint: = preload("res://mirror_imprint.gd").new()
var anchor: = Vector2.INF
var trail: = PackedVector2Array()
var outline: = PackedVector2Array()
var bounds: = Rect2()
var captured: = PackedVector2Array()
var ring: = PackedVector2Array()
var center_point: = Vector2.ZERO
var sparks: = PackedVector2Array()
var flash: = 0.0
var last_count: = 0
var preview: = 0
var echo_bounds: = Rect2()
var armed: = false
var replayed: = false
var pickups: = PackedVector2Array()
var pulled: = 0

func reward_only() -> bool:
	return preview == 0 and not pickups.is_empty()


func ready(g) -> bool:
	return armed and allowed(g) and anchor == g.double_position and g.twin.ready(g)

func arm(g):
	armed = last_count > 0 and g.twin.full and allowed(g)
	if armed: echo_bounds = bounds

func clear():
	imprint.reset()
	armed = false
	replayed = false
	pulled = 0
	anchor = Vector2.INF
	trail.clear()
	outline.clear()
	captured.clear()
	pickups.clear()
	sparks.clear()
	ring.clear()
	last_count = 0
	preview = 0
	flash = 0

func start(g):
	imprint.preview = false
	armed = false
	anchor = g.double_position
	trail = PackedVector2Array([g.player])
	outline.clear()
	captured.clear()
	pickups.clear()
	preview = 0

func allowed(g) -> bool:
	return g.endless_mode and g.double_active and not g.seal_locked and not g.room_clear and not g.exit_open and g.replay_id < 0

func tick(g, dt: float):
	imprint.tick(g, dt)
	flash = maxf(0, flash - dt)
	if g.twin.left <= 0: armed = false
	if not allowed(g):
		if anchor.is_finite(): clear()
		return
	if anchor != g.double_position or trail.is_empty() or trail[-1].distance_to(g.player) > 128:
		start(g)
		return
	if trail[-1].distance_to(g.player) >= STEP:
		trail.append(g.player)
		if trail.size() > MAX_POINTS: trail.remove_at(0)

func prepare(g):
	preview = 0
	captured.clear()
	pickups.clear()
	outline.clear()
	if not allowed(g) or anchor != g.double_position or trail.size() < 3: return
	var tip: Vector2 = g.player
	if tip.distance_to(anchor) > 720: return
	var width: = 0.0
	var axis: = tip - anchor
	if axis.length_squared() < 32 * 32:
		for sample in trail:
			if sample.distance_squared_to(anchor) > axis.length_squared(): axis = sample - anchor
	if axis.is_zero_approx(): return
	bounds = Rect2(anchor, Vector2.ZERO).expand(tip)
	for p in trail:
		bounds = bounds.expand(p)
		var foot: = anchor + (p - anchor).project(axis)
		width = maxf(width, p.distance_squared_to(foot))
	if width < 72 * 72 or bounds.get_area() < 13000: return
	outline.append(anchor)
	outline.append_array(trail)
	if tip != trail[-1]: outline.append(tip)


func scan(g, power: float = 0.0, element: int = 0):
	imprint.preview = false
	var repeat: = ready(g)
	if repeat:
		preview = 0
		captured.clear()
		pickups.clear()
		for gem in g.gems:
			if gem.kind != "xp" or gem.speed > 0 or gem.get("magnetized", false): continue
			if not echo_bounds.has_point(gem.p) or not Geometry2D.is_point_in_polygon(gem.p, ring): continue
			if pickups.size() < 12: pickups.append(gem.p)
			if power > 0:
				gem.speed = 540.0
				pulled += 1
			elif pickups.size() == 12: break
	else:
		prepare(g)
		if outline.is_empty() or g.double_recharge > 0: return

	var area: = echo_bounds if repeat else bounds
	var polygon: = ring if repeat else outline
	var extra: float = g.swap_path.attack_width(g)
	for e in g.enemies:
		if e.hp <= 0 or not area.has_point(e.p) or e.get("trial83", false) or e.get("map_event", false): continue
		if g.swap_path.crosses(e, g.player, anchor, false, extra): continue
		if not Geometry2D.is_point_in_polygon(e.p, polygon): continue
		if e.boss: imprint.select(g, power)
		preview += 1
		if captured.size() < 12: captured.append(e.p)
		if power <= 0: continue
		var factor: float = (0.32 if e.boss else 0.7) if repeat else (0.65 if e.boss else 1.0)
		g.damage_with_leech(e, power * factor, 0)
		e.flash = 0.18
		e.last_element = element
		if not repeat: e.push_dir = g.player.direction_to(anchor)

func close_loop(g, power: float, element: int):
	pulled = 0
	replayed = ready(g)
	scan(g, power, element)
	armed = false
	last_count = preview
	flash = 0
	if preview == 0 and pulled == 0: return
	sparks = pickups.duplicate() if preview == 0 else captured.duplicate()
	flash = LIFE
	if replayed: return
	g.first_climb.done(g, "loop")
	ring = outline.duplicate()
	ring.append(anchor)
	center_point = bounds.get_center()
	g.sfx("chain", 1.12 if preview < 4 else 1.33)

func draw(g):
	if not allowed(g): return
	var d = g.draw_target
	if flash > 0 and g.options84.skill_fx:
		var t: = 1.0 - flash / LIFE
		var scale: = 1.0 - t if replayed else t
		var arc: = PackedVector2Array()
		for p in ring: arc.append(p.lerp(center_point, scale * scale) - Vector2(0, 10))
		d.draw_polyline(arc, Color(MINT, 0.24 * (1 - t)), 14)
		d.draw_polyline(arc, Color(GOLD, 1 - t), 4)
		for j in range(0, arc.size() - 1, 2):
			g.twin.star(d, arc[j], 9 - 5 * t, Color(MINT, 1 - t))
		for p in sparks:
			var center: = p - Vector2(0, 16)
			for i in 4:
				var dir: = Vector2.from_angle(i * PI / 2 + 0.7 + t)
				var q: = center + dir * (8 + 35 * t)
				d.draw_line(q, q + dir * 16, Color(MINT, 1 - t), 4)
				g.twin.star(d, q, 7 - 4 * t, Color(GOLD, 1 - t))
	if not g.options84.hints or g.swap_path.directing or g.touch.aim != Vector2.ZERO:
		preview = 0
		imprint.preview = false
		return
	scan(g)
	if ready(g):
		var shade: = GOLD if preview > 0 or reward_only() else Color("ada4c2", 0.6)
		var ghost: = ring.duplicate()
		for j in ghost.size(): ghost[j] -= Vector2(0, 10)
		d.draw_polyline(ghost, Color("201637", 0.85), 6)
		d.draw_polyline(ghost, shade, 2)
		var progress: = clampf(g.twin.left / g.twin.WINDOW, 0, 1)
		for j in range(0, ghost.size() - 1, 2):
			var lit: = j < float(ghost.size() - 1) * progress
			g.twin.star(d, ghost[j], 8 if lit else 4, shade if lit else Color("9479a6"))
		mark_targets(d, GOLD)
		for p in pickups:
			g.twin.star(d, p - Vector2(0, 22 + 3 * sin(g.anim_time * 7)), 5, GOLD)
		return
	if outline.is_empty(): return
	var lit: = preview > 0
	var c: = MINT if lit else Color("93c4ee", 0.38)
	var line: = outline.duplicate()
	for i in line.size(): line[i] -= Vector2(0, 10)
	if lit: d.draw_polyline(line, Color("142441", 0.8), 6)
	d.draw_polyline(line, c, 2.5 if lit else 1.5)
	for i in range(1, line.size(), 3):
		g.twin.star(d, line[i], 5 if lit else 3, c)
	mark_targets(d, MINT)

func mark_targets(d, tint: Color):
	for p in captured:
		var tip: = p - Vector2(0, 9)
		for side in [-1, 1]:
			var edge: = tip + Vector2(side * 24, 0)
			var bracket: = PackedVector2Array([edge + Vector2(-7 * side, -7), edge, edge + Vector2(-7 * side, 7)])
			d.draw_polyline(bracket, Color("142441"), 6)
			d.draw_polyline(bracket, tint, 3)
