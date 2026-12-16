extends RefCounted



enum {BOAR, CAT, STAG, PENGUIN, DRAGON, MAPLE, FOX, BLOOM, ICE}
const NAMES: = ["가시넝쿨", "돌아가는 초롱", "초승달 활시위", "미끄럼틀", "꿈의 소용돌이", "단풍 바람", "여우불 춤", "꽃잎 펼치기", "얼음 거울"]
const ENGLISH: = ["Briar Rush", "Lantern Swing", "Crescent Bow", "Ice Slide", "Dream Spiral", "Maple Gust", "Foxfire Dance", "Petal Fan", "Ice Mirrors"]
const RATE: = 60
const RADIUS: = 17.0
const CATCH: = 40.0
const RETURN: = 0.46
const WINDUP: = 1.68
const Art: = preload("res://dream_light_art.gd")
var art: = Art.new()



var preview_mark: Dictionary = {}
var preview_pose: = -1
var preview_player: = Vector2.INF
var preview_double: = Vector2.INF
var guarding: = false
var suggested: = Vector2.INF

func due(g, boss: Dictionary) -> bool:
	var f: = 1 + posmod(g.tower_floor() - 1, 180)
	if f < 93 or f > 117 or g.boss_phase < 1: return false
	if boss.get("light_phase", 0) == g.boss_phase and boss.get("light_rest", false):
		boss.light_rest = false
		return false
	return true

func live(g) -> bool:
	return not g.seal_locked and not g.boss_counter_regions.is_empty() and g.boss_counter_regions[0].has("prism")



func pose(k: int, lane: int, t: float) -> PackedVector2Array:
	var sign_y: = 1.0 if lane % 2 == 0 else -1.0
	var u: = 2 * t - 1
	match k:
		BOAR:

			return [Vector2(-256, 0), Vector2(-155, 66), Vector2(-89, 0),
				Vector2(-88 + 338 * t * t, 0)]
		CAT:
			var lamp: = Vector2(-224, 0)
			return [lamp, lamp + Vector2(494, 0).rotated(u * 0.58)]
		STAG:
			var bow: = PackedVector2Array()
			for j in 9:
				var v: = j / 4.0 - 1
				bow.append(Vector2(v * 251, sign_y * (124 * v * v + u * 124)))
			return bow
		PENGUIN:
			var y: float = 137 * cos(t * TAU * 1.5)
			return [Vector2(-236, y - 72), Vector2(-129, y), Vector2(129, y), Vector2(236, y + 72)]
		DRAGON:
			var coil: = PackedVector2Array()
			for j in 13:
				var r: = 1.0 - j / 12.0
				coil.append(Vector2.from_angle(PI + 2.9 * (1 - r) + t * 3.45) * 235 * r + Vector2(u * 117, 0))
			return coil
		MAPLE:
			var x: = 184 * u * sign_y
			return [Vector2(x + 51, -202 * sign_y), Vector2(x - 34, -87 * sign_y),
				Vector2(x + 34, 87 * sign_y), Vector2(x - 51, 202 * sign_y)]
		FOX:
			var y: = sin(u * PI * 0.75) * sign_y * 112
			var fire: = PackedVector2Array()
			for j in 13:
				var x: = j / 6.0 - 1
				fire.append(Vector2(x * 259, y + sin(x * PI) * sign_y * 86).rotated(0.45 * sign_y))
			return fire
		BLOOM:
			var angle: = lane * TAU / 3
			var edge: = Vector2(-215, 0)
			return [edge.rotated(angle), (edge + Vector2(455, 0).rotated(0.23 * u)).rotated(angle)]
		ICE:
			var skew: = u * 127
			var path: = PackedVector2Array([Vector2(-247, -93), Vector2(-108, 103 + skew),
				Vector2(108, -103 + skew), Vector2(247, 93)])
			if lane == 1: path.reverse()
			for i in path.size(): path[i].y *= sign_y
			return path
	return []

func frame(m: Dictionary, t: float) -> int:
	return clampi(roundi(t / m.art_span * m.frames), 0, m.frames) * int(m.stride)

func age(m: Dictionary) -> float:
	return m.art_span - m.duration if m.active else - m.warning



func depth(points: PackedVector2Array, first: int, stride: int, p: Vector2, r: float) -> float:
	for i in range(first, first + stride - 1):
		var a: = points[i]
		var v: = points[i + 1] - a
		var t: = clampf((p - a).dot(v) / maxf(0.001, v.length_squared()), 0, 1)
		if p.distance_squared_to(a + t * v) <= r * r: return float(i - first) + t
	return INF


func contact(m: Dictionary, p: Vector2, q: Vector2, lo: float, hi: float) -> Dictionary:
	if hi < 0 or lo > m.art_span or lo > hi or m.has("result"): return {}
	var points: PackedVector2Array = m.rays
	var separated: = q.is_finite() and p.distance_squared_to(q) > CATCH * CATCH
	for first in range(frame(m, lo), frame(m, hi) + 1, m.stride):
		var mage: = depth(points, first, m.stride, p, RADIUS)
		var clone: = depth(points, first, m.stride, q, CATCH) if separated else INF
		if mage == INF and clone == INF: continue
		var time: = clampf(m.art_span * float(first) / (points.size() - m.stride), lo, hi)
		return {"time": time, "index": first, "blocked": clone < mage, "depth": clone}
	return {}

func hazard(g, m: Dictionary, p: Vector2, after: float, end: float) -> float:

	if g.swap_path.aiming and p == g.swap_path.target and p != g.player: return INF
	var clone: = Vector2.INF
	if g.double_active: clone = g.double_position if p == g.player else g.player
	var now: = age(m)
	var hit: = contact(m, p, clone, now + after, now + end)
	return INF if hit.is_empty() or hit.blocked else hit.time - now

func geometry(k: int, lane: int, span: float) -> Dictionary:
	var frames: = ceili(span * RATE)
	var points: = PackedVector2Array()
	for j in frames + 1:
		points.append_array(pose(k, lane, float(j) / frames))


	if lane > 0:
		match k:
			STAG: points = Transform2D(PI / 4, Vector2.ZERO) * points
			MAPLE: points = Transform2D(PI / 2, Vector2.ZERO) * points
			ICE: points = Transform2D(PI / 6, Vector2.ZERO) * points
	var stride: = points.size() / (frames + 1)

	var m: = {"rays": points, "frames": frames, "stride": stride, "art_span": span}
	var index: int = contact(m, Vector2.ZERO, Vector2.INF, 0, span).index
	var spot: = points[index]
	for i in range(index, index + stride - 1):
		var nearest: = Geometry2D.get_closest_point_to_segment(Vector2.ZERO, points[i], points[i + 1])
		if nearest.length() > 146: continue
		spot = nearest.move_toward(points[i], sqrt(maxf(0, 146 * 146 - nearest.length_squared())))
		break
	return {"rays": points, "frames": frames, "stride": stride, "spot": spot, "aim_index": index, "art_span": span}

func rotation(j: int) -> float:
	return ceilf(j * 0.5) * (1 if j % 2 else -1) * TAU / 24




func layout(g, boss: Dictionary, lanes: Array):
	var pivot: Vector2 = g.player
	var body: Rect2 = g.seal_view.silhouette(g, boss.p).grow(25)
	var props: Array = g.upper.badge.obstacles(g)
	var view: Vector2 = g.TOP_DOWN_ROOM_CENTER + Vector2(g.camera83, g.camera_y85)
	var best: = INF
	var angle: = 0
	var costs: Array = []
	for j in 24:
		var basis: = Transform2D(rotation(j), pivot)
		var score: = float(j) * 0.36
		var row: PackedFloat32Array = []
		for m in lanes:
			var spot: Vector2 = basis * m.spot
			var screen: Vector2 = g.TOP_DOWN_FRAME_CENTER + (spot - view) * g.TOP_DOWN_ZOOM
			var cost: = 0.0
			if not g.on_floor(spot, 16): cost += 10000
			if body.has_point(spot): cost += 600
			if body.has_point(basis * m.rays[0]): cost += 16
			if screen.y < 182 or screen.y > 528 or screen.x < 83 or screen.x > 1060: cost += 60
			for p: Vector2 in props:
				if spot.distance_squared_to(p - Vector2(0, 25)) < 71 * 71: cost += 12
			row.append(cost)
			score += cost
		costs.append(row)
		if score < best:
			angle = j
			best = score
		if best == 0: break
	var bases: Array[Transform2D] = []
	for m in lanes: bases.append(Transform2D(rotation(angle), pivot))
	for i in lanes.size():
		if costs[angle][i] < 600 and (i == 0 or bases[i - 1] == bases[i]): continue
		best = INF
		for j in costs.size():
			var basis: = Transform2D(rotation(j), pivot)
			var score: float = costs[j][i] + absf(wrapf(rotation(j) - rotation(angle), - PI, PI)) * 9
			var spot: Vector2 = basis * lanes[i].spot
			for k in lanes.size():
				if k != i and spot.distance_to(bases[k] * lanes[k].spot) < 90: score += 300
			if i > 0 and score < best:
				var prev: = basis.affine_inverse() * (bases[i - 1] * Vector2(lanes[i - 1].spot))
				if contact(lanes[i], Vector2.ZERO, prev, 0, lanes[i].art_span).blocked: score += 400
			if score < best:
				bases[i] = basis
				best = score
	for i in lanes.size():
		lanes[i].rays = bases[i] * lanes[i].rays
		lanes[i].spot = bases[i] * lanes[i].spot

func cast(g, boss: Dictionary):
	var first: int = g.biome_marks82.size()
	var k: = posmod(g.tower_floor() - 1, 180) / 3 - 30
	var count: int = [1, 1, 2, 1, 1, 2, 2, 3, 2][k]
	var span: float = [1.08, 1.42, 1.05, 1.94, 1.98, 1.16, 1.4, 1.01, 1.42][k]
	var lanes: Array = []
	for i in count: lanes.append(geometry(k, i, span))
	layout(g, boss, lanes)
	for i in count:
		var delay: = WINDUP + i * (0.89 if k == BLOOM else 1.12)
		var data: Dictionary = lanes[i]
		g.add_biome_mark82(data.rays[0], RADIUS, delay / g.BOSS_WINDUP_SCALE, span, Rect2(), 21 + g.boss_phase * 2)
		var m: Dictionary = g.biome_marks82.back()
		m.merge(data)
		m.merge({"major": true, "prism": k, "power": 0.03 / count})
	boss.light_phase = g.boss_phase
	boss.light_rest = true
	g.commit_moving_attack(boss, first, 6.6)

func next_light(g) -> Dictionary:
	if not live(g): return {}
	for m in g.boss_counter_regions:
		if not m.has("result") and m.duration > 0 and m.warning <= WINDUP + 0.01: return m
	return {}

func preview(g, m: Dictionary, q: Vector2):
	var t: = age(m)
	var index: = frame(m, t)
	if is_same(m, preview_mark) and preview_pose == index and g.player == preview_player and q == preview_double: return
	preview_mark = m
	preview_pose = index
	preview_player = g.player
	preview_double = q
	guarding = contact(m, g.player, q, t, m.art_span).get("blocked", false)
	suggested = Vector2.INF
	if guarding:
		suggested = q
	elif index <= m.aim_index and g.player.distance_squared_to(m.spot) <= g.swap_path.RANGE * g.swap_path.RANGE:


		if g.on_floor(m.spot, 13) and contact(m, g.player, m.spot, t, m.art_span).get("blocked", false):
			suggested = m.spot

func placement(g) -> Vector2:
	if not g.double_active or g.double_recharge > 0: return Vector2.INF
	var m: = next_light(g)
	if m.is_empty(): return Vector2.INF
	preview(g, m, g.double_position)
	return suggested

func offer(g) -> bool:
	var dest: = placement(g)
	return dest.is_finite() and dest != g.double_position

func show_place(g) -> bool:
	return g.options84.hints and not g.swap_path.aiming and offer(g)

func caption(g) -> String:
	var first: Dictionary = g.boss_counter_regions[0]
	for m in g.boss_counter_regions:
		if m.get("result", "") == "return" and m.duration > 0:
			return "Reflected!" if g.options84.english else "반사 성공"
	return ENGLISH[first.prism] if g.options84.english else NAMES[first.prism]

func advance(g, m: Dictionary, dt: float):
	if m.has("result"):
		m.duration -= dt
		var target: Dictionary = g.mirror.boss(g)
		if not target.is_empty(): m.finish = target.p - Vector2(0, 52)
		return
	var start: = age(m)
	var end: = start + dt
	m.warning = maxf(0, - end)
	if end < 0: return
	if not m.active:
		m.active = true
		if m.has("imprint"): g.star_loop.imprint.fire(g, m)
	var hit: = contact(m, g.player, g.double_position if g.double_active else Vector2.INF, start, end)
	m.duration = m.art_span - end
	if (m.duration <= 0 or not hit.is_empty()) and is_same(m, preview_mark): preview_mark = {}
	m.pos = m.rays[frame(m, end)]
	if hit.is_empty(): return
	if not hit.blocked:
		m.result = "hit"
		m.duration = 0
		g.boss_pattern_hit = true
		g.take_boss_hit(m.damage)
		g.burst(g.player, 40, Art.HOT)
		return
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty():
		m.duration = 0
		return
	m.result = "return"
	m.duration = RETURN
	m.damage = 0
	m.bounce = g.double_position
	m.finish = boss.p - Vector2(0, 52)
	m.contact_frame = hit.index
	m.contact_segment = floori(hit.depth)
	m.pos = m.rays[m.contact_frame]
	g.damage_with_leech(boss, boss.max * m.power, 0)
	boss.flash = 0.16
	g.double_recharge = minf(g.double_recharge, 0.16)
	g.spawn_motes81(m.bounce, Art.MINT, 6, false)
	g.sfx("snap")
