extends RefCounted

const READY: = Color("95edff")
const FULL: = Color("ffda7a")
const AIM: = Color("89ffca")
const RANGE: = 360.0
const BASE_WIDTH: = 25.0
const MARK_LIMIT: = 10
var star_points: Array[Vector2] = []
var shield_points: Array[Vector2] = []
var breaks_chain: = false
var hits: = 0
var recent: = 0
var shattered: = 0
const RECENT_DURATION: = 0.72
var recent_time: = 0.0
var arrived: = false
var marks: Array[Vector2] = []
var frost_marks: = 0
var target: = Vector2.ZERO
var aiming: = false
const DANGER: = Color("ff8473")
var danger: = false
var impact: = INF
var enabled: = false

const TAP_WINDOW: = 0.14
var carry_time: = 0.0
var carry_dir: = Vector2.ZERO
var net_aim: = false
var light_order: = -1
var opening_aim: = false
var pad_step: = -1
var directing: = false
var first_target: = Vector2.INF
var summoning: = false
var began_in_seal: = false
var auto_flank: = false
var portal_aim: = false
var portal_seat: = Vector2.INF
var flank_point: = Vector2.INF
var approach_dir: = Vector2.ZERO
var strike_ready: = false
var linked: = false
var offset: = Vector2.ZERO

func keyboard(g, event) -> bool:
	if not event is InputEventKey or event.keycode != KEY_Q: return false
	if not event.pressed and directing:
		release_aim(g, false)
		return true
	if g.state != "play" or not event.pressed or event.echo or g.room_clear: return false
	if g.double_recharge <= 0:
		directing = true
		summoning = not g.double_active
		began_in_seal = g.seal_locked
		carry_dir = g.move_input()
		carry_time = 0.0 if carry_dir.is_zero_approx() else TAP_WINDOW
		opening_aim = g.boss_link.opportunity(g)
		auto_flank = opening_aim
		var goal: Vector2
		if g.sequences.memory.active(g):
			# Start from the nearest footprint, never the hidden solution.
			goal = g.sequences.memory.nearest(g, g.player, RANGE)
			if not goal.is_finite(): goal = g.double_landing()
		elif g.reef_net.placement(g).is_finite():
			net_aim = true
			auto_flank = false
			opening_aim = false
			first_target = g.reef_net.placement(g)
			goal = first_target
		elif not g.double_active:


			first_target = g.double_landing()
			goal = first_target
		elif g.seal_locked:
			var cue = g.seal_prompt
			var action: int = cue.objective(g)
			if g.summit.live(g):
				goal = cue.point if action in [cue.PLACE, cue.CLOSER] else g.double_position
			elif g.crown == g.upper and g.upper.clone_pad(g).is_finite():
				pad_step = g.upper.count
				goal = g.double_position if g.upper.clone_on_pad(g) else g.upper.clone_pad(g)
			elif g.sovereign.trial.lava.active(g) and g.sovereign.trial.lava.partner(g).is_finite():
				pad_step = g.sovereign.count
				goal = keyboard_target(g)
			elif action in [cue.PLACE, cue.CLOSER]: goal = cue.point
			elif action == cue.SWAP and g.sovereign.keep.gate_active(g): goal = g.double_position
			elif (g.crown == g.dream_boss and g.crown.id == 2 and action == cue.SWAP) or (g.crown == g.sovereign and g.sovereign.key == 16):

				goal = g.double_position
			elif g.crown.id < 0 and g.island_region in [0, 1, 2, 3, 4, 6]:
				goal = g.double_position
				if g.island_region == 0 and action == cue.SWAP:
					var intercept: Vector2 = g.island_seal.reef.intercept(g, g.island_seal)
					if intercept.is_finite(): goal = intercept
			elif g.island_region < 0 and g.crown.id < 0 and ((g.stage == 1 and g.book_guarded()) or (g.stage == 4 and g.boss_phase == 2)):
				goal = g.double_position
			else: goal = g.player
		elif g.dream_lights.placement(g).is_finite():
			auto_flank = false
			opening_aim = false
			light_order = g.dream_lights.next_light(g).order
			first_target = g.dream_lights.placement(g)
			goal = first_target
		elif auto_flank:
			goal = flank_or_current(g)
		else:
			goal = g.portal_guide.landing(g)
			portal_aim = goal.is_finite()
			if not portal_aim: goal = g.double_landing()
		offset = (goal - g.player).limit_length(RANGE)
	return true

func cancel_aim():
	net_aim = false
	if directing: aiming = false
	first_target = Vector2.INF
	light_order = -1
	summoning = false
	pad_step = -1
	directing = false
	auto_flank = false
	portal_aim = false
	opening_aim = false
	carry_time = 0.0



func release_aim(g, strike: bool):
	if not valid_aim(g):
		cancel_aim()
		return
	if portal_aim:
		cancel_aim()
		g.portal_guide.place(g, strike)
		return
	var automatic: = auto_flank
	var expired: bool = opening_aim and not g.boss_link.opportunity(g)
	var dest: = keyboard_target(g) if not automatic and not expired else Vector2.INF
	cancel_aim()
	if expired: return
	if not g.double_active:
		g.begin_time_double(dest)
		return
	if automatic:
		g.reposition_double()
	else:
		g.mirror.place(g, dest)
	if not strike: return
	if g.double_recharge > 0 and g.boss_link.placed.is_finite():
		g.boss_link.request(g)
	elif g.boss_link.can_strike(g):
		g.begin_time_double()
	elif g.double_recharge <= 0 and g.upper.strokes.can_cut(g, g.double_position):
		g.begin_time_double()
	elif g.double_recharge <= 0 and g.seal_locked and g.crown.id < 0 and g.island_region in [1, 2, 3, 6]:

		if g.phase_guard > 0 or g.boss_link.landing_risk(g, g.double_position, 0): return
		var s = g.island_seal
		match g.island_region:
			6:
				if not s.committed and s.fold.ready(s, g.player, g.double_position): g.begin_time_double()
			1:
				if s.surge_ready(g, g.player, g.double_position): g.begin_time_double()
			2:
				if g.boss_link.spans(g.player, g.double_position, s.anchors[1], s.STAR_REACH): g.begin_time_double()
			3:
				if s.reef.ready(g, s): g.begin_time_double()
	elif g.double_recharge <= 0 and g.sovereign.keep.gate_active(g):

		if g.boss_link.seal_targets(g, g.double_position, 0) and not g.boss_link.landing_risk(g, g.double_position, 0):
			g.begin_time_double()

func valid_aim(g) -> bool:
	if net_aim and g.reef_net.placement(g) != first_target: return false
	if light_order >= 0:
		if g.dream_lights.next_light(g).get("order", -1) != light_order: return false
		if g.dream_lights.placement(g) != first_target: return false
	if portal_aim and not g.portal_guide.available(g): return false
	return g.state == "play" and not g.room_clear and g.double_recharge <= 0 and began_in_seal == g.seal_locked and summoning == ( not g.double_active)



func movement(g, dir: Vector2, dt: float) -> Vector2:
	if directing and not valid_aim(g): cancel_aim()
	if not directing: return dir
	if carry_time > 0 and dir.is_equal_approx(carry_dir):
		carry_time = maxf(0, carry_time - dt)
		return dir
	carry_time = 0.0
	if (auto_flank or portal_aim or pad_step >= 0) and not dir.is_zero_approx():
		offset = (keyboard_target(g) - g.player).limit_length(RANGE)
	steer(dir, dt)
	return Vector2.ZERO

func follow_movement(delta: Vector2):
	if not auto_flank and not offset.is_zero_approx() and not delta.is_zero_approx():
		offset = (offset - delta).limit_length(RANGE)

func flank_or_current(g) -> Vector2:
	if not g.boss_link.can_strike(g):
		var next: Vector2 = g.boss_link.flank(g)
		if next.is_finite(): return next
	return g.double_position



func keyboard_target(g) -> Vector2:
	if first_target.is_finite():
		if light_order >= 0: return first_target
		var reach: float = g.DOUBLE_REACH + 76
		return first_target if g.player.distance_to(first_target) <= reach else walk_back(g, g.player.direction_to(first_target) * reach)
	if auto_flank: return flank_or_current(g)
	if portal_aim:
		var seat: Vector2 = g.portal_guide.landing(g)
		return seat if seat.is_finite() else g.double_position
	if pad_step >= 0:
		var lava = g.sovereign.trial.lava
		if lava.active(g):
			var partner: Vector2 = lava.partner(g)
			if g.sovereign.count != pad_step or not partner.is_finite() or lava.linked(g): return g.double_position
			return landing(g, partner - g.player)
		if not g.seal_locked or g.crown != g.upper or g.upper.count != pad_step: return g.double_position
		var dest: Vector2 = g.upper.clone_pad(g)
		if not dest.is_finite() or g.upper.clone_on_pad(g): return g.double_position
		return landing(g, dest - g.player)
	return landing(g, offset)

func steer(dir: Vector2, dt: float):
	if dir.is_zero_approx(): return
	net_aim = false
	first_target = Vector2.INF
	light_order = -1
	pad_step = -1
	auto_flank = false
	portal_aim = false
	offset = (offset + dir.limit_length(1.0) * dt * 470).limit_length(RANGE)

func clear():
	portal_seat = Vector2.INF
	cancel_aim()
	flank_point = Vector2.INF
	approach_dir = Vector2.ZERO
	strike_ready = false
	linked = false
	recent_time = 0
	shattered = 0
	arrived = false
	hits = 0
	enabled = false
	aiming = false
	danger = false
	impact = INF
	marks.clear()
	frost_marks = 0
	shield_points.clear()
	star_points.clear()
	breaks_chain = false

func attack_width(g) -> float:
	var thread: bool = g.meta.skin==7 and g.endless_mode and g.replay_id<0 and not g.seal_locked and not g.exit_open and g.double_active
	return (6.0 if thread else 0.0) + 6.0 * g.training.rank("width") + (g.star_lane.EXTRA if g.star_lane.armed(g) or g.first_climb.partner else 0.0)


func crosses(e: Dictionary, a: Vector2, b: Vector2, locked: bool, extra: = 0.0) -> bool:
	if e.hp <= 0 or (locked and e.boss): return false
	var radius: float = BASE_WIDTH + e.r + extra
	var p: Vector2 = e.p
	if p.x < minf(a.x, b.x) - radius or p.x > maxf(a.x, b.x) + radius or p.y < minf(a.y, b.y) - radius or p.y > maxf(a.y, b.y) + radius: return false
	var closest: = a if a.is_equal_approx(b) else Geometry2D.get_closest_point_to_segment(p, a, b)
	return closest.distance_squared_to(p) <= radius * radius

func landing(g, delta: Vector2) -> Vector2:
	var offset: = delta.limit_length(RANGE)
	var p: Vector2 = g.player + offset
	if g.sequences.memory.active(g):
		var mark: Vector2 = g.sequences.memory.nearest(g, p, 48)
		if mark.is_finite(): return mark
	if not g.seal_locked and not g.boss_counter_regions.is_empty() and g.boss_counter_regions[0].has("royal"):
		p = g.royal.aim(g, p)
	elif g.summit.live(g):
		var seat: Vector2 = g.summit.opposite_pad(g.player) if g.summit.blind_return(g) else g.summit.copy_goal(g)
		if seat.is_finite() and seat.distance_to(p) < 52 and seat.distance_to(g.player) <= RANGE: p = seat
	elif g.crown == g.upper: p = g.upper.assist(g, p)
	elif g.sovereign.trial.lava.active(g): p = g.sovereign.trial.lava.snap(g, p)
	elif g.seal_locked and g.crown == g.sovereign:
		if g.sovereign.key == 1: p = g.sovereign.keep.assist(g, g.sovereign, p)
		elif g.sovereign.key == 3: p = g.sovereign.trial.needle.assist(g, p)
	if g.on_floor(p, 13): return p

	var closest: = walk_back(g, offset)
	if closest.distance_to(p) < 20: return closest
	var snapped: Vector2 = g.nearest_player_floor(p)
	return snapped if snapped.distance_to(g.player) <= RANGE else closest

func walk_back(g, offset: Vector2) -> Vector2:
	var base: Vector2 = g.player
	var dir: = offset.normalized()
	var distance: = offset.length()
	while distance > 0:
		var p: = base + dir * distance
		if g.on_floor(p, 13): return p
		distance -= 16
	return base



func choose(g, groups: Dictionary, fallback: Vector2) -> Vector2:
	var width: = attack_width(g)
	var ranked: = groups.values()
	ranked.sort_custom( func(a, b): return a.score > b.score)
	var best: = fallback
	var best_score: = - INF
	for i in range(mini(ranked.size(), 6)):
		var group: Dictionary = ranked[i]
		var dir: Vector2 = g.player.direction_to(group.center)
		if dir.is_zero_approx(): continue
		var end: = walk_back(g, dir * (g.DOUBLE_REACH + 76))
		var reach: float = g.player.distance_to(group.center) + 76.0
		var count: = 0
		for e in g.enemies:
			if crosses(e, g.player, end, g.seal_locked, width):
				count += 1
				reach = maxf(reach, dir.dot(e.p - g.player) + 76)
		var landing: = walk_back(g, dir * minf(reach, g.player.distance_to(end)))
		if landing.distance_to(end) > 0.1 and landing.distance_to(g.player) + 1 < reach:
			count = 0
			for e in g.enemies:
				if crosses(e, g.player, landing, g.seal_locked, width): count += 1
		var score: float = count + 0.1 * group.score / (group.count + 1.0)
		if landing.distance_to(g.player) < 64: score -= 1
		if score > best_score:
			best_score = score
			best = landing
	return best

func arrival_delay(g) -> float:
	if g.upper.strokes.can_cut(g, target) and not g.boss_counter_regions[0].get("prepared", false): return 0
	return g.mirror.placement_delay(g) if target != g.double_position else g.double_recharge



func strike_aim(g) -> bool:
	if not aiming or not linked or danger or not g.boss_link.opportunity(g): return false
	return minf(g.boss_link.opening, g.boss_exposure) > arrival_delay(g)


func seal_target(g) -> Vector2:
	return target if aiming and (g.options84.hints or g.cues.teaching(g)) else g.double_position



func view_point(g) -> Vector2:
	if aiming: return target
	return g.double_position if g.double_active else Vector2.INF



func clear_x(g, feet: Vector2) -> float:
	var left: = 125.0
	var right: float = g.W - 185.0
	if g.touch.enabled:
		var pad: Vector2 = g.touch.center
		var beside_pad: = 1.0 - smoothstep(115, 174, absf(feet.y - 20 - pad.y))
		left = lerpf(left, pad.x + 136, beside_pad)
		right = lerpf(right, g.touch.MAGIC.x - 108, smoothstep(252, 386, feet.y))
	if g.tracked_recipe >= 0:
		var clear_recipe: = smoothstep(g.HUD_RECIPE.end.y + 56, g.HUD_RECIPE.end.y + 117, feet.y)
		right = minf(right, lerpf(g.HUD_RECIPE.position.x - 40, right, clear_recipe))
	return clampf(feet.x, left, right)

func camera_offset(g, anchor: Vector2, zoom: float) -> Vector2:
	var point: = view_point(g)
	if not point.is_finite(): return Vector2.ZERO
	var span: Vector2 = (point - g.player) * zoom

	var distance: = span.length()
	if distance >= 750: return Vector2.ZERO
	var top: = 216.0 if g.boss_spawned else 142.0
	var screen: = anchor + span
	var y: = screen.y - clampf(screen.y, top, 558.0)

	y = clampf(y, anchor.y - 550, anchor.y - (226 if g.boss_spawned else 168))
	y *= 1.0 - smoothstep(425, 670, distance)
	screen.y -= y
	var x: = clampf(screen.x - clear_x(g, screen), -144, 144) * (1.0 - smoothstep(545, 750, distance))
	return Vector2(x, y) / zoom

func seal_color(connected: bool, idle: Color) -> Color:
	if aiming and danger: return DANGER
	return AIM if connected else idle

func scan(g, manual: bool):
	if directing and not valid_aim(g): cancel_aim()
	var preview: bool = manual and (directing or g.touch.aim != Vector2.ZERO)
	var guided: bool = g.options84.hints or g.cues.teaching(g)
	enabled = g.state == "play" and not g.room_clear and (preview or (g.double_active and guided))
	aiming = enabled and manual and g.double_recharge <= 0
	marks.clear()
	frost_marks = 0
	shield_points.clear()
	star_points.clear()
	breaks_chain = false
	hits = 0
	danger = false
	impact = INF
	target = g.double_position
	flank_point = Vector2.INF
	approach_dir = Vector2.ZERO
	strike_ready = false
	linked = false
	portal_seat = g.portal_guide.landing(g) if g.exit_open and not aiming and (g.options84.hints or g.touch.enabled) else Vector2.INF
	if not enabled: return
	if aiming:
		target = g.touch.landing(g) if g.touch.aim != Vector2.ZERO else keyboard_target(g)
		if g.double_active and target.distance_to(g.double_position) < 3:
			target = g.double_position
			if directing and (auto_flank or portal_aim or pad_step >= 0): aiming = false


	if not guided: return
	var gate: bool = g.sovereign.keep.gate_active(g)
	var check_occupied: bool = gate or g.boss_link.opportunity(g) or g.boss_link.seal_mask != 0
	if g.boss_spawned and g.double_active and (g.double_recharge <= 0 or check_occupied):
		impact = g.boss_link.landing_eta(g, target, arrival_delay(g))
		danger = impact < INF or (check_occupied and g.boss_link.occupied(g, target))
	if g.boss_link.opportunity(g):
		linked = g.boss_link.aligned(g.mirror.boss(g), g.player, target)
		if not aiming and g.double_recharge <= 0:
			strike_ready = linked and not danger
			if not strike_ready and not g.twin.queued:
				flank_point = g.boss_link.flank(g)
				if not flank_point.is_finite() and not danger and g.boss_link.canceled <= 0:
					approach_dir = g.boss_link.approach(g)
	if g.double_recharge > 0:

		if g.boss_link.portal_return and g.portal_guide.anchored(g):
			impact = g.boss_link.landing_eta(g, target, g.double_recharge)
			danger = impact < INF or g.boss_link.occupied(g, target)
		return


	var check_landing: bool = g.double_active and not aiming and not g.boss_spawned
	if check_landing: impact = g.boss_link.ranged_time(g, target, 0)
	if not aiming:
		for i in g.twin.catchable(g, g.player, target, true, g.twin.STAR_CAP if g.twin.ready(g) else 1):
			star_points.append(g.shots[i].p)
	if g.device.ward:
		for i in g.device.absorbable(g, g.player, target):
			shield_points.append(g.shots[i].p)
	var width: = attack_width(g)
	for e in g.enemies:
		if check_landing and e.p.distance_squared_to(target) <= g.boss_link.MELEE_SCAN * g.boss_link.MELEE_SCAN:
			impact = minf(impact, g.boss_link.melee_time(g, e, target, 0))
		if not crosses(e, g.player, target, g.seal_locked, width): continue
		if g.device.chain and e.get("trial83", false): breaks_chain = true
		hits += 1
		if marks.size() < MARK_LIMIT and not (linked and e.boss):
			if g.double_active and not g.seal_locked and g.clone_growth.can_shatter(g, e):
				frost_marks |= 1 << marks.size()
			marks.append(e.p)
	if check_landing: danger = impact <= g.battle_art.ALERT_WINDOW or (g.portal_guide.anchored(g) and g.boss_link.occupied(g, target))

func projected_charge(g) -> int:
	if not enabled or g.double_recharge > 0: return 0

	if aiming and g.double_active: return 0
	if g.double_active and not g.seal_locked and g.echo_charge < g.ECHO_CAPACITY:
		var remaining: int = g.rhythm.goal(g) - g.rhythm.pierced
		if remaining > 0 and hits >= remaining: return g.ECHO_CAPACITY - g.echo_charge
	return hits + (g.star_loop.preview if g.double_active else 0)

func mark_shots(g):
	for p in star_points:
		for side in [-1, 1]:
			var edge: = p + Vector2(18 * side, 0)
			var stroke: = PackedVector2Array([edge + Vector2(-6 * side, -9), edge, edge + Vector2(-6 * side, 9)])
			g.draw_target.draw_polyline(stroke, Color("261a3d"), 7)
			g.draw_target.draw_polyline(stroke, FULL, 3)
		g.twin.star(g.draw_target, p - Vector2(0, 19), 7, FULL)
	for p in shield_points:
		var size: = 17.0 + sin(g.anim_time * 6) * 2
		for side in [-1, 1]:
			var edge: Vector2 = p + Vector2.RIGHT * side * size
			var offset: = Vector2(5 * side, 0)
			var line: = PackedVector2Array([edge - offset + Vector2.UP * 8, edge, edge - offset + Vector2.DOWN * 8])
			g.draw_target.draw_polyline(line, Color("102139"), 8)
			g.draw_target.draw_polyline(line, AIM, 4)

func tint(g) -> Color:
	if danger: return DANGER
	if aiming or breaks_chain or not shield_points.is_empty(): return AIM
	if g.echo_charge == g.ECHO_CAPACITY: return Color(g.COLORS[g.swap_spell().element]).lightened(0.28)
	return FULL if g.echo_charge + hits >= g.ECHO_CAPACITY else READY

func path(g):
	var d = g.draw_target
	var active: bool = enabled and g.double_recharge <= 0
	var to: Vector2 = target if active else g.double_position
	var a: Vector2 = g.player - Vector2(0, 10)
	var b: = to - Vector2(0, 10)
	var c: = tint(g) if active or danger else Color("a49ed5")

	var star_link: bool = g.crown.id < 0 and g.island_region in [2, 3]
	var tower_link: bool = g.crown.id < 0 and g.island_region < 0 and (
		(g.stage == 1 and not aiming and (g.book_guarded() or not g.boss_link.can_cut_book(g))) or
		(g.stage == 2 and (g.boss_link.ember > 0 or (g.boss_link.lure > 0 and not aiming))) or (g.stage == 3 and g.boss_phase == 1) or g.stage == 4)
	var dream_link: bool = (g.crown == g.dream_boss and g.crown.id in [1, 2]) or (g.crown == g.sovereign and g.crown.key in [1, 16, 19])
	var seal_thread: bool = (g.reef_net.live(g) and not aiming) or g.seal_locked and (star_link or tower_link or ( not aiming and (dream_link or g.crown == g.upper)))
	if not g.options84.hints and not g.cues.teaching(g) and not aiming:
		if seal_thread: return
		var charged: bool = g.echo_charge == g.ECHO_CAPACITY
		d.draw_dashed_line(a, b, Color(tint(g) if charged else c, 0.76 if charged else 0.32), 2.5 if charged else 1.5, 10, true)
		if charged: d.draw_circle(a.lerp(b, fposmod(g.anim_time, 1)), 3, tint(g))
		return

	if a.distance_to(b) > 6 and not linked and not seal_thread and not flank_point.is_finite() and approach_dir.is_zero_approx():
		var paired: bool = active and not danger and not aiming and g.twin.ready(g)
		if not danger and (paired or not star_points.is_empty()): c = g.twin.GOLD
		if active and (paired or hits > 0 or not shield_points.is_empty()): d.draw_line(a, b, Color(c, 0.19), 12 + 12 * g.training.rank("width"))
		d.draw_line(a, b, Color("0d1126", 0.58), 5)
		d.draw_dashed_line(a, b, Color(c, 1.0 if active else 0.4), 3 if active else 2, 10, true)
		var rune = g.clone_growth.rune
		if active and g.options84.hints and not danger and not aiming and rune.ready(g, g.player, to, hits):
			var mid := a.lerp(b, 0.5)
			d.draw_circle(mid, 11, Color("191530"))
			g.twin.star(d, mid, 9, rune.COLORS[rune.active])
		if active:
			var dir: = a.direction_to(b)
			var side: = dir.orthogonal() * 5
			if paired and g.options84.skill_fx:
				var phase: = fposmod((g.twin.WINDOW - g.twin.left) * 1.6, 1.0)
				for edge in [a, b]:
					var mid: = a.lerp(b, 0.5)
					var spark: = mid.lerp(edge, phase)
					d.draw_line(mid.lerp(edge, maxf(0, phase - 0.28)), spark, Color(c, 0.5), 6)
					g.twin.star(d, spark, 9, c)
			for i in range(3):
				var p: = a.lerp(b, fposmod(g.anim_time * 0.66 + i / 3.0, 1))
				d.draw_polyline(PackedVector2Array([p - dir * 6 + side, p, p - dir * 6 - side]), c, 2.5)
	if not active or aiming: return
	if hits == 0 and g.first_climb.partner and g.first_climb.opening(g) and a.distance_to(b) > 48:
		g.twin.star_sprite(g, a.lerp(b, 0.5))
	for i in marks.size():
		var p: = marks[i]
		if (frost_marks & (1 << i)) and not danger:

			var snow: Vector2 = p + Vector2(0, 11)
			d.draw_circle(snow, 12, Color("153552"))
			for arm in 6:
				var ray: = Vector2.from_angle(arm * PI / 3.0 - PI / 2)
				d.draw_line(snow, snow + ray * 10, Color("8befff"), 2)
				for side in [-1, 1]:
					d.draw_line(snow + ray * 5, snow + ray * 7 + ray.orthogonal() * side * 3, Color.WHITE, 1.5)
			continue
		for sign_x in [-1, 1]:
			var tip: = p + Vector2(21 * sign_x, 6)
			d.draw_polyline(PackedVector2Array([tip + Vector2(0, -6), tip, tip - Vector2(7 * sign_x, 0)]), c, 3)



func draw_aim(g):
	if not aiming: return
	var d = g.draw_target
	var c: = tint(g)
	var dark: = Color("101329")
	var pulse: = sin(g.anim_time * 7.0) if g.options84.skill_fx else 0.0
	if g.options84.hints and not g.seal_locked:
		if not danger: g.clone_growth.rune.aim_hint(g, target, hits)
		for p in marks:
			for side in [-1, 1]:
				var tip: = p + Vector2(side * (20 + pulse * 2), -6)
				var wing: = Vector2(7 * side, 0)
				var mark: = PackedVector2Array([tip + wing + Vector2.UP * 6, tip, tip + wing + Vector2.DOWN * 6])
				d.draw_polyline(mark, dark, 7)
				d.draw_polyline(mark, c, 3)
	var centre: = target.round() + Vector2(0, 3)
	var rim: = PackedVector2Array([centre - Vector2(32, 0), centre - Vector2(0, 11), centre + Vector2(32, 0), centre + Vector2(0, 11), centre - Vector2(32, 0)])
	d.draw_colored_polygon(rim.slice(0, 4), Color(dark, 0.6))
	d.draw_polyline(rim, dark, 7)
	d.draw_polyline(rim, c, 3)
	if not g.double_active or target != g.double_position:
		g.upright98(target.round(), 0, Vector2(-1 if target.x > g.player.x else 1, 1))
		g.draw_echo_pose(0, -3 - pulse * 2, Color("ffa8a2cb") if danger else Color("ffffffda"))
		g.transform83(Vector2.ZERO)
	for side in [-1, 1]:
		g.MoonUI.glint(g, centre + Vector2(32 * side, 0), 5 + pulse, Color.WHITE)



func draw_arrival(g):
	if not arrived or not g.double_active or recent_time <= RECENT_DURATION - 0.54: return
	var t: = (RECENT_DURATION - recent_time) / 0.54
	var motion: bool = g.options84.skill_fx
	var gather: = 1.0 - smoothstep(0.0, 0.46, t) if motion else 0.0
	var fade: = 1.0 - smoothstep(0.58, 1.0, t)
	var d = g.draw_target
	var center: Vector2 = g.player.round() + Vector2(0, 3)
	for side in [-1, 1]:
		var tip: = center + Vector2(side * (26 + roundf(22 * gather)), 0)
		var edge: = PackedVector2Array([tip + Vector2(11 * side, -9), tip, tip + Vector2(11 * side, 9)])
		d.draw_polyline(edge, Color("251733", fade), 9)
		d.draw_polyline(edge, Color("ffe89b", fade), 5)
		if motion:
			g.MoonUI.glint(g, tip + Vector2(16 * side, -14 * t), 5, Color("fffce0", fade))

func hud(g):
	if g.pincer.finishing(): return
	if g.boss_link.strike_time > 0 or (g.boss_link.opening > 0 and g.boss_exposure > 0 and ( not aiming or (linked and not danger))): return
	if not enabled or g.state != "play" or not g.options84.hints: return
	if g.first_climb.showing_trail(g) or (g.first_climb.cross_tip(g) and not danger): return
	if g.first_climb.returning and not aiming and not g.twin.paired: return
	var finished: bool = g.star_lane.result_left > 0
	if recent_time > 0 and (finished or g.star_loop.flash > 0 or recent > 0 or g.twin.paired or g.twin.caught > 0) and not g.twin.ready(g) and not g.star_lane.ready(g):
		var pos: Vector2 = g.dungeon_view.position + g.project_ground(g.player) * g.dungeon_view.scale
		var below: = pos.y + 48
		if g.star_lane.armed(g): pos.y -= 46
		var returning: bool = g.rhythm.return_left > 0 and g.rhythm.return_left < 0.47
		if returning and pos.y < 530:
			pos.y += 44 + g.rhythm.return_left * 20
		else:
			pos.y -= 76 + (RECENT_DURATION - recent_time) * 36
		if finished or g.twin.caught > 0:
			if pos.y <= 165:
				pos.y = maxf(170, below)
			pos.x = clampf(pos.x, 82, g.W - 82)
			if pos.x > 1070 and pos.y < 275: pos.x = 1070
		if pos.y > 165:

			var text: = "" if recent == 1 and g.boss_exposure > 0 and g.mirror.feedback_time > 0 else ("Pierced ×%d" if g.options84.english else "관통 ×%d") % recent
			if g.rhythm.glow > 0: text = ("Stars ×%d" if g.options84.english else "별똥별 ×%d") % g.rhythm.trails.size()
			if g.twin.full: text = "Charged!" if g.options84.english else "충전 완료"
			if g.twin.paired: text = "Twin burst!" if g.options84.english else "쌍성 폭발!"
			var ink: Color = g.rhythm.SKY if returning else FULL
			if g.twin.caught > 0:
				text = ("Star return ×%d" if g.options84.english else "별 반사 ×%d") % g.twin.caught
				ink = FULL
			elif g.twin.paired and g.twin.combo_kills > 0:
				text = ("Swap · %d kills" if g.options84.english else "교대 · %d마리 처치") % g.twin.combo_kills
				ink = FULL
			elif returning: text = ("Swap −%.2fs" if g.options84.english else "교대 −%.2f초") % g.rhythm.refund
			if g.star_loop.flash > 0 and g.star_loop.last_count > 0:
				text = ("Caught ×%d" if g.options84.english else "포위 ×%d") % g.star_loop.last_count
				if g.star_loop.replayed: text = ("Encore ×%d" if g.options84.english else "재폭발 ×%d") % g.star_loop.last_count
				ink = FULL if g.star_loop.replayed else g.star_loop.MINT
			elif g.star_loop.flash > 0 and g.star_loop.pulled > 0:
				text = "XP collected" if g.options84.english else "경험치 회수"
				ink = FULL
			if g.star_lane.armed(g) and g.twin.paired:
				text = ("%d kills · Star trail" if g.options84.english else "%d마리 처치 · 별길") % g.twin.combo_kills
				ink = g.star_lane.SKY
			if shattered > 0 and not returning and not g.twin.paired and g.twin.caught == 0 and g.star_loop.flash <= 0:
				text = ("Shatter ×%d" if g.options84.english else "얼음 파괴 ×%d") % shattered
				ink = Color("97f3ff")
			if finished:
				var count: int = g.star_lane.total_kills
				text = "Triple swap!" if g.options84.english else "3연속 교대!"
				if count > 0: text = ("3 swaps · %d kills" if g.options84.english else "3연속 교대 · %d처치") % count
				ink = g.star_lane.SKY
			if text.is_empty(): return
			var width: = 150 if finished or returning or g.twin.paired or shattered > 0 else 108
			var box: = Rect2(pos - Vector2(width * 0.5, 13), Vector2(width, 26))
			g.pixel_hud_panel(box, ink, true, 0.96)
			g.text_center_fit(pos + Vector2(0, 5), text, width - 7, 15, ink)
	if g.double_recharge > 0: return


	if g.double_active and danger and impact < INF: return
	var c: = tint(g)
	if not aiming and not danger and not g.star_lane.ready(g) and g.star_loop.preview == 0 and hits == 0 and star_points.is_empty() and shield_points.is_empty() and g.echo_charge < g.ECHO_CAPACITY: return
	var p: Vector2 = g.dungeon_view.position + g.project_ground(target) * g.dungeon_view.scale
	if g.star_loop.ready(g) and not aiming: p.y += 121
	elif g.twin.ready(g) and not aiming: p.y -= 46
	elif g.rhythm.stars > 0 and not aiming: p.y -= 41
	p.y -= 78 if g.mirror.bait > 0 else 63
	if g.boss_exposure > 0 and g.crown == g.upper and not aiming:
		var boss: Dictionary = g.mirror.boss(g)
		if boss.get("dive_stun", false) and boss.p.distance_to(target) < 108:
			p.y = (g.dungeon_view.position + g.project_ground(target) * g.dungeon_view.scale).y + 42
	if g.star_lane.guiding(g): p = g.star_lane.prompt(g)
	if not Rect2(57, 114, 1160, 472).has_point(p) or (p.x > 1080 and p.y < 270) or (p.x < 347 and p.y < 155): return
	if g.seal_locked and ( not aiming or ( not danger and g.seal_prompt.action in [g.seal_prompt.PLACE, g.seal_prompt.OK, g.seal_prompt.LINK, g.seal_prompt.APART])): return
	if aiming: p.y -= 10
	var label: = "배치" if aiming else ("교대" if g.touch.enabled else "R")
	if g.options84.english: label = "Aim" if aiming else ("Swap" if g.touch.enabled else "R")
	if not g.double_active: label = "Summon" if g.options84.english else "소환"
	if g.star_lane.ready(g) and not aiming:
		label = ("Tap" if g.options84.english else "탭") if g.touch.enabled else "R"
		label += (" · Star trail" if g.options84.english else " · 별길")
		if hits > 0: label += " ×%d" % hits
		c = g.star_lane.SKY
	elif g.star_loop.imprint.preview and not aiming:
		label += (" · Copy attack" if g.options84.english else " · 기술 복사")
		c = AIM
	elif g.star_loop.ready(g) and not aiming:
		if g.star_loop.preview > 0:
			label += (" · Repeat ×%d" if g.options84.english else " · 재폭발 ×%d") % g.star_loop.preview
		elif g.star_loop.reward_only():
			label += (" · Gather XP" if g.options84.english else " · 경험치 회수")
		else:
			label += (" · Twin" if g.options84.english else " · 쌍성 폭발")
		c = FULL
	elif not shield_points.is_empty(): label += (" · Shield +%d" if g.options84.english else " · 보호막 +%d") % (shield_points.size() * g.device.SHIELD_PER_SHOT)
	elif breaks_chain: label += " · " + ("Freeze guards" if g.options84.english else "호위 빙결")
	elif not star_points.is_empty():
		label += " · " + ("Reflect" if g.options84.english else "별 반사")
		c = FULL
	elif g.star_loop.preview > 0 and not aiming:
		label += (" · Trap %d" if g.options84.english else " · 포위 %d") % g.star_loop.preview
		c = g.star_loop.MINT
	elif g.twin.ready(g) and not aiming: label += " · " + g.twin.action_label(g)
	elif g.rhythm.stars > 0 and hits >= 3 and not aiming:
		label += " · " + ("Double chain" if g.options84.english else "2연쇄")
		c = FULL
	elif hits > 0 and ( not aiming or not g.double_active):
		var count: = ("Pierce ×%d" if g.options84.english else "관통 ×%d") % hits
		label = label + " · " + count if g.double_active else count
	elif not aiming: label += (" · Release" if g.options84.english else " · 방출")
	if g.rhythm.stars > 0 and not aiming and not g.star_lane.ready(g) and not g.star_loop.ready(g) and not g.twin.ready(g):

		label = label.trim_prefix("R · ").trim_prefix("교대 · ").trim_prefix("Swap · ")
	if danger:
		c = DANGER
		label = ("Occupied" if g.options84.english else "적 위치") if impact == INF else ("Danger" if g.options84.english else "착지 위험")
	var width: = 154 if breaks_chain or not shield_points.is_empty() else (106 if aiming else (134 if label.length() >= 8 else 88))
	p.x = clampf(p.x, width * 0.5 + 6, g.W - width * 0.5 - 6)
	var rect: = Rect2(p - Vector2(width * 0.5, 14), Vector2(width, 28))
	g.pixel_hud_panel(rect, c, true, 0.95)
	g.text_center_fit(p + Vector2(0, 5), label, width - 8, 15, c)
