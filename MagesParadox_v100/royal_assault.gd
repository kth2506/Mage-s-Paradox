extends RefCounted




enum {GATE = 1, TIDE, CLOCK, MOON, FLOCK, SCRIPT}
const TITLES: = ["", "닫히는 성문", "갈라진 해일", "멈춰 선 시곗바늘", "쌍둥이 달", "쐐기 강하", "기억 되감기"]
const ENGLISH: = ["", "Closing Gate", "Breaking Tide", "Clock Hands", "Twin Moons", "Diving V", "Memory Rewind"]
const Art: = preload("res://royal_art.gd")
var art: = Art.new()

func due(g, boss: Dictionary) -> bool:
	if g.boss_phase < 1 or g.tower_floor() % 30 != 0: return false
	if boss.get("royal_phase", 0) == g.boss_phase and boss.get("rest_turn", false):
		boss.rest_turn = false
		return false
	return true



func record(g, boss: Dictionary, dt: float):
	if g.tower_floor() % 180 != 0 or g.boss_phase < 1: return
	if g.seal_locked:
		boss.erase("memory_path")
		return
	var trail: PackedVector2Array = boss.get("memory_path", PackedVector2Array())
	if trail.is_empty() or boss.get("memory_age", 0.0) >= 0.18:
		trail.append(g.player)
		if trail.size() > 12: trail.remove_at(0)
		boss.memory_path = trail
		boss.memory_age = 0.0
	boss.memory_age += dt

func add(g, path: PackedVector2Array, warning: float, span: float, radius: float, group: int, leader: = false):

	g.seal_pressure.sweeps.launch(g, path, warning / g.BOSS_WINDUP_SCALE, span, radius)
	var m: Dictionary = g.biome_marks82.back()
	m.royal = 1 + posmod(g.tower_floor() - 1, 180) / 30
	m.pack = group
	m.leader = leader
	m.major = true
	m.damage = 22 if leader else 18
	m.tell = warning

func cast(g, boss: Dictionary):
	var kind: = 1 + posmod(g.tower_floor() - 1, 180) / 30
	var p: Vector2 = g.player
	var late: bool = g.boss_phase >= 2
	var turn: = 1 if (g.mirror.pattern_cursor / 2) % 2 == 0 else -1
	var first: int = g.biome_marks82.size()
	match kind:
		GATE: gate(g, p, late, turn)
		TIDE: tide(g, p, late, turn)
		CLOCK: clock(g, p, late, turn)
		MOON: moon(g, p, late, turn)
		FLOCK: flock(g, p, late, turn)
		SCRIPT: rewind(g, boss, p, late)
	if kind != SCRIPT: orient(g, boss, p, first)
	boss.royal_phase = g.boss_phase
	boss.rest_turn = true
	g.commit_moving_attack(boss, first, 5.8 if late else 6.6)


func gate(g, p: Vector2, late: bool, turn: int):
	for i in 2:
		var axis: Vector2 = Vector2.RIGHT * turn if i == 0 else (Vector2.DOWN if late else - Vector2.RIGHT * turn)
		for j: int in [0, -1, 1]:
			var lane: = p + axis.orthogonal() * j * 55
			var start: = lane - axis * (243 + absi(j) * 48)
			add(g, [start, lane - axis * (119 + absi(j) * 29), lane, lane + axis * 88], 1.4 + i * 0.54, 1.32, 31, i, j == 0)


func tide(g, p: Vector2, late: bool, turn: int):
	for i in range(-4, 5):
		var lane: = p + Vector2(i * 55, 0)
		var drift: = Vector2(0, turn)
		var path: = PackedVector2Array([lane - drift * 221, lane - drift * 110, lane, lane + drift * 110, lane + drift * 221])
		if late:
			for j in range(1, 5): path.append(lane + drift * (221 - j * 110.5))
		add(g, path, 1.23 + 0.08 * absi(i), 2.66 if late else 1.45, 30, i, i == 0)


func clock(g, p: Vector2, late: bool, turn: int):
	var hub: = p + Vector2(-122 * turn, 0)
	for hand in (2 if late else 1):
		for j in [1, 0, 2, 3]:
			var path: = PackedVector2Array()
			for step in 25:
				var angle: float = lerpf(-1.94, 2.9, step / 24.0) * (1 if hand == 0 else -1)
				path.append(hub + Vector2.RIGHT.rotated(angle) * (67 + j * 55) * turn)
			add(g, path, 1.4 + hand * 0.89, 1.84, 30, hand, j == 1)
			g.biome_marks82.back().hub = hub



func moon(g, p: Vector2, late: bool, turn: int):
	var axis: Vector2 = p.direction_to(g.double_position) if g.double_active else Vector2.ZERO
	if axis.is_zero_approx(): axis = Vector2.LEFT
	for pair in (2 if late else 1):
		var a: = axis if pair == 0 else axis.orthogonal() * turn
		for side in [-1, 1]:
			var path: = PackedVector2Array()
			for i in 17:
				var t: = i / 16.0
				path.append(p + a * lerpf(-204, 204, t) + a.orthogonal() * side * (sin(TAU * t) * 76 + cos(PI * t) * 75))
			add(g, path, 1.31 + pair * 0.83, 1.54, 32, pair, true)


func flock(g, p: Vector2, late: bool, turn: int):
	var dir: = Vector2(0.65 * turn, 1).normalized()
	for j in [0, -1, 1, -2, 2]:
		var offset: Vector2 = dir.orthogonal() * j * 85
		var path: = PackedVector2Array([p - dir * (224 + absi(j) * 43) + offset, p - dir * 113 + offset, p + offset * 0.8, p + dir * 108 + offset * 0.45, p + dir * 224])
		if late and j != 0:
			path.append(p + dir * 100 - offset * 0.73)
			path.append(p - offset * 0.88)
			path.append(p - dir * 142 - offset)
		add(g, path, 1.22 + 0.16 * absi(j), 0.34 * (path.size() - 1), 32 if j == 0 else 26, 0, j == 0)



func rewind(g, boss: Dictionary, p: Vector2, late: bool):
	var trail: PackedVector2Array = boss.get("memory_path", PackedVector2Array())
	var line: = PackedVector2Array([p])
	for i in range(trail.size() - 1, -1, -1):
		var last: Vector2 = line[-1]
		if last.distance_squared_to(trail[i]) < 36 * 36: continue
		var next: = p + (trail[i] - p).limit_length(310)
		if last.distance_squared_to(next) < 36 * 36: continue

		var steps: = ceili(last.distance_to(next) / 65)
		for j in range(1, steps + 1): line.append(last.lerp(next, float(j) / steps))
		if line.size() >= 11: break
	var axis: = line[0].direction_to(line[1]) if line.size() > 1 else Vector2.LEFT
	if line.size() < 3:
		var last: Vector2 = line[-1]
		for i in range(1, 5): line.append(last + axis * i * 52)
	for i in range(1, 5): line.insert(0, p - axis * i * 50)
	var span: = clampf((line.size() - 1) * 0.15, 1.25, 2.32)
	for i in (3 if late else 2):
		var copy: = line.duplicate()
		if i == 2: copy.reverse()
		add(g, copy, 1.32 + 0.66 * i, span, 30 if i == 0 else 24, 0, i == 0)

func linked(source: Dictionary, other: Dictionary) -> bool:
	if not other.has("royal") or other.has("blocked") or other.duration <= 0: return false
	if source.royal == TIDE: return absi(source.pack - other.pack) <= 1
	return source.leader and source.pack == other.pack

func intercept(g, source: Dictionary):
	var sweep = g.seal_pressure.sweeps
	for m in g.biome_marks82:
		if not linked(source, m): continue
		m.active = true
		m.dispersed = true
		g.double_recharge = 0.0
		sweep.stop(m)
		if g.options84.particles > 0: g.spawn_motes81(m.pos, sweep.MINT, 4, false)



func advance(g, dt: float):
	var sweep = g.seal_pressure.sweeps
	var events: = []
	for m in g.biome_marks82:
		if not m.has("royal"): continue
		if m.has("blocked") or m.warning >= dt:
			sweep.advance(g, m, dt)
			continue
		var now: float = sweep.age(m)
		var block: float = sweep.block_time(g, m, now, now + dt)
		var hit: float = sweep.contact(g, m, g.player, now, now + dt)
		if block == INF and hit == INF:
			sweep.advance(g, m, dt)
		else:
			events.append([minf(block, hit) - now, m])
	events.sort_custom( func(a, b): return a[0] < b[0])
	for event in events:
		if not event[1].has("blocked"): sweep.advance(g, event[1], dt)



func orient(g, boss: Dictionary, p: Vector2, first: int):
	var silhouette: Rect2 = g.seal_view.silhouette(g, boss.p).grow(37)
	var camera: Vector2 = g.TOP_DOWN_ROOM_CENTER + Vector2(g.camera83, g.camera_y85)
	var best: = INF
	var angle: = 0.0
	for step: int in [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6]:
		var rotation: = step * PI / 6.0
		var cost: = absf(rotation)
		for i in range(first, g.biome_marks82.size()):
			var m: Dictionary = g.biome_marks82[i]
			var from: = p + (Vector2(m.pos) - p).rotated(rotation)
			var screen: Vector2 = g.TOP_DOWN_FRAME_CENTER + (from - camera) * g.TOP_DOWN_ZOOM
			var weight: = 4.0 if m.leader else 1.0
			if screen.y < 164 or screen.y > 594 or screen.x < 52 or screen.x > 1110: cost += 24 * weight
			if silhouette.has_point(from): cost += 12 * weight
			if not g.on_floor(from, 13): cost += 4 * weight
		if cost < best:
			angle = rotation
			best = cost
		if best == 0: return
	if angle == 0: return
	for i in range(first, g.biome_marks82.size()):
		var m: Dictionary = g.biome_marks82[i]
		for j in m.sweep.size(): m.sweep[j] = p + (m.sweep[j] - p).rotated(angle)
		m.pos = m.sweep[0]
		if m.has("hub"): m.hub = p + (m.hub - p).rotated(angle)



func aim(g, point: Vector2) -> Vector2:
	var result: = point
	var best: = 44.0 * 44.0
	var s = g.seal_pressure.sweeps
	for m in g.boss_counter_regions:
		if not m.has("royal") or m.has("blocked") or m.duration <= 0: continue
		if not m.leader and m.royal != TIDE: continue
		var start: float = maxf(0, s.age(m))
		var step: float = m.art_span / (m.sweep.size() - 1)
		var a: Vector2 = m.pos
		for i in range(floori(start / step) + 1, m.sweep.size()):
			var b: Vector2 = m.sweep[i]
			var candidate: = a if a == b else Geometry2D.get_closest_point_to_segment(point, a, b)
			a = b
			var distance: = candidate.distance_squared_to(point)
			if distance >= best or candidate.distance_squared_to(g.player) > g.swap_path.RANGE * g.swap_path.RANGE: continue
			if not g.on_floor(candidate, 13): continue
			result = candidate
			best = distance
	return result



func predict(g, point: Vector2, stops: Dictionary, clears: Dictionary):
	var s = g.seal_pressure.sweeps
	var events: = []
	var impacts: = {}
	for m in g.boss_counter_regions:
		if m.has("blocked") or m.duration <= 0: continue
		var now: float = s.age(m)
		var hit: float = s.contact(g, m, g.player, now, m.art_span)
		impacts[m.order] = minf(hit, m.art_span) - now
		var cut: float = s.contact(g, m, point, now, m.art_span)
		if cut < hit: events.append([cut - now, m, cut])
	events.sort_custom( func(a, b): return a[0] < b[0])
	for event in events:
		var m: Dictionary = event[1]
		if clears.has(m.order): continue
		stops[m.order] = event[2]
		for other in g.boss_counter_regions:
			if stops.has(other.order) or clears.has(other.order) or not linked(m, other): continue
			if event[0] < impacts[other.order]: clears[other.order] = event[0]
