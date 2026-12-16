extends RefCounted



enum {HARE, NEWT, OWL, FOX, CUCKOO, FENNEC, MOLE, EAGLE, MANTIS}
const NAMES: = ["태엽 뜀박질", "쏟아지는 불씨", "오로라 물결", "두 갈래 일식", "자정의 소용돌이", "모래시계", "엇갈린 풀무", "황혼의 급강하", "쌍날 초침"]
const ENGLISH: = ["Spring Hops", "Ember Shower", "Aurora Tide", "Split Eclipse", "Midnight Spiral", "Hourglass", "Bellows", "Dusk Dive", "Twin Seconds"]
const COUNTS: = [5, 6, 7, 6, 8, 7, 7, 7, 8]
const LEAD: = 1.12
const SPAN: = 2.8
const OPEN: = 0.22
const CLOSE: = 1.38
const HOLD: = 1.85
const THAW: = 0.37
const PULL: = 0.19
const REACH: = 65.0
const RADIUS: = 22.0
const Art: = preload("res://clockfall_art.gd")
var art: = Art.new()

func due(g, boss: Dictionary) -> bool:
	var f: = 1 + posmod(g.tower_floor() - 1, 180)
	if f < 63 or f > 87 or g.boss_phase == 0: return false
	if boss.get("clock_phase", 0) == g.boss_phase and boss.get("clock_rest", false):
		boss.clock_rest = false
		return false
	return true

func live(g) -> bool:
	return not g.seal_locked and not g.boss_counter_regions.is_empty() and g.boss_counter_regions[0].has("clockwork")

func open(m: Dictionary) -> bool:
	var t: float = m.art_span - m.duration
	return m.active and not m.has("start") and t >= OPEN and t <= CLOSE

func ready(g) -> bool:
	return live(g) and open(g.boss_counter_regions[0]) and g.double_active and g.double_recharge <= 0 and g.player.distance_to(g.double_position) >= 60

func prompt(g) -> bool:
	return g.options84.hints and not g.swap_path.aiming and not g.swap_path.danger and ready(g)



func path_point(k: int, i: int, u: float) -> Vector2:
	var side: = 1 if i % 2 == 0 else -1
	var pair: = i / 2
	match k:
		HARE:
			var h: = i - 2
			return Vector2(273 * u - abs(h) * 36, h * 83 - sin(u * TAU) * side * 46)
		NEWT:
			var x: = i - 2
			return Vector2(x * (62 + 27 * u) + sin(u * PI) * 50, 255 * u - abs(x) * 38)
		OWL:
			var y: = i - 3
			return Vector2(267 * u, 74 * y + 80 * sin(PI * (u + 0.2 * y)))
		FOX:
			var arc: = Vector2.from_angle(u * 1.96 + 0.3 * pair)
			return arc * side * (264 * u - 67 * pair) + arc.orthogonal() * (pair * 54)
		CUCKOO:
			var hand: = Vector2.UP.rotated(i * TAU / 8 + u * 1.8)
			return hand * (263 * u - (0 if i == 0 else 73 + 18 * (i % 2)))
		FENNEC:
			var row: = i - 3
			return Vector2(283 * u - row * 18, row * 74 * cos((u + 1) * PI / 2) + sin(row * 1.5) * 63)
		MOLE:
			var column: = i - 3
			return Vector2(column * 73, side * (260 * sin(u * PI * 0.75) - abs(column) * 37))
		EAGLE:
			var wing: = i - 3
			return Vector2(wing * (39 + 64 * u * u), 220 - 405 * absf(u - 0.55) - abs(wing) * 83 + 3)
		MANTIS:
			var blade: = Vector2(231 * u, 231 * u * side)
			return blade + Vector2( - side, 1) * ((pair - 1) * 59) + Vector2(45 * side * sin(u * PI), 0)
	return Vector2.ZERO

func cast(g, boss: Dictionary):
	var first: int = g.biome_marks82.size()
	var k: = posmod(g.tower_floor() - 1, 180) / 3 - 20
	var axis: Vector2 = boss.p.direction_to(g.player)
	var turn: float = 0.0 if axis.is_zero_approx() else axis.angle()

	if k in [NEWT, MOLE, EAGLE]: turn = 0
	var transform: = Transform2D(turn, g.player)
	var lanes: Array = []
	for i in COUNTS[k]:
		var path: = PackedVector2Array()
		for j in 25: path.append(transform * path_point(k, i, j / 12.0 - 1))
		lanes.append({"sweep": path, "art_span": SPAN, "pos": path[0], "radius": RADIUS})
	g.add_biome_mark82(g.player, RADIUS, LEAD / g.BOSS_WINDUP_SCALE, SPAN, Rect2(), 20 + g.boss_phase * 2)
	var m: Dictionary = g.biome_marks82.back()
	m.merge({"major": true, "clockwork": k, "lanes": lanes, "frozen": 0.0, "stars": 0})
	boss.clock_phase = g.boss_phase
	boss.clock_rest = true
	g.commit_moving_attack(boss, first, 6.8)




func star_site(g, m: Dictionary, ideal: Vector2, body: Rect2, sites: Array[Vector2], first: bool) -> Vector2:
	var best: = INF
	var chosen: Vector2 = g.player
	for ring in 7:
		var radius: = ring * 48.0
		for i in (1 if ring == 0 else 16):
			var p: = ideal + Vector2.from_angle(i * TAU / 16) * radius
			if not g.on_floor(p, 16) or body.has_point(p): continue
			var cost: = radius + maxf(0, p.distance_to(g.player) - 265)
			if first and p.distance_to(Geometry2D.get_closest_point_to_segment(p, m.start, m.end)) > REACH: cost += 250
			for other in sites:
				if other.distance_squared_to(p) < 62 * 62: cost += 200
			if cost < best:
				best = cost
				chosen = p
		if best <= radius + 48: break
	return chosen

func swap(g, origin: Vector2):
	if not live(g): return
	var m: Dictionary = g.boss_counter_regions[0]
	if not open(m): return
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return
	m.frozen = HOLD
	m.start = origin
	m.end = g.player
	m.previous = g.player
	var body: Rect2 = g.seal_view.silhouette(g, boss.p).grow(17)
	var order: Array = []
	for lane in m.lanes:
		if lane.has("hit"): continue
		lane.bridge = Geometry2D.get_closest_point_to_segment(lane.pos, origin, g.player)
		order.append(lane)
	order.sort_custom( func(a, b): return a.pos.distance_squared_to(a.bridge) < b.pos.distance_squared_to(b.bridge))
	var sites: Array[Vector2] = []
	for lane in order:
		var ideal: Vector2 = lane.bridge.lerp(lane.pos, 0.57)
		ideal = g.player + (ideal - g.player).limit_length(260)
		if sites.is_empty(): ideal = lane.bridge.lerp(origin.lerp(g.player, 0.5), 0.76)
		lane.star = star_site(g, m, ideal, body, sites, sites.is_empty())
		sites.append(lane.star)
	g.biome_clock82 += HOLD
	g.boss_clock += HOLD * g.BOSS_CAST_RATE
	if g.crown == g.sovereign: g.sovereign.strike_clock += HOLD
	g.sfx("ward")

func hazard(g, m: Dictionary, p: Vector2, after: float, end: float) -> float:

	if after == 0 and p == g.double_position and not g.swap_path.aiming and ready(g): return INF
	var sweeps = g.seal_pressure.sweeps
	var now: float = sweeps.age(m)
	if m.frozen > 0:
		if end <= m.frozen: return INF
		after = maxf(after, m.frozen)
		now -= m.frozen
	if now + end < 0: return INF
	var hit: = INF
	for lane in m.lanes:
		if lane.has("hit") or lane.has("taken"): continue
		if m.frozen > THAW and p.distance_to(lane.star) <= REACH: continue
		hit = minf(hit, sweeps.contact(g, lane, p, now + after, now + end))
	return hit - now

func gather(g, m: Dictionary, dt: float):
	var left: float = m.frozen
	m.frozen = maxf(0, left - dt)
	if left <= THAW or m.frozen > HOLD - PULL: return
	var echo: float = HOLD - g.clock_echo.DELAY
	var crosses: bool = left > echo and m.frozen <= echo
	var collected: = 0
	for lane in m.lanes:
		if lane.has("hit") or lane.has("taken"): continue
		var pos: Vector2 = lane.star
		var walk: = Geometry2D.get_closest_point_to_segment(pos, m.previous, g.player)
		var caught: = pos.distance_squared_to(walk) <= REACH * REACH
		if g.double_active and pos.distance_to(g.double_position) <= REACH: caught = true
		if crosses and pos.distance_to(Geometry2D.get_closest_point_to_segment(pos, m.start, m.end)) <= REACH: caught = true
		if not caught: continue
		lane.taken = m.frozen
		collected += 1
		g.spawn_motes81(pos, Art.GOLD, 4, false)
	m.previous = g.player
	if collected == 0: return
	m.stars += collected
	var boss: Dictionary = g.mirror.boss(g)
	if not boss.is_empty():
		g.damage_with_leech(boss, boss.max * 0.04 * collected / m.lanes.size(), 0)
		boss.flash = 0.14
		m.finish = boss.p - Vector2(0, 62)
	g.sfx("snap")
	if m.stars == m.lanes.size():
		g.double_recharge = 0
		for lane in m.lanes:
			lane.taken -= maxf(0, m.frozen - THAW)
		m.frozen = minf(m.frozen, THAW)

func advance(g, m: Dictionary, dt: float):
	if m.frozen > 0:
		var held: float = minf(dt, m.frozen)
		gather(g, m, held)
		dt -= held
		if m.stars == m.lanes.size() and m.frozen <= 0:
			m.duration = 0
			return
		if dt <= 0: return
	var sweeps = g.seal_pressure.sweeps
	var start: float = sweeps.age(m)
	var end: float = minf(start + dt, m.art_span)
	m.warning = maxf(0, - end)
	if end < 0: return
	if not m.active:
		m.active = true
		if m.has("imprint"): g.star_loop.imprint.fire(g, m)
	m.duration = m.art_span - end
	var remain: = false
	var hurt: = false
	for lane in m.lanes:
		if lane.has("hit") or lane.has("taken"): continue
		var hit: float = sweeps.contact(g, lane, g.player, start, end)
		lane.pos = sweeps.sample(lane, minf(end, hit))
		if hit == INF:
			remain = true
		else:
			lane.hit = true
			hurt = true
	if hurt:
		g.boss_pattern_hit = true
		g.take_boss_hit(m.damage)
		g.burst(g.player, 32, Art.HOT)
	if not remain: m.duration = 0

func caption(g) -> String:
	var m: Dictionary = g.boss_counter_regions[0]
	if m.stars == m.lanes.size(): return "All caught!" if g.options84.english else "별을 다 모았어!"
	if m.frozen > 0:
		if m.frozen <= THAW: return "Restarting" if g.options84.english else "다시 움직여!"
		return ("Collect stars  %d / %d" if g.options84.english else "별 모으기  %d / %d") % [m.stars, m.lanes.size()]
	return ENGLISH[m.clockwork] if g.options84.english else NAMES[m.clockwork]
