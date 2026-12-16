extends RefCounted

const WINDOW: = 3.0
const TINT: = ["8eebff", "a7f6cf", "ffdf90", "ffad80"]
var count: = 0
var peak: = 0
var remaining: = 0.0
var flash: = 0.0
var saved: = 0.0
var cue_delay: = 0.0
var cue_pending: = false


const STAR_CAP: = 3
const REBATE: = 0.25
const RETURN_TIME: = 0.72
var refund: = 0.0
var return_left: = 0.0
const REACH: = 228.0
const GOLD: = Color("ffdc82")
const SKY: = Color("88f7ff")
var stars: = 0
var glow: = 0.0
var trails: Array[Dictionary] = []

# One challenge per three-floor encounter. Only actual swaps count.
const GOALS := [2, 4, 6, 8]
var pierced := 0
var prize_left := 0.0
var prize_text := ""

func goal(g) -> int:
	if not g.endless_mode or g.replay_id >= 0 or g.boss_spawned or g.exit_open or g.room_clear: return 0
	var index := floori((g.tower_floor() - 1) / 3.0)
	return GOALS[index] if index >= 0 and index < GOALS.size() else 0

func mastery_slot(g) -> int:
	var id: int = g.chest_ult
	if id < 0 or id in g.fused_ults or not g.guidebook.gaps(g, id, g.spells).is_empty(): return -1
	var levels: Array = g.mastery(g.spells)
	var need: int = g.mastery_need(g.recipe_shape(id)[0])
	var best := -1
	for i in g.spells.size():
		var el: int = g.spells[i].element
		if levels[el] < need and (best < 0 or levels[el] < levels[g.spells[best].element]):
			best = i
	return best

func pierce(g, hits: int) -> bool:
	var limit := goal(g)
	if hits <= 0 or pierced >= limit: return false
	pierced = mini(limit, pierced + hits)
	if pierced < limit: return false
	var slot := mastery_slot(g)
	if slot >= 0:
		var spell: Dictionary = g.spells[slot]
		spell["mastery_bonus"] = int(spell.get("mastery_bonus", 0)) + 1
		prize_text = ("Mastery +1" if g.options84.english else "숙련도 +1")
	else:
		g.shield_hp += 8
		prize_text = "Shield +8" if g.options84.english else "보호막 +8"
	prize_left = 1.8
	return true

func reset():
	pierced = 0
	prize_left = 0
	refund = 0
	return_left = 0
	stars = 0
	glow = 0
	trails.clear()
	count = 0
	remaining = 0
	flash = 0
	saved = 0
	cue_delay = 0
	cue_pending = false

func tick(dt: float):
	prize_left = maxf(0, prize_left - dt)
	glow = maxf(0, glow - dt)
	return_left = maxf(0, return_left - dt)
	if return_left == 0: refund = 0
	if glow == 0 and return_left == 0 and not trails.is_empty(): trails.clear()
	cue_delay = maxf(0, cue_delay - dt)
	flash = maxf(0, flash - dt)
	remaining = maxf(0, remaining - dt)
	if remaining == 0: count = 0

func tier() -> int:
	return 3 if count >= 30 else (2 if count >= 20 else (1 if count >= 10 else 0))

func kill(g):
	if not g.endless_mode or g.exit_open or g.boss_spawned or g.room_clear: return
	count += 1
	peak = maxi(peak, count)
	remaining = WINDOW
	if count % 5 == 0: stars = mini(stars + 1, STAR_CAP)
	if count != 5 and count % 10 != 0: return
	if flash <= 0: saved = 0
	flash = 0.8
	var before: float = g.clear_bonus
	g.clear_bonus = minf(g.MAX_CLEAR_BONUS, before + 1.0)
	saved += g.clear_bonus - before
	if cue_delay <= 0: cue_pending = true


func play_cue(g):
	if not cue_pending: return
	cue_pending = false
	if not g.exit_open and not g.boss_spawned:
		cue_delay = 0.65
		g.sfx("chain", [1.0, 1.12246, 1.25992, 1.49831][tier()])

func hud(g):
	if g.boss_spawned or g.exit_open or g.room_clear: return
	var limit := goal(g)
	var challenge: bool = g.options84.hints and pierced < limit
	if limit > 0 and (prize_left > 0 or (challenge and count < 5)):
		var complete := prize_left > 0
		var tint := GOLD if complete else SKY
		var en: bool = g.options84.english
		var title := ("Pierce %d/%d" if en else "교대 관통 %d/%d") % [pierced, limit]
		var detail := "Shield +8" if en else "보호막 +8"
		if complete:
			title = "Perfect!" if en else "관통 성공!"
			detail = prize_text
		elif mastery_slot(g) >= 0:
			detail = "Mastery +1" if en else "숙련도 +1"
		g.cute_panel(Rect2(873, 17, 131, 66), Color("191e38"), tint, 16, 1)
		g.text_center_fit(Vector2(938, 43), title, 116, 17, tint)
		g.text_center_fit(Vector2(938, 62), detail, 115, 14, Color("fff1ce"))
		g.draw_hud_resource(Rect2(888, 70, 101, 4), float(pierced) / limit, tint)
		return
	if count < 5: return
	var accent: = Color(TINT[tier()])
	var pulse: = maxf(0, (flash - 0.54) / 0.26)
	var box: = Rect2(873, 17, 131, 66)
	g.cute_panel(box, Color("191e38").lerp(accent, 0.16 * pulse), accent, 16, 1)
	var center: = box.get_center()
	g.text_center_fit(center + Vector2(0, -7), "연속  ×%d" % count, 116, 19 + roundi(4 * pulse), accent)
	var detail: = "최고  %d" % peak
	if flash > 0 and saved >= 0.05:
		detail = "보스  −%.1f초" % saved
	elif count >= peak:
		detail = "다음  ×%d" % ((floori(count / 10.0) + 1) * 10)
	if challenge:
		detail = ("Pierce %d/%d" if g.options84.english else "교대 관통 %d/%d") % [pierced, limit]
	elif stars < STAR_CAP and not (flash > 0 and saved >= 0.05):
		detail = ("Next star  ×%d" if g.options84.english else "다음 별  ×%d") % ((floori(count / 5.0) + 1) * 5)
	g.text_center_fit(center + Vector2(0, 12), detail, 115, 13, Color("fff1ce"))
	g.draw_hud_resource(Rect2(888, 70, 101, 4), remaining / WINDOW, accent)

func discharge(g, a: Vector2, b: Vector2, hits: int, element: int, power: float, paired: = false) -> int:
	refund = 0
	return_left = 0
	if stars == 0 or (hits == 0 and not paired) or not g.endless_mode or g.boss_spawned or g.exit_open or g.seal_locked or g.room_clear: return 0


	var struck: Dictionary = {}
	var width: float = g.swap_path.attack_width(g)
	var spent: = 0
	var paths: Array[Dictionary] = []
	for i in stars:
		var source: = a.lerp(b, (i + 0.5) / stars)
		for jump in (2 if hits >= 3 else 1):
			var reach: float = g.DOUBLE_REACH if paired and jump == 0 else REACH
			var best: = -1
			var score: = INF
			var launch: = source
			for j in g.enemies.size():
				var foe: Dictionary = g.enemies[j]
				if j in struck or foe.boss or foe.hp <= 0: continue
				var point: Vector2 = foe.p
				var start: = source
				if jump == 0 and not a.is_equal_approx(b):
					start = Geometry2D.get_closest_point_to_segment(point, a, b)
				var dist: = point.distance_squared_to(start)
				if dist > reach * reach: continue
				if jump == 0: dist += 0.35 * start.distance_squared_to(source)

				if g.swap_path.crosses(foe, a, b, false, width): dist += reach * reach + a.distance_squared_to(b) + 1
				if dist < score:
					score = dist
					best = j
					launch = start
			if best < 0: break
			struck[best] = true
			if jump == 0: spent += 1
			var enemy: Dictionary = g.enemies[best]
			var before: float = enemy.hp
			g.damage_with_leech(enemy, power * (0.85 if jump == 0 else 0.55), 0)
			g.double_damage += before - maxf(0, enemy.hp)
			enemy.flash = 0.16
			enemy.last_element = element
			source = enemy.p
			paths.append({"a": launch, "b": source, "jump": jump})
	if spent == 0: return 0
	stars -= spent
	trails = paths
	glow = 0.52
	return paths.size() - spent


func accelerate(g, bounces: int):
	if bounces <= 0: return
	var target: float = g.SWAP_COOLDOWN - REBATE * mini(STAR_CAP, bounces)
	if g.double_recharge <= target: return
	refund = g.double_recharge - target
	g.double_recharge = target
	g.tower_echo.cooldown_factor = target / g.SWAP_COOLDOWN
	return_left = RETURN_TIME

func draw_return(g, source: Vector2):
	var t: = clampf((RETURN_TIME - return_left - 0.25) / 0.4, 0, 1)
	if t <= 0 or t >= 1: return
	var d = g.draw_target
	var dest: Vector2 = g.player - Vector2(0, 22)
	var curve: Vector2 = source.lerp(dest, 0.5) + source.direction_to(dest).orthogonal() * 65
	var trail: = PackedVector2Array()
	for k in 9:
		var u: = maxf(0, t - (8 - k) * 0.032)
		trail.append(source.lerp(curve, u).lerp(curve.lerp(dest, u), u))
	var fade: = 1.0 - smoothstep(0.83, 1.0, t)
	d.draw_polyline(trail, Color(SKY, 0.22 * fade), 9, true)
	d.draw_polyline(trail, Color(SKY, 0.85 * fade), 2, true)
	var head: = trail[-1]
	d.draw_circle(head, 13, Color(GOLD, 0.29 * fade))
	g.twin.star(d, head, 10, Color(GOLD, fade))



func charge_badge(g):
	if stars == 0 or not g.endless_mode or g.state != "play" or g.boss_spawned or g.exit_open or g.room_clear or g.swap_path.aiming: return
	var p: Vector2 = g.cues.screen(g, g.double_position if g.double_active else g.player).round() - Vector2(0, 61)
	if g.compass.covered(p) or g.compass.under_control(g.touch, p): return
	var ready: bool = g.options84.hints and g.double_recharge <= 0 and not g.swap_path.danger
	var hot: bool = ready and ( not g.double_active or g.swap_path.hits > 0 or g.twin.ready(g))
	var c: = GOLD if hot else Color("d4c3ff")
	var half: = Vector2(26, 18) if ready else Vector2(26, 7)
	g.cute_panel(Rect2(p - half, half * 2), Color("19152e"), c, 9, 2)
	if ready:
		var key: = "R"
		if g.touch.enabled: key = "Tap" if g.options84.english else "탭"
		g.text_center_fit(p + Vector2(0, 3), key, 42, 18, c)
	for i in STAR_CAP:
		var q: = p + Vector2((i - 1) * 13, 10 if ready else 0)
		g.cute_panel(Rect2(q - Vector2(5, 2), Vector2(10, 4)), GOLD if i < stars else Color("56506c"), Color.TRANSPARENT, 2, 0)

func draw_stars(g):
	if not g.endless_mode or g.boss_spawned or g.exit_open or g.room_clear: return
	var d = g.draw_target
	for path in trails:
		if return_left > 0 and path.jump: draw_return(g, path.b - Vector2(0, 18))
		var t: = clampf((0.52 - glow - 0.09 * path.jump) / 0.4, 0, 1)
		if t <= 0 or t >= 1: continue
		var a: Vector2 = path.a - Vector2(0, 18)
		var b: Vector2 = path.b - Vector2(0, 18)
		var fade: = 1.0 - smoothstep(0.44, 1.0, t)
		var tint: = SKY if path.jump else GOLD
		var points: = PackedVector2Array()
		for k in 15:
			var u: = k / 14.0
			points.append(a.lerp(b, u) - Vector2(0, 38 * sin(PI * u)))
		d.draw_polyline(points, Color(tint, 0.23 * fade), 11, true)
		d.draw_polyline(points, Color(tint, 0.97 * fade), 3, true)
		var head: = points[mini(14, roundi(t * 36))]
		d.draw_circle(head, 17, Color(tint, 0.23 * fade))
		g.twin.star(d, head, 13, Color(tint, fade))
		for k in 5:
			var p: = b + Vector2.from_angle(k * TAU / 5.0) * (8 + 27 * t)
			d.draw_rect(Rect2(p.round(), Vector2.ONE * 4), Color(tint, fade))
