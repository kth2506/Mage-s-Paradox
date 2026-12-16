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

func reset():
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
	return Rect2(chest(i) - Vector2(158, 244), Vector2(316, 277))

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
		for i in 3:
			if hitbox(i).has_point(p) and hitbox(i).has_point(anchor):
				selected = i
				committed = true
				g.touch.buzz(g)
				return
		target = p.clamp(Vector2(151, 423), Vector2(1129, 561))

func handle(g, event):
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
	var c = g.clone_growth
	var room = g.title_menu.first_spell
	var en: bool = g.options84.english
	room.room(g, true)
	g.MoonUI.heading(g, 102, ("Floor %d  ·  Clone Awakening" if en else "%d층 돌파  ·  분신 각성") % c.cleared_floor, 30)
	for i in 3:
		var p: = chest(i)
		var id: int = c.offers[i]
		var hot: = selected == i
		var color: Color = c.Preview.palette(c, id)
		var amount: = smoothstep(0, 0.26, lift) if hot else 0.0
		if committed and not hot and lift > 0: continue
		if lift > 0:
			g.text_center_fit(Vector2(p.x, 242), c.name_for(g, id), 285, 25, GOLD)
			for side in [-1, 1]:
				Page.glint(g, Vector2(p.x + side * 108, 234), 6, color)
		else:
			var r: = hitbox(i)
			r.size.y = 196
			var x: = p.x
			var tone: = GOLD if hot else Color("716a95")
			g.cute_panel(r, Color("1c1934").lerp(color, 0.1 if hot else 0.02), tone, 18, 3 if hot else 1)
			c.Preview.draw(g, Vector2(x, 199), id, hot)
			c.pair_badge(g, id, Vector2(x, 133))
			if not g.touch.enabled: Page.key(g, Vector2(x - 131, 155), str(i + 1), hot)
			g.text_center_fit(Vector2(x, 277), c.name_for(g, id), 276, 22, color)
			var desc: Array = c.lines(g, id, en)
			for j in desc.size():
				var size: int = g.CombatHUD.fit_size(g, desc[j], 292, 17)
				g.text_center_fit(Vector2(x, 298 + 21 * j + (10 if desc.size() == 1 else 0)), desc[j], 292, size, Color("f2ecff"))
		g.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(112, 125), Vector2(224, 211)), false, Color(color, 0.74 if hot else 0.26))
		if hot:
			g.draw_set_transform(p + Vector2(0, 21), 0, Vector2(1, 0.29))
			for radius in [63, 71]: g.draw_arc(Vector2.ZERO, radius, 0, TAU, 44, GOLD, 2.5, true)
			g.draw_set_transform(Vector2.ZERO)
			for side in [-1, 1]:
				Page.glint(g, p + Vector2(side * 55, -4 + sin(time * 4) * 6), 6, GOLD)
				Page.glint(g, p + Vector2(side * 65, 13), 3, color)
		room.cache(g, p, amount)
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
		if g.touch.enabled: g.centered(613, "Drag to walk  ·  Tap to open" if en else "드래그로 이동   ·   상자를 눌러 열기", 20, Color("edeaff"))
		else:
			Page.key(g, Vector2(480, 606), "WASD")
			g.text_center_fit(Vector2(565, 613), "Walk" if en else "이동", 94, 20, Page.LILAC)
			Page.key(g, Vector2(690, 606), "Space", true)
			g.label_fit(Vector2(736, 613), "Open" if en else "상자 열기", 120, 20, GOLD)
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
