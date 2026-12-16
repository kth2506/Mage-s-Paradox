extends RefCounted



enum {INK, FOLD, WICK, QUILL, BUBBLE, WEB, PRESS, EYE, SAND}
const NAMES: = ["물결치는 먹물", "접히는 책장", "타는 심지", "까마귀의 두 획", "솟는 물거품", "실잣기", "활자 찍기", "눈 깜빡임", "거꾸로 흐르는 모래"]
const ENGLISH: = ["Ink Wash", "Folding Pages", "Burning Wick", "Crossed Quills", "Bubble Lift", "Spinning Web", "Printing Press", "Blink", "Reversing Sands"]
const HZ: = 60
const GAP: = 85.0
const WIDTH: = 16.0
const Art: = preload("res://archive_stroke_art.gd")
var art: = Art.new()

func due(g, boss: Dictionary) -> bool:
	if g.boss_phase < 1 or g.upper.k < 10 or g.upper.k > 18: return false
	if boss.get("stroke_phase", 0) == g.boss_phase and boss.get("normal_next", false):
		boss.normal_next = false
		return false
	return true

func live(g) -> bool:
	return not g.seal_locked and not g.boss_counter_regions.is_empty() and g.boss_counter_regions[0].has("stroke")



func layout(g, boss: Dictionary, kind: int, count: int, late: bool) -> Transform2D:
	var p: Vector2 = g.player
	var mirror: = Vector2(1 if boss.p.x >= p.x else -1, -1 if boss.get("stroke_turn", false) else 1)
	boss.stroke_turn = mirror.y > 0
	var view: Vector2 = g.TOP_DOWN_ROOM_CENTER + Vector2(g.camera83, g.camera_y85)
	var body: Rect2 = g.seal_view.silhouette(g, boss.p).grow(24)
	var props: Array = g.upper.badge.obstacles(g)
	var best: = INF
	var chosen: = Transform2D.IDENTITY
	for i: int in [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6]:
		var basis: = Transform2D(i * PI / 6, Vector2.ZERO).scaled_local(mirror)
		var cost: = absf(i) * 1.4
		var available: = false
		for lane in count:
			var pair: = pose(kind, lane, 0, late)
			var a: = p + basis * pair[0]
			var b: = p + basis * pair[1]
			for tip: Vector2 in [a, b]:
				var screen: Vector2 = g.TOP_DOWN_FRAME_CENTER + (tip - view) * g.TOP_DOWN_ZOOM
				if screen.y < 146 or screen.y > 601 or screen.x < 48 or screen.x > 1190: cost += 20
				if body.has_point(tip): cost += 18
			var ready: = false
			for u: float in [0.5, 0.25, 0.75, 0.12, 0.88]:
				var knot: = a.lerp(b, u)
				if body.has_point(knot): cost += 4
				for prop: Vector2 in props:
					if knot.distance_squared_to(prop - Vector2(0, 25)) < 50 * 50: cost += 2
				var landing: = knot + p.direction_to(knot) * 54
				if p.distance_to(landing) <= g.swap_path.RANGE and g.on_floor(landing, 13):
					ready = true
					available = true
			if not ready: cost += 38
		if not available: cost += 500
		if cost < best:
			best = cost
			chosen = basis
		if best == 0: break
	return chosen

func cast(g, boss: Dictionary):
	var first: int = g.biome_marks82.size()
	var kind: int = g.upper.k - 10
	var late: bool = g.boss_phase > 1
	var count: int = [1, 2, 3, 2, 2, 1, 2, 2, 1][kind]
	if late and kind in [WEB, PRESS]: count += 1
	var basis: = layout(g, boss, kind, count, late)
	for lane in count:
		var delay: = 1.52
		var span: = 1.85
		match kind:
			INK: span = 2.15
			FOLD: delay += lane * 0.25
			WICK:
				delay += lane * 0.56
				span = 1.18
			QUILL:
				delay += lane * 0.84
				span = 1.1
			BUBBLE: span = 2.24
			WEB:
				delay += lane * 0.44
				span = 2.46
			PRESS:
				delay += lane * 0.64
				span = 1.26
			EYE: span = 2.65 if late else 1.68
			SAND: span = 3.14 if late else 2.78
		var ends: = PackedVector2Array()
		var frames: = ceili(HZ * span)
		for j in frames + 1:
			var pair: = pose(kind, lane, float(j) / frames, late)
			ends.append(g.player + basis * pair[0])
			ends.append(g.player + basis * pair[1])
		g.add_biome_mark82(ends[0].lerp(ends[1], 0.5), WIDTH, delay / g.BOSS_WINDUP_SCALE, span, Rect2(), 20 + g.boss_phase * 2)
		var mark: Dictionary = g.biome_marks82.back()
		mark.merge({"major": true, "stroke": kind, "ends": ends, "slit": -1.0, "tell": delay, "lane": lane})
	boss.stroke_phase = g.boss_phase
	boss.normal_next = true
	g.commit_moving_attack(boss, first, 6.3 if late else 7.0)

func bar(center: Vector2, half: Vector2) -> PackedVector2Array:
	return PackedVector2Array([center - half, center + half])


func pose(kind: int, lane: int, t: float, late: bool) -> PackedVector2Array:
	var side: = 1.0 if lane % 2 == 0 else -1.0
	match kind:
		INK:
			return bar(Vector2(418 * t - 209, 82 * sin(t * TAU)), Vector2.DOWN.rotated(0.59 * sin(t * TAU)) * 227)
		FOLD:
			var spine: = Vector2(0, side * 209)
			return [spine, spine + Vector2(0, - side * 292).rotated(side * lerpf(-1.07, 1.07, t))]
		WICK:
			return bar(Vector2((lane - 1) * 141, side * (t * 394 - 197)), Vector2(98, 0))
		QUILL:
			var tilt: = 0.55 + lane * PI / 2
			return bar(Vector2(445 * t - 222, 0).rotated(tilt), Vector2(0, 187).rotated(tilt))
		BUBBLE:
			var hole: = 109 * sin(PI * t)
			return bar(Vector2(hole + side * 189, 211 - 422 * t), Vector2(127, 0))
		WEB:
			var arm: = Vector2.from_angle(lerpf(-1.17, 3.94, t) + lane * PI / 2)
			return bar(Vector2(-102, 0), arm * 221)
		PRESS:
			var offset: float = [-85, 85, 0][lane]
			var down: = smoothstep(0.1, 0.5, t) - smoothstep(0.72, 1, t)
			if lane == 2: return bar(Vector2(lerpf(-238, 22, down), 0), Vector2(0, 181))
			return bar(Vector2(offset, side * lerpf(-198, 24, down)), Vector2(116, 0))
		EYE:
			var blink: = cos(t * PI * (2 if late else 1))
			return bar(Vector2(0, 153 * side * blink), Vector2(201, 52 * side * blink))
		SAND:
			var u: = smoothstep(0, 0.43, t) - smoothstep(0.57, 1, t)
			var tilt: = lerpf(-0.73, 0.73, u)
			return bar(Vector2(408 * u - 204, 0), Vector2(0, lerpf(132, 221, absf(2 * u - 1) if late else 1.0)).rotated(tilt))
	return []

func age(m: Dictionary) -> float:
	return m.art_span - m.duration if m.active else - m.warning

func frame(m: Dictionary, seconds: float) -> int:
	return clampi(roundi(seconds * (m.ends.size() / 2 - 1) / m.art_span), 0, m.ends.size() / 2 - 1) * 2



func crossing(m: Dictionary, p: Vector2, q: Vector2, after: = 0.0) -> float:
	if m.slit >= 0 or m.duration <= 0 or p.distance_squared_to(q) < 48 * 48: return -1
	var t: = age(m) + after
	if t >= m.art_span: return -1
	var j: = frame(m, t)
	var a: Vector2 = m.ends[j]
	var b: Vector2 = m.ends[j + 1]
	var delta: = b - a
	var normal: = delta.normalized().orthogonal()
	var start: float = (p - a).dot(normal)
	var finish: float = (q - a).dot(normal)
	if start * finish > 0 or absf(start - finish) < 16: return -1
	var at: = p.lerp(q, start / (start - finish))
	var along: float = (at - a).dot(delta) / delta.length_squared()
	return clampf(along, 0, 1) if along >= -0.02 and along <= 1.02 else -1.0

func can_cut(g, q: Vector2) -> bool:
	if not live(g) or not g.double_active: return false
	for m in g.boss_counter_regions:
		if crossing(m, g.player, q) >= 0: return true
	return false

func show_cut(g) -> bool:
	return g.options84.hints and g.double_recharge <= 0 and not g.swap_path.danger and not g.swap_path.aiming and can_cut(g, g.double_position)



func prepare(g):
	if not can_cut(g, g.double_position): return
	var first: Dictionary = g.boss_counter_regions[0]
	if first.get("prepared", false): return
	first.prepared = true
	g.double_recharge = 0.0

func swap(g, origin: Vector2):
	if not live(g): return
	var cut: = false
	for m in g.boss_counter_regions:
		var slit: = crossing(m, origin, g.player)
		if slit < 0: continue
		m.slit = slit
		m.flash = 0.34
		var j: = frame(m, age(m))
		var point: Vector2 = m.ends[j].lerp(m.ends[j + 1], slit)
		g.spawn_motes81(point, Art.MINT, 7, false)
		cut = true
	if cut:
		g.sfx("snap")
		g.double_recharge = minf(g.double_recharge, 0.48)
		g.tower_echo.cooldown_factor = maxf(0.01, g.double_recharge / g.SWAP_COOLDOWN)


func touches(p: Vector2, a: Vector2, b: Vector2, slit: float) -> bool:
	var delta: = b - a
	var length: = delta.length()
	var dir: = delta / length
	var along: float = (p - a).dot(dir)
	var across: float = (p - a).cross(dir)
	if absf(across) > WIDTH: return false
	var dx: = absf(along - clampf(along, 0, length))
	if slit >= 0:
		var low: = slit * length - GAP
		var high: = slit * length + GAP
		dx = minf(absf(along - clampf(along, 0, low)) if low > 0 else INF, absf(along - clampf(along, high, length)) if high < length else INF)
	return dx * dx + across * across <= WIDTH * WIDTH



func contact(m: Dictionary, p: Vector2, lo: float, hi: float, slit: float) -> float:
	if hi < 0 or lo >= m.art_span or hi < lo: return INF
	var ends: PackedVector2Array = m.ends
	for j in range(frame(m, lo), frame(m, hi) + 1, 2):
		if touches(p, ends[j], ends[j + 1], slit):
			return maxf(lo, m.art_span * float(j) / (ends.size() - 2))
	return INF

func hazard(g, m: Dictionary, point: Vector2, after: float, end: float) -> float:
	if m.duration <= 0: return INF
	var now: = age(m)
	var slit: float = m.slit
	if slit < 0 and g.double_active and point != g.player:
		slit = crossing(m, g.player, point, after)
	return contact(m, point, now + after, now + end, slit) - now

func advance(g, m: Dictionary, dt: float):
	var start: = age(m)
	var end: = start + dt
	m.warning = maxf(0, - end)
	if m.has("flash"): m.flash = maxf(0, m.flash - dt)
	if end < 0: return
	if not m.active:
		m.active = true
		if m.has("imprint"): g.star_loop.imprint.fire(g, m)
	m.duration = m.art_span - end
	var j: = frame(m, end)
	m.pos = m.ends[j].lerp(m.ends[j + 1], 0.5)
	if contact(m, g.player, start, end, m.slit) == INF: return
	m.duration = 0
	g.boss_pattern_hit = true
	g.take_boss_hit(m.damage)
	g.burst(g.player, 38, Art.HOT)
