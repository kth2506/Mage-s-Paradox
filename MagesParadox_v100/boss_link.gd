extends RefCounted

const HOLD: = 0.8
const MINT: = Color("82fff0")
const GOLD: = Color("ffe296")
var cut: = 0
var lure: = 0.0
var ember: = 0.0
var ember_span: = 3.0
const EMBER_HEIGHT: = 96.0
var opening: = 0.0
const STRIKE_DURATION: = 0.48
const CONTACT_RATIO: = 0.4
const CONTACT_LEFT: = STRIKE_DURATION * (1.0 - CONTACT_RATIO)
const BONUS_TIME: = 0.7
const CANCEL_TIME: = 0.38
const MELEE_SCAN: = 100.0
const STRIKE_MESSAGE: = "협공"
var strike_damage: = 0.0
var strike_time: = 0.0
var strike_origin: = Vector2.ZERO
var strike_end: = Vector2.ZERO
var strike_center: = Vector2.ZERO
var strike_element: = 0
var strike_rank: = 0

var placed: = Vector2.INF
const GATE_TARGET: = 8
const EMBER_TARGET: = 4
var seal_mask: = 0
var last_cut: = 0
var split_at: = - INF
var portal_return: = false
var queued: = false
var canceled: = 0.0

func clear_input():
	portal_return = false
	seal_mask = 0
	placed = Vector2.INF
	queued = false
	canceled = 0

func reset():
	clear_input()
	cut = 0
	last_cut = 0
	split_at = - INF
	lure = 0
	ember = 0
	opening = 0
	strike_time = 0
	strike_damage = 0

func spans(a: Vector2, b: Vector2, p: Vector2, width: float, margin: = 36.0) -> bool:
	var along: float = (p - a).dot(a.direction_to(b))
	return along >= margin and along <= a.distance_to(b) - margin and Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= width

func aligned(boss: Dictionary, a: Vector2, b: Vector2) -> bool:
	return not boss.is_empty() and spans(a, b, boss.p, boss.r + 25, FLANK_MARGIN)

const PLACE_DELAY: = 0.45
const FLANK_MARGIN: = 36.0
const FLANK_ANGLES: = [0.0, 0.48, -0.48, 0.95, -0.95]
const FLANK_DISTANCES: = [108, 76, 45, 145]

func opportunity(g) -> bool:
	return opening > 0 and g.boss_exposure > 0 and g.double_active and not g.seal_locked and not g.room_clear and g.phase_guard <= 0



func in_focus(g) -> bool:
	return strike_time > 0 or g.boss_release.broken > 0 or opportunity(g)



func melee_time(g, foe: Dictionary, point: Vector2, after: float) -> float:
	var windup: float = foe.get("attack_windup", 0.0)
	if windup <= 0 or foe.boss or foe.hp <= 0 or foe.type in g.RANGED_ENEMIES: return INF
	var eta: float = windup + maxf(0, foe.get("freeze", 0.0))
	if eta < after or eta > after + g.battle_art.ALERT_WINDOW: return INF
	return eta if g.melee_hits(foe, g.melee_origin(foe), point) else INF

func ranged_time(g, point: Vector2, after: float) -> float:
	return minf(g.battle_art.hazard_time(g, point, after), g.battle_art.projectile_time(g, point, after))


func landing_eta(g, point: Vector2, after: float) -> float:
	var hit: = ranged_time(g, point, after)
	for foe in g.enemies:
		if foe.p.distance_squared_to(point) <= MELEE_SCAN * MELEE_SCAN:
			hit = minf(hit, melee_time(g, foe, point, after))
	return hit - after if hit <= after + g.battle_art.ALERT_WINDOW else INF

func threatened(g, point: Vector2, after: float) -> bool:
	return landing_eta(g, point, after) < INF

func occupied(g, point: Vector2) -> bool:
	for foe in g.enemies:
		if foe.hp > 0 and foe.p.distance_squared_to(point) < (foe.r + 13) * (foe.r + 13): return true
	return false

func landing_risk(g, point: Vector2, after: float) -> bool:
	return threatened(g, point, after) or occupied(g, point)

func can_strike(g) -> bool:
	if not opportunity(g) or g.double_recharge > 0: return false
	return aligned(g.mirror.boss(g), g.player, g.double_position) and not landing_risk(g, g.double_position, 0)


func seal_targets(g, dest: Vector2, delay: float) -> int:
	if not g.seal_locked or g.island_region >= 0: return 0
	var keep = g.sovereign.keep
	if keep.gate_active(g):
		return GATE_TARGET if keep.crosses(g.crown, g.player, dest, keep.swing_delay(g, delay)) else 0
	if g.phase_guard > 0 or g.crown.id >= 0: return 0
	if g.stage == 4 and g.boss_phase == 1: return shards(g, g.player, dest)
	if g.stage == 2 and ember > delay and crosses(g.player, dest, g.seal_right): return EMBER_TARGET
	return 0

func note_placement(g, portal: = false):
	clear_input()
	if portal:
		portal_return = true
		placed = g.double_position
		return
	seal_mask = seal_targets(g, g.double_position, g.double_recharge)
	if seal_mask or (opportunity(g) and aligned(g.mirror.boss(g), g.player, g.double_position)):
		placed = g.double_position

func can_buffer(g) -> bool:
	if not placed.is_finite() or g.state != "play" or g.double_position != placed or not g.double_active or g.room_clear: return false
	if portal_return: return g.portal_guide.anchored(g)
	if seal_mask: return (seal_targets(g, g.double_position, g.double_recharge) & seal_mask) == seal_mask
	return opportunity(g) and minf(opening, g.boss_exposure) > g.double_recharge and aligned(g.mirror.boss(g), g.player, placed)



func cancel_request(show: bool):
	queued = false
	canceled = CANCEL_TIME if show else 0.0

func request(g):
	if can_buffer(g) and not landing_risk(g, placed, g.double_recharge):
		queued = true
		canceled = 0
		g.twin.queued = false
	else:
		cancel_request(true)

func tick_input(g, dt: float) -> bool:
	canceled = maxf(0, canceled - dt)
	if not placed.is_finite(): return false
	var expired: = not can_buffer(g) if seal_mask or portal_return else ( not opportunity(g) or minf(opening, g.boss_exposure) <= dt)
	if expired or g.double_position != placed:
		clear_input()
		return false
	if queued and (( not seal_mask and not can_buffer(g)) or landing_risk(g, placed, g.double_recharge)):
		cancel_request(true)
	if g.double_recharge > 0:
		if canceled > 0 and can_buffer(g) and not landing_risk(g, placed, g.double_recharge):
			canceled = 0
		return false
	if not queued and g.touch.buffered_press: return false
	placed = Vector2.INF
	seal_mask = 0
	portal_return = false
	if not queued: return false
	queued = false
	if not g.on_floor(g.double_position, 13):
		canceled = CANCEL_TIME
		return false
	return true

func input_label(g) -> String:
	if queued:
		if g.options84.english: return "Queued"
		return "교대 예약" if seal_mask or portal_return else "협공 예약"
	if g.double_recharge > 0 and can_buffer(g) and not landing_risk(g, placed, g.double_recharge):
		if portal_return: return "Swap" if g.options84.english else "교대"
		if not seal_mask: return "Strike" if g.options84.english else "협공"
		return "Queue" if g.options84.english else "예약 가능"
	if canceled > 0: return "Canceled" if g.options84.english else "예약 취소"
	return ""




const CLEARANCE: = 48.0
const APPROACH_ROOM: = 82.0
const TAP_TIME: = 0.14
func incoming(foe: Dictionary) -> Vector2:
	if foe.boss or foe.get("attack_windup", 0) > 0 or foe.get("attack_release", 0) > 0: return Vector2.ZERO
	var dt: = maxf(0.0, PLACE_DELAY - foe.get("freeze", 0.0))
	var velocity: Vector2 = foe.get("pursuit", Vector2.ZERO)
	return velocity * dt

func space_at(g, dest: Vector2, nearby: Array, travel: PackedVector2Array) -> float:
	var gap: = CLEARANCE
	for i in nearby.size():
		var foe: Dictionary = nearby[i]
		var radius: float = foe.r + 13
		var d2: float = foe.p.distance_squared_to(dest)
		if d2 < radius * radius: return -1.0
		if foe.boss: continue
		if d2 <= MELEE_SCAN * MELEE_SCAN and melee_time(g, foe, dest, PLACE_DELAY) < INF: return -1.0
		var stride: = travel[i]
		if not stride.is_zero_approx():
			var closest: = Geometry2D.get_closest_point_to_segment(dest, foe.p, foe.p + stride)
			d2 = minf(d2, closest.distance_squared_to(dest))
		if d2 < (radius + gap) * (radius + gap): gap = maxf(0, sqrt(d2) - radius)
	return gap

func placement_window(g) -> float:
	return maxf(0.0, minf(opening, g.boss_exposure) - PLACE_DELAY)


func flank(g) -> Vector2:
	if not opportunity(g) or placement_window(g) <= 0 or g.double_recharge > 0: return Vector2.INF
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty() or g.player.distance_to(boss.p) > g.swap_path.RANGE - FLANK_MARGIN: return Vector2.INF
	return placement_from(g, boss, g.player)

func placement_from(g, boss: Dictionary, p: Vector2) -> Vector2:
	var axis: = p.direction_to(boss.p)
	var nearby: Array = []
	var travel: = PackedVector2Array()
	var farthest: float = FLANK_DISTANCES.max()
	for foe in g.enemies:
		if foe.hp <= 0: continue
		var stride: = incoming(foe)
		var reach: = farthest + maxf(MELEE_SCAN, foe.r + 13 + CLEARANCE + stride.length())
		if foe.p.distance_squared_to(boss.p) > reach * reach: continue
		nearby.append(foe)
		travel.append(stride)
	var best: = Vector2.INF
	var best_gap: = -1.0
	for distance in FLANK_DISTANCES:
		for angle in FLANK_ANGLES:
			var dest: Vector2 = boss.p + axis.rotated(angle) * distance

			if dest.distance_squared_to(g.double_position) < 9: continue
			if p.distance_to(dest) > g.swap_path.RANGE or not aligned(boss, p, dest): continue
			if not g.on_floor(dest, 13): continue
			var gap: = space_at(g, dest, nearby, travel)
			if gap <= best_gap: continue
			if ranged_time(g, dest, PLACE_DELAY) <= PLACE_DELAY + g.battle_art.ALERT_WINDOW: continue
			if gap >= CLEARANCE: return dest
			best_gap = gap
			best = dest
	return best



func approach(g) -> Vector2:
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty() or not opportunity(g) or g.double_recharge > 0: return Vector2.ZERO
	var delta: Vector2 = boss.p - g.player
	var distance: float = delta.length() - (g.swap_path.RANGE - APPROACH_ROOM)
	if distance <= 0: return Vector2.ZERO
	var speed: float = g.walk_speed()
	if speed <= 0 or distance / speed + TAP_TIME >= placement_window(g): return Vector2.ZERO
	var axis: = delta.normalized()
	var end: Vector2 = g.player + axis * distance


	for foe in g.enemies:
		if foe.hp <= 0: continue
		var nearest: = Geometry2D.get_closest_point_to_segment(foe.p, g.player, end)
		var d2: float = nearest.distance_squared_to(foe.p)
		if d2 < (foe.r + 13) * (foe.r + 13): return Vector2.ZERO
		if d2 <= MELEE_SCAN * MELEE_SCAN and melee_time(g, foe, nearest, g.player.distance_to(nearest) / speed) < INF: return Vector2.ZERO
	var count: = ceili(distance / 24)
	for i in range(1, count + 1):
		var step: = distance * i / count
		var tile: Vector2 = g.player + axis * step
		if not g.on_floor(tile, 13): return Vector2.ZERO
		var eta: = step / speed
		if i <= 4 and ranged_time(g, tile, eta) <= eta + g.battle_art.ALERT_WINDOW: return Vector2.ZERO
	if not placement_from(g, boss, end).is_finite(): return Vector2.ZERO
	return axis

func can_cut_book(g) -> bool:
	return g.double_active and g.seal_charge <= 0 and not g.paper_hit and g.paper_distance > 0 and crosses(g.player, g.double_position, g.seal_spirit)



func ember_exit(g, clone: Vector2, boss: = Vector2.INF) -> Vector2:
	if not boss.is_finite(): boss = g.seal_right
	var axis: = clone.direction_to(boss)
	if axis.is_zero_approx(): return Vector2.INF
	var body: Rect2 = g.seal_view.silhouette(g, boss)
	for distance in [142, 214, 98, 64]:
		for turn in [0.0, 0.22, -0.22, 0.44, -0.44]:
			var p: Vector2 = boss + axis.rotated(turn) * distance
			if not crosses(p, clone, boss) or g.seal_view.gap(body, p) < 28: continue
			if not g.on_floor(p, 15) or not g.on_floor(boss.lerp(p, 0.5), 13): continue
			return p
	return Vector2.INF



func reserve_ember_lane(g, boss: Dictionary):
	var origin: Vector2 = g.player
	if ember_exit(g, origin, boss.p).is_finite(): return
	var axis: Vector2 = origin.direction_to(boss.p)
	if axis.is_zero_approx(): axis = Vector2.RIGHT
	for i in 16:
		var dir: = axis.rotated(ceilf(i * 0.5) * PI / 8 * (1 if i % 2 else -1))
		var seat: = origin + dir * 186
		if not g.on_floor(seat, 28) or not g.on_floor(origin + dir * 93, 14): continue
		if seat.distance_to(g.double_position) < 82 or not ember_exit(g, origin, seat).is_finite(): continue
		if g.seal_view.gap(g.seal_view.silhouette(g, seat), g.seal_spirit) < 48: continue
		boss.p = seat
		return

func shards(g, a: Vector2, b: Vector2) -> int:
	var mask: = 0
	if crosses(a, b, g.seal_left): mask |= 1
	if crosses(a, b, g.seal_right): mask |= 2
	return mask & ~ cut

func swap(g, origin: Vector2):


	if g.phase_guard > 0 and not (g.tower_floor() == 9 and g.cues.teaching(g)): return
	if g.seal_locked:
		if g.crown.id >= 0 or g.island_region >= 0: return
		if g.stage == 1 and can_cut_book(g):
			g.complete_clone_seal(g.seal_spirit)
			return
		if g.stage == 2:
			if ember > 0 and crosses(origin, g.player, g.seal_right):
				ember = 0

				g.complete_clone_seal(g.player + Vector2.UP * EMBER_HEIGHT)
				return
			ember = 0
			lure = 1.8
		if g.stage != 4 or g.boss_phase != 1: return
		var mask: = shards(g, origin, g.player)
		if mask == 0: return
		cut |= mask
		last_cut = mask
		split_at = g.anim_time
		g.seal_relay = 2 if cut == 3 else 1
		g.sfx("snap")
		if cut == 3: g.complete_clone_seal(g.seal_left if mask & 1 else g.seal_right)
		return
	if opening <= 0 or g.boss_exposure <= 0: return
	var boss: Dictionary = g.mirror.boss(g)
	if not aligned(boss, origin, g.player): return
	strike_time = STRIKE_DURATION
	strike_origin = origin + Vector2.UP * 24
	strike_end = g.player + Vector2.UP * 24
	strike_center = boss.p + Vector2.UP * (72.0 if g.crown == g.upper else clampf(boss.r * 1.3, 38, 60))
	var spell: Dictionary = g.swap_spell()
	strike_element = spell.element
	strike_rank = g.evolution.tier(spell.power)
	opening = 0
	g.boss_exposure += BONUS_TIME
	g.boss_clock += BONUS_TIME
	g.mirror.element = strike_element
	strike_damage = 0
	g.mirror.feedback = STRIKE_MESSAGE
	g.mirror.feedback_time = 1.2
	g.mirror.close_call = false
	g.collection.pincer(g)
	g.damage_with_leech(boss, g.spell_damage(spell) * 1.5, 0.0)

func reporting(g) -> bool:
	return not g.seal_locked and not g.exit_open and g.boss_exposure > 0 and g.mirror.feedback_time > 0 and g.mirror.feedback == STRIKE_MESSAGE

func record_strike(g, boss: Dictionary, before: float, power: float):

	var gates: Array = g.boss_thresholds()
	var minimum: float = boss.max * gates[g.boss_phase] if g.boss_phase < gates.size() else 0.0
	strike_damage = maxf(0, before - maxf(boss.hp, minimum))
	if strike_damage > 0: g.pincer.launch(g, boss, power, minimum)



func tick_strike(g, dt: float):
	if strike_time <= 0: return
	if g.seal_locked or g.exit_open:
		strike_time = 0
		return
	var before: = strike_time
	strike_time = maxf(0, strike_time - dt)
	if before <= CONTACT_LEFT or strike_time > CONTACT_LEFT: return
	g.sfx("unison")
	if g.options84.skill_fx: g.impact_pulse = maxf(g.impact_pulse, 0.74 * g.spell_alpha())
	if g.options84.hitstop:
		g.hit_pause81 = maxf(g.hit_pause81, 0.062)
		g.hit_pause_cd81 = maxf(g.hit_pause_cd81, 0.28)

func strike_weight() -> float:
	if strike_time <= 0 or strike_time > CONTACT_LEFT: return 0.0
	var age: = CONTACT_LEFT - strike_time
	return 1.0 - smoothstep(0.045, 0.21, age)

func crosses(a: Vector2, b: Vector2, p: Vector2) -> bool:
	return a.distance_to(b) >= 64 and Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= 38

func draw_shards(g):
	var a: Vector2 = g.player
	var b: Vector2 = g.swap_path.seal_target(g)
	var mask: = shards(g, a, b) if g.double_active else 0
	if g.double_active: g.seal_art.thread(g, a, b, g.swap_path.seal_color(mask != 0, Color("b9ceffba")))
	for i in 2:
		var p: Vector2 = g.seal_left if i == 0 else g.seal_right
		if cut & (1 << i):
			if g.options84.skill_fx and g.anim_time - split_at < 0.32:
				g.seal_art.splinters(g, p, (g.anim_time - split_at) / 0.32)
			continue
		g.seal_art.shard(g, p, i, (mask & (1 << i)) != 0, true)


func strike_point(source: Vector2, progress: float) -> Vector2:
	var delta: = strike_center - source
	var normal: = delta.normalized().orthogonal()
	return source + delta * progress + normal * (sin(progress * PI) * minf(38, delta.length() * 0.27))



func ally_opacity(g) -> float:
	if strike_time > 0: return lerpf(1.0, 0.24, smoothstep(0, 0.2, strike_time))
	if g.double_active and g.boss_release.broken > 0: return lerpf(1.0, 0.3, smoothstep(0, 0.21, g.boss_release.broken))
	var crowd: = smoothstep(0, 0.28, g.feedback.swarm_left)
	if g.seal_locked: return 1.0 - 0.5 * crowd
	if not opportunity(g): return 1.0
	return lerpf(1.0, 0.5 - 0.22 * crowd, smoothstep(0, 0.22, minf(opening, g.boss_exposure)))



func draw_cut(g, axis: Vector2, burst: float, side: int, tint: Color):
	var d = g.draw_target
	var arc: = ease(burst, 0.49)
	var ray: = axis.rotated(side * (0.77 - 0.31 * arc))
	var wing: = ray.orthogonal() * side
	var radius: = 96 + 59 * arc
	var alpha: float = g.spell_alpha() * (1.0 - smoothstep(0.18, 1.0, burst))
	var shade: = tint.darkened(0.32)
	for sign_x in [-1, 1]:
		var edge: = PackedVector2Array()
		var back: = PackedVector2Array()
		for j in 13:
			var s: = j / 12.0
			var t: = lerpf(smoothstep(0.04, 1.0, burst) * 0.91, 1.0, s)
			var p: = strike_center + ray * (float(sign_x) * t * radius) - wing * (t * t * radius * 0.33)
			edge.append(p)
			back.append(p + wing * (sin(s * PI) * (19 - 13 * burst)))
		var outline: = edge.duplicate()
		back.reverse()
		outline.append_array(back)
		d.draw_polyline(outline, Color(INK, 0.83 * alpha), 6)
		d.draw_colored_polygon(outline, Color(tint, alpha))
		d.draw_polyline(back, Color(shade, alpha), 3)
		d.draw_polyline(edge, Color(Color.WHITE, alpha), 4)
		if g.options84.particles > 0:
			var spark: = edge[10] - wing * 15
			g.MoonUI.glint(g, spark, roundi(10 * alpha), Color(tint, alpha))
			g.MoonUI.glint(g, edge[6] + wing * 30, roundi(5 * alpha), Color(Color.WHITE, alpha))

func draw_strike(g):
	var d = g.draw_target
	var alpha: float = g.spell_alpha()
	var colors: Array = g.evolution.PALETTE[strike_element]
	var t: = clampf(1.0 - strike_time / STRIKE_DURATION, 0, 1)
	var travel: = minf(1, t / CONTACT_RATIO)
	var burst: = clampf(1.0 - strike_time / CONTACT_LEFT, 0, 1)
	var axis: = strike_origin.direction_to(strike_end)
	var span: float = [110, 94, 78, 64, 55][strike_rank]
	if alpha <= 0 or burst >= 0.99: return
	if g.options84.glow and burst > 0:
		var r: = 98.0 * (1.0 + burst)
		d.draw_texture_rect(g.GLOW_ART, Rect2(strike_center - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(g.COLORS[strike_element], alpha * 0.58 * (1 - burst)))
	for i in 2:
		var source: = strike_origin if i == 0 else strike_end
		var color: = Color(colors[i]).lightened(0.14)
		var tail: = maxf(0, travel - 0.64 + burst)
		if tail < travel:
			var trail: = PackedVector2Array()
			for j in 13:
				trail.append(strike_point(source, lerpf(tail, travel, j / 12.0)))
			d.draw_polyline(trail, Color(color, alpha * 0.24), 15)
			d.draw_polyline(trail, Color(color, alpha), 6)
			d.draw_polyline(trail, Color(Color.WHITE, alpha), 2)
		if travel < 1:
			g.evolution.spirit(g, strike_point(source, travel), strike_element, strike_rank, span, alpha, i)
		if strike_time > CONTACT_LEFT: continue
		draw_cut(g, axis, burst, 1 if i == 0 else -1, color)
	if strike_time <= CONTACT_LEFT:
		var count: int = 4 * int(g.options84.particles)
		var tint: Color = g.COLORS[strike_element].lightened(0.44)
		for j in count:
			var dir: = axis.rotated(TAU * j / count + 0.25 * burst)
			var point: = strike_center + dir * lerpf(24, 88, ease(burst, 0.45))
			g.evolution.glint(d, point, strike_element, 6 - 3 * burst, tint, alpha * (1 - burst))
		g.evolution.spirit(g, strike_center, strike_element, strike_rank, span * (1.32 - 0.5 * burst), alpha * (1 - smoothstep(0.12, 0.68, burst)))
		if burst < 0.35:
			g.MoonUI.glint(g, strike_center, roundi(28 * (1 - burst / 0.35)), Color(Color.WHITE, alpha))

const INK: = Color("17152f")
const CORAL: = Color("ff887b")



func pin_position(g, center: Vector2, boss: Vector2) -> Vector2:
	var sign_x: = 1.0 if center.x >= boss.x else -1.0
	var near_body: bool = absf(center.x - boss.x) < 135 and center.y < boss.y + 35 and center.y > boss.y - g.boss_release.head
	var preferred: = center + Vector2(0, -48)
	if near_body:
		preferred = Vector2(boss.x + sign_x * 146, clampf(preferred.y, boss.y - 96, boss.y - 29))
	for pos in [preferred, center + Vector2(0, 51), boss + Vector2( - sign_x * 146, -70), boss + Vector2(0, 68)]:
		var screen: Vector2 = g.cues.screen(g, pos)
		if g.compass.covered(screen) or g.compass.under_control(g.touch, screen): continue
		if screen.y < 150 or screen.y > 575 or screen.x < 60 or screen.x > 1220: continue
		if Rect2(Vector2(pos) - Vector2(93, 39), Vector2(186, 126)).has_point(g.player): continue
		return pos
	return preferred

func draw_flank(g, point: Vector2, boss: Vector2):
	var d = g.draw_target
	var center: = point.round()
	var marker: = pin_position(g, center, boss).round()
	var tip: = marker.direction_to(center)


	if absf(center.x - boss.x) < 86 and center.y < boss.y - 34 and center.y > boss.y - g.boss_release.head:
		var arrow: = marker + tip * (64 if g.touch.enabled else 56)
		var wing: = tip.orthogonal() * 9
		var shape: = PackedVector2Array([arrow - wing, arrow + tip * 9, arrow + wing])
		d.draw_polyline(shape, INK, 9)
		d.draw_polyline(shape, GOLD, 4)
	else:
		var end: = center - tip * 8
		d.draw_line(marker, end, INK, 7)
		d.draw_line(marker, end, GOLD, 3)
		var rim: = PackedVector2Array([center + Vector2(-25, 0), center + Vector2(0, -10), center + Vector2(25, 0), center + Vector2(0, 10), center + Vector2(-25, 0)])
		d.draw_colored_polygon(rim.slice(0, 4), INK)
		d.draw_polyline(rim, INK, 7)
		d.draw_polyline(rim, GOLD, 3)
		g.MoonUI.glint(g, center, 6, Color.WHITE)
	var socket: = Rect2(marker - Vector2(25, 22), Vector2(50, 44))
	g.cute_panel(socket.grow(3), INK, INK, 18, 1)
	g.cute_panel(socket, Color("302949"), GOLD, 16, 2)
	g.echo_art.draw(d, socket.grow(-2))


const BOOT: = [
	".wwwwww....",
	".gggggg....",
	"..aggaa....",
	"..aggwg....",
	"..aggggg...",
	"..aggggggg.",
	"..oaaaaaaa.",
	"..oo..oooo."]
func draw_approach(g, axis: Vector2):
	var d = g.draw_target
	var at: Vector2 = (g.player + Vector2.UP * 6 + axis * (thread_inset(axis) + 33)).round()
	var beat: = 0.5 + 0.5 * sin(10 * g.anim_time) if g.options84.skill_fx else 0.5
	for i in 2:
		var point: Vector2 = at + axis * (26 + 17 * i + beat * 5)
		var wing: = axis.orthogonal() * (10 - i * 2)
		var arrow: = PackedVector2Array([point + wing - axis * 6, point + axis * 3, point - wing - axis * 6])
		d.draw_polyline(arrow, INK, 10)
		d.draw_polyline(arrow, GOLD if i == 0 else GOLD.lerp(Color.WHITE, beat), 5)
	draw_boot(g, at - Vector2(0, roundf(beat * 3)), axis.x < 0)

func draw_boot(g, toe: Vector2, left: bool):
	var d = g.draw_target
	if left:
		g.upright98(toe, 0, Vector2(-1, 1))
		g.seal_art.tile(d, "opening_boot", BOOT, Vector2.ZERO, 3)
		g.transform83(Vector2.ZERO)
	else:
		g.seal_art.tile(d, "opening_boot", BOOT, toe, 3)



func thread_inset(dir: Vector2) -> float:
	var x: = 31.0 / maxf(0.001, absf(dir.x))
	var y: = (70.0 if dir.y < 0 else 10.0) / maxf(0.001, absf(dir.y))
	return minf(x, y)



func draw_thread(g):
	if g.boss_release.in_flight() and not g.swap_path.aiming: return
	var path = g.swap_path
	var preview: bool = path.flank_point.is_finite()
	if not g.options84.hints or not (preview or path.linked): return
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return
	var d = g.draw_target
	var a: Vector2 = g.player + Vector2.UP * 6
	var b: Vector2 = (path.flank_point if preview else path.target) + Vector2.UP * 6
	var dir: = a.direction_to(b)
	a += dir * thread_inset(dir)
	b -= dir * (22.0 if preview else thread_inset( - dir))
	if (b - a).dot(dir) < 8: return
	var risk: bool = path.danger and not preview
	var color: = CORAL if risk else MINT if path.strike_ready or queued else GOLD
	var middle: = Geometry2D.get_closest_point_to_segment(boss.p, a, b)
	var beat: = fposmod(g.anim_time * 1.7, 1.0) if g.options84.skill_fx else 0.5

	for source in [a, b]:
		var ray: Vector2 = middle.direction_to(source)
		var reach: float = source.distance_to(middle)
		var trim: = minf(55.0 / maxf(absf(ray.x), 0.001), g.boss_release.head / maxf( - ray.y, 0.001)) if ray.y < -0.35 else 0.0
		if reach - trim < 8: continue
		var stop: = middle + ray * trim
		d.draw_line(source, stop, Color(INK, 0.82), 7)
		if risk or preview or path.aiming:
			d.draw_dashed_line(source, stop, color, 3, 9, true)
		else: d.draw_line(source, stop, color, 3)
		if risk or reach - trim < 28: continue
		var point: Vector2 = source.lerp(stop, 0.19 + beat * 0.62)
		var wing: = ray.orthogonal() * 7
		var arrow: = PackedVector2Array([point + wing + ray * 5, point - ray * 3, point - wing + ray * 5])
		d.draw_polyline(arrow, INK, 8)
		d.draw_polyline(arrow, color, 4)
		if not preview: g.MoonUI.glint(g, point - ray * 4, 4, Color.WHITE)



func prompt_position(g, boss: Vector2) -> Vector2:
	var center: = boss.round() + Vector2(0, 54)
	var path = g.swap_path
	var landing: Vector2 = path.flank_point if path.flank_point.is_finite() else path.target
	var margin: = 121 if g.touch.enabled else 102
	var side: = 1 if g.player.x < boss.x else -1
	for delta: Vector2 in [Vector2.ZERO, Vector2(0, 65), Vector2(side * margin, 0), Vector2( - side * margin, 0),
			Vector2(176 * side, -105), Vector2(-176 * side, -105)]:
		var p: = center + delta
		var box: = Rect2(p - Vector2(margin, 36), Vector2(margin * 2, 160))
		if box.has_point(g.player) or box.has_point(g.double_position) or box.has_point(landing): continue
		var screen: Vector2 = g.cues.screen(g, p)
		if screen.y < 155 or screen.y > 566 or screen.x < 89 or screen.x > 1191: continue
		if g.compass.covered(screen) or g.compass.under_control(g.touch, screen): continue
		return p
	return center + Vector2(side * margin, 0)

func check_mark(d, p: Vector2, color: Color):
	d.draw_polyline(PackedVector2Array([p + Vector2(-10, -2), p + Vector2(-3, 5), p + Vector2(10, -8)]), color, 5)

func draw_sequence(g, center: Vector2, placed_now: bool):
	var d = g.draw_target
	var touch: bool = g.touch.enabled
	var step: = 48.0 if touch else 32.0
	var half: = step * 2 - 8
	var ink: = Color("302844")
	var accent: = MINT if placed_now else GOLD
	var box: = Rect2(center - Vector2(half, 24), Vector2(half * 2, 50))
	g.cute_panel(box.grow(3), INK, INK, 17, 1)
	g.cute_panel(box, ink, accent, 15, 2)
	var names: = ["Q", "R"]
	if touch: names = ["Flank", "Strike"] if g.options84.english else ["배치", "협공"]
	for i in 2:
		var on: bool = placed_now == (i == 1)
		var p: = center + Vector2(step * (2 * i - 1), -1)
		var w: = step - 13
		if on:
			g.cute_panel(Rect2(p - Vector2(w, 17), Vector2(2 * w, 34)), accent, Color.TRANSPARENT, 9, 0)
		if placed_now and i == 0:
			check_mark(d, p, MINT)
		else:
			g.text_center_fit(p + Vector2(0, 7), names[i], 2 * w - 3, 19 if touch else 24, INK if on else Color("c0bbd6"))
	var tip: = center + Vector2(3, 0)
	d.draw_polyline(PackedVector2Array([tip - Vector2(7, 7), tip, tip - Vector2(7, -7)]), accent, 4)

	var remaining: = minf(opening, g.boss_exposure) if placed_now else placement_window(g)
	var duration: float = g.BOSS_EXPOSURE_DURATION - (0.0 if placed_now else PLACE_DELAY)
	var width: = roundf((half - 9) * clampf(remaining / duration, 0, 1))
	g.cute_panel(Rect2(center + Vector2( - half + 6, 19), Vector2(2 * half - 12, 9)), INK, INK, 4, 1)
	if width > 0:
		g.cute_panel(Rect2(center + Vector2( - width, 21), Vector2(2 * width, 5)), CORAL if remaining < 0.6 else accent, Color.TRANSPARENT, 3, 0)

func draw_opening(g):
	if g.boss_release.in_flight() and not g.swap_path.aiming: return
	if g.seal_locked or g.room_clear or g.boss_exposure <= 0 or opening <= 0: return
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return
	var d = g.draw_target
	var path = g.swap_path
	var center: = prompt_position(g, boss.p)
	var color: = GOLD
	var key: = ""
	var checked: = false
	var interrupted: = false
	if g.options84.hints:
		if path.flank_point.is_finite():
			draw_flank(g, path.flank_point, boss.p)
			draw_sequence(g, center, false)
			return
		elif not path.approach_dir.is_zero_approx():
			draw_approach(g, path.approach_dir)
		elif canceled > 0 and not path.aiming and not path.strike_ready:
			interrupted = true
			color = CORAL
		elif path.danger:
			color = CORAL
		elif queued:
			color = MINT
			checked = true
		elif not path.aiming and not path.strike_ready and can_buffer(g):
			draw_sequence(g, center, true)
			return
		elif path.strike_ready:
			color = MINT
			key = ("Strike" if g.options84.english else "협공") if g.touch.enabled else "R"
		elif path.strike_aim(g):
			key = ("Release" if g.options84.english else "손 떼기") if g.touch.enabled else "R"
	var show_key: = checked or interrupted or not key.is_empty()
	var mid: = center + Vector2(0, 21) if show_key else center
	var ratio: = clampf(minf(opening, g.boss_exposure) / g.BOSS_EXPOSURE_DURATION, 0, 1)
	if checked: ratio = clampf(1.0 - g.double_recharge / PLACE_DELAY, 0, 1)
	var span: = roundf(52 * ratio)
	g.cute_panel(Rect2(mid - Vector2(56, 6), Vector2(112, 12)), INK, Color(color, 0.6), 6, 1)
	if span > 0: g.cute_panel(Rect2(mid - Vector2(span, 3), Vector2(span * 2, 6)), color, Color.TRANSPARENT, 3, 0)
	if not show_key: return
	var half: = 46 if g.touch.enabled and not key.is_empty() else 23
	var badge: = Rect2(center - Vector2(half, 20), Vector2(half * 2, 38))
	g.cute_panel(badge.grow(3), INK, INK, 14, 1)
	g.cute_panel(badge, color if path.strike_ready or checked or interrupted else INK, color, 11, 2)
	var pulse: = 3 * cos(g.anim_time * 8) if g.options84.skill_fx else 0.0
	for sign_x in [-1, 1]:
		var tip: = center + Vector2((half + 11 + pulse) * sign_x, -1)
		var wing: = PackedVector2Array([tip + Vector2(9 * sign_x, -10), tip, tip + Vector2(9 * sign_x, 10)])
		d.draw_polyline(wing, INK, 9)
		d.draw_polyline(wing, color, 4)
	if interrupted:
		var extent: = 9.0 + roundf(4 * smoothstep(0.23, CANCEL_TIME, canceled)) if g.options84.skill_fx else 9.0
		for side in [-1, 1]:
			var v: = Vector2(side, 1) * extent
			d.draw_line(center - v, center + v, INK, 5)
	elif checked:
		check_mark(d, center, INK)
	else:
		g.text_center_fit(center + Vector2(0, 6), key, half * 2 - 6, 19 if g.touch.enabled else 23, INK if path.strike_ready else color)
