extends RefCounted


const Reunion := preload("res://reunion.gd")
var reunion := Reunion.new()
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
const Stone := preload("res://moon_stone.gd")
var target: = Vector2.INF
var finger: = -1
var anchor: = Vector2.ZERO
var axis: = Vector2.ZERO
var dragged: = false

const Region := preload("res://sanctuary_region.gd")
const TOP := 194.0
const BASE := 469.0
const MAGIC := Rect2(827, 54, 368, 87)
const STYLE := Rect2(827, 145, 368, 44)
var climbing := false
var shortcut := false
var reward := -1
var ceremony := preload("res://link_ceremony.gd").new()

func open_stairs(id: int):
	climbing = true
	reward = id
	committed = false
	lift = 0
	time = 0
	finger = -1
	axis = Vector2.ZERO
	target = Vector2.INF

func magic(g, p: Vector2) -> bool:
	if not shortcut or climbing or committed: return false
	if MAGIC.has_point(p):
		var list: Array = g.ACTIVE_ULTIMATES.duplicate()
		list.append(-1)
		var step := -1 if p.x < MAGIC.position.x + 58 else 1
		g.set_start_magic(list[posmod(list.find(g.chest_ult) + step, list.size())], -1)
	elif STYLE.has_point(p) and g.chest_ult >= 0:
		var slot: int = g.atelier.flex_slot(g.chest_ult)
		var form: int = g.atelier.chest_forms(g.chest_ult, g.chest_focus)[slot]
		g.set_start_magic(g.chest_ult, (form + 1) % 3)
	else: return false
	g.sfx("tap")
	g.climb_save.capture(g)
	return true

func climb(g, dt: float):
	var move: Vector2 = axis if finger >= 0 else g.move_input()
	if move != Vector2.ZERO: target = Vector2.INF
	var old := pos
	if target.is_finite():
		pos.y = move_toward(pos.y, target.y, 240 * dt)
		if pos.y == target.y: target = Vector2.INF
	else:
		pos.y = clampf(pos.y + move.y * 240 * dt, TOP, BASE)
	pos.x = lerpf(640, altar(selected).x, inverse_lerp(TOP, BASE, pos.y))
	gait.advance(pos - old)
	if pos.y < old.y and g.apprentice.chapter(g) >= 0:
		for beat in [0.10, 0.28, 0.86]:
			var step_y := lerpf(BASE, TOP, beat)
			if old.y > step_y and pos.y <= step_y: g.sfx("tap")
	if pos.y <= TOP: g.passage.begin(g,true)

func half_reward(g) -> bool:
	return climbing and not shortcut and g.exit_open and g.tower_floor()==180 and g.skins.Orbit.HALF in g.meta.skins

func half_button() -> Rect2:
	return Rect2(100 if selected==0 else 848,399,332,54)

func wear_half(g):
	g.skins.selected = g.skins.Orbit.HALF
	g.skins.equip(g)

func draw_stairs(g):
	var en: bool = g.options84.english
	Stone.bridge(g,self)
	if g.options84.glow: g.draw_texture_rect(g.GLOW_ART, Rect2(490, 85, 300, 190), false, Color(Region.LIGHT[Region.hall(g)],0.5))
	g.apprentice.stairs(g,self)
	if half_reward(g):
		var button := half_button()
		var x := button.get_center().x
		Stone.panel(g,Rect2(x-209,148,418,318),Color("15132ef5"),GOLD)
		g.text_center_fit(Vector2(x,189),"Half Moon · Unlocked" if en else "반월 대례복 · 반월의 궤도 해금",382,23,GOLD)
		g.skins.preview(g,Vector2(x,334),0.30,g.skins.Orbit.HALF)
		g.text_center_fit(Vector2(x,374),"Charged swap · Origin burst at 50%" if en else "완충 교대 시 출발점에도 50% 위력으로 폭발",393,17,Color("bdeaff"))
		var equipped: bool = g.meta.skin==g.skins.Orbit.HALF
		var label := ("Equipped" if en else "착용 중") if equipped else ("Equip now" if en else "지금 착용")+("" if g.touch.enabled else " · E")
		g.cute_button(button,label,true,not equipped)
	elif not shortcut and g.exit_open and g.tower_floor() in [30,60,90,120,150]:
		var stage := int(g.tower_floor()/30)
		var x := half_button().get_center().x
		Stone.panel(g,Rect2(x-209,148,418,298),Color("15132ef5"),GOLD)
		g.text_center_fit(Vector2(x,191),("%d° · " % (stage*30))+g.skins.tailor.NAMES[stage][int(en)],380,24,GOLD)
		g.skins.preview(g,Vector2(x,354),0.33,g.meta.skin,stage)
		var note := "Outfit · Available in Skins" if en else "스킨 상점에서 갈아입을 수 있어요"
		if g.skins.tailor.current(g.meta)==stage: note = "Outfit equipped" if en else "착용 중 · 스킨 상점에서 변경 가능"
		g.text_center_fit(Vector2(x,411),note,388,18,Color("bdeaff"))
	draw_mage(g, lerpf(0.16, 0.22, inverse_lerp(TOP, BASE, pos.y)))
	Stone.panel(g,Rect2(360, 573, 560, 94), Color("12102bf2"), GOLD)
	var next: int = g.tower_floor() + int(g.exit_open)
	var label := ("To floor %d" if en else "%d층으로") % next
	if g.clone_growth.pending > 0:
		var next_reward: int = next - (g.clone_growth.pending - 1) * g.TOWER_SPAN
		label = ("F%d sanctuary" if en else "%d층 성소로") % next_reward
	var growth = g.clone_growth
	var result: String = growth.name_for(g, reward)
	var pair: Array = growth.evolution(reward)
	if not pair.is_empty() and growth.ranks.get(reward) == 1:
		result = ("Evolved · " if en else "진화 완료 · ") + pair[3 if en else 2]
		if growth.active(growth.companion(reward)):
			result = ("Linked · " if en else "연계 완성 · ") + growth.link_for(reward)[3 if en else 2]
	g.text_center_fit(Vector2(640, 609), result + "  ·  " + label, 526, 23, GOLD)
	g.centered(643, "Walk up or tap the top step" if en else "W / ↑ 로 올라가거나 계단 끝을 눌러 이동하세요", 18, Color("e7e3ff"))

func draw_mage(g, scale: float):
	g.draw_texture_rect(g.SOFT81, Rect2(pos - Vector2(38, 12), Vector2(76, 24)), false, Color("130d28de"))
	g.collection.rewards.companion(g, escort.position(pos), 2.25, lift if lift > 0 else -1.0)
	var feet := pos
	if climbing and g.options84.skill_fx:
		feet.y -= absf(sin(inverse_lerp(BASE,TOP,pos.y)*15*PI))*2.5
	if climbing and g.options84.glow:
		g.draw_texture_rect(g.GLOW_ART,Rect2(feet-Vector2(64,95),Vector2(128,128)),false,Color("ffe1af88"))
	g.skins.walk(g, gait, feet, scale, true)
	if g.tower_floor() > 240:
		var bob := roundi(sin(time*7)*2) if g.options84.skill_fx else 0
		Reunion.Art.sprite(g,Reunion.Art.CHILD,feet+Vector2(53,-30+bob),2,true)

func draw_altar(g, p: Vector2, tint: Color, id: int):
	Stone.altar(g,p,p == altar(selected))
	if lift > 0: return
	var gem := p - Vector2(0, 72 + snappedf(sin(time * 3 + id) * 4, 3))
	Stone.panel(g,Rect2(gem-Vector2(30,30),Vector2(60,60)),Color("17132f"),tint)
	g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(gem - Vector2.ONE * 25, Vector2.ONE * 50), g.icon_cell(g.clone_growth.icon(g, id)))

func reset():
	reunion = Reunion.new()
	ceremony.clear()
	shortcut = false
	reward = -1
	climbing = false
	gait.reset()
	escort.reset()
	gait.row = gait.BACK
	pos = START
	selected = 1
	committed = false
	time = 0
	lift = 0
	target = Vector2.INF
	finger = -1
	axis = Vector2.ZERO
	dragged = false

func altar(i: int) -> Vector2:
	return Vector2(640 + (i - 1) * 346, 377)

func hitbox(i: int) -> Rect2:
	return Rect2(altar(i) - Vector2(158, 158), Vector2(316, 204))

func walk_to(i: int):
	selected = i
	target = altar(i) + Vector2(0, 94)

func touch(g, event, p: Vector2):
	if reunion.phase != Reunion.OFF:
		reunion.input(g,event,p)
		return
	if ceremony.active():
		if event is InputEventScreenTouch and event.pressed: skip_ceremony(g)
		return
	if committed: return
	if event is InputEventScreenTouch and event.pressed:
		if finger >= 0: return
		finger = event.index
		anchor = p
		dragged = false
		target = Vector2.INF
		if climbing: return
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
		if magic(g, p): return
		if climbing:
			if half_reward(g) and half_button().has_point(p):
				wear_half(g)
				return
			target = Vector2(640, clampf(p.y, TOP, BASE))
			return
		for i in 3:
			if hitbox(i).has_point(p) and hitbox(i).has_point(anchor):
				if selected == i and pos.distance_to(altar(i)) < 115:
					committed = true
				else: walk_to(i)
				g.touch.buzz(g)
				return
		target = p.clamp(Vector2(151, 423), Vector2(1129, 561))

func skip_ceremony(g):
	g.audio_tracks["ascend_" + ceremony.link[3]].stop()
	ceremony.clear()
	time = 0

func handle(g, event):
	if reunion.phase != Reunion.OFF:
		reunion.input(g,event)
		return
	if ceremony.active():
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER]:
			skip_ceremony(g)
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			skip_ceremony(g)
		return
	if shortcut and not climbing and not committed:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_TAB:
				magic(g, MAGIC.get_center())
				return
			if event.keycode == KEY_Q:
				magic(g, STYLE.get_center())
				return
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if magic(g, g.make_input_local(event).position): return
	if climbing:
		if half_reward(g) and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_E:
			wear_half(g)
			return
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if half_reward(g) and half_button().has_point(g.make_input_local(event).position):
				wear_half(g)
				return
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
	if reunion.phase != Reunion.OFF:
		reunion.tick(g,dt)
		return
	escort.tick(pos.x, 640, dt)
	time += dt
	if ceremony.active():
		if time >= ceremony.LENGTH or not g.options84.skill_fx:
			ceremony.clear()
			time = 0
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
	var goal: = altar(selected) + Vector2(0, 92)
	var old: = pos
	pos = pos.move_toward(goal, dt * 460)
	gait.advance(pos - old)
	if pos != goal: return
	gait.stop()
	gait.left = false
	gait.row = gait.BACK
	if lift == 0: g.sfx("reward")
	lift += dt
	if lift >= 0.72:
		g.clone_growth.claim(g, selected)

func draw(g):
	if reunion.phase != Reunion.OFF:
		reunion.draw(g)
		return
	var zone := Region.hall(g)
	Region.backdrop(g,zone,time)
	if ceremony.active():
		ceremony.draw(g, time)
		return
	if climbing:
		draw_stairs(g)
		return
	var c = g.clone_growth
	var en: bool = g.options84.english
	Stone.panel(g,Rect2(85, 54, 363, 100), Color("14112dee"), Color("ae8e72"))
	var place: String = g.apprentice.REGIONS[zone][int(en)]
	var caption := (("F%d · " if en else "%d층 · ") % g.tower_floor()) + place
	if shortcut:
		var total: int = g.start_region()
		var number: int = total - c.pending + 1
		caption = ("F%d · %s %d/%d" if en else "%d층 · %s %d/%d") % [number * g.TOWER_SPAN, place, number, total]
	g.text_center_fit(Vector2(267, 96), caption, 332, 26, GOLD)
	var tip := "Move · Space to learn" if en else "이동 후 Space 또는 제단 클릭"
	if g.touch.enabled: tip = "Tap twice to learn" if en else "제단을 두 번 눌러 강화"
	g.text_center_fit(Vector2(267, 132), tip, 332, 17, Color("e1dafa"))
	if shortcut:
		Stone.panel(g,MAGIC, Color("14112dee"), Color("ae8e72"))
		for side in [-1, 1]: g.button_arrow(Vector2(1011 + 152 * side, 98), GOLD, side < 0)
		g.text_center_fit(Vector2(1011, 83), "Ultimate · Tab" if en else "궁극기 변경 · Tab", 232, 16, GOLD)
		var name: String = g.ULT_NAMES[g.chest_ult] if g.chest_ult >= 0 else ("My build" if en else "내 편성")
		g.text_center_fit(Vector2(1011, 119), name, 241, 22, Color.WHITE)
		if g.chest_ult >= 0:
			Stone.panel(g,STYLE, Color("14112dee"), Color("8367a8"))
			for j in g.spells.size(): g.draw_skill_icon(Vector2(860 + j * 41, 167), g.spells[j].element, g.spells[j].shape, 30)
			g.text_center_fit(Vector2(1095, 173), "Q · Change form" if en else "Q · 주문 형태 변경", 180, 16, GOLD)
	if lift == 0:
		var choice: int = c.offers[selected]
		c.attire.preview(g, choice, 675, 464)
		if c.advances_link(choice):
			var link: Array = c.link_for(choice)
			var caption_link: String = ("Link · " if en else "연계 · ") + link[3 if en else 2]
			if c.evolution(choice).is_empty(): caption_link += "  3/4"
			else: caption_link += "  4/4"
			var center_x := 640 if shortcut else 1011
			Stone.panel(g,Rect2(center_x - 179, 54, 358, 100), Color("14112dee"), GOLD)
			g.text_center_fit(Vector2(center_x, 96), caption_link, 336, 22, GOLD)
			g.text_center_fit(Vector2(center_x, 130), link[5 if en else 4], 336, 16, Color.WHITE)
		var tint: Color = c.Preview.palette(c, choice)
		Stone.panel(g,Rect2(256, 562, 768, 151), Color("17132ff2"), tint)
		c.Preview.draw(g, Vector2(430, 637), choice, true)
		var lines: Array = c.lines(g, choice, en)
		var pair: Array = c.recipe(choice)
		var title: String = c.name_for(g, choice)
		var synergy: Array = c.match_for(choice)
		if not pair.is_empty() and not synergy.is_empty() and synergy != pair:
			title += " + " + c.name_for(g, c.partner_id(synergy, choice))
		g.text_center_fit(Vector2(803, 593), title, 374, 23, GOLD)
		for j in lines.size(): g.text_center_fit(Vector2(803, 618 + j * 21), lines[j], 376, 17, Color("efeaff"))
		if not pair.is_empty():
			g.text_center_fit(Vector2(803, 667), c.route_hint(g, choice), 378, 18, GOLD)
			g.text_center_fit(Vector2(803, 691), pair[5 if en else 4], 378, 16, tint)
		else: c.pair_badge(g, choice, Vector2(803, 685))
	for i in 3:
		var p := altar(i)
		var id: int = c.offers[i]
		var hot := selected == i
		var color: Color = c.Preview.palette(c, id)
		var amount := smoothstep(0, 0.26, lift) if hot else 0.0
		if committed and not hot and lift > 0: continue
		var title: String = c.name_for(g, id)
		if not c.ranks.has(id) and not c.evolution(id).is_empty(): title = ("Evolve · " if en else "진화 · ") + title
		Stone.panel(g,Rect2(p.x - 141, 225, 282, 40), Color("191633"), GOLD if hot else color)
		if c.advances_link(id): title = ("Link · " if en else "연계 · ") + c.name_for(g, id)
		var goal_item: bool = g.clone_stats.needed(g,id)
		if goal_item: title = ("Goal · " if en else "목표 · ") + title
		g.text_center_fit(Vector2(p.x + 10, 252), title, 222, 18 if goal_item else 20, GOLD if hot or goal_item else color)
		if not g.touch.enabled: Page.key(g, Vector2(p.x - 117, 245), str(i + 1), hot)
		if hot and g.options84.glow:
			g.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(100,155),Vector2(200,180)),false,Color(color,0.33))
		draw_altar(g, p, color, id)
		if amount > 0:
			var icon: = p - Vector2(0, 72 + 13 * amount)
			icon = icon.lerp(pos - Vector2(0, 49), smoothstep(0.2, 0.56, lift))
			g.draw_circle(icon, 26, Color("201929"))
			g.draw_arc(icon, 26, 0, TAU, 36, color, 2, true)
			g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(icon - Vector2.ONE * 21, Vector2.ONE * 42), g.icon_cell(c.icon(g, id)))
	draw_mage(g, 0.205)
	var beam: = maxf(1.0 - smoothstep(0, 0.52, time), smoothstep(0.14, 0.62, lift))
	if beam > 0 and g.options84.skill_fx:
		for i in 4:
			var width: = 18.0 + beam * (28 + 24 * i)
			g.draw_colored_polygon(PackedVector2Array([pos + Vector2( - width, 5), pos + Vector2(width, 5), Vector2(pos.x + width * 0.65, 0), Vector2(pos.x - width * 0.65, 0)]), Color(GOLD, beam * 0.16))
		for i in 32:
			var t: = fposmod(time * 0.88 + i * 0.287, 1)
			var star: = pos + Vector2(sin(i * 27) * 89, - t * 420)
			g.draw_rect(Rect2(star, Vector2(4, 9)), Color(Color.WHITE, sin(t * PI) * beam))
