extends RefCounted


const INK_SPOTS: = [Vector2(-140, -72), Vector2(-116, 75), Vector2(0, -5), Vector2(111, -90), Vector2(140, 70)]
const BUBBLE_PERIOD: = 2.65
const EYE_PERIOD: = 2.9
const SAND_START: = 0.86
const SAND_END: = 2.45
const WEAVE_RADIUS: = 46.0
const STAR_RADIUS: = 130.0
const STAR_SLOP: = 47.0
const ORBIT_SPEED: = 0.6
const STEAL_TIME: = 0.41
const SPINDLE_RADIUS: = 53.0
var orbit: = 0.0
var escape: = Vector2.ZERO
var erased: = 0
var progress: = 0.0
var shuttle: = 0
var last_end: = Vector2.INF
var crossed: = false
var flight: = 0.0

func reset(c):
	progress = 0
	shuttle = 0
	last_end = Vector2.INF
	crossed = false
	flight = 0
	if c.count == 0:
		orbit = 0
		erased = 0
		match c.k:
			10: c.goal = INK_SPOTS.size()
			14: c.goal = 3
			15: c.goal = 1
			19: c.goal = 3 if c.turn > 0 else 5
	if c.k == 19: edge(c)

func edge(c):
	c.start = star(c, c.count)
	c.target = star(c, c.count + 1)
	c.direction = c.start.direction_to(c.target)

func label(c) -> String:
	match c.k:
		10: return "분신 줄로 먹물 닦기"
		11: return "접는 선에 맞춰 교대"
		12: return "촛불 옮기기"
		13: return "가로질러 한 획 더" if c.armed else "교대로 첫 획 긋기"
		14: return "줄로 진주 건지기"
		15: return "실을 좌우로 엮기"
		16: return "중앙과 같은 글자에 서서 교대"
		17: return "교대로 책갈피 훔치기" if sleeping(c) or c.passed else "눈이 감길 때까지"
		18:
			if not c.armed: return "모래시계 뒤집기"
			return "지금 다시 교대" if rewind(c) else "모래가 돌아올 때"
		19: return "교대로 별 잇기"
	return ""

func star(c, n: int) -> Vector2:
	var stride: = 1 if c.goal == 3 else 2
	return c.center + Vector2.from_angle(orbit - PI / 2 + TAU * posmod(n * stride, c.goal) / c.goal) * STAR_RADIUS

func stain(c, i: int) -> Vector2:
	var off: Vector2 = INK_SPOTS[i]
	return c.center + Vector2(off.x * c.turn, off.y)

func wipes(c, p: Vector2, q: Vector2, i: int) -> bool:
	return not (erased & (1 << i)) and p.distance_to(q) >= 83 and c.sky.near_line(p, q, stain(c, i), 42)

func reflection(c, p: Vector2) -> Vector2:
	return c.center + (p - c.center).reflect(c.direction)

func fold(c, p: Vector2, q: Vector2) -> bool:

	return p.distance_to(q) >= 126 and p.lerp(q, 0.5).distance_to(c.center) <= 62 and reflection(c, p).distance_to(q) <= 66

func wick(c) -> Vector2:
	return c.center + c.direction.rotated(sin(c.timer * 1.68) * 0.54) * 125

func lit(c, p: Vector2, q: Vector2) -> bool:
	return minf(p.distance_to(c.start), q.distance_to(c.start)) <= 60 and c.sky.near_line(p, q, wick(c), 52)

func net_axis(c) -> Vector2:
	var angle: float = [0.0, PI / 2, - PI / 4][c.count % 3] * c.turn
	return Vector2.from_angle(angle)

func stream(c, t: float) -> Vector2:
	var side: float = [-88, 65, 0][c.count % 3] * c.turn
	var axis: = net_axis(c)
	return c.center + axis * (side + sin(t * TAU) * 40) + axis.orthogonal() * (290 * t - 145)

func pearl(c) -> Vector2:
	return stream(c, clampf(c.timer / BUBBLE_PERIOD, 0, 1))

func stretched(c, p: Vector2, q: Vector2) -> bool:
	var axis: = net_axis(c)
	return absf((q - p).dot(axis)) >= 98 and absf(p.direction_to(q).dot(axis)) >= 0.78

func net(c, p: Vector2, q: Vector2) -> bool:
	if not stretched(c, p, q): return false
	var axis: = net_axis(c)
	var point: = pearl(c)
	var a: = (p - point).dot(axis)
	var b: = (q - point).dot(axis)
	return minf(a, b) <= -16 and maxf(a, b) >= 16 and c.sky.near_line(p, q, point, 39)



func peg(c, index: int) -> Vector2:
	return c.center + Vector2((110 if index % 2 == 0 else -110) * c.turn, 97)

func spooling(c, p: Vector2, q: Vector2) -> bool:
	return minf(p.distance_to(c.center), q.distance_to(c.center)) <= SPINDLE_RADIUS

func weave(g, c, p: Vector2, q: Vector2, dt: float) -> bool:
	if not spooling(c, p, q):
		last_end = Vector2.INF
		crossed = false
		return false
	var end: = p if p.distance_to(c.center) > q.distance_to(c.center) else q
	var middle: Vector2 = c.center + Vector2(0, 97)
	if last_end.distance_to(end) > dt * maxf(510, g.speed_mult * 245) + 15:
		crossed = false
	elif last_end != end and Geometry2D.get_closest_point_to_segment(middle, last_end, end).distance_to(middle) <= 39:
		crossed = true
	last_end = end
	var goal: = peg(c, shuttle)
	if end.distance_to(goal) > WEAVE_RADIUS or (shuttle > 0 and not crossed): return false
	g.burst(goal, 43, Color("fecc8b"))
	shuttle += 1
	crossed = false
	progress = shuttle / 3.0
	if shuttle < 3: g.sfx("chain")
	return shuttle == 3

func rune(c, i: int) -> Vector2:
	return c.center + c.direction.rotated(TAU * i / 3) * 136

func symbol(c, i: int) -> int:
	return posmod(i + c.count * c.turn + 1, 3)

const TYPE_RADIUS := 39.0

func sleeping(c) -> bool:
	return fposmod(c.timer, EYE_PERIOD) >= 1.02

func steal(c, p: Vector2, q: Vector2) -> bool:
	return minf(p.distance_to(c.start), q.distance_to(c.start)) <= 58 and maxf(p.distance_to(c.start), q.distance_to(c.start)) >= 185

func rewind(c) -> bool:
	return c.armed and c.timer >= SAND_START and c.timer <= SAND_END

func fits(g, c, p: Vector2, q: Vector2) -> bool:
	if c.passed: return false
	match c.k:
		11: return fold(c, p, q)
		13: return g.boss_link.spans(p, q, c.center, 44) and absf(p.direction_to(q).dot(c.stroke_axis())) > 0.87
		16: return g.pads.fits(p, q, c.center, rune(c, 0), TYPE_RADIUS, TYPE_RADIUS)
		17: return sleeping(c) and steal(c, p, q)
		18:
			if not g.boss_link.spans(p, q, c.center, 48): return false
			return not c.armed or (rewind(c) and absf(p.direction_to(q).dot(c.ink_axis)) >= 0.8)
		19: return c.sky.near_line(p, q, c.start, STAR_SLOP) and c.sky.near_line(p, q, c.target, STAR_SLOP)
	return false

func preview(g, c, p: Vector2, q: Vector2) -> bool:
	match c.k:
		10:
			for i in c.goal:
				if wipes(c, p, q, i): return true
			return false
		12: return lit(c, p, q) or q.distance_to(c.start) <= 60
		14: return net(c, p, q)
		15: return spooling(c, p, q)
		17: return steal(c, p, q)
		18: return g.boss_link.spans(p, q, c.center, 48) and ( not c.armed or absf(p.direction_to(q).dot(c.ink_axis)) >= 0.8)
	return fits(g, c, p, q)

func swapped(g, c, origin: Vector2):
	if c.k in [13, 18] and not c.armed:
		c.ink_axis = origin.direction_to(g.player)
		c.armed = true
		c.timer = 0
		progress = 0.5
		g.sfx("snap")
		return
	c.passed = true
	if c.k == 11: flight = 0.48
	if c.k == 17:
		escape = origin if origin.distance_to(c.start) > g.player.distance_to(c.start) else g.player
		flight = STEAL_TIME
	if c.k == 19:
		flight = 0.26 if c.count + 1 < c.goal else 0.62
		g.burst(c.start, 35, Color("fff1a5"))

func wash(g, c, p: Vector2, q: Vector2) -> bool:
	var before: int = c.count
	for i in c.goal:
		if not wipes(c, p, q, i): continue
		erased |= 1 << i
		c.count += 1
		g.burst(stain(c, i), 35, Color("9de5ff"))
	if c.count > before:
		g.sfx("ward" if c.count == c.goal else "chain")
	return c.count == c.goal

func tick(g, c, e, dt: float) -> bool:
	var p: Vector2 = g.player
	var q: Vector2 = g.double_position
	if c.passed:
		flight = maxf(0, flight - dt)
		if flight > 0: return false
		return c.score(g, e, reward(c))


	if c.k == 19 and c.turn < 0:
		orbit = fposmod(orbit + dt * ORBIT_SPEED, TAU)
		edge(c)
	if c.armed and c.k in [13, 18]: g.double_recharge = minf(g.double_recharge, 0.42)
	var done: = false
	match c.k:
		10: return wash(g, c, p, q)
		12:
			progress = clampf(progress + dt * (1.48 if lit(c, p, q) else -0.46), 0, 1)
			done = progress >= 1
		14:
			done = net(c, p, q)
			if not done and c.timer >= BUBBLE_PERIOD:
				g.seal_pressure.miss(g)
				c.timer = 0
		15: done = weave(g, c, p, q, dt)
		18:
			if c.armed and c.timer > SAND_END:
				g.seal_pressure.miss(g)
				c.armed = false
				progress = 0
				c.timer = 0
				g.double_recharge = minf(g.double_recharge, 0.35)
	if not done: return false
	return c.score(g, e, reward(c))

func reward(c) -> Vector2:
	match c.k:
		12: return wick(c)
		14: return pearl(c)
		16: return rune(c, 0)
		17: return escape
		19: return c.target
	return c.center

func goals(c) -> Array:
	match c.k:
		10:
			var dots: = []
			for i in c.goal:
				if not (erased & (1 << i)): dots.append(stain(c, i))
			return dots
		11: return [c.center]
		12: return [c.start, wick(c)]
		13: return [c.center - c.stroke_axis() * 139, c.center + c.stroke_axis() * 139]
		14: return [pearl(c)]
		15: return [c.center, peg(c, shuttle)]
		18: return [c.center]
		16: return [c.center, rune(c, 0)]
		17: return [c.start]
		19: return [c.start, c.target]
	return []

func anchors(c) -> Array:
	if c.passed: return []
	match c.k:
		12, 17: return [c.start]
		15: return [c.center]
		16: return [c.center, rune(c, 0)]
		19: return [c.start, c.target]
	return []

func radius(c) -> float:
	match c.k:
		12: return 60
		15: return SPINDLE_RADIUS
		16: return TYPE_RADIUS
		17: return 58
		19: return STAR_SLOP
	return 0

func destination(g, c) -> Vector2:
	var points: = anchors(c)
	if points.is_empty(): return Vector2.INF
	if points.size() == 1: return points[0]
	if c.k == 16:
		if g.player.distance_to(points[1]) <= TYPE_RADIUS: return points[0]
		if g.player.distance_to(points[0]) <= TYPE_RADIUS: return points[1]
		if g.double_position.distance_to(points[0]) <= TYPE_RADIUS: return points[0]
		return points[1]
	if g.player.distance_to(c.start) <= STAR_SLOP: return c.target
	if g.player.distance_to(c.target) <= STAR_SLOP: return c.start
	if g.double_active and g.double_position.distance_to(c.target) <= STAR_SLOP: return c.target
	return c.start
