extends RefCounted

const WINDUP: = 0.98
const RANGE: = 60.0
const DANGER: = 88.0
const RED: = Color("ff806f")
const GOLD: = Color("ffdc83")
const MINT: = Color("89ffef")
const INK: = Color("201836")
const RETRY: = 0.8
const LIFT: = 116.0
const MIRROR_OFFSET: = 60.0
const TOLERANCE: = 48.0
var left: = 0.0
var rest: = 0.0
var source: = Vector2.ZERO
var impact: = Vector2.ZERO
var energized_at: = - INF

func reset():
	left = 0
	rest = 0
	energized_at = - INF

func baited(g) -> bool:
	var core: Vector2 = g.relay_position()
	return g.player.distance_to(core) <= RANGE or grounded(g)

func grounded(g) -> bool:
	return g.double_active and g.double_position.distance_to(g.relay_position()) <= RANGE

func can_swap_out(g) -> bool:
	var p: Vector2 = g.relay_position()
	return left > 0 and g.double_active and g.player.distance_to(p) <= RANGE and g.double_position.distance_to(p) > DANGER



func frame(g, focus: Vector2) -> Vector2:
	var center: Vector2 = g.seal_left.lerp(g.seal_right, 0.5)
	var goal: = center + Vector2.UP * LIFT
	var weight: = 1.0 - smoothstep(144, 264, g.player.distance_to(center))
	return focus.lerp(goal, weight)



func pose(feet: Vector2) -> Vector2:
	if left > 0:
		var t: = 1 - left / WINDUP
		var lift: = LIFT * smoothstep(0.14, 0.48, t) * (1 - smoothstep(0.78, 1, t))
		var squat: = 11 * sin(PI * minf(t / 0.2, 1))
		return feet + Vector2(0, squat - lift)
	if rest > RETRY - 0.34:
		var t: float = (RETRY - rest) / 0.34
		return impact.lerp(feet, smoothstep(0, 1, t)) + Vector2.UP * 52 * sin(PI * t)
	return feet


func slam(g, boss: Dictionary, dt: float):
	if rest > 0:
		rest = maxf(0, rest - dt)
		return
	var core: Vector2 = g.relay_position()
	if left <= 0:
		if not baited(g): return
		source = boss.p
		left = WINDUP
		g.sfx("windup")
		return
	left = maxf(0, left - dt)
	boss.p = source.lerp(core, smoothstep(0.14, 0.81, 1 - left / WINDUP))
	if left > 0: return
	impact = core
	boss.pose_until = g.elapsed + 0.19
	g.sfx("slam")
	var caught: bool = g.player.distance_to(core) <= DANGER
	if caught or not grounded(g):
		g.seal_pressure.miss(g, 15.0 if caught else 0.0)
		g.double_recharge = minf(g.double_recharge, 0.35)
		boss.p = source
		rest = RETRY
		return
	g.seal_relay += 1
	if g.seal_relay == 2:
		g.complete_clone_seal(core)
	else:
		g.seal_view.reserve(g, boss, g.seal_view.zone([g.seal_right], 78))
		rest = 0.35
		g.double_recharge = 0

func slam_color(g) -> Color:
	if left > 0 and g.player.distance_to(g.relay_position()) <= DANGER: return RED
	return MINT if grounded(g) else GOLD

func slam_floor(g):
	var d = g.draw_target
	for i in range(g.seal_relay, 2):
		var p: Vector2 = g.seal_left if i == 0 else g.seal_right
		var live: bool = i == g.seal_relay
		var tint: = slam_color(g) if live else Color("9991af")
		var points: = PackedVector2Array()
		for j in 7: points.append(p + Vector2.from_angle(j * TAU / 6) * Vector2(60, 40))
		if live: g.seal_art.glow(g, p, tint, 84)
		d.draw_colored_polygon(points, INK.lerp(tint, 0.19 if live else 0.03))
		d.draw_polyline(points, INK, 11)
		d.draw_polyline(points, tint, 4)
		g.seal_art.tile(d, "bolt", g.seal_art.SPARK, p, 3.3 if live else 2.4, Color.WHITE if live else tint)
		for side in [-1, 1]:
			var port: = p + Vector2(side * 55, 0)
			d.draw_rect(Rect2(port - Vector2(7, 10), Vector2(14, 20)), INK)
			d.draw_rect(Rect2(port - Vector2(4, 7), Vector2(8, 14)), tint)
	if left <= 0 or not g.options84.skill_fx: return
	var boss: Vector2 = g.seal_view.feet
	var air: = pose(boss)
	if boss.y - air.y < 36: return
	for side in [-1, 1]:
		var fist: = air + Vector2(side * 68, -39)
		var tip: Vector2 = g.relay_position() + Vector2(side * 55, 0)
		g.seal_art.current(g, fist, tip, slam_color(g), 1 - left / WINDUP)

func draw_slam(g):
	var d = g.draw_target
	var core: Vector2 = g.relay_position()
	if rest > 0 and g.options84.skill_fx:
		var missed: = impact == core
		var age: float = (RETRY if missed else 0.35) - rest
		if age < 0.32: g.seal_art.fracture(g, impact, clampf(age / 0.32, 0, 1), RED if missed else MINT)
	if left <= 0: return
	var c: = slam_color(g)

	var fraction: = left / WINDUP
	for i in 4:
		var dir: = Vector2.from_angle(PI / 4 + i * PI / 2)
		var tip: = core + dir * DANGER
		var edge: = dir.orthogonal() * 16
		var wing: = PackedVector2Array([tip + edge + dir * 14, tip, tip - edge + dir * 14])
		d.draw_polyline(wing, INK, 11)
		d.draw_polyline(wing, c, 5)
		var fuse: = tip + dir * (5 + 43 * fraction)
		d.draw_line(tip, fuse, INK, 8)
		d.draw_line(tip, fuse, c, 4)
		g.twin.star(d, fuse, 6, Color.WHITE)
	g.seal_art.progress(d, core + Vector2(0, 51), fraction, c)
	if grounded(g) and c == MINT:
		g.seal_art.check(d, core + Vector2(0, 30), c)
	elif g.options84.hints and can_swap_out(g):
		g.seal_art.swap_signal(g, core + Vector2(0, 22))

func reflection(g) -> Vector2:
	return 2 * g.seal_spirit - g.double_position



func image_at(g, pos: Vector2) -> Vector2:
	if not g.double_active or pos.distance_to(g.seal_spirit) < MIRROR_OFFSET: return Vector2.INF
	var image: Vector2 = 2 * g.seal_spirit - pos
	return image if g.on_floor(image, 14) else Vector2.INF

func fallback_clone(g) -> Vector2:
	var opposite: = image_at(g, g.player)
	if opposite.is_finite() and g.player.distance_to(opposite) <= g.swap_path.RANGE: return opposite
	return g.seal_right if g.player.distance_to(g.seal_left) < g.player.distance_to(g.seal_right) else g.seal_left

func reserve_mirror(g, boss: Dictionary):
	var area: Rect2 = g.seal_view.zone([g.seal_spirit], 175)
	var image: = image_at(g, g.double_position)
	if image.is_finite(): area = area.merge(g.seal_view.zone([image], 80))
	g.seal_view.reserve(g, boss, area)


func clone_moved(g):
	if not g.seal_locked or g.stage != 4 or g.boss_phase != 2 or g.crown.id >= 0 or g.island_region >= 0: return
	reserve_mirror(g, g.mirror.boss(g))

func matched(g) -> bool:
	return matched_at(g, g.double_position)

func matched_at(g, clone: Vector2) -> bool:

	var span: float = maxf(clone.distance_to(g.seal_spirit), g.player.distance_to(g.seal_spirit))
	return g.double_active and span >= MIRROR_OFFSET and g.player.distance_to(2 * g.seal_spirit - clone) <= TOLERANCE and g.boss_link.spans(g.player, clone, g.seal_spirit, 43)

func covers_mirror(g) -> bool:
	return g.seal_spirit.distance_to(g.player) < 42 or (g.double_active and g.seal_spirit.distance_to(g.double_position) < 42)

func draw_mirror(g):
	var center: Vector2 = g.seal_spirit
	var pos: Vector2 = g.swap_path.seal_target(g)
	var aligned: = matched_at(g, pos)
	var image: = image_at(g, pos)
	var art = g.seal_art
	if aligned:
		art.thread(g, g.player, pos, g.swap_path.seal_color(true, MINT))
	elif image.is_finite():
		art.mirror_axis(g, center, pos, false)
		art.mirror_axis(g, center, image, true)
	else:
		var site: = fallback_clone(g)
		art.mirror_axis(g, center, site, true)
		art.mirror_axis(g, center, 2 * center - site, true)
	if not covers_mirror(g): art.shard(g, center, 0, aligned)
	if g.seal_charge > 0:
		art.progress(g.draw_target, center + Vector2(0, 37), g.seal_charge / g.boss_link.HOLD, MINT if matched(g) else GOLD)


func volley(g, e: Dictionary):
	var dir: Vector2 = e.p.direction_to(g.player)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var side: = dir.orthogonal()
	var turn: = int(e.get("duel_turn", 0))
	e.duel_turn = turn + 1

	if turn % 2 == 1:
		g.seal_pressure.sweeps.opening(g, e.p, 1.1, 1.0 if turn % 4 == 1 else -1.0)
		g.boss_clock = 2.65
		e.major_clock = maxf(e.get("major_clock", 0.0), g.boss_clock)
		g.sfx("warning")
		return

	var alternate: = turn % 4 == 2
	match g.stage:
		1:
			var gap: = 1 if alternate else -1
			for j in range(-3, 4):
				if j != gap: bolt(g, e.p + side * j * 57, dir * 194, 1)
		2:
			for j in 8:
				var angle: float = (j + (0.5 if alternate else 0.0)) * TAU / 8
				bolt(g, e.p, dir.rotated(angle) * (138 if j % 2 == 0 else 231), 0)
		3:
			for sign_x in [-1, 1]:
				for j in 3:
					bolt(g, e.p, dir.rotated(sign_x * 0.28) * (155 + 65 * j), 2)
		4:


			var other: Vector2 = e.p.direction_to(g.double_position) if g.double_active else side
			if other.is_zero_approx() or absf(dir.angle_to(other)) < 0.53: other = - dir
			for axis: Vector2 in [dir, other]:
				for j in [-1, 0, 1]: bolt(g, e.p, axis.rotated(j * 0.21) * 211, 3)

func bolt(g, p: Vector2, v: Vector2, el: int):
	g.shots.append({"p": p, "v": v * g.BOSS_PROJECTILE_SPEED, "life": 3.6, "r": 8.0, "damage": 17.0 + 2 * g.stage, "color": g.COLORS[el], "boss_shot": true, "hostile": true, "shape": "Bolt", "element": el})
