extends RefCounted



const INK: = Color("20192e")
const GOLD: = Color("ffdb88")
const SKY: = Color("95e9ff")
const MINT: = Color("93ffcb")
const LILAC: = Color("d6b6ff")
const HOT: = Color("ff807d")
const ROLL: = 232.0
const FLIGHT: = 0.52
const WALK: = 146.0
const NET: = 43.0
const ECHO_NET: = NET + 16.0
const MIN_SPAN: = 95.0
const CATCH_TIME: = 0.46
const FIREFLY: = [
	"..b.....b..",
	"...b...b...",
	"ww..ddd..ww",
	"bwbdaaadbwb",
	".bbgdgdgbb.",
	"...ggwgg...",
	"...awwwa...",
	"....ggg....",
	".....a....."]
const BALL: = [
	".....bbbb.....",
	"...bbwwwwbb...",
	"..bwwwwwwwwb..",
	".bwwwwwwwwwwb.",
	".bwwbbwwbbwwb.",
	"bwwwddwwddwwbb",
	"bwwwddwwddwwbb",
	"bwwrrwaawrrwbb",
	"bwwwwwwwwwwbbb",
	".bwwwwwwwwbbb.",
	".bbwwwwwbbbbt.",
	"..tbbbbbbbbt..",
	"...ttbbbbtt...",
	".....tttt....."]
const EYE: = [
	".....rrrrr.....",
	"...rrwwwwwrr...",
	"..rwwaagaawwr..",
	".rwwagdddgawwr.",
	"rwwwagdwddawwwr",
	".rwwagdddgawwr.",
	"..rwwaagaawwr..",
	"...rrwwwwwrr...",
	".....rrrrr....."]
const SLEEP: = [
	".....l.....",
	"..wllllll..",
	".ll.....ll.",
	".lv.....vl.",
	"ll.l...l.ll",
	"lv..lll..vl",
	".v...l...v.",
	"..vvvvvvv.."]
var hub: = Vector2.ZERO
var last: = Vector2.ZERO
var amount: = 0.0
var pace: = 1.0
var flight: = 0.0
var thrown: = Vector2.ZERO
var hiding: = false
var alarm: = false
var awake_at: = Vector2.ZERO
var caught: Array[bool] = []
var catches: Array[Dictionary] = []

func begin(g, c, e):
	last = g.player
	catches.clear()
	amount = 0
	flight = 0
	hiding = false
	alarm = false
	pace = 1.0 + 0.1 * int(c.hard) + 0.06 * (g.boss_phase - 1)
	c.goal = (4 if c.id == 1 else 2) + int(c.hard)
	var trial = g.sovereign.trial
	hub = g.player
	if c.id == 1:
		for i in 140:
			if trial.clear_ground(g, hub): break
			hub = hub.move_toward(Vector2(640, 390), 24)
		hub = trial.clear_center(g, hub)
		caught.resize(c.goal + 1)
		caught.fill(false)
	c.start = hub
	c.target = hub
	trial.flank(g, e, hub)
	g.seal_view.reserve(g, e, g.seal_view.zone([hub], 232))

func fly(c, i: int, ago: = 0.0) -> Vector2:
	var a: = TAU * i / caught.size() - PI / 2
	var t: float = maxf(0, c.timer - ago) * pace
	var wind: float = c.turn * (0.42 * sin(t * 1.65 + i * 1.3) + 0.06 * t)
	return hub + Vector2.from_angle(a + wind) * (133 + 31 * sin(t * 2.2 + 2 * i))

func strung(p: Vector2, q: Vector2, bug: Vector2, r: float = NET) -> bool:
	if p.distance_to(q) < MIN_SPAN: return false
	return bug.distance_to(Geometry2D.get_closest_point_to_segment(bug, p, q)) <= r

func netting(c, p: Vector2, q: Vector2) -> bool:
	for i in caught.size():
		if not caught[i] and strung(p, q, fly(c, i)): return true
	return false

func collect(g, c, dt: float):
	for i in range(catches.size() - 1, -1, -1):
		catches[i].age += dt
		if catches[i].age >= CATCH_TIME: catches.remove_at(i)
	var before: int = c.count


	var ago: = minf(dt, 0.05)
	var memory: bool = c.trace.active(c)
	for i in caught.size():
		if caught[i]: continue
		var at: = fly(c, i)
		var previous: = fly(c, i, ago)
		var a: Vector2 = g.player
		var b: Vector2 = g.double_position
		if not g.double_active or not (strung(a, b, at) or strung(a, b, previous)):
			if not memory: continue
			a = c.trace.point
			b = c.trace.other
			if not (strung(a, b, at, ECHO_NET) or strung(a, b, previous, ECHO_NET)): continue
		catches.append({"from": at, "to": a.lerp(b, 0.5), "age": 0.0})
		caught[i] = true
		c.count += 1
		g.burst(at, 34, GOLD)
		g.add_spell_visual(at, 4, "link", 1, 0.32, hub - at)
		if c.count >= c.goal: break
	if c.count > before:
		g.sfx("chain")
		g.double_recharge = minf(g.double_recharge, 0.35)

func swap(g, c, origin: Vector2):
	match c.id:
		1:
			if origin.distance_to(g.player) >= MIN_SPAN:
				c.trace.remember(g, c, origin, g.player, 1.35, true)
		3:
			if flight <= 0 and amount >= ROLL:
				thrown = ball_pos(origin)
				flight = FLIGHT
				c.trace.remember(g, c, origin, g.player, 0.68, true)
		4:

			c.trace.remember(g, c, origin, g.player, 1.15)
	last = g.player

func ball_pos(p: Vector2) -> Vector2:
	return p + Vector2(0, 19 + amount / ROLL * 15)

func snow(g, c, e, step: float, dt: float):
	if flight > 0:
		flight = maxf(0, flight - dt)
		if flight > 0: return
		c.count += 1
		amount = 0
		e.flash = 0.14
		g.burst(e.p - Vector2(0, 55), 70, SKY)
		g.sfx("ward")
	elif amount < ROLL:
		amount = minf(ROLL, amount + step)
		if amount >= ROLL:
			g.double_recharge = minf(g.double_recharge, 0.15)
			g.sfx("snap")

func sleep_time(c) -> float:
	return (1.76 - 0.12 * c.count) / pace

func warning(c) -> bool:
	return not hiding and c.timer >= sleep_time(c) - 0.51

func dragon(g, c, step: float, dt: float):
	if not hiding:
		amount = minf(WALK, amount + step)
		if c.timer - dt < sleep_time(c) - 0.51 and warning(c): g.sfx("warning")
		if c.timer < sleep_time(c): return
		awake_at = g.player
		hiding = true
		c.timer = 0
		return
	if c.trace.active(c):
		awake_at = g.player
	elif g.player.distance_to(awake_at) > 37:
		alarm = true
	if c.timer < 0.82: return
	if alarm:
		g.seal_pressure.miss(g)
		g.burst(g.player, 38, HOT)
	elif amount >= WALK:
		c.count += 1
		g.sfx("chain")
		g.burst(g.player, 41, MINT)
	c.timer = 0
	amount = 0
	alarm = false
	hiding = false

func tick(g, c, e, dt: float) -> bool:
	var step: = last.distance_to(g.player)
	if step > dt * maxf(430, 245 * g.speed_mult) + 2: step = 0
	step = minf(step, 430 * dt)
	last = g.player
	match c.id:
		1: collect(g, c, dt)
		3: snow(g, c, e, step, dt)
		4: dragon(g, c, step, dt)
	return c.count >= c.goal

func caption(c) -> String:
	match c.id:
		1: return "줄로 반딧불 모으기"
		3: return "눈덩이 굴리기" if amount < ROLL else "교대로 눈덩이 던지기"
		4:
			if alarm: return "들켰다"
			if hiding: return "살금살금" if c.trace.active(c) else "쉿, 멈춰요"
			if warning(c): return "곧 눈을 떠요"
			return "잠들면 걷기"
	return ""

func partial(c) -> float:
	if c.id == 3: return amount / ROLL * 0.9
	if c.id == 4 and not alarm: return amount / WALK * 0.85
	return 0


func draw_band(d, a: Vector2, b: Vector2, r: float, tint: Color, strength: float):
	var wing: = a.direction_to(b).orthogonal() * r
	var shade: = Color(tint, 0.13 * strength)
	var edge: = Color(tint, 0.65 * strength)
	d.draw_line(a, b, shade, 2 * r)
	for side in [-1, 1]:
		d.draw_dashed_line(a + wing * side, b + wing * side, edge, 2, 8)
		var point: = a if side < 0 else b
		var cap: = PackedVector2Array()
		for j in 17:
			cap.append(point + wing.rotated(side * PI * j / 16.0))
		d.draw_colored_polygon(cap, shade)
		for j in range(0, 16, 2): d.draw_line(cap[j], cap[j + 1], edge, 2)

func draw_net(g, c):
	var d = g.draw_target
	var q: Vector2 = g.swap_path.seal_target(g)
	var p: Vector2 = g.player
	var live: = netting(c, p, q)
	var color: = MINT if live else SKY
	var memory: bool = c.trace.active(c)
	if memory:

		var a: Vector2 = c.trace.point
		var b: Vector2 = c.trace.other
		draw_band(d, a, b, ECHO_NET, LILAC, minf(1.0, c.trace.remaining * 4))
	if p.distance_to(q) >= MIN_SPAN:
		draw_band(d, p, q, NET, color, 1.0)
		g.seal_art.thread(g, p, q, color)
	else:
		var axis: = p.direction_to(q) if p != q else Vector2.RIGHT
		for side in [-1, 1]:
			g.sovereign.trial.arrow(d, p.lerp(q, 0.5) + axis * 76 * side, axis * side, GOLD)
	for i in caught.size():
		if caught[i]: continue
		var pos: = fly(c, i)
		var predicted: = strung(p, q, pos) or (memory and strung(c.trace.point, c.trace.other, pos, ECHO_NET))
		var tint: = MINT if predicted else GOLD
		g.seal_art.glow(g, pos, tint, 61 + 7 * sin(g.anim_time * 6 + i))
		for j in 3:
			var tail: = fly(c, i, 0.08 * (j + 1))
			d.draw_rect(Rect2(tail - Vector2(2, 2), Vector2.ONE * (5 - j)), Color(tint, 0.85 - 0.2 * j))
		g.seal_art.tile(d, "forest_firefly", FIREFLY, pos, 4.3 + 0.3 * sin(g.anim_time * 12 + i))
		if predicted: g.MoonUI.glint(g, pos - Vector2(0, 27), 11, MINT)
	for hit in catches:
		var t: float = hit.age / CATCH_TIME
		var pos: Vector2 = hit.from.lerp(hit.to, smoothstep(0, 0.85, t)) + Vector2.UP * 32 * sin(t * PI)
		var opacity: = 1.0 - smoothstep(0.6, 1, t)
		g.seal_art.tile(d, "forest_firefly", FIREFLY, pos, 4.2 - 2.5 * t, Color(MINT, opacity))
		g.MoonUI.glint(g, pos, 7 + 8 * t, Color(MINT, opacity))

func draw_snow(g, c, e):
	var d = g.draw_target
	var p: = ball_pos(g.player)
	var size: = amount / ROLL
	if flight > 0:
		var u: = 1 - flight / FLIGHT
		p = thrown.lerp(e.p - Vector2(0, 55), u) - Vector2(0, 119 * sin(u * PI))
		for i in 5:
			var f: = maxf(0, u - 0.04 * (i + 1))
			var at: = thrown.lerp(e.p - Vector2(0, 55), f) - Vector2(0, 119 * sin(f * PI))
			d.draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), SKY)
	else:
		d.draw_circle(p + Vector2(0, 13 + 20 * size), 14 + 19 * size, Color(INK, 0.48))
		if amount >= ROLL:
			g.seal_art.swap_signal(g, g.player + Vector2(0, -92))
			g.seal_art.glow(g, p, MINT, 80)
		else:
			g.seal_art.progress(d, p + Vector2(0, 56), size, SKY)
		for i in 6:
			var at: = p + Vector2.from_angle(i * TAU / 6 + amount / 31) * (18 + 26 * size)
			d.draw_rect(Rect2(at, Vector2(5, 5)), Color.WHITE)
	g.seal_art.tile(d, "rolling_snow", BALL, p, 2.0 + 3.5 * size)

func draw_dragon(g, c, e):
	var d = g.draw_target
	var p: Vector2 = g.player - Vector2(0, 91)
	var ghost: bool = c.trace.active(c)
	var color: = HOT if alarm else MINT if ghost else GOLD if warning(c) else HOT if hiding else LILAC
	if hiding or warning(c):
		var spot: Vector2 = c.trace.point if ghost else awake_at if hiding else g.player
		var from: Vector2 = e.p - Vector2(0, 54)
		var wing: = from.direction_to(spot).orthogonal() * 54
		if not wing.is_zero_approx():
			d.draw_colored_polygon(PackedVector2Array([from, spot + wing, spot - wing]), Color(color, 0.22))
		d.draw_dashed_line(from, spot, color, 3, 10)
		g.seal_art.tile(d, "dragon_watch", EYE, p, 4.5 if hiding else 3.6)
	else:
		g.seal_art.tile(d, "dragon_nap", SLEEP, p, 4)
		for i in 3:
			var pos: Vector2 = e.p + Vector2(60 + i * 16, -97 - i * 22 + 4 * sin(4 * g.anim_time + i))
			d.draw_polyline(PackedVector2Array([pos, pos + Vector2(14, 0), pos + Vector2(0, 12), pos + Vector2(14, 12)]), LILAC, 4)
	g.seal_art.progress(d, p + Vector2(0, 29), c.timer / 0.82 if hiding else c.timer / sleep_time(c), color)
	if amount >= WALK and not alarm: g.seal_art.check(d, p + Vector2(39, 0), MINT)

func draw(g, c, e):
	match c.id:
		1: draw_net(g, c)
		3: draw_snow(g, c, e)
		4: draw_dragon(g, c, e)
