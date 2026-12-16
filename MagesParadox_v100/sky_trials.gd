extends RefCounted


const PRESSURE_BAND: = 43.0
const POST_TIME: = 0.46
const CAPTIONS: = ["양을 울타리로 몰기", "금빛 날개 붙잡기", "편지 배달", "병아리 비 가리기", "초록 눈금 맞추기",
	"꽃가루 옮기기", "빛과 그림자 잇기", "번개 빼돌리기", "같은 빛으로 잇기", "교대로 밧줄 끊기"]
var progress: = 0.0
var flight: = 0.0
var sent_from: = Vector2.ZERO
var cut: = 0
var pending: = 0
var flash: = 0.0
var slashes: = PackedVector2Array()

func reset(c):
	progress = 0
	flight = 0
	flash = 0
	cut = 0
	pending = 0
	slashes.clear()
	if c.k == 0: c.start = c.center - c.direction * 76
	if c.k == 9: c.goal = 3 + int(c.turn < 0)

func label(c) -> String:
	match c.k:
		1: return "옆 날개도 붙잡기" if c.armed else CAPTIONS[1]
		2: return "교대로 우편함에 쏙" if c.armed else "편지 줍기"
		4: return "그대로" if progress > 0 else CAPTIONS[4]
		7: return "충전 중" if c.timer < 0.72 else "교대로 번개 빼돌리기"
	return CAPTIONS[c.k]

func sheep(c) -> Vector2:
	return c.start.lerp(c.target, progress)

func behind(c) -> Vector2:
	return sheep(c) - c.direction * 58

func near_line(p: Vector2, q: Vector2, at: Vector2, r: float) -> bool:
	if p == q: return at.distance_to(p) <= r
	return Geometry2D.get_closest_point_to_segment(at, p, q).distance_to(at) <= r

func herd(c, p: Vector2, q: Vector2) -> bool:
	return near_line(p, q, behind(c), 64)

func chick(c) -> Vector2:
	return c.center + Vector2([-86, 94, -8][c.count] * c.turn, [60, 24, 89][c.count])

func downpour(c) -> float:
	return 2.36 if c.turn > 0 else 2.04

func roof(c, p: Vector2, q: Vector2) -> bool:
	var bird: = chick(c)
	if absf(p.x - q.x) < 102 or minf(p.x, q.x) > bird.x - 14 or maxf(p.x, q.x) < bird.x + 14: return false
	var y: = lerpf(p.y, q.y, (bird.x - p.x) / (q.x - p.x))
	return y >= bird.y - 158 and y <= bird.y - 20

func pressure(c) -> float:
	return 120.0 if (c.count == 0) == (c.turn > 0) else 279.0

func gauge(c, p: Vector2, q: Vector2) -> bool:
	return absf(p.distance_to(q) - pressure(c)) <= PRESSURE_BAND

func prism(c, p: Vector2, q: Vector2) -> bool:
	if p.distance_to(q) < 112: return false

	return near_line(p, q, c.center, 50) and absf(p.direction_to(q).dot(c.direction)) >= 0.91

func ship(c, i: int) -> Vector2:
	var a: float = TAU * i / c.goal + c.turn * (c.timer * 0.39 - PI / 2)
	return c.center + Vector2.from_angle(a) * 155

func rope(c, i: int) -> Vector2:
	return ship(c, i).lerp(ship(c, i + 1), 0.5)

func cuts(c, p: Vector2, q: Vector2) -> int:
	if p.distance_to(q) < 82: return 0
	var result: = 0
	var n: = 0
	var axis: = p.direction_to(q) * 15
	for i in c.goal:
		if (cut | pending) & (1 << i): continue
		var a: = ship(c, i)
		var b: = ship(c, i + 1)

		if Geometry2D.segment_intersects_segment(p - axis, q + axis, a, b) != null or near_line(a, b, p, 13) or near_line(a, b, q, 13):
			result |= 1 << i
			n += 1


			if n == 2: break
	return result

func goals(c) -> Array:
	match c.k:
		0: return [sheep(c), c.target]
		1: return [c.start, c.target] if c.armed else [c.moving()]
		2: return [c.target] if c.armed else [c.start]
		3: return [chick(c)]
		4: return []
		5: return [c.moving()] if c.armed else [c.start]
		6: return [c.center, c.moving()]
		7: return [c.start]
		8: return [c.center, c.target]
		9:
			var result: = []
			for i in c.goal:
				if not (cut & (1 << i)): result.append(rope(c, i))
			return result
	return []

func fits(c, p: Vector2, q: Vector2) -> bool:
	match c.k:
		2:
			var collected: bool = c.armed or minf(p.distance_to(c.start), q.distance_to(c.start)) <= 55
			return collected and flight == 0 and p.distance_to(q) >= 90 and near_line(p, q, c.target, 57)
		7:
			return c.timer >= 0.72 and c.timer <= strike_time(c) and minf(p.distance_to(c.start), q.distance_to(c.start)) <= 58 and p.distance_to(q) >= 155
		9: return cuts(c, p, q) != 0
	return false

func strike_time(c) -> float:
	return 2.65 if c.turn > 0 else 2.22

func letter(c, p: Vector2, q: Vector2) -> Vector2:
	if not c.armed: return c.start
	return p.lerp(q, 0.5) + Vector2.UP * 48

func swapped(g, c, origin: Vector2):
	match c.k:
		2:
			sent_from = letter(c, origin, g.player)
			c.armed = true
			flight = POST_TIME
			g.sfx("snap")
		7:
			g.add_spell_visual(c.start, 2, "link", 1, 0.32, g.player - origin)
			c.passed = true
		9:

			pending = cuts(c, origin, g.player)
			slashes.clear()
			for i in c.goal:
				if pending & (1 << i):
					var a: = ship(c, i)
					var b: = ship(c, i + 1)
					var point = Geometry2D.segment_intersects_segment(origin, g.player, a, b)
					if point == null: point = Geometry2D.get_closest_points_between_segments(origin, g.player, a, b)[1]
					slashes.append(point)
			flash = 0.38

func fleet(g, c, dt: float) -> bool:
	flash = maxf(0, flash - dt)
	if pending == 0: return false
	for at in slashes:
		g.burst(at, 45, Color("fff49b"))
		c.count += 1
	cut |= pending
	pending = 0
	g.double_recharge = minf(g.double_recharge, 0.35)
	g.sfx("ward" if c.count >= c.goal else "chain")
	if c.count < c.goal: return false
	g.burst(c.center, 107, Color("9afff7"))
	return true

func hold(live: bool, seconds: float, dt: float) -> bool:
	progress = clampf(progress + dt * (1.0 if live else -0.6) / seconds, 0, 1)
	return progress >= 1

const VANE: = 54.0

func grips(c, p: Vector2, q: Vector2) -> bool:
	if not c.armed: return minf(p.distance_to(c.moving()), q.distance_to(c.moving())) <= VANE
	return (p.distance_to(c.start) <= VANE and q.distance_to(c.target) <= VANE) or (q.distance_to(c.start) <= VANE and p.distance_to(c.target) <= VANE)

func brake(g, c, p: Vector2, q: Vector2, dt: float) -> bool:
	if not c.armed:
		if not grips(c, p, q): return false
		c.start = c.moving()
		c.target = c.center + (c.start - c.center).rotated(c.turn * PI / 2)
		c.armed = true
		c.charge = 0
		progress = 0.45
		g.sfx("snap")
		return false
	if minf(p.distance_to(c.start), q.distance_to(c.start)) > VANE + 14:
		c.armed = false
		c.charge = 0
		progress = 0
		return false
	c.charge = clampf(c.charge + (dt if grips(c, p, q) else - dt), 0, 0.32)
	progress = 0.45 + 0.55 * c.charge / 0.32
	return c.charge >= 0.32

func tick(g, c, dt: float) -> bool:
	var p: Vector2 = g.player
	var q: Vector2 = g.double_position
	match c.k:
		0:
			if herd(c, p, q):
				progress = minf(1, progress + dt * 0.72)
			return progress >= 1
		1: return brake(g, c, p, q, dt)
		2:
			if flight > 0:
				flight = maxf(0, flight - dt)
				progress = 1.0 - flight / POST_TIME
				return flight == 0
			if not c.armed and g.pads.occupied(g, c.start, 55):
				c.armed = true
				g.sfx("snap")
		3:
			var period: = downpour(c)
			if c.timer > period - 0.52: hold(roof(c, p, q), 0.27, dt)
			if c.timer >= period:
				if progress >= 0.8: return true
				g.seal_pressure.miss(g)
				c.timer = 0
				progress = 0
		4: return hold(gauge(c, p, q), 0.66, dt)
		5:
			if not c.armed and g.pads.occupied(g, c.start, 55):
				c.armed = true
				g.sfx("snap")
			return c.armed and near_line(p, q, c.moving(), 56)
		6:
			var ok: = hold(g.pads.pair(g, c.center, c.moving(), c.SUN_RADIUS, c.SUN_RADIUS), c.hold_time(), dt)
			c.charge = progress * c.hold_time()
			return ok
		7:
			if c.passed: return true
			if c.timer > strike_time(c):
				g.burst(c.start, 49, Color("ffe9a7"))
				g.seal_pressure.miss(g)
				g.double_recharge = minf(g.double_recharge, 0.4)
				c.timer = 0
		8: return hold(prism(c, p, q), 0.51, dt)
	return false

func reward_point(c) -> Vector2:
	match c.k:
		0, 2, 8: return c.target
		3: return chick(c)
		5: return c.moving()
		7: return c.start
	return c.center
