extends RefCounted



const KILLS: = 3
const WINDOW: = 2.4
const EXTRA: = 72.0
const FLIGHT: = 0.46
const SKY: = Color("75fff1")
const SUN: = Color("ffde8b")
var left: = 0.0
var flight: = 0.0
var start: = Vector2.ZERO
var finish: = Vector2.ZERO
var pickup_radius: = 0.0
var prior_kills := 0
var result_left := 0.0
var total_kills := 0

func clear():
	prior_kills = 0
	total_kills = 0
	result_left = 0
	left = 0
	flight = 0
	pickup_radius = 0

func allowed(g) -> bool:
	return g.endless_mode and g.replay_id < 0 and g.double_active and not g.room_clear and not g.exit_open and not g.boss_spawned and not g.seal_locked

func armed(g) -> bool:
	return left > 0 and allowed(g)

func ready(g) -> bool:
	return armed(g) and g.double_recharge <= 0

func tick(g, dt: float):
	result_left = maxf(0, result_left - dt)
	if left <= 0 and flight <= 0: return
	if not allowed(g):
		clear()
		return
	left = maxf(0, left - dt)
	flight = maxf(0, flight - dt)

func resolve(g, a: Vector2, b: Vector2, used: bool, width: float):
	result_left = 0
	if used:
		total_kills = prior_kills + g.twin.combo_kills
		result_left = g.swap_path.RECENT_DURATION
		left = 0
		start = a
		finish = b
		flight = FLIGHT
		pickup_radius = width + g.swap_path.BASE_WIDTH
		return
	if not g.twin.paired or not allowed(g): return


	if g.twin.combo_kills < KILLS and not (g.first_climb.returning and g.twin.caught > 0): return
	g.double_recharge = minf(g.double_recharge, g.twin.RESET)
	g.tower_echo.cooldown_factor = maxf(0.01, g.double_recharge / g.SWAP_COOLDOWN)
	prior_kills = g.twin.combo_kills
	left = WINDOW + g.double_recharge

	g.rhythm.return_left = 0
	g.rhythm.refund = 0



func gather(g):
	if pickup_radius <= 0: return
	var radius_sq: = pickup_radius * pickup_radius
	pickup_radius = 0
	for gem in g.gems:
		if gem.kind != "xp" or gem.speed > 0 or gem.get("magnetized", false): continue
		var near: = start if start.is_equal_approx(finish) else Geometry2D.get_closest_point_to_segment(gem.p, start, finish)
		if near.distance_squared_to(gem.p) <= radius_sq: gem.speed = 540.0

func label(g, full: = false) -> String:
	if g.options84.english: return "Star trail"
	return "별길" if g.touch.enabled and not full else "별길 돌진"

func guiding(g) -> bool:
	return armed(g) and not g.swap_path.aiming and not g.swap_path.danger and g.options84.hints

func prompt(g) -> Vector2:

	var axis: Vector2 = g.player.direction_to(g.double_position)
	var mid: Vector2 = g.player.lerp(g.double_position, 0.5)
	var side: = axis.orthogonal()
	if side.y > 0: side = - side
	var distance: float = g.swap_path.attack_width(g) + 108
	for sign_y in [1, -1]:
		var p: Vector2 = g.cues.screen(g, mid + side * distance * sign_y)
		if Rect2(108, 135, 875, 435).has_point(p): return p
	return Vector2.INF



func ground(g):
	if not guiding(g) or not ready(g): return
	var a: Vector2 = g.player
	var b: Vector2 = g.double_position
	if a.distance_squared_to(b) < 32 * 32: return
	var d = g.draw_target
	var side: = a.direction_to(b).orthogonal()
	var span: float = g.swap_path.attack_width(g)
	var travel: = fposmod(g.anim_time * 0.95, 1.0) if g.options84.skill_fx else 0.5
	for sign_y in [-1, 1]:
		var hue: = SKY if sign_y == 1 else SUN
		var offset: Vector2 = side * span * sign_y
		var tip: = a.lerp(b, travel) + offset
		d.draw_line(a + offset, b + offset, Color(hue, 0.1), 12)
		d.draw_dashed_line(a + offset, b + offset, Color(hue, 0.8), 2, 9, true)
		g.twin.star(d, tip, 6, hue)
		g.twin.star(d, b + offset, 5, hue)

func draw(g):
	if not g.options84.skill_fx: return
	var firing: = flight > 0
	if not firing and not guiding(g): return
	var a: Vector2 = start if firing else g.player
	var b: Vector2 = finish if firing else g.double_position
	var direction: = a.direction_to(b)
	if direction.is_zero_approx(): return
	var side: = direction.orthogonal()
	var t: = 1.0 - flight / FLIGHT
	var d = g.draw_target
	if firing and t >= 0.55:
		# The two outer runners close into a single three-point landing crest.
		var u := smoothstep(0.55, 1.0, t)
		var center: Vector2 = b - Vector2(0, 18)
		for i in range(-1, 2):
			var ray := direction.rotated(i * 0.68)
			var tip := center + ray * (26 + 58 * u)
			var wing := ray.orthogonal() * (6 - 5 * u)
			var base := center + ray * (60 * u)
			var hue := SUN if i == 0 else SKY
			d.draw_colored_polygon(PackedVector2Array([base, base.lerp(tip, 0.42) + wing, tip, base.lerp(tip, 0.42) - wing]), Color(hue, 1.0 - u))
			d.draw_line(base, tip, Color(Color.WHITE, 1.0 - u), 2)
	for sign_y in [-1, 1]:
		var hue: = SKY if sign_y == 1 else SUN
		var flank: Vector2 = side * sign_y * EXTRA
		var p: = a + flank
		var opacity: = 0.9
		if firing:
			var phase: = 1.0 - pow(1.0 - t, 2.0)
			opacity = 1.0 - smoothstep(0.63, 1.0, t)
			p = a.lerp(b, phase) + flank
			var head: = p - Vector2(0, 15)
			var tail: = a.lerp(b, maxf(0, phase - 0.56)) + flank - Vector2(0, 15)
			if head != tail:
				d.draw_line(tail, head, Color(hue, 0.18 * opacity), 26)
				d.draw_line(tail, head, Color(hue, 0.95 * opacity), 5)
				d.draw_line(tail, head, Color(Color.WHITE, opacity), 2)
			if g.options84.particles > 0:
				for i in 6:
					var f: = float(i) / 6
					var spark: = head.lerp(tail, f) + side * 12 * sin(i * 2.5 + sign_y * t * 8)
					g.twin.star(d, spark, 8 - 5 * f, Color(hue, opacity))


				if t > 0.55:
					var u: = smoothstep(0.55, 1.0, t)
					var dest: Vector2 = g.player - Vector2(0, 25)
					var source: = b + flank - Vector2(0, 40)
					for i in 4:
						var f: = maxf(0, u - 0.085 * i)
						var point: = source.lerp(dest, f) - Vector2(0, 23 * sin(PI * f))
						g.twin.star(d, point, 9 - i * 2, Color(hue, (1.0 - i * 0.23) * smoothstep(0.0, 0.15, f)))
		else:
			var enter: = smoothstep(0, 0.32, WINDOW + g.twin.RESET - left)
			p = a + flank * enter - Vector2(0, 3 * sin(g.anim_time * 5 + sign_y))
			opacity *= enter * smoothstep(0, 0.22, left)
		if opacity <= 0: continue
		var dot: = p.round()
		d.draw_circle(dot - Vector2(0, 15), 21, Color(hue, 0.14 * opacity))
		g.upright98(dot, 0, Vector2(-0.68 if direction.x < 0 else 0.68, 0.68))
		g.draw_echo_pose(3 if firing else 0, 0, Color(Color.WHITE, opacity))
		g.transform83(Vector2.ZERO)
		g.twin.star(d, dot - Vector2(0, 40), 7, Color(hue, opacity))
