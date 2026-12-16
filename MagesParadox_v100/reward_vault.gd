extends RefCounted


const START: = Vector2(640, 541)
const GOLD: = Color("ffe3a6")
const Page: = preload("res://vault_ui.gd")
var escort: = preload("res://journal_pals.gd").Escort.new()
var gait: = preload("mage_stride.gd").new()
var pos: = START
var selected: = 1
var committed: = false
var time: = 0.0
var lift: = 0.0
var arrival: = false
var target: = Vector2.INF
var finger: = -1
var anchor: = Vector2.ZERO
var axis: = Vector2.ZERO
var dragged: = false

var chest_room := false
var climbing := false
const CACHE := Vector2(640, 336)
const OPEN_AT := Vector2(640, 414)

func tier(g) -> int:
	var growth = g.clone_growth
	return growth.cleared_floor - (growth.pending - 1) * g.TOWER_SPAN

func open_chest():
	if lift == 0: target = OPEN_AT

func approach_chest(g, dt: float):
	var prev := pos
	if lift == 0:
		var move: Vector2 = axis if finger >= 0 else g.move_input()
		if move != Vector2.ZERO:
			target = Vector2.INF
			pos = (pos + move.limit_length(1) * 340 * dt).clamp(Vector2(392, 394), Vector2(888, 557))
		elif target.is_finite():
			pos = pos.move_toward(target, 380 * dt)
		gait.advance(pos - prev)
		if pos.distance_to(OPEN_AT) > 32: return
		g.sfx("reward")
		gait.stop()
	lift += dt
	if lift >= 0.75:
		reset()
		climbing = true
		g.climb_save.capture(g)

func draw_chest_room(g):
	var room = g.title_menu.first_spell
	var en: bool = g.options84.english
	room.room(g, true)
	g.MoonUI.heading(g, 106, ("Floor %d · Echo Chest" if en else "%d층 · 분신의 상자") % tier(g), 31)
	g.centered(153, ("Ascend to floor %d · %d left" if en else "%d층 출발 · 남은 각성 %d회") % [g.tower_floor(), g.clone_growth.pending], 19, Page.LILAC)
	for side in [-1, 1]:
		room.lamp(g, CACHE + Vector2(side * 167, -15))
		for j in 9:
			g.draw_rect(Rect2(638 + side * 88, 333 + j * 27, 4, 17), Color(GOLD, 0.55))
	var t := smoothstep(0, 0.55, lift)
	g.draw_texture_rect(g.GLOW_ART, Rect2(CACHE - Vector2(158, 178), Vector2(316, 280)), false, Color(GOLD, 0.55 + t * 0.42))
	room.cache(g, CACHE, t)
	if lift > 0:
		var spirit := CACHE + Vector2.UP * (46 + t * 69)
		gait.draw(g, spirit, 0.17, Color("92ecff", t), gait.frame, false)
		for i in 8: Page.glint(g, spirit + Vector2.from_angle(TAU * i / 8 + time) * t * 65, 5, GOLD)
	g.draw_texture_rect(g.SOFT81, Rect2(pos - Vector2(38, 12), Vector2(76, 24)), false, Color("130d28de"))
	gait.draw(g, pos, 0.21, Color.WHITE, gait.frame, gait.left)
	var prompt := ("Walk to the chest · E / Space" if en else "상자로 걸어가거나 E / Space를 눌러 여세요")
	if g.touch.enabled: prompt = "Tap the chest" if en else "상자를 눌러 여세요"
	g.cute_panel(Rect2(360, 586, 560, 57), Color("17132ff2"), Color("766993"), 15, 2)
	g.centered(622, prompt, 20, GOLD)
	if lift > 0.5: g.draw_rect(Rect2(0, 0, 1280, 720), Color("17132f", smoothstep(0.5, 0.75, lift)))
const TOP := 186.0
const BASE := 541.0

func climb(g, dt: float):
	var movement: Vector2 = axis if finger >= 0 else g.move_input()
	if movement != Vector2.ZERO:
		target = Vector2.INF
	elif target.is_finite():
		movement = pos.direction_to(target)
	var old := pos
	var stride := 255.0 * dt
	if target.is_finite(): stride = minf(stride, pos.distance_to(target))
	pos += movement.limit_length(1) * stride
	pos.y = clampf(pos.y, TOP, BASE)
	var width := lerpf(104, 191, inverse_lerp(TOP, BASE, pos.y))
	pos.x = clampf(pos.x, 640 - width, 640 + width)
	if target.is_finite() and (pos.distance_to(target) < 1 or pos == old): target = Vector2.INF
	gait.advance(pos - old)
	if pos.y <= TOP:
		if g.clone_growth.pending > 0:
			# Shortcut stairs are inside the reward room, never advance the combat floor.
			reset()
			g.climb_save.capture(g)
		else:
			g.enter_exit(true)

func draw_stairs(g):
	var en: bool = g.options84.english
	g.title_menu.first_spell.room(g, true)
	g.draw_rect(Rect2(40, 40, 1200, 640), Color("110e29aa"))
	g.MoonUI.heading(g, 102, ("Floor %d  ·  Clone Altar" if en else "%d층 돌파  ·  분신 강화 제단") % (tier(g) if g.clone_growth.pending > 0 else g.tower_floor()), 30)
	g.draw_texture_rect(g.GLOW_ART, Rect2(396, 48, 488, 244), false, Color("ffd68b"))
	for i in 16:
		var y := TOP + i * 24
		var half := 130 + 6 * i
		var stone := Color("514779").lerp(Color("a397c5"), 1.0 - i / 16.0)
		g.draw_rect(Rect2(640 - half, y, half * 2, 24), Color("251d42"))
		g.draw_rect(Rect2(640 - half, y, half * 2, 16), stone)
		g.draw_rect(Rect2(640 - half, y + 14, half * 2, 2), Color("d4c6e6"))
		g.draw_rect(Rect2(582, y, 116, 22), Color("663455"))
		for side in [-1, 1]:
			g.draw_rect(Rect2(639 + side * 54, y, 2, 22), GOLD)
			g.draw_rect(Rect2(628 + side * half, y - 4, 24, 26), Color("403556"))
			g.draw_rect(Rect2(628 + side * half, y - 4, 24, 5), GOLD)
			if i % 4 == 0:
				g.title_menu.first_spell.lamp(g, Vector2(640 + side * half, y - 8))
		if i % 4 == 1:
			Page.glint(g, Vector2(640, y + 8), 6 + 2 * sin(time * 4 + i), GOLD)
	g.draw_texture_rect(g.GLOW_ART, Rect2(528, 108, 224, 122), false, Color("ffe0aa"))
	g.draw_texture_rect(g.SOFT81, Rect2(pos - Vector2(38, 12), Vector2(76, 24)), false, Color("130d28de"))
	gait.draw(g, pos, lerpf(0.16, 0.22, inverse_lerp(TOP, BASE, pos.y)), Color.WHITE, gait.frame, gait.left)
	g.cute_panel(Rect2(367, 592, 546, 52), Color("17132ff2"), Color("766993"), 16, 2)
	var prompt := ("Drag up or tap the landing" if en else "위로 드래그하거나 계단 꼭대기를 누르세요") if g.touch.enabled else ("W / ↑  ·  Walk up to the altar" if en else "W / ↑  ·  계단을 올라 제단으로 이동하세요")
	g.centered(625, prompt, 20, GOLD)

func draw_altar(g, p: Vector2, tint: Color, amount: float):
	for i in 3:
		var half := 48 - 7 * i
		var y := p.y + 14 - i * 10
		g.draw_rect(Rect2(p.x - half, y, half * 2, 11), Color("33254e"))
		g.draw_rect(Rect2(p.x - half, y, half * 2, 4), GOLD if i == 2 else Color("9683ba"))
	var gem := p - Vector2(0, 28 + sin(time * 3) * 3)
	g.draw_colored_polygon(PackedVector2Array([gem + Vector2.UP * 17, gem + Vector2.RIGHT * 12, gem + Vector2.DOWN * 17, gem + Vector2.LEFT * 12]), tint)
	Page.glint(g, gem, 7 + amount * 12, Color.WHITE)

func reset():
	chest_room = false
	climbing = false
	gait.reset()
	escort.reset()
	gait.row = gait.BACK
	pos = START
	selected = 1
	committed = false
	time = 0
	lift = 0
	arrival = false
	target = Vector2.INF
	finger = -1
	axis = Vector2.ZERO
	dragged = false

func chest(i: int) -> Vector2:
	return Vector2(640 + (i - 1) * 346, 377)

func hitbox(i: int) -> Rect2:
	return Rect2(chest(i) - Vector2(158, 92), Vector2(316, 138))

func walk_to(i: int):
	selected = i
	target = chest(i) + Vector2(0, 94)

func touch(g, event, p: Vector2):
	if committed: return
	if event is InputEventScreenTouch and event.pressed:
		if finger >= 0: return
		finger = event.index
		anchor = p
		dragged = false
		target = Vector2.INF
		if climbing or chest_room: return
		for i in 3:
			if hitbox(i).has_point(p): selected = i
	elif event.index == finger:
		if event is InputEventScreenDrag:
			var delta: = p - anchor
			if delta.length() > 12: dragged = true
			axis = (delta / 65).limit_length(1) if dragged else Vector2.ZERO
			return
		finger = -1
		axis = Vector2.ZERO
		if event.canceled or dragged or p.distance_to(anchor) > 30: return
		if chest_room:
			if p.distance_to(CACHE) <= 122 or p.y >= 580: open_chest()
			return
		if climbing:
			target = Vector2(640, clampf(p.y, TOP, BASE))
			return
		for i in 3:
			if hitbox(i).has_point(p) and hitbox(i).has_point(anchor):
				if selected == i and pos.distance_to(chest(i)) < 115:
					committed = true
				else: walk_to(i)
				g.touch.buzz(g)
				return
		target = p.clamp(Vector2(151, 423), Vector2(1129, 561))

func handle(g, event):
	if chest_room:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			open_chest()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var point: Vector2 = g.make_input_local(event).position
			if point.distance_to(CACHE) <= 122 or point.y >= 580: open_chest()
		return
	if climbing:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			target = Vector2(640, clampf(g.make_input_local(event).position.y, TOP, BASE))
		return
	if committed: return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT: walk_to(posmod(selected - 1, 3))
			KEY_RIGHT: walk_to((selected + 1) % 3)
			KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: committed = true
			KEY_1, KEY_2, KEY_3:
				selected = [KEY_1, KEY_2, KEY_3].find(event.keycode)
				committed = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		for i in 3:
			if hitbox(i).has_point(g.make_input_local(event).position):
				selected = i
				committed = true
	elif event is InputEventMouseMotion:
		for i in 3:
			if hitbox(i).has_point(g.make_input_local(event).position):

				if not target.is_finite(): selected = i

func tick(g, dt: float):
	escort.tick(pos.x, 640, dt)
	time += dt
	if chest_room:
		approach_chest(g, dt)
		return
	if climbing:
		climb(g, dt)
		return
	if not committed:
		var move: Vector2 = g.move_input()
		if finger >= 0: move = axis
		var prev: = pos


		if target.is_finite() and move.y == 0 and not Input.is_physical_key_pressed(KEY_A) and not Input.is_physical_key_pressed(KEY_D) and finger < 0 and g.touch.stick < 0: move.x = 0
		if move != Vector2.ZERO:
			target = Vector2.INF
			pos = (pos + move.limit_length(1) * dt * 365).clamp(Vector2(151, 423), Vector2(1129, 561))
		elif target.is_finite():
			pos = pos.move_toward(target, dt * 460)
			if pos == target: target = Vector2.INF
		if pos != prev and not target.is_finite():
			var nearest: = clampi(roundi((pos.x - 640) / 346.0) + 1, 0, 2)
			if nearest != selected:
				selected = nearest
				g.sfx("tap")
		gait.advance(pos - prev)
		return
	var goal: = chest(selected) + Vector2(0, 92)
	var old: = pos
	pos = pos.move_toward(goal, dt * 460)
	gait.advance(pos - old)
	if pos != goal: return
	gait.stop()
	gait.left = false
	gait.row = gait.BACK
	if lift == 0: g.sfx("reward")
	lift += dt
	if lift >= 0.82:
		arrival = true
		g.arrival_fx = 0.46
		g.clone_growth.claim(g, selected)

func draw(g):
	if chest_room:
		draw_chest_room(g)
		return
	if climbing:
		draw_stairs(g)
		return
	var c = g.clone_growth
	var room = g.title_menu.first_spell
	var en: bool = g.options84.english
	room.room(g, true)
	g.MoonUI.heading(g, 102, ("Floor %d  ·  Clone Altar" if en else "%d층 돌파  ·  분신 강화 제단") % tier(g), 30)
	# A single shared preview leaves the three physical altars visible.
	if lift == 0:
		var choice: int = c.offers[selected]
		var tint: Color = c.Preview.palette(c, choice)
		g.cute_panel(Rect2(277, 126, 726, 151), Color("17132ff2"), tint, 20, 2)
		c.Preview.draw(g, Vector2(446, 201), choice, true)
		var lines: Array = c.lines(g, choice, en)
		var pair: Array = c.recipe(choice)
		var title: String = c.name_for(g, choice)
		var synergy: Array = c.match_for(choice)
		if not pair.is_empty() and not synergy.is_empty() and synergy != pair:
			title += " + " + c.name_for(g, c.partner_id(synergy, choice))
		g.text_center_fit(Vector2(793, 157), title, 374, 23, GOLD)
		for j in lines.size(): g.text_center_fit(Vector2(793, 182 + j * 21), lines[j], 376, 17, Color("efeaff"))
		if not pair.is_empty():
			g.text_center_fit(Vector2(793, 231), c.route_hint(g, choice), 378, 18, GOLD)
			g.text_center_fit(Vector2(793, 255), pair[5 if en else 4], 378, 16, tint)
		else: c.pair_badge(g, choice, Vector2(793, 249))
	for i in 3:
		var p := chest(i)
		var id: int = c.offers[i]
		var hot := selected == i
		var color: Color = c.Preview.palette(c, id)
		var amount := smoothstep(0, 0.26, lift) if hot else 0.0
		if committed and not hot and lift > 0: continue
		var title: String = c.name_for(g, id)
		if not c.ranks.has(id) and not c.evolution(id).is_empty(): title = ("Evolve · " if en else "진화 · ") + title
		g.cute_panel(Rect2(p.x - 141, 288, 282, 40), Color("191633"), GOLD if hot else color, 14, 2)
		g.text_center_fit(Vector2(p.x + 10, 315), title, 222, 20, GOLD if hot else color)
		if not g.touch.enabled: Page.key(g, Vector2(p.x - 117, 308), str(i + 1), hot)
		g.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(112, 125), Vector2(224, 211)), false, Color(color, 0.74 if hot else 0.26))
		if hot:
			g.draw_set_transform(p + Vector2(0, 21), 0, Vector2(1, 0.29))
			for radius in [63, 71]: g.draw_arc(Vector2.ZERO, radius, 0, TAU, 44, GOLD, 2.5, true)
			g.draw_set_transform(Vector2.ZERO)
			for side in [-1, 1]:
				Page.glint(g, p + Vector2(side * 55, -4 + sin(time * 4) * 6), 6, GOLD)
				Page.glint(g, p + Vector2(side * 65, 13), 3, color)
		draw_altar(g, p, color, amount)
		if amount > 0:
			var icon: = p - Vector2(0, 19 + 52 * amount)
			icon = icon.lerp(pos - Vector2(0, 49), smoothstep(0.2, 0.56, lift))
			g.draw_circle(icon, 26, Color("201929"))
			g.draw_arc(icon, 26, 0, TAU, 36, color, 2, true)
			g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(icon - Vector2.ONE * 21, Vector2.ONE * 42), g.icon_cell(c.icon(g, id)))
	g.draw_texture_rect(g.SOFT81, Rect2(pos - Vector2(38, 12), Vector2(76, 24)), false, Color("130d28de"))
	g.collection.rewards.companion(g, escort.position(pos), 2.25, lift if lift > 0 else -1.0)
	gait.draw(g, pos, 90.0 / 440.0, Color.WHITE, gait.frame, gait.left)
	if not committed:
		var half: = 208 if g.touch.enabled else 224
		g.cute_panel(Rect2(640 - half, 579, 2 * half, 54), Color("17132ff2"), Color("584775"), 18, 1)
		if g.touch.enabled: g.centered(613, "Tap to approach · Tap again to learn" if en else "제단을 눌러 이동 · 한 번 더 눌러 강화", 20, Color("edeaff"))
		else:
			Page.key(g, Vector2(480, 606), "WASD")
			g.text_center_fit(Vector2(565, 613), "Walk" if en else "이동", 94, 20, Page.LILAC)
			Page.key(g, Vector2(690, 606), "Space", true)
			g.label_fit(Vector2(736, 613), "Enhance" if en else "분신 강화", 120, 20, GOLD)
	var beam: = maxf(1.0 - smoothstep(0, 0.52, time), smoothstep(0.14, 0.62, lift))
	if beam > 0:
		for i in 4:
			var width: = 18.0 + beam * (28 + 24 * i)
			g.draw_colored_polygon(PackedVector2Array([pos + Vector2( - width, 5), pos + Vector2(width, 5), Vector2(pos.x + width * 0.65, 0), Vector2(pos.x - width * 0.65, 0)]), Color(GOLD, beam * 0.16))
		for i in 32:
			var t: = fposmod(time * 0.88 + i * 0.287, 1)
			var star: = pos + Vector2(sin(i * 27) * 89, - t * 420)
			g.draw_rect(Rect2(star, Vector2(4, 9)), Color(Color.WHITE, sin(t * PI) * beam))
	var fade: = maxf(0.78 * (1 - smoothstep(0, 0.3, time)), smoothstep(0.47, 0.82, lift))
	if fade > 0: g.draw_rect(Rect2(0, 0, 1280, 720), Color(Color("fff5da"), fade))
