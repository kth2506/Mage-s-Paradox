extends RefCounted

const MINT: = Color("99f6dc")
const GOLD: = Color("ffe3a6")
const HOME: = Rect2(440, 560, 194, 48)
const GROW: = Rect2(646, 560, 194, 48)
const TRAIL_REACTION: = 0.85
enum {CROSS, REFLECT, TRAIL}
var showcase_left: = 0.0
var showcase_slot: = -1
var showcase_power: = false
var old_radius: = 0.0
const FIRST_CAST_DELAY := 1.6
const READ_TIME := 4.2
var reading := 0.0
var partner: = false
var returning: = false
var first_trail: = false
var finish_left: = 0.0
var reveal_left: = 0.0
var trail_from: = Vector2.ZERO
var trail_to: = Vector2.ZERO
var trail_element: = 0
var beats: = 0
var prompt: = ""
var age: = 0.0
var rest: = 0.0
var retry_at: = {}
var inaugural: = false
var hammer_tries: = 0
var show_result: = false
var cheapest: = 0
var affordable: = 0

func reset():
	reading = 0.0
	inaugural = false
	showcase_left = 0
	showcase_slot = -1
	returning = false
	first_trail = false
	finish_left = 0
	partner = false
	reveal_left = 0
	beats = 0
	retry_at.clear()
	prompt = ""
	age = 0
	rest = 0
	hammer_tries = 0
	show_result = false

func begin(g):
	if g.replay_id >= 0 or not g.endless_mode: return
	inaugural = g.tower_floor() == 1 and int(g.meta.runs) == 0 and not g.meta.lessons.has("started") and not g.meta.lessons.has("seal_lens")
	g.meta.lessons.started = true

	if opening(g) and not g.double_active:
		place_partner(g)
		if partner:
			g.floor_intro = 0.0
			reading = READ_TIME

func place_partner(g):
	var spot: Vector2 = g.double_landing()
	if g.player.distance_to(spot) >= 64 and g.enemies.any( func(e): return g.swap_path.crosses(e, g.player, spot, false, 6.0 * g.training.rank("width"))):
		g.double_position = spot
		g.double_faces_left = spot.x > g.player.x
		g.double_shot_clock = FIRST_CAST_DELAY
		g.double_active = true
		g.add_player_visual(spot, 1, "cast", 55, 0.4)
		g.sfx("cast")
		partner = true
		rest = 0
		prompt = "swap"
		age = 0

func holding_first_cast(g) -> bool:
	# Give a new player a short chance to hit the line before auto-fire does.
	return partner and g.elapsed < FIRST_CAST_DELAY and opening(g)

func eligible(g) -> bool:
	return inaugural and g.tower_floor() <= 9 and g.endless_mode and g.replay_id < 0 and g.options84.tutorial and g.options84.hints

func done(g, key: String):
	if g.endless_mode and g.replay_id < 0 and not g.meta.lessons.has(key):
		g.meta.lessons[key] = true
	if prompt == key:
		prompt = ""
		rest = 1.3

func blocked(g) -> bool:
	return not eligible(g) or g.boss_spawned or g.exit_open or g.room_clear or g.seal_locked or g.cues.key != "" or g.floor_intro > 0 or g.arrival_fx > 0 or g.notice_time83 > 0

func clone_tip(g, key: String) -> bool:
	if g.meta.lessons.has(key): return false
	if not retry_at.has(key): return true
	if prompt == key: return true
	if g.tower_floor() > 3 or g.elapsed < retry_at[key]: return false
	if key == "swap": return g.swap_path.enabled and g.swap_path.hits > 0
	return not g.enemies.is_empty()

func opening(g) -> bool:
	return eligible(g) and g.tower_floor() == 1 and g.swap_casts == 0 and not g.meta.lessons.has("swap") and not g.boss_spawned and not g.room_clear and not g.seal_locked


func preview_reward(g):
	if not eligible(g) or g.notice_time83 > 0: return
	var en: bool = g.options84.english
	match g.tower_floor():
		3: g.announce83("Beat the guardian for an Awakening Stone" if en else "3층 수호자를 쓰러뜨리고 분신 각성석을 얻으세요")
		6: g.announce83("Beat the guardian for a Swap Rune" if en else "6층 수호자를 쓰러뜨리고 교대 룬을 얻으세요")
		9: g.announce83("Beat the guardian for an Evolution Stone" if en else "9층 수호자를 쓰러뜨리고 분신 진화석을 얻으세요")

# A single borrowed cast on floor two. The saved use count prevents repeat casts
# after resuming. Never add the spell to the player's fused recipes here.
func borrowed(g) -> bool:
	return inaugural and g.endless_mode and g.replay_id < 0 and g.tower_floor() == 2 \
		and g.chest_ult in g.ACTIVE_ULTIMATES and g.ult_uses == 0 and g.fused_ults.is_empty() \
		and not g.seal_locked and not g.room_clear and not g.boss_spawned

func gather_choice(g):
	var remaining: int = g.needed() - g.xp
	if remaining <= 0: return
	# Count drops already travelling to the mage once. Difficulty and pet
	# bonuses apply to the batch, including any XP carried from the last star.
	var incoming := 0
	for item in g.gems:
		if item.kind == "xp" and (item.speed > 0 or item.get("magnetized", false)):
			incoming += int(item.value)
	for item in g.gems:
		if item.kind != "xp" or item.speed > 0 or item.get("magnetized", false): continue
		if g.projected_xp(incoming) >= remaining: break
		item.speed = 100.0
		incoming += int(item.value)

func holding_for_seal(g) -> bool:
	if inaugural and g.tower_floor() <= 3 and g.seal_locked: return true
	if g.cues.teaching(g):
		if g.phase_guard > 0 or g.cues.lesson.remaining > 0: return true
		if g.stage == 1 and g.book_turn == 0: return true
		if g.stage == 2 and (g.boss_link.ember > 0 or g.boss_link.lure > 0): return true
	if hammer_tries == 1 and g.tower_floor() == 3 and g.options84.tutorial:
		if g.boss_release.rebound.is_finite(): return true
		if g.teaching_seal() and not g.boss_counter_regions.is_empty():
			var mark: Dictionary = g.boss_counter_regions.front()
			if mark.get("lesson", false) and not mark.active: return true
	return false

func holding_for_cast(g) -> bool:
	return inaugural and g.tower_floor() <= 3 and g.ult_fx > 0

func opening_step(g, dt: float) -> bool:
	# Let the first ultimate and seal lesson play out before opening a card picker.
	if holding_for_cast(g) or holding_for_seal(g): return true
	if showcase_left > 0:
		showcase_left = maxf(0, showcase_left - dt)
		return showcase_left > 0

	if returning:
		if g.twin.paired:
			finish_left = 0.55
			returning = false
			first_trail = g.star_lane.armed(g) and eligible(g)
		elif g.twin.left <= 0 or not eligible(g) or not g.double_active or g.seal_locked:
			returning = false
	finish_left = maxf(0, finish_left - dt)


	if first_trail:
		if not eligible(g) or not g.star_lane.allowed(g):
			first_trail = false
		elif g.star_lane.flight > 0:
			finish_left = maxf(finish_left, g.star_lane.flight)
			first_trail = false
		elif g.star_lane.left <= g.star_lane.WINDOW - TRAIL_REACTION:
			first_trail = false
	if reveal_left > 0:
		reveal_left = maxf(0, reveal_left - dt)
		if beats == 0:
			for item in g.gems:
				if item.kind != "xp": continue
				var near: = Geometry2D.get_closest_point_to_segment(item.p, trail_from, trail_to)
				if near.distance_to(item.p) < 100: item.speed = maxf(100, item.speed)
		if beats < 3 and reveal_left <= 0.84 - 0.11 * beats:
			var point: = trail_from.lerp(trail_to, (beats + 1) * 0.25)
			g.add_player_visual(point, trail_element, "impact", 76, 0.35)
			beats += 1
	if reveal_left > 0 or returning or finish_left > 0 or first_trail: return true
	# A missed opening swap used to leave the first reward behind the player.
	# Pull only enough existing XP to reach the first choice.
	if inaugural and g.tower_floor() == 1 and g.level == 1 and g.elapsed >= FIRST_CAST_DELAY:
		gather_choice(g)
		if g.xp >= g.needed():
			partner = false
			return false
	if not opening(g) or g.elapsed >= 6.5:
		partner = false
		return false
	if not g.double_active and not g.swap_path.directing and g.elapsed >= 3.0 and g.touch.finger < 0 and not blocked(g):
		place_partner(g)

	return g.level == 1 and g.kills > 0 and (partner or not g.double_active)

func move_spark(g, shot: Dictionary):
	if not returning or g.twin.left <= 0 or not eligible(g) or not g.double_active or g.seal_locked:
		shot.life = 0
		return
	var to: Vector2 = g.double_position.lerp(g.player, shot.practice) - Vector2(0, 10)
	var t: = clampf(1.0 - g.double_recharge / g.twin.RESET, 0, 1)
	shot.p = shot.source.lerp(to, t) - Vector2(0, 38 * sin(PI * t))
	shot.v = g.double_position.direction_to(g.player) * 95
	shot.life = g.twin.left

func opening_hit(g, a: Vector2, b: Vector2, element: int, power: float):
	if not partner: return
	partner = false
	returning = g.twin.full
	if returning:
		g.rhythm.stars = maxi(1, g.rhythm.stars)



		var count: = clampi(g.twin.targets.size(), 1, clampi(int(a.distance_to(b) / 100), 1, 3))
		for i in count:
			var start: Vector2 = a.lerp(b, 0.5) if g.twin.targets.is_empty() else g.twin.targets[i]
			var weight: = float(i + 1) / (count + 1)
			g.shots.append({"practice": weight, "source": start, "p": start, "v": Vector2.UP,
				"life": g.twin.left, "r": 6.0, "damage": 0.0, "color": GOLD, "hostile": true,
				"weavable": true, "shape": "Bolt", "element": element})


	trail_from = a
	trail_to = b
	trail_element = element
	beats = 0
	reveal_left = 0.95
	if g.options84.hitstop: g.hit_pause81 = 0.085
	if g.twin.targets.is_empty(): return

	for foe in g.enemies:
		if foe.hp <= 0 or foe.boss or foe.elite: continue
		var closest: = Geometry2D.get_closest_point_to_segment(foe.p, a, b)
		if closest.distance_to(foe.p) > 75 + foe.r: continue
		g.damage_with_leech(foe, power, 0)
		foe.last_element = element
		foe.flash = 0.15

func candidate(g) -> String:
	if returning or finish_left > 0 or first_trail: return ""
	if partner and opening(g) and g.double_active and not g.swap_path.aiming: return "swap"
	var seen: Dictionary = g.meta.lessons
	if borrowed(g) and not seen.has("borrow") and (g.chest_ult == 15 or g.ultimate_targets(g.chest_ult) > 0):
		return "borrow"
	if not seen.has("walk") and g.tower_floor() == 1: return "walk"
	var pet = g.collection.rewards.combat
	if g.tower_floor()<=2 and not seen.has("pet_hit") and pet.active(g,g.collection.rewards) and pet.feet.is_finite() and (pet.hits>0 or prompt=="pet_hit"): return "pet_hit"
	if not seen.has("shop"):
		var shop: int = g.services.find("Shop")
		if shop >= 0 and g.player.distance_to(g.SERVICE_POINTS[shop]) <= 165: return "shop"
	if not seen.has("merge") and g.ultimate_notice <= 0 and g.last_unlocked >= 0 and g.ultimate_kind(g.spells) < 0 and not g.available_ults(g.spells).is_empty():
		return "merge"
	if not seen.has("cast") and g.ult_cooldown <= 0 and g.fusion_reward.id < 0:
		var id: int = g.ultimate_kind(g.spells)
		if id >= 0 and (id == 15 or g.ultimate_targets(id) > 0): return "cast"
	if g.elapsed >= 6 and g.double_recharge <= 0 and not g.swap_path.aiming:
		if not g.double_active and clone_tip(g, "summon"): return "summon"
		if g.double_active and clone_tip(g, "swap"): return "swap"
		if g.double_active and seen.has("swap") and not seen.has("loop") and g.elapsed > 10 and g.twin.left <= 0 and g.enemies.size() >= 3 and g.player.distance_to(g.double_position) <= 540:
			if prompt == "loop" or not retry_at.has("loop"): return "loop"
	return ""

func tick(g, dt: float):
	if g.moving and not g.meta.lessons.has("walk"): done(g, "walk")
	rest = maxf(0, rest - dt)
	if blocked(g) or rest > 0:
		prompt = ""
		return
	var next: = candidate(g)
	if prompt != next:
		prompt = next
		if retry_at.has(next): retry_at[next] = INF
		age = 0
	if prompt == "": return
	age += dt
	if age < 3.4: return
	if prompt in ["summon", "swap", "loop"]:

		if not retry_at.has(prompt): retry_at[prompt] = g.elapsed + 10.0
		prompt = ""
		rest = 1.3
	else: done(g, prompt)

func hammer(g):
	hammer_tries += 1

func speed(g, dt: float) -> float:
	# Only the first stationary lineup gets extra reading time. Never slow a later stop.
	if reading > 0:
		if not holding_first_cast(g) or not g.options84.hitstop or not g.double_active \
				or not g.move_input().is_zero_approx() or g.swap_path.directing or g.touch.finger >= 0:
			reading = 0.0
		else:
			reading = maxf(0.0, reading - dt)
			return FIRST_CAST_DELAY / READ_TIME
	return g.cues.lesson.speed(g, dt)

func bubble(g, p: Vector2, words: String, tint: Color):
	var width: = clampf(g.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 44, 156, 410)
	var center: = p.clamp(Vector2(width / 2 + 10, 128), Vector2(1270 - width / 2, 594))
	var box: = Rect2(center - Vector2(width / 2, 21), Vector2(width, 42))
	g.cute_panel(box, Color("1a1936", 0.96), tint, 18, 2)
	g.text_center_fit(center + Vector2(0, 7), words, width - 18, 19, tint)

func showing_trail(g) -> bool:
	return first_trail and g.state == "play" and (g.twin.queued or g.star_lane.ready(g)) and g.star_lane.guiding(g)

func cross_tip(g) -> bool:
	return partner and prompt == "swap" and not g.swap_path.aiming and not blocked(g)

func tip_position(player: Vector2, clone: Vector2) -> Vector2:
	# Place the prompt beside a vertical crossing, above or below a horizontal one.
	var delta := clone - player
	var x := 158 if delta.x <= 0 else -158
	var y := 112 if delta.y <= 0 else -112
	var offsets := [Vector2(x, 0), Vector2(-x, 0), Vector2(0, y), Vector2(0, -y)]
	if absf(delta.x) >= absf(delta.y): offsets = [offsets[2], offsets[3], offsets[0], offsets[1]]
	var anchor := player - Vector2(0, 26)
	var other := clone - Vector2(0, 26)
	var best := anchor
	var clearance := -INF
	for offset in offsets:
		var pos := (anchor + Vector2(offset)).clamp(Vector2(118, 148), Vector2(1000, 542))
		var near := Geometry2D.get_closest_point_to_segment(pos, anchor, other)
		var gap := ((pos - near) / Vector2(132, 68)).abs()
		var score := maxf(gap.x, gap.y)
		if score >= 1: return pos
		if score > clearance:
			best = pos
			clearance = score
	return best

func swap_tip(g, step: int):
	var en: bool = g.options84.english
	var back: = step == REFLECT
	var queued: bool = step != CROSS and g.twin.queued
	var tint: Color = g.star_lane.SKY if step == TRAIL else GOLD if back else MINT
	var key: = ("Tap" if en else "탭") if g.touch.enabled else "R"
	var label: = "Swap" if en else "분신과 교대"
	if step == TRAIL:
		label = g.star_lane.label(g, true)
		if queued: label = "Queued" if en else "돌진 예약"
	elif back:
		label = "Again!" if en else "한 번 더!"
		if queued: label = "Queued" if en else "반사 예약"
	elif g.swap_path.hits > 0:
		label = ("Pierce ×%d" if en else "관통 ×%d") % g.swap_path.hits
	var hero: Vector2 = g.cues.screen(g, g.player)
	var pos := tip_position(hero, g.cues.screen(g, g.double_position))
	var box: = Rect2(pos - Vector2(93, 24), Vector2(186, 48))
	g.cute_panel(box, Color("17152c", 0.97), tint, 19, 2)
	var cap: = Rect2(pos - Vector2(83, 15), Vector2(44, 29))
	if not queued:
		g.cute_panel(cap, tint, tint, 10, 1)
		g.text_center_fit(cap.get_center() + Vector2(0, 6), key, 39, 18, Color("1e162f"))
	if step != CROSS: g.twin.star_sprite(g, pos + Vector2(-48 if queued else -18, 0))
	g.text_center_fit(pos + Vector2(14 if queued else 21 if step == CROSS else 38, 7), label, 108 if step == CROSS else 88, 19, tint)
	if step != CROSS and not queued:
		var fraction: float = g.star_lane.left / g.star_lane.WINDOW if step == TRAIL else g.twin.left / g.twin.WINDOW
		g.draw_rect(Rect2(pos + Vector2(-73, 21), Vector2(146 * minf(1.0, fraction), 4)), tint)
	if queued: return
	var pulse: = 0.75 + 0.23 * sin(g.anim_time * 9)
	if g.touch.enabled:
		g.draw_arc(g.touch.CLONE, 79, 0, TAU, 56, Color(tint, pulse), 3)
	else:
		g.cute_panel(g.HUD_SWAP.grow(4), Color.TRANSPARENT, Color(tint, pulse), 17, 3)

# The two lights trade places on the first crossing, just like the mages.
func draw_crossing(g):
	if reveal_left <= 0 or not inaugural or g.state != "play" or not g.options84.skill_fx or g.options84.particles == 0: return
	var a: Vector2 = g.cues.screen(g,trail_from) + Vector2.UP*25
	var b: Vector2 = g.cues.screen(g,trail_to) + Vector2.UP*25
	var normal := a.direction_to(b).orthogonal()
	var t := 1.0-reveal_left/0.95
	for side in [-1,1]:
		var tint := MINT if side == 1 else GOLD
		for j in 7:
			var u := clampf(t*1.35-j*0.035,0,1)
			var point: Vector2 = a.lerp(b,u if side == 1 else 1-u) + normal * (side*29*sin(PI*u))
			g.MoonUI.glint(g,point,8-j,Color(tint,(1-j/7.0)*sin(PI*u)))

func draw(g):
	draw_crossing(g)
	if g.swap_path.aiming and prompt in ["summon", "swap"]: return
	if showing_trail(g):
		swap_tip(g, TRAIL)
		return
	if returning and g.state == "play" and not g.swap_path.aiming and eligible(g) and (g.twin.ready(g) or g.twin.can_queue(g)):
		swap_tip(g, REFLECT)
		return
	if prompt == "" or g.state != "play" or blocked(g): return
	if prompt == "borrow" and g.HUD_MAGIC.has_point(g.ui_cursor.position) and not g.touch.enabled: return
	if partner and prompt == "swap":
		swap_tip(g, CROSS)
		return
	var touch: bool = g.touch.enabled
	var en: bool = g.options84.english
	var pulse: = 0.68 + 0.3 * sin(age * 6)
	var player: Vector2 = g.cues.screen(g, g.player)
	var point: = Vector2.ZERO
	var words: = ""
	match prompt:
		"pet_hit":
			var r = g.collection.rewards
			if not r.combat.active(g,r) or not r.combat.feet.is_finite(): return
			point = g.cues.screen(g,r.combat.feet)+Vector2(0,-98)
			var skill: Array = r.combat.TRAITS[r.combat.current(g)-r.FIRST]
			words = ("Every 3 hits · " if en else "세 번 맞히면 발동 · ")+str(skill[int(en)])
		"loop":
			point = player + Vector2(0, 94 if g.double_position.y <= g.player.y else -112)
			if g.star_loop.preview > 0: return
			words = "Circle the enemies" if en else "적을 감싸며 달려 봐"
		"walk":
			point = Vector2(180, 404) if touch else player + Vector2(0, 77)
			if touch:
				g.draw_arc(g.touch.PAD, 90, 0, TAU, 48, Color(MINT, pulse), 3)
				words = "Drag to move · Auto attack" if en else "드래그로 이동 · 공격은 자동"
			else:
				words = "WASD · Move · Auto attack" if en else "WASD 이동 · 공격은 자동"
		"summon", "swap", "cast", "borrow":
			var cast: = prompt in ["cast","borrow"]
			var button: Vector2 = (g.touch.MAGIC if cast else g.touch.CLONE) if touch else (Vector2(801, 680) if cast else Vector2(941, 671))
			if touch:
				g.draw_arc(button, 54 if cast else 74, 0, TAU, 56, Color(MINT, pulse), 4)
			else:
				var slot: Rect2 = g.HUD_MAGIC if cast else g.HUD_SWAP
				g.cute_panel(slot.grow(4), Color.TRANSPARENT, Color(MINT, pulse), 17, 3)
			point = button - Vector2(0, 119 if touch else 99)
			if prompt == "borrow":
				words = "Borrow your future ult · 1 use" if en else "미래의 내 궁극기 · 1회 체험"
				if g.collection.rewards.combat.guest>=0:
					words = "Cast to befriend your guest" if en else "궁극기 체험 · 마지막 파동에 친구 합류"
			elif cast: words = "Unleash ultimate" if en else "궁극기 발동"
			elif prompt == "swap":
				if g.swap_path.hits > 0: words = "Swap to hit enemies" if en else "교대로 적을 관통해!"
				else: words = "Swap places with your clone" if en else "분신과 자리 바꾸기"
			else: words = "Summon a fighting clone" if en else "함께 싸울 분신 소환"
			words = (("Tap" if en else "탭") if touch else ("Space" if cast else "R")) + "  ·  " + words
		"shop":
			point = g.cues.screen(g, g.SERVICE_POINTS[g.services.find("Shop")]) + Vector2(0, -155)
			words = ("Tap · Shop" if en else "탭 · 상점 열기") if touch else ("E · Shop" if en else "E · 상점 열기")
			if g.touch.interaction(g) != "상점":
				words = "Move closer to shop" if en else "상점에 가까이 가 봐"
			elif touch: g.draw_arc(g.touch.USE, 54, 0, TAU, 40, Color(MINT, pulse), 3)
		"merge":

			if touch and g.touch.interaction(g) == "합성":
				g.draw_arc(g.touch.USE, 54, 0, TAU, 40, Color(GOLD, pulse), 3)
			return
	bubble(g, point, words, GOLD if prompt == "merge" else MINT)

func play_pick(g, card: Dictionary, previous_radius: float):
	if card.kind not in ["geometry", "power"] or not comparing(g) or g.tower_floor() != 1: return

	g.spells[card.slot].clock = 0.0
	if g.double_active:
		g.echo_slot = card.slot
		g.double_shot_clock = 0.0
		showcase_slot = card.slot
		showcase_power = card.kind == "power"
		old_radius = previous_radius
		showcase_left = 1.1
		rest = maxf(rest, showcase_left)



func show_volley(g, origin: Vector2, count: int, echo: bool):
	if not g.options84.skill_fx or g.options84.particles == 0 or g.seal_locked: return
	var shots: Array = g.shots.slice( - count)
	g.add_player_visual(origin, shots[0].element, "first_volley", 0, 0.55)
	var v: Dictionary = g.spell_visuals.back()
	v.volley = shots
	v.focus = showcase_power
	v.companion = echo

func draw_volley(g, v: Dictionary, t: float):
	if g.options84.particles == 0 or g.seal_locked: return
	var tint: Color = MINT if v.companion else Color(g.bloom.INK[v.element])
	var alpha: float = (1.0 - smoothstep(0.38, 1.0, t)) * (0.74 if v.companion else 1.0)
	var d = g.draw_target
	for shot in v.volley:
		var end: Vector2 = shot.p
		var delta: Vector2 = end - v.p
		if delta.length_squared() < 16: continue
		var start: Vector2 = end - delta.limit_length(136)
		var tip: Color = GOLD if v.focus else tint.lightened(0.5)
		d.draw_line(start, end, Color(tint, 0.27 * alpha), 11 if v.focus else 6)
		d.draw_line(start, end, Color(tip, 0.94 * alpha), 4 if v.focus else 2)
		if v.focus: d.draw_line(start, end, Color(Color.WHITE, alpha), 1)
		if shot.life <= 0: g.twin.star(d, end, 8 if v.focus else 5, Color(tip, alpha))

func comparing(g) -> bool:
	if g.state != "upgrade" or g.level != 2 or g.guardian_reward_pending or not eligible(g) or g.meta.lessons.has("compare"): return false
	return g.choices.size() >= 2 and g.choices[0].kind == "geometry" and g.choices[0].value in ["shot_bonus", "size_bonus"] and g.choices[1].kind == "power" and g.choices[0].slot == g.choices[1].slot

func result(g):
	show_result = eligible(g) and not g.retired and not g.meta.lessons.has("result")
	if not show_result: return
	done(g, "result")
	cheapest = 999999
	affordable = 0
	for id in g.meta_catalog_order:
		if g.rank46(id) >= g.META_CAP[id]: continue
		var price: int = g.meta_price(id)
		cheapest = mini(cheapest, price)
		if g.meta.shards >= price: affordable += 1
	show_result = cheapest < 999999

func draw_result(g):
	if not show_result or not g.options84.hints:
		g.cute_button(g.RESULT_HOME, "성소로 돌아가기")
		return
	var en: bool = g.options84.english
	g.cute_button(HOME, "Home" if en else "성소로")
	if affordable:
		g.cute_button(GROW, ("Upgrades · %d" if en else "영구 강화 · %d종 가능") % affordable)
	else:
		g.cute_button(GROW, ("%d more shards" if en else "강화까지 파편 %d개") % (cheapest - g.meta.shards))

func open_upgrades(g, p: Vector2) -> bool:
	if not show_result or not g.options84.hints or not GROW.has_point(p): return false
	g.state = "meta"
	g.sanctuary.category = 1 if affordable else 0
	g.sanctuary.cheap = true
	g.sanctuary.clear_scroll(g)
	return true
