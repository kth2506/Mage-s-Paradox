extends RefCounted



enum {FROG, SHELL, MOTH, PONY, JELLY, OTTER, KNIGHT, OCTOPUS, ANGLER}
const NAMES: = ["연잎 뜀뛰기", "두 갈래 물살", "유리 날갯짓", "진주 물결", "밀려오는 우산", "숨바꼭질", "산호 돌파", "여덟 갈래 소용돌이", "심해의 입"]
const ENGLISH: = ["Lily Leaps", "Split Current", "Glass Wings", "Pearl Wave", "Jelly Drift", "Hide and Seek", "Coral Charge", "Eight Arms", "Deep Jaws"]
const LEAD: = 1.32
const SPAN: = 4.0
const BACK: = 0.62
const NEED: = 3
const MIN_GAP: = 90.0
const WIDTH: = 31.0
const Art: = preload("res://reef_net_art.gd")
var art: = Art.new()

func due(g, boss: Dictionary) -> bool:
	var f: = 1 + posmod(g.tower_floor() - 1, 180)
	if f < 33 or f > 57 or g.boss_phase == 0: return false
	if boss.get("net_phase", 0) == g.boss_phase and boss.get("net_rest", false):
		boss.net_rest = false
		return false
	return true

func live(g) -> bool:
	return not g.seal_locked and not g.boss_counter_regions.is_empty() and g.boss_counter_regions[0].has("shoal")

func placement(g) -> Vector2:
	if not live(g) or g.double_recharge > 0: return Vector2.INF
	var m: Dictionary = g.boss_counter_regions[0]
	if m.has("returning") or g.player.distance_to(m.buoy) > g.swap_path.RANGE: return Vector2.INF
	return m.buoy

func offer(g) -> bool:
	var p: = placement(g)
	return p.is_finite() and ( not g.double_active or g.double_position.distance_to(p) > 50)

func berth(g, boss: Dictionary, k: int) -> Vector2:
	var body: Rect2 = g.seal_view.silhouette(g, boss.p).grow(32)
	var dir: = Vector2.from_angle([0.0, 0.53, -0.48, 1.57, 0.2, -0.72, 1.1, 0.68, -0.14][k])
	for reach in [245, 190, 141]:
		for i in 16:
			var offset: float = ceilf(i * 0.5) * (1 if i % 2 == 0 else -1) * TAU / 16
			var goal: Vector2 = g.player + dir.rotated(offset) * reach
			if not body.has_point(goal) and g.on_floor(goal, 24): return goal
	return g.safe_spawn(g.player + dir * 224)



func path(k: int, i: int, u: float) -> Vector2:
	var side: = 1 if i % 2 == 0 else -1
	var x: float = [0.72, 0.38, 0.0, 0.55, -0.51, 1.22, 0.21, -0.78][i]
	if k >= JELLY and i == 3: x = -0.38
	var y: = u * 272
	match k:
		FROG: return Vector2(x * 245 + 44 * sin(PI * u), y - 24 * sin(PI * 2 * u))
		SHELL: return Vector2(x * 245 + side * 85 * u, y * side)
		MOTH: return Vector2(x * 245 + side * 118 * sin(PI * u * 0.85), y)
		PONY: return Vector2(x * 245 + 52 * sin(u * TAU), side * (y + 25 * sin(PI * u)))
		JELLY: return Vector2(x * (245 + 94 * u) + 72 * u * u, y - 39 * sin(PI * u))
		OTTER: return Vector2(x * 245 + 83 * sin(u * PI), side * (y + 82 * sin(u * 4.2)))
		KNIGHT: return Vector2(x * 245 - side * 126 * absf(u), y * side * 1.2)
		OCTOPUS: return Vector2(120, 0) + Vector2(x * 245 - 120, y * side).rotated(u * 1.55)
		ANGLER: return Vector2(x * 245 + 92 * side * u, side * (210 * u + 57 * u * u * u))
	return Vector2.ZERO

func cast(g, boss: Dictionary):
	var first: int = g.biome_marks82.size()
	var k: = posmod(g.tower_floor() - 1, 180) / 3 - 10
	var tip: = berth(g, boss, k)
	var axis: Vector2 = g.player.direction_to(tip)
	var formation: = Transform2D((tip - g.player) / 245, axis.orthogonal(), g.player)
	var lanes: = []
	for i in [5, 5, 6, 6, 6, 7, 7, 8, 8][k]:
		var points: = PackedVector2Array()
		var arrival: float = 0.94 + i * 0.33
		if k in [SHELL, KNIGHT, ANGLER]: arrival = 1.18 + (i / 2) * 0.55 + (i % 2) * 0.13
		for j in 33:
			var u: float = clampf(j * SPAN / 32 - arrival, -1.32, 1.32)
			points.append(formation * path(k, i, u))
		lanes.append({"sweep": points, "pos": points[0], "art_span": SPAN, "radius": 22.0, "arrival": arrival})
	g.add_biome_mark82(g.player, 22, LEAD / g.BOSS_WINDUP_SCALE, SPAN, Rect2(), 18 + g.boss_phase * 2)
	var m: Dictionary = g.biome_marks82.back()
	m.merge({"major": true, "shoal": k, "buoy": tip, "lanes": lanes, "caught": 0})
	boss.net_phase = g.boss_phase
	boss.net_rest = true
	g.commit_moving_attack(boss, first, 7.0)



func catch_time(lane: Dictionary, a: Vector2, b: Vector2, start: float, end: float) -> float:
	var length: = a.distance_to(b)
	if length < MIN_GAP or end <= 0: return INF
	var axis: = (b - a) / length
	var up: = axis.orthogonal()
	var points: PackedVector2Array = lane.sweep
	var step: = SPAN / (points.size() - 1)
	var lo: = maxf(start, 0)
	for i in range(floori(lo / step), mini(ceili(end / step), points.size() - 1)):
		var from: = points[i] - a
		var delta: = points[i + 1] - points[i]
		var enter: = maxf(0, lo / step - i)
		var leave: = minf(1, end / step - i)
		for normal in [axis, up]:
			var value: = from.dot(normal)
			var speed: = delta.dot(normal)
			var low: = 43.0 if normal == axis else - WIDTH
			var high: = length + WIDTH if normal == axis else WIDTH
			if absf(speed) < 0.0001:
				if value < low or value > high: leave = -1
			else:
				var t0: float = (low - value) / speed
				var t1: float = (high - value) / speed
				enter = maxf(enter, minf(t0, t1))
				leave = minf(leave, maxf(t0, t1))
			if leave < enter: break
		if enter <= leave: return (i + enter) * step
	return INF


func contacts(g, m: Dictionary, p: Vector2, partner: Vector2, start: float, end: float) -> Array:
	var events: = []
	for lane in m.lanes:
		if lane.has("done"): continue
		var lo: = maxf(start, lane.arrival - 1.32)
		var hi: = minf(end, lane.arrival + 1.32)
		if hi <= lo: continue
		var hit: float = g.seal_pressure.sweeps.contact(g, lane, p, lo, hi)
		var t: = catch_time(lane, p, partner, lo, minf(hit, hi)) if g.double_active else INF
		if minf(t, hit) < INF: events.append({"lane": lane, "time": minf(t, hit), "caught": t <= hit})
	if events.size() > 1: events.sort_custom( func(a, b): return a.time < b.time)
	return events

func hazard(g, m: Dictionary, p: Vector2, after: float, end: float) -> float:
	if m.has("returning"): return INF
	var age: float = g.seal_pressure.sweeps.age(m)
	if age + end <= 0: return INF
	var other: Vector2 = g.double_position if p == g.player else g.player
	var caught: int = m.caught
	for event in contacts(g, m, p, other, age, age + end):
		if event.caught:
			caught += 1
			if caught == NEED: break
		elif event.time >= age + after: return event.time - age
	return INF

func finish(g, m: Dictionary, dt: float):
	m.returning = maxf(0, m.returning - dt)
	if m.returning > 0: return
	var boss: Dictionary = g.mirror.boss(g)
	if not boss.is_empty():
		g.damage_with_leech(boss, boss.max * 0.03, 0)
		boss.flash = 0.18
		g.burst(m.finish, 58, Art.MINT)
		g.sfx("snap")
	m.duration = 0

func advance(g, m: Dictionary, dt: float):
	if m.duration <= 0: return
	if m.has("returning"):
		finish(g, m, dt)
		return
	var s = g.seal_pressure.sweeps
	var start: float = s.age(m)
	var end: = minf(SPAN, start + dt)
	m.warning = maxf(0, - end)
	if end < 0: return
	if not m.active:
		m.active = true
		if m.has("imprint"): g.star_loop.imprint.fire(g, m)
	m.duration = SPAN - end
	for event in contacts(g, m, g.player, g.double_position, start, end):
		var lane: Dictionary = event.lane
		lane.done = event.time
		lane.pos = s.sample(lane, event.time)
		if not event.caught:
			g.boss_pattern_hit = true
			g.take_boss_hit(m.damage)
			g.burst(g.player, 32, Art.RED)
			continue
		lane.slot = m.caught
		m.caught += 1
		g.spawn_motes81(lane.pos, Art.MINT, 5, false)
		if m.caught < NEED:
			g.sfx("coin")
			continue
		var boss: Dictionary = g.mirror.boss(g)
		if boss.is_empty():
			m.duration = 0
			return
		m.finish = boss.p - Vector2(0, 70)
		m.returning = BACK
		m.duration = BACK
		g.sfx("sweep")
		for fish in m.lanes:
			if fish.has("slot"): fish.launch = art.perch(g, fish)
		finish(g, m, start + dt - event.time)
		return
	for lane in m.lanes:
		if not lane.has("done"): lane.pos = s.sample(lane, end)

func caption(g) -> String:
	var m: Dictionary = g.boss_counter_regions[0]
	if m.has("returning"): return "Turn the tide!" if g.options84.english else "물고기 반격!"
	if m.caught > 0: return ("In the net  %d / %d" if g.options84.english else "그물에 잡힌 물고기  %d / %d") % [m.caught, NEED]
	return ("%s   %d / %d" % [ENGLISH[m.shoal] if g.options84.english else NAMES[m.shoal], m.caught, NEED])
