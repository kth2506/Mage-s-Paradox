extends RefCounted



enum {SHEPHERD, MOLE, POST, RAIN, BEE, VINE, SUN, STORM, PRISM}
const NAMES: = ["구름 박치기", "나선 비행", "왕복 특급", "통통 빗방울", "쌍침 돌진", "덩굴 타기", "햇살 도약", "벼락 꺾기", "무지개 부채"]
const ENGLISH: = ["Cloud Ram", "Spiral Dive", "Return Mail", "Rain Bounce", "Twin Sting", "Vine Swing", "Sun Leap", "Forked Bolt", "Prism Fan"]
const TRACK: = 1.05
const LOCK: = 0.94
const LURE_RADIUS: = 54.0
const EXTRA_OPENING: = 1.2
const STEPS: = 8
var art: = preload("res://sky_dive_art.gd").new()

func due(g, boss: Dictionary) -> bool:
	if g.boss_phase < 1 or g.upper.k < 0 or g.upper.k > PRISM: return false
	if boss.get("dive_phase", 0) == g.boss_phase and boss.get("dive_rest", false):
		boss.dive_rest = false
		return false
	return true

func live(g) -> bool:
	return not g.seal_locked and not g.boss_counter_regions.is_empty() and g.boss_counter_regions[0].has("dive")



func leg(path: PackedVector2Array, tip: Vector2, beats: int, control: = Vector2.INF):
	var start: = path[-1]
	if not control.is_finite(): control = start.lerp(tip, 0.5)
	for i in range(1, beats * STEPS + 1):
		var t: = float(i) / (beats * STEPS)
		path.append(start.lerp(control, t).lerp(control.lerp(tip, t), t))

func flight(k: int, late: bool) -> PackedVector2Array:
	var path: = PackedVector2Array()
	const O: = Vector2.ZERO
	match k:
		SHEPHERD:
			path.append(Vector2(211, 0))
			leg(path, Vector2(259, 0), 1)
			leg(path, O, 2)
			leg(path, Vector2(-228, 0), 2)
		MOLE:
			path.append(Vector2(234, 14))
			leg(path, Vector2(24, -147), 2, Vector2(220, -172))
			leg(path, Vector2(-117, 24), 2, Vector2(-169, -139))
			leg(path, O, 1, Vector2(-54, 89))
			leg(path, Vector2(125, 86), 2, Vector2(100, -82))
			leg(path, Vector2(-169, 135), 2, Vector2(113, 238))
		POST:
			path.append(Vector2(237, -153))
			leg(path, O, 3)
			leg(path, Vector2(-211, 131), 2)
			leg(path, Vector2(-211, -131), 3, Vector2(-304, 0))
			leg(path, O, 2)
			leg(path, Vector2(237, 153), 2)
		RAIN:
			path.append(Vector2(49, -146))
			leg(path, O, 3, Vector2(-4, -148))
			leg(path, Vector2(127, 78), 3, Vector2(118, -183))
			leg(path, Vector2(235, 113), 2, Vector2(205, -35))
		BEE:
			path.append(Vector2(221, -117))
			leg(path, O, 2)
			leg(path, Vector2(178, 102), 2)
			leg(path, Vector2(178, 102), 2)
			leg(path, O, 1)
			leg(path, Vector2(-228, -125), 2)
		VINE:
			path.append(Vector2(219, -143))
			leg(path, O, 3, Vector2(166, 0))
			leg(path, Vector2(-219, -143), 3, Vector2(-166, 0))
		SUN:
			path.append(Vector2(213, 83))
			leg(path, Vector2(119, -168), 2, Vector2(263, -141))
			leg(path, O, 2)
			leg(path, Vector2(-119, 168), 2)
			if late:
				leg(path, Vector2(-213, -83), 2, Vector2(-284, 141))
				leg(path, O, 2)
				leg(path, Vector2(213, 83), 2)
		STORM:
			path.append(Vector2(228, -153))
			leg(path, Vector2(-84, -101), 2)
			leg(path, Vector2(-84, -101), 1)
			leg(path, O, 1)
			leg(path, Vector2(84, 101), 1)
			leg(path, Vector2(84, 101), 1)
			leg(path, Vector2(-228, 153), 2)
		PRISM:
			path.append(Vector2(214, -154))
			leg(path, O, 2)
			leg(path, Vector2(254, 6), 3, Vector2(151, 116))
			leg(path, O, 2, Vector2(151, -116))
			leg(path, Vector2(214, 154), 2)
			if late:
				leg(path, O, 2, Vector2(-36, 146))
				leg(path, Vector2(-239, -47), 3, Vector2(-102, -184))
	return path

func cast(g, boss: Dictionary):
	var first: int = g.biome_marks82.size()
	var k: int = g.upper.k
	var path: = flight(k, g.boss_phase > 1)
	var beat: float = [0.22, 0.18, 0.18, 0.22, 0.21, 0.2, 0.19, 0.21, 0.2][k]
	var span: float = (path.size() - 1) * beat / STEPS
	var times: Array[float] = []
	var flip: = Vector2(1 if boss.p.x >= g.player.x else -1, 1)
	if not g.on_floor(g.player + path[0] * flip, 18): flip.x *= -1

	var min_y: float = g.WIDE_ARENA.position.y - 38 + 132 / g.TOP_DOWN_ZOOM + 194
	if not g.on_floor(g.player + path[0] * flip, 18) or g.player.y + path[0].y < min_y: flip.y *= -1
	for i in path.size():
		if path[i] == Vector2.ZERO: times.append(i * beat / STEPS)
		path[i] *= flip
	var radius: = 46.0 if k in [SHEPHERD, RAIN, SUN] else 39.0
	g.add_biome_mark82(boss.p, radius, (TRACK + LOCK) / g.BOSS_WINDUP_SCALE, span, Rect2(), 20 + 2 * g.boss_phase)
	var m: Dictionary = g.biome_marks82.back()

	m.merge({"major": true, "dive": k, "target": g.player, "origin": boss.p, "passes": times,
		"route": {"sweep": path, "art_span": span, "radius": radius}, "locked": false, "hit": false})
	m.chase = g.boss_phase > 1 and k in [VINE, STORM]
	m.ceiling = ceiling(path)
	boss.dive_phase = g.boss_phase
	boss.dive_rest = true
	g.commit_moving_attack(boss, first, 6.8)

func next_pass(m: Dictionary, age: float) -> float:
	for t: float in m.passes:
		if t > age: return t
	return INF

func in_target(m: Dictionary, p: Vector2) -> bool:
	return p.distance_squared_to(m.target) <= LURE_RADIUS * LURE_RADIUS

func hazard(g, m: Dictionary, point: Vector2, after: float, end: float) -> float:
	if m.hit or not m.locked: return INF
	var s = g.seal_pressure.sweeps
	var now: float = s.age(m)
	var until: = now + end
	var bait: Vector2 = g.double_position if point == g.player else g.player
	if g.double_active and in_target(m, bait):
		until = minf(until, next_pass(m, now + after))
	return s.contact(g, m.route, point - m.target, now + after, until) - now

func show_lure(g) -> bool:
	if not live(g) or not g.options84.hints or not g.double_active or g.double_recharge > 0: return false
	var m: Dictionary = g.boss_counter_regions[0]
	if not m.locked or m.hit or g.swap_path.aiming or g.swap_path.danger or not in_target(m, g.player): return false
	var now: float = g.seal_pressure.sweeps.age(m)
	var impact: = next_pass(m, now)
	return impact < INF and hazard(g, m, g.double_position, 0, impact - now) == INF

func caption(g) -> String:
	var m: Dictionary = g.boss_counter_regions[0]
	if show_lure(g): return "Swap to lure" if g.options84.english else "교대로 유인"
	return ENGLISH[m.dive] if g.options84.english else NAMES[m.dive]



func ceiling(path: PackedVector2Array) -> float:
	var highest: = 0.0
	for v in path: highest = minf(highest, v.y)
	return highest

func frame(g, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var m: Dictionary = g.boss_counter_regions[0]
	var high: float = m.target.y + m.ceiling
	var low: float = maxf(g.player.y, m.target.y)
	var top: = high + (anchor.y - 127) / zoom - 201
	var bottom: = low - (536 - anchor.y) / zoom
	focus.y = minf(clampf(focus.y, bottom, maxf(bottom, top)), g.player.y + (anchor.y - 210) / zoom)
	return focus



func loot_floor(g, p: Vector2) -> Vector2:
	if g.on_floor(p, 44): return p
	var base: Vector2 = g.nearest_player_floor(p)
	for radius in [48, 96, 144]:
		for j in 8:
			var point: Vector2 = base + Vector2.from_angle(TAU * j / 8) * radius
			if g.on_floor(point, 44): return point
	return g.TOP_DOWN_ROOM_CENTER

func lock_on(g, m: Dictionary):
	m.locked = true
	g.double_recharge = 0.0

	var path: PackedVector2Array = m.route.sweep
	var end: Vector2 = m.target + path[-1]
	if g.on_floor(end, 15): return
	var landing: Vector2 = g.safe_spawn(end)
	var n: = STEPS * 2
	for j in range(1, n + 1):
		path[-1 - n + j] += (landing - end) * smoothstep(0, n, j)
	m.ceiling = ceiling(path)



func turn_back(g, m: Dictionary):
	var start: Vector2 = m.pos - g.player
	var axis: Vector2 = start.normalized()
	if axis.is_zero_approx(): axis = Vector2.LEFT
	var path: = PackedVector2Array([start])
	var swing: bool = m.dive == VINE
	var beat: = maxf(0.21, start.length() / 1160)
	if swing:
		leg(path, Vector2.ZERO, 3, start * 0.5 + Vector2(0, 173))
		leg(path, - axis * 204, 2, - axis * 129 + Vector2(0, 84))
	else:
		leg(path, start * 0.47 + axis.orthogonal() * 101, 2)
		leg(path, Vector2.ZERO, 1)
		leg(path, - axis * 222, 2)
	m.chase = false
	m.returning = true
	m.target = g.player
	m.active = false
	m.warning = LOCK
	m.art_span = 5 * beat
	m.duration = m.art_span
	m.ceiling = ceiling(path)
	m.route.sweep = path
	m.route.art_span = m.art_span
	m.passes.assign([3 * beat])
	lock_on(g, m)
	g.boss_clock = (LOCK + m.art_span) * g.BOSS_CAST_RATE + 0.8
	g.biome_clock82 = maxf(g.biome_clock82, LOCK + m.art_span + 0.4)

func advance(g, m: Dictionary, dt: float):
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty():
		m.active = true
		m.duration = 0
		return
	var s = g.seal_pressure.sweeps
	var start: float = s.age(m)
	var end: float = minf(m.art_span, start + dt)
	m.warning = maxf(0, - end)
	if not m.locked:
		m.target = g.player
		if end >= - LOCK: lock_on(g, m)
	if not m.active:

		var launch: Vector2 = m.target + m.route.sweep[0]
		var goal: Vector2 = m.origin.lerp(launch, smoothstep( - TRACK - LOCK, - LOCK, end))
		var speed: = maxf(690, boss.p.distance_to(launch) / maxf(0.001, - start))
		boss.p = boss.p.move_toward(goal, speed * dt)
		m.pos = boss.p
	if end < 0: return
	if not m.active:
		m.active = true
		if m.has("imprint"): g.star_loop.imprint.fire(g, m)
	var impact: = next_pass(m, start)
	var caught: bool = not m.hit and impact <= end and g.double_active and in_target(m, g.double_position)
	var hit: bool = not m.hit and s.contact(g, m.route, g.player - m.target, start, impact if caught else end) < INF
	if caught and not hit: end = impact
	m.duration = m.art_span - end
	m.pos = m.target + s.sample(m.route, end)
	boss.p = m.pos
	if hit:
		m.hit = true
		g.boss_pattern_hit = true
		g.take_boss_hit(m.damage)
		g.burst(g.player, 38, art.HOT)
	elif caught:

		m.duration = 0
		boss.p = m.target
		boss.dive_stun = true
		g.boss_exposure = g.BOSS_EXPOSURE_DURATION + EXTRA_OPENING
		g.double_recharge = minf(g.double_recharge, 0.2)
		g.spawn_motes81(m.target, art.MINT, 12, false)
		g.burst(m.target, 64, art.GOLD)
	elif m.duration <= 0 and m.chase and not m.hit:
		turn_back(g, m)
		if start + dt > end: advance(g, m, start + dt - end)
