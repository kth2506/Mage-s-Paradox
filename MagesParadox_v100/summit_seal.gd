extends RefCounted

# The first lock teaches the region's native seal. At 30% HP the ruler changes rules.
enum {FORGE, TIDE, CLOCK, MOON, FLEET, ARCHIVE, REWRITE}
const PAGES := [FLEET, CLOCK, TIDE, FORGE, REWRITE]
const GOALS := [2, 2, 2, 3, 3, 5]
# The second circuit tests how earlier rules fit together. A saved first-circuit
# trial keeps its original steps, even if it was started above floor 180.
const RETURN_ROUTES := [
	[FORGE, TIDE, REWRITE],
	[TIDE, FORGE, TIDE, REWRITE],
	[CLOCK, TIDE, FORGE, REWRITE],
	[MOON, MOON, MOON, CLOCK, REWRITE],
	[MOON, MOON, MOON, FLEET, FLEET, FLEET],
	[MOON, MOON, MOON, FLEET, FLEET, FLEET, CLOCK, TIDE, FORGE, REWRITE]
]
const INK := Color("19152f")
const GOLD := Color("ffda81")
const MINT := Color("80ffcd")
const BLUE := Color("82ddff")
const ROSE := Color("ff827e")
const LILAC := Color("d4acff")
const REACH := 48.0
const SHOW := 0.82
const PERIOD := 3.2
const ARC := 0.75
const HAMMER := 2.15
var kind := -1
var returning := false
var written_from := Vector2.ZERO
var written_to := Vector2.ZERO
var hub := Vector2.ZERO
var order := []
var elapsed := 0.0
var timer := 0.0
var charge := 0.0
var last := -1
var accepted := false
var retry := 0.0

func live(g) -> bool:
	return kind >= 0 and g.seal_locked

func rule(g) -> int:
	if returning: return RETURN_ROUTES[kind][mini(g.crown.count, g.crown.goal - 1)]
	return PAGES[mini(g.crown.count, PAGES.size() - 1)] if kind == ARCHIVE else kind

func begin(g, boss: Dictionary):
	kind = (g.tower_floor() / 30 - 1) % 6
	returning = g.tower_floor() > 180
	written_from = Vector2.ZERO
	written_to = Vector2.ZERO
	g.crown.count = 0
	g.crown.goal = RETURN_ROUTES[kind].size() if returning else GOALS[kind]
	g.crown.trace.clear()
	var field = g.sovereign.trial
	hub = g.player
	for i in 140:
		if field.clear_ground(g, hub): break
		hub = hub.move_toward(Vector2(640, 390), 24)
	hub = field.clear_center(g, hub)
	g.seal_view.reserve(g, boss, g.seal_view.zone([hub], 205))
	if g.crown == g.upper: g.upper.center = hub
	else: g.sovereign.swap_seen = true
	var first: int = g.rng.randi_range(0, 2)
	var step: int = g.rng.randi_range(1, 2)
	order = [first, (first + step) % 3, (first + 2 * step) % 3]
	reset_step()

func reset_step():
	elapsed = 0
	timer = 0
	charge = 0
	last = -1
	accepted = false
	retry = 0

func axis(g) -> Vector2:
	var angle: float = [0.0, PI * 0.5, PI, -PI * 0.5][g.crown.count % 4]
	return Vector2.from_angle(angle + PI * 0.5 * ((g.tower_floor() - 1) / 180))

func moon(i: int) -> Vector2:
	return hub + Vector2.from_angle(-PI / 2 + i * TAU / 3) * 132

func moon_id(step: int) -> int:
	return order[2 - step] if returning and kind != ARCHIVE else order[step]

func ship_id(g) -> int:
	var step: int = g.crown.count % 3
	return order[2 - step] if returning and kind == ARCHIVE else order[step]

func ship(g) -> Vector2:
	if returning: return moon(ship_id(g))
	return hub + Vector2.from_angle(ship_id(g) * TAU / 3 + 0.35 * sin(elapsed)) * 164

func clock_open() -> bool:
	return absf(fposmod(elapsed, PERIOD) - 2.1) <= ARC

func rotation() -> int:
	if not returning: return 0
	match kind:
		CLOCK: return 1
		MOON: return -1
		ARCHIVE: return [0, 1, -1][order.front()]
	return 0

func recalled(point: Vector2) -> Vector2:
	return hub + (point - hub).rotated(PI / 2 * rotation())

func blind_return(g) -> bool:
	return live(g) and returning and rule(g) == REWRITE

func opposite_pad(pos: Vector2) -> Vector2:
	var ray := hub.direction_to(pos)
	if ray.is_zero_approx(): return hub
	return hub - Vector2.from_angle(snappedf(ray.angle(), PI / 2)) * 116

func copy_goal(g) -> Vector2:
	match rule(g):
		REWRITE: return recalled(written_from)
		FORGE, CLOCK: return hub + axis(g) * 116
		TIDE: return hub - axis(g) * 82
		FLEET: return hub
	return Vector2.INF

func hero_goal(g) -> Vector2:
	match rule(g):
		REWRITE: return recalled(written_to)
		FORGE, CLOCK: return hub - axis(g) * 116
		TIDE: return hub + axis(g) * 84
		FLEET: return hub.lerp(ship(g), 0.68)
	return hub

func protected(g) -> bool:
	var v: Vector2 = g.player - copy_goal(g)
	return g.double_position.distance_to(copy_goal(g)) <= REACH and v.dot(axis(g)) >= 86 and absf(v.cross(axis(g))) <= 51 and g.player.distance_to(hub) < 178

func aimed(g) -> bool:
	var beam: Vector2 = g.player - hub
	return g.double_position.distance_to(hub) <= 40 and beam.length() >= 68 and beam.length() <= 190 and beam.normalized().dot(hub.direction_to(ship(g))) >= 0.95

func objective(g, cue) -> int:
	var mode := rule(g)
	cue.point = hub
	if mode == MOON: return cue.NONE
	if blind_return(g):
		cue.point = opposite_pad(g.player)
		if g.player.distance_to(hub) < 70: return cue.NONE
		return cue.SWAP if g.double_position.distance_to(cue.point) <= REACH else cue.PLACE
	if mode == FORGE and accepted: return cue.WAIT
	cue.point = copy_goal(g)
	var radius := 40.0 if mode == FLEET else REACH
	if g.double_position.distance_to(cue.point) > radius:
		return cue.CLOSER if g.player.distance_to(cue.point) > g.swap_path.RANGE else cue.PLACE
	cue.point = hero_goal(g)
	if mode == FLEET:
		if returning: return cue.NONE
		return cue.OK if aimed(g) else cue.STEP
	if mode == TIDE: return cue.OK if protected(g) else cue.STEP
	if g.player.distance_to(cue.point) > REACH: return cue.STEP
	if mode == REWRITE: return cue.SWAP
	if mode == FORGE: return cue.SWAP if timer > 0 else cue.WAIT
	return cue.SWAP if clock_open() else cue.WAIT

func swapped(g, origin: Vector2):
	if g.phase_guard > 0 or accepted or not g.double_active: return
	var mode := rule(g)
	if mode not in [FORGE, CLOCK, REWRITE]: return
	if origin.distance_to(hero_goal(g)) > REACH or g.player.distance_to(copy_goal(g)) > REACH:
		if blind_return(g):
			retry = 1.6
			g.sfx("warning")
		return
	if mode == REWRITE or (mode == FORGE and timer > 0) or (mode == CLOCK and clock_open()):
		accepted = true
		if returning and ((mode == FORGE and kind in [FORGE, TIDE]) or mode == CLOCK):
			# Record the two pads, not the player's sub-pixel offset on each pad.
			written_from = hero_goal(g)
			written_to = copy_goal(g)
		elif kind == ARCHIVE and mode == CLOCK:
			written_from = origin
			written_to = g.player
	elif mode == CLOCK:
		retry = 0.75
		g.sfx("warning")

func remember(g) -> bool:
	var on := -1
	for i in 3:
		if g.player.distance_to(moon(i)) <= 42: on = i
	if elapsed < SHOW * 3:
		last = on
		return false
	if on == last: return false
	last = on
	if on < 0: return false
	if on == moon_id(g.crown.count): return true
	# Replay the clue without taking away correctly remembered steps.
	elapsed = 0
	retry = 0.65
	g.sfx("warning")
	return false

func update(g, boss: Dictionary, dt: float) -> bool:
	if not g.double_active: return false
	elapsed += dt
	retry = maxf(0, retry - dt)
	var done := false
	var mode := rule(g)
	match mode:
		FORGE:
			if timer <= 0:
				if g.player.distance_to(hero_goal(g)) <= REACH and g.double_position.distance_to(copy_goal(g)) <= REACH:
					timer = HAMMER
					g.sfx("warning")
			else:
				timer = maxf(0, timer - dt)
				if timer <= 0:
					done = accepted and g.double_position.distance_to(hero_goal(g)) <= REACH and g.player.distance_to(hero_goal(g)) > 75
					g.burst(hero_goal(g), 75, GOLD)
					if not done:
						accepted = false
						retry = 0.6
						g.seal_pressure.miss(g)
		TIDE:
			if elapsed >= PERIOD:
				done = protected(g)
				if not done:
					elapsed = 0
					retry = 0.7
					g.seal_pressure.miss(g)
		CLOCK, REWRITE: done = accepted
		MOON: done = remember(g)
		FLEET:
			charge = minf(1, charge + dt / 0.55) if aimed(g) else 0.0
			done = charge >= 1
	if not done: return false
	var at: Vector2 = ship(g) if mode == FLEET else g.player
	g.add_spell_visual(at, g.crown.element(), "reflection", 1, 0.38, boss.p - at)
	g.burst(at, 58, MINT)
	g.crown.count += 1
	g.double_recharge = minf(g.double_recharge, 0.32)
	if g.crown.count >= g.crown.goal: return true
	g.sfx("chain")
	if mode != MOON or rule(g) != MOON: reset_step()
	return false

func caption(g) -> String:
	var en: bool = g.options84.english
	var msg := ""
	match rule(g):
		FORGE:
			msg = "Clone blue · Stand on gold" if en else "분신은 파랑 · 나는 금빛 발판"
			if timer > 0: msg = "Swap before impact!" if en else "망치가 떨어지기 전 교대!"
			if accepted: msg = "Leave clone on anvil" if en else "모루 위 분신 유지"
		TIDE: msg = "Hide behind your clone" if en else "파랑에 분신 · 뒤에 숨기"
		CLOCK:
			msg = "Blue clone · Gold mage" if en else "분신은 파랑 · 나는 금빛 발판"
			if g.player.distance_to(hero_goal(g)) <= REACH and g.double_position.distance_to(copy_goal(g)) <= REACH:
				msg = "Swap on green" if en else "바늘이 초록에 닿으면 교대"
			if clock_open(): msg = "Swap now!" if en else "지금 양쪽 발판에서 교대!"
		REWRITE:
			msg = "Reverse the recorded arrow" if en else "기록된 화살표와 반대로 교대"
			if rotation() == 1: msg = "Turn right 90° · Reverse" if en else "기록을 오른쪽 90° 돌려 역교대"
			if rotation() == -1: msg = "Turn left 90° · Reverse" if en else "기록을 왼쪽 90° 돌려 역교대"
		MOON:
			var reverse := returning and kind != ARCHIVE
			if elapsed < 3 * SHOW: msg = "Watch the moons" if en else "달이 빛나는 순서 기억"
			elif reverse: msg = "Walk in reverse order" if en else "달이 켜진 역순으로 밟기"
			else: msg = "Walk in order" if en else "기억한 순서로 밟기"
		FLEET:
			msg = "Clone at hub · Aim beam" if en else "중앙에 분신 · 빛으로 조준"
			if returning and g.double_position.distance_to(hub) <= 40:
				msg = "Aim in reverse walking order" if en else "밟았던 달의 역순으로 조준"
	if kind == ARCHIVE and rule(g) == CLOCK and accepted:
		msg = "Swap recorded" if en else "교대 기록 완료"
	if retry > 0 and rule(g) != REWRITE: msg = "Try again" if en else "다시 도전"
	return "%d/%d  %s" % [g.crown.count, g.crown.goal, msg]

func meter(g) -> float:
	return (g.crown.count + charge) / g.crown.goal

func hint(g) -> String:
	var en: bool = g.options84.english
	match rule(g):
		FORGE:
			if returning and kind in [FORGE, TIDE]:
				return "Remember the direction of your hammer swap" if en else "망치를 피한 교대 방향을 기억해 둬"
			return "Swap off the anvil and leave the clone behind" if en else "금빛 모루에 분신만 남도록 교대해"
		TIDE: return "Let the clone face the crest and stand in its wake" if en else "밀려오는 파도와 너 사이에 분신이 있어야 해"
		CLOCK:
			if returning or kind == ARCHIVE:
				return "Remember the gold-to-blue stroke for the last seal" if en else "금빛에서 파랑으로 그은 선이 마지막 봉인의 단서야"
			return "Hold both pads and wait for the green arc" if en else "두 발판에 한 명씩 서고 초록 구간을 기다려"
		MOON:
			if returning and kind != ARCHIVE:
				return "Start at the last moon and retrace the lights" if en else "마지막에 켜진 달부터 거꾸로 밟아"
			return "Follow the three flashes. A mistake replays them" if en else "세 달이 켜진 순서대로 걸어 봐. 틀리면 다시 보여 줄게"
		FLEET:
			if returning:
				return "Anchor your clone. Aim at the last moon you stepped on first" if en else "중앙에 분신을 두고 마지막에 밟은 달부터 배를 겨눠"
			return "Keep your clone at the hub and hold the beam on the ship" if en else "분신을 중심에 두고 배에 빛을 잠시 비춰"
		REWRITE:
			if returning:
				if retry > 0: return "Reverse the direction. Use the pad opposite you" if en else "출발점과 도착점을 확인해. 서로 마주 보는 두 발판이야"
				return "Stand at the new arrowhead. Place your clone opposite" if en else "회전을 마친 화살촉에 서서 맞은편에 분신을 놓아"
			return "Start where the clock swap ended" if en else "시계에서 교대가 끝났던 곳이 이번 출발점이야"
	return ""

func pad(g, p: Vector2, radius: float, color: Color, lit: bool):
	var d = g.draw_target
	var ink := MINT if lit else color
	d.draw_circle(p, radius, Color(INK, 0.75))
	d.draw_circle(p, radius - 6, Color(ink, 0.24 if lit else 0.09))
	d.draw_arc(p, radius, 0, TAU, 48, ink, 3)
	for i in 4:
		var v := Vector2.from_angle(i * PI / 2)
		d.draw_line(p + v * (radius - 7), p + v * (radius + 4), ink, 4)
	if lit: g.seal_art.check(d, p + Vector2.DOWN * (radius - 7), MINT)
	else: g.twin.star(d, p, 10, ink)

func draw_record(g):
	var d = g.draw_target
	for i in 4:
		var pos := hub + Vector2.from_angle(i * PI / 2) * 116
		var occupied: bool = g.double_position.distance_to(pos) <= REACH
		var standing: bool = g.player.distance_to(pos) <= REACH
		pad(g, pos, REACH, BLUE if occupied else GOLD if standing else LILAC, false)
	var ray := written_from.direction_to(written_to)
	var a := hub - ray * 60
	var b := hub + ray * 60
	var ink := ROSE if retry > 0 else GOLD
	d.draw_line(a, b, INK, 11)
	d.draw_line(a, b, Color(ink, 0.38), 6)
	g.seal_art.arrows(d, a, b, ink, fposmod(elapsed, 1))
	g.twin.star(d, a, 8, ink)
	# Show the original stroke and the operation, not the solved orientation.
	if rotation() != 0:
		var angle := ray.angle()
		var turn := rotation() * PI / 2
		d.draw_arc(hub, 56, angle, angle + turn, 18, BLUE, 3)
		var tip := hub + ray.rotated(turn) * 56
		var tangent := ray.rotated(turn).orthogonal() * rotation()
		d.draw_polyline(PackedVector2Array([tip - tangent * 9 + tangent.orthogonal() * 6, tip, tip - tangent * 9 - tangent.orthogonal() * 6]), BLUE, 4)

func draw_fleet(g, aligned: bool):
	var d = g.draw_target
	for i in 3:
		var at := moon(i)
		var used: bool = order.find(i) < g.crown.count - 3 if kind == FLEET else order.find(i) >= 6 - g.crown.count
		if used:
			g.seal_art.check(d, at, MINT)
			continue
		d.draw_dashed_line(hub, at, Color(LILAC, 0.65), 3, 10)
		g.seal_art.tile(d, "sky_ship", preload("res://sky_trial_art.gd").AIRSHIP, at, 3.0)
		if aligned and elapsed > 6 and i == ship_id(g):
			d.draw_arc(at, 41, 0, TAU, 36, GOLD, 3)
	if aligned:
		var end := hub + hub.direction_to(g.player) * 172
		d.draw_line(hub, end, Color(BLUE, 0.27), 18)
		d.draw_line(hub, end, MINT if aimed(g) else BLUE, 4)
	if charge > 0: g.seal_art.progress(d, ship(g) + Vector2.DOWN * 35, charge, MINT)

func floor_art(g):
	var d = g.draw_target
	var mode := rule(g)
	var p := hero_goal(g)
	var q := copy_goal(g)
	var v := axis(g)
	var wing := v.orthogonal()
	d.draw_circle(hub, 196, Color(INK, 0.46))
	for radius in [187, 195]: d.draw_arc(hub, radius, 0, TAU, 96, Color(LILAC, 0.52), 2)
	if mode == MOON:
		for i in 3:
			var at := moon(i)
			var lit: bool = elapsed < 3 * SHOW and order[floori(elapsed / SHOW)] == i and fposmod(elapsed, SHOW) < 0.68
			var visited := false
			for j in g.crown.count:
				if moon_id(j) == i: visited = true
			pad(g, at, 42, LILAC, visited)
			if lit:
				g.seal_art.glow(g, at, GOLD, 150)
				d.draw_arc(at, 51, 0, TAU, 40, GOLD, 6)
			d.draw_circle(at, 23, GOLD if lit else LILAC)
			if i != 1: d.draw_circle(at + Vector2((i - 1) * 6, -3), 20, INK)
		return
	if blind_return(g):
		draw_record(g)
		return
	var aligned: bool = g.double_position.distance_to(q) <= (40 if mode == FLEET else REACH)
	pad(g, q, 40 if mode == FLEET else REACH, BLUE, aligned)
	match mode:
		REWRITE:
			pad(g, p, REACH, GOLD, g.player.distance_to(p) <= REACH)
			d.draw_line(p, q, Color(LILAC, 0.26), 20)
			g.seal_art.arrows(d, p, q, MINT if aligned else GOLD, fposmod(g.anim_time * 1.7, 1))
			for j in 5:
				var ray := Vector2.from_angle(TAU * j / 5)
				g.twin.star(d, hub + ray * 176, 9, GOLD)
		FORGE:
			pad(g, p, REACH, GOLD, accepted or g.player.distance_to(p) <= REACH)
			if timer > 0:
				d.draw_arc(p, 75, -PI / 2, -PI / 2 + TAU * timer / HAMMER, 48, MINT if accepted else ROSE, 5)
		TIDE:
			var wake := PackedVector2Array([q + v * 86 - wing * 51, q + v * 248 - wing * 51, q + v * 248 + wing * 51, q + v * 86 + wing * 51])
			d.draw_colored_polygon(wake, Color(MINT if aligned else BLUE, 0.24))
			d.draw_dashed_line(q + v * 86, q + v * 248, MINT if protected(g) else BLUE, 3, 9)
			var crest := hub + v * lerpf(-215, 84, elapsed / PERIOD)
			for i in 3:
				var points := PackedVector2Array()
				for j in range(-18, 19):
					points.append(crest + wing * j * 10 + v * (sin(j * 0.64 + elapsed * 5) * 6 - 12 * i))
				d.draw_polyline(points, Color(BLUE, 0.8 - i * 0.22), 6)
		CLOCK:
			pad(g, p, REACH, GOLD, g.player.distance_to(p) <= REACH)
			for i in 12:
				var ray := Vector2.from_angle(TAU * i / 12)
				d.draw_line(hub + ray * 166, hub + ray * 184, GOLD, 4)
			d.draw_arc(hub, 176, -PI / 2 - ARC * TAU / PERIOD, -PI / 2 + ARC * TAU / PERIOD, 48, MINT, 9)
			var tip := hub + Vector2.UP.rotated((elapsed - 2.1) * TAU / PERIOD) * 176
			d.draw_line(hub, tip, INK, 8)
			d.draw_line(hub, tip, MINT if clock_open() else GOLD, 4)
			if kind == ARCHIVE or returning:
				d.draw_dashed_line(p, q, LILAC, 3, 10)
				g.seal_art.arrows(d, p, q, LILAC, fposmod(elapsed, 1))
			g.twin.star(d, tip, 14, Color.WHITE)
		FLEET:
			if returning:
				draw_fleet(g, aligned)
				return
			var aim := ship(g)
			var end := hub + hub.direction_to(g.player) * 186
			d.draw_dashed_line(hub, aim, GOLD, 3, 9)
			if aligned:
				d.draw_line(hub, end, Color(BLUE, 0.27), 19)
				d.draw_line(hub, end, MINT if aimed(g) else BLUE, 4)
			g.seal_art.tile(d, "sky_ship", preload("res://sky_trial_art.gd").AIRSHIP, aim, 3.3)
			g.seal_art.progress(d, aim + Vector2.DOWN * 35, charge, MINT)

func overlay(g):
	var d = g.draw_target
	var mode := rule(g)
	if mode == FORGE and timer > 0:
		g.seal_art.tile(d, "summit_hammer", g.seal_art.HAMMER, hero_goal(g) - Vector2(0, 32 + 102 * timer / HAMMER), 3.3)
	if mode == TIDE:
		g.seal_art.progress(d, hub + Vector2.DOWN * 202, elapsed / PERIOD, MINT if protected(g) else BLUE)
	if (kind == ARCHIVE or returning) and written_from != written_to and mode == TIDE and elapsed < 1.35:
		d.draw_dashed_line(written_from, written_to, Color(LILAC, 0.7), 3, 9)
		g.twin.star(d, written_from.lerp(written_to, elapsed / 1.35), 10, LILAC)
	if (mode == REWRITE and not returning or (mode == CLOCK and clock_open())) and g.player.distance_to(hero_goal(g)) <= REACH and g.double_position.distance_to(copy_goal(g)) <= REACH:
		g.seal_art.swap_signal(g, hub)
