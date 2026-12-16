extends RefCounted

const NAMES: = [
	["심지 화살", "잿불 고리", "숯불 화단"], ["고드름 침", "서리 수레바퀴", "눈꽃 정원"],
	["피뢰침", "축전 고리", "폭풍 웅덩이"], ["가시 독침", "포자 화환", "늪지 꽃밭"],
	["새벽 바늘", "등불 궤도", "별빛 제단"], ["그믐 가시", "밤의 위성", "그림자 샘"]]
const CONDITIONS: = [
	["첫 타격", "화상 중인 적", "체력 절반 이하"], ["둔화된 적", "거리 75 이내", "빙결 중인 적"],
	["거리 180 이상", "충전된 적", "정예 또는 보스"], ["중독 전 첫 타격", "독 2중첩 이상", "둔화된 적"],
	["체력 75% 이상", "보호막 보유 중", "체력 40% 이하"], ["다른 원소가 묻은 적", "본체와 분신 사이의 적", "분신 반경 90 이내"]]
const ENTRY: = Rect2(210, 585, 230, 56)
const BACK: = Rect2(1030, 24, 210, 48)
const TOOLS: = ["되돌리기", "다시 적용", "즐겨찾기 저장", "즐겨찾기 적용", "슬롯 복사", "슬롯 붙이기"]
var tab: = 0
var undo: = {}
var redo: = {}
var copied: = {}
var hits: = {}
var bonus_hits: = {}
var note: = ""

func favored(g, e: Dictionary, element: int, shape: int) -> bool:
	match element * 3 + shape:
		0: return e.hp >= e.max
		1: return e.burn > 0
		2: return e.hp <= e.max * 0.5
		3: return e.slow > 0
		4: return g.player.distance_squared_to(e.p) <= 5625
		5: return e.get("freeze", 0) > 0
		6: return g.player.distance_squared_to(e.p) >= 32400
		7: return e.get("charge", 0) > 0
		8: return e.elite or e.boss
		9: return e.poison <= 0
		10: return e.get("venom", 0) >= 2
		11: return e.slow > 0
		12: return e.hp >= e.max * 0.75
		13: return g.shield_hp > 0
		14: return e.hp <= e.max * 0.4
		15: return e.get("affinity", -1) >= 0 and e.affinity != element
		16:
			if not g.double_active or g.player.distance_squared_to(g.double_position) < 1600: return false
			return Geometry2D.get_closest_point_to_segment(e.p, g.player, g.double_position).distance_squared_to(e.p) <= 1600
		17: return g.double_active and g.double_position.distance_squared_to(e.p) <= 8100
	return false

func record_run(g):
	for key in hits:
		g.meta.form_bests[key] = maxi(hits[key], g.meta.form_bests.get(key, 0))
	for mask in g.pair_uses:
		var key: = str(mask)
		g.meta.reaction_bests[key] = maxi(g.pair_uses[mask], g.meta.reaction_bests.get(key, 0))

func snapshot(g) -> Dictionary:
	return {"active": g.meta.starter_kit_active, "solo": g.meta.start, "type": g.meta.solo_attack_type,
		"slots": g.meta.starter_selection.duplicate(), "types": g.meta.kit_attack_types.duplicate()}

func restore(g, v: Dictionary):
	g.meta.starter_kit_active = v.active
	g.meta.start = v.solo
	g.meta.solo_attack_type = v.type
	g.meta.starter_selection = v.slots.duplicate()
	g.meta.kit_attack_types = v.types.duplicate()
	g.save_meta()

func set_form(g, element: int, shape: int):
	var template: int = g.START_ELEMENTS.find(element)
	if not g.meta.unlocked[template]:
		note = "마법 편성에서 속성을 먼저 해금하세요"
		return
	undo = snapshot(g)
	redo = {}
	if g.meta.starter_kit_active:
		g.meta.starter_selection[g.kit_swap_slot] = template
		g.meta.kit_attack_types[g.kit_swap_slot] = g.ATTACK_TYPES[shape]
	else:
		g.meta.start = template
		g.meta.solo_attack_type = g.ATTACK_TYPES[shape]
	note = NAMES[element][shape] + " 장착"
	g.save_meta()

func recipe_elements(g, id: int, ultimate: = false) -> Array:
	var elements: Array = []
	if ultimate or tab == 1:
		for el in g.ULT_RECIPES[id]:
			for copy in range(int(4 / g.ULT_RECIPES[id].size())): elements.append(el)
	else:
		for i in range(2):
			for el in range(6):
				if id & (1 << el): elements.append(el)
	return elements


const ULT_FORMS: = {
	0: [0, 2, 0, 1], 1: [0, 1, 2, 1], 3: [0, 0, 1, 2], 7: [1, 0, 2, 2], 15: [0, 1, 0, 2], 16: [2, 0, 1, 2],
	17: [0, 1, 2, 0], 2: [1, 2, 0, 1], 11: [0, 1, 0, 2], 14: [0, 1, 0, 2]}

func flex_slot(id: int) -> int:
	var forms: Array = ULT_FORMS[id]
	for i in forms.size():
		if forms.find(forms[i]) != i: return i
	return -1

func chest_forms(id: int, focus: int) -> Array:
	var result: Array = ULT_FORMS[id].duplicate()
	if focus >= 0: result[flex_slot(id)] = focus
	return result


const ALT_ULT: = {
	0: [0, 0, 0, 2], 1: [1, 1, 1, 2], 3: [0, 0, 0, 0], 7: [2, 2, 2, 1], 15: [1, 1, 0, 0],
	16: [2, 2, 2, 0], 17: [0, 0, 2, 2], 2: [0, 0, 1, 1], 11: [2, 2, 1, 1], 14: [1, 1, 1, 1]}
const ALT_REACTION: = {
	3: [0, 0, 0, 2], 5: [1, 1, 1, 1], 9: [2, 2, 0, 2], 6: [0, 0, 0, 0], 10: [1, 2, 1, 2],
	12: [2, 2, 2, 1], 17: [0, 1, 0, 1], 18: [1, 1, 1, 0], 20: [0, 0, 0, 2], 24: [2, 0, 2, 0],
	33: [0, 0, 0, 1], 34: [1, 2, 1, 2], 36: [2, 2, 0, 2], 40: [2, 1, 2, 1], 48: [0, 0, 0, 0]}
const ALT_BOX: = Rect2(543, 86, 180, 44)
var alternate: = false

func forms(id: int) -> Array:
	if tab == 1: return (ALT_ULT if alternate else ULT_FORMS)[id]
	return (ALT_REACTION if alternate else REACTION_FORMS)[id]

const REACTION_FORMS: = {
	3: [0, 1, 2, 0], 5: [2, 0, 1, 1], 9: [0, 2, 1, 0], 6: [0, 0, 1, 2], 10: [2, 0, 1, 2],
	12: [0, 2, 1, 0], 17: [1, 0, 2, 1], 18: [1, 1, 0, 0], 20: [0, 0, 1, 2], 24: [2, 0, 1, 1],
	33: [0, 2, 1, 0], 34: [0, 1, 2, 0], 36: [0, 2, 1, 1], 40: [2, 1, 0, 2], 48: [0, 2, 1, 0]}

func apply_preset(g, id: int, ultimate: = false):
	if not g.meta.starter_kit_unlocked:
		note = "주문 슬롯 4개를 먼저 열어 주세요"
		return
	undo = snapshot(g)
	redo = {}
	var elements: = recipe_elements(g, id, ultimate)
	var shapes: Array = ULT_FORMS[id] if ultimate else forms(id)
	g.meta.starter_kit_active = true
	for i in range(4):
		g.meta.starter_selection[i] = g.START_ELEMENTS.find(elements[i])
		g.meta.kit_attack_types[i] = g.ATTACK_TYPES[shapes[i]]
	g.save_meta()
	note = "네 슬롯 편성 완료"

func selected(g) -> Vector2i:
	var slot: int = g.kit_swap_slot if g.meta.starter_kit_active else -1
	var idx: int = g.meta.start if slot < 0 else g.meta.starter_selection[slot]
	return Vector2i(g.START_ELEMENTS[idx], g.ATTACK_TYPES.find(g.start_attack_type(idx, slot)))

func tool_enabled(g, i: int) -> bool:
	match i:
		0: return not undo.is_empty()
		1: return not redo.is_empty()
		3: return not g.meta.favorite_kit.is_empty()
		5: return not copied.is_empty()
	return true

func use_tool(g, i: int):
	if not tool_enabled(g, i): return
	match i:
		0:
			redo = snapshot(g)
			restore(g, undo)
			undo = {}
		1:
			undo = snapshot(g)
			restore(g, redo)
			redo = {}
		2:
			g.meta.favorite_kit = snapshot(g)
			g.save_meta()
		3:
			undo = snapshot(g)
			redo = {}
			restore(g, g.meta.favorite_kit)
		4:
			var pick: = selected(g)
			copied = {"el": pick.x, "shape": pick.y}
		5: set_form(g, copied.el, copied.shape)
	note = TOOLS[i] + " 완료"

func card(i: int) -> Rect2:
	return Rect2(32 + (i % 6) * 204, 185 + floori(i / 6.0) * 114, 194, 106)

func tab_box(i: int) -> Rect2: return Rect2(32 + i * 166, 86, 156, 44)
func tool_box(i: int) -> Rect2: return Rect2(32 + i * 204, 565, 194, 44)
func slot_box(i: int) -> Rect2: return Rect2(748 + i * 124, 86, 116, 44)

func draw(g):
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 62, "마법 연구실")
	g.cute_button(BACK, "Back" if g.options84.english else "돌아가기", true)
	for i in range(3): g.sanctuary.chip(g, tab_box(i), ["주문", "궁극기 편성", "원소 연계 편성"][i], tab == i)
	if g.meta.starter_kit_active:
		for i in range(4): g.sanctuary.chip(g, slot_box(i), "슬롯 %d" % [i + 1], g.kit_swap_slot == i)
	var ids: Array = range(18) if tab == 0 else (g.ACTIVE_ULTIMATES if tab == 1 else g.REACTION_BOOK.keys())
	if tab != 0: g.sanctuary.chip(g, ALT_BOX, "편성 B" if alternate else "편성 A", alternate)
	var selection: = selected(g)
	var preview: = ""
	var shown: = -1
	for i in range(ids.size()):
		var id: int = ids[i]
		var r: = card(i)
		var top: Vector2 = r.get_center() - Vector2(0, 19)
		var title: String
		var detail: String
		var focused: = false
		if tab == 0:
			var el: = floori(id / 3.0)
			var shape: = id % 3
			title = NAMES[el][shape]
			detail = CONDITIONS[el][shape] + " +15%"
			focused = selection == Vector2i(el, shape)
		else:
			title = g.ULT_NAMES[id] if tab == 1 else g.REACTION_BOOK[id][0]
			detail = g.recipe_rule(id).replace(" + ", "+") if tab == 1 else "한 판 최고 %d회" % int(g.meta.reaction_bests.get(str(id), 0))
		if tab != 0 and g.meta.starter_kit_active:
			focused = true
			var layout: = recipe_elements(g, id)
			for j in range(4):
				var template: int = g.meta.starter_selection[j]
				if g.START_ELEMENTS[template] != layout[j] or g.start_attack_type(template, j) != g.ATTACK_TYPES[forms(id)[j]]: focused = false
		if tab != 0 and (r.has_point(g.ui_cursor.position) or (focused and shown < 0)):
			shown = id
			preview = g.REACTION_BOOK[id][1] if tab == 2 else "속성별 숙련도 %d 필요" % g.mastery_need(g.recipe_shape(id)[0])
			var types: = PackedStringArray()
			for form in forms(id): types.append(g.ATTACK_LABELS[form])
			preview += "     ·     " + " / ".join(types)
		g.moon_frame(r, focused, g.button_hot(r), true, 0)
		if tab == 0:
			var el: = floori(id / 3.0)
			var shape: = id % 3
			var t: float = fmod(g.anim_time * 0.75, 1.0)
			var offset: = Vector2((t - 0.5) * 68, 0) if shape == 0 else Vector2.from_angle(t * TAU) * 17 if shape == 1 else Vector2.ZERO
			match el:
				0: offset.y -= absf(sin(t * PI)) * 5
				1: offset = offset.snapped(Vector2(3, 3))
				2: offset.y += sin(t * TAU * 3) * 4
				3: offset.y -= sin(t * PI) * 9
				4: offset.x += sin(t * TAU) * 5
				5: offset = offset.rotated(0.24 * sin(t * TAU))
			if shape == 2: g.draw_arc(top, 8 + 20 * t, 0, TAU, 24, Color(g.COLORS[el], 1 - t), 2)
			g.draw_skill_icon(top + offset, el, g.ATTACK_TYPES[shape], 32)
			var best: int = g.meta.form_bests.get(str(id), 0)
			var locked: bool = not g.meta.unlocked[g.START_ELEMENTS.find(el)]
			if locked or best > 0:
				g.label_fit(r.position + Vector2(10, 20), "잠김" if locked else str(best) + "타", 66, 13, Color("ddd1ef"))
		else:
			var elements: = recipe_elements(g, id)
			for j in range(4):
				var form: int = forms(id)[j]
				g.draw_skill_icon(top + Vector2((j - 1.5) * 31, 0), elements[j], g.ATTACK_TYPES[form], 29)
		g.text_center_fit(r.get_center() + Vector2(0, 19), title, 181, 18, Color("fff0df"))
		g.text_center_fit(r.get_center() + Vector2(0, 42), detail, 183, 14, Color("d9d2f6"))
	if tab == 1:
		if shown < 0:
			shown = g.ACTIVE_ULTIMATES[0]
			preview = "" if g.touch.enabled or g.keyboard.active else "카드에 마우스를 올리면 네 주문을 미리 봅니다"
		var parts: = recipe_elements(g, shown)
		g.centered(453, g.ULT_NAMES[shown] + "   ·   " + g.recipe_rule(shown), 20, Color("ffd8ad"))
		for j in range(4):
			var el: int = parts[j]
			var form: int = forms(shown)[j]
			var r: = Rect2(48 + j * 300, 472, 282, 70)
			g.cute_panel(r, Color("2a2142"), g.COLORS[el], 16, 1)
			g.draw_skill_icon(r.position + Vector2(36, 35), el, g.ATTACK_TYPES[form], 44)
			g.label_fit(r.position + Vector2(71, 29), NAMES[el][form], 200, 18, g.COLORS[el])
			g.label_fit(r.position + Vector2(71, 54), CONDITIONS[el][form] + " +15%", 202, 14, Color("ead9eb"))
	for i in range(6): g.cute_button(tool_box(i), TOOLS[i], false, tool_enabled(g, i))
	g.centered(647, preview, 16, Color("bce7fc"))
	g.centered(684, note if tab == 0 or g.meta.starter_kit_unlocked else "주문 슬롯 4개를 먼저 열어 주세요", 17, Color("ecdbbf"))

func handle(g, event) -> bool:
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var p: Vector2 = g.make_input_local(event).position if click else Vector2.ZERO
	if g.state == "loadout" and not g.sanctuary.expanded and click and ENTRY.has_point(p):
		g.state = "atelier"
		tab = 0
		undo = {}
		redo = {}
		note = ""
		return true
	if g.state != "atelier": return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			tab = posmod(tab + (-1 if event.shift_pressed else 1), 3)
			note = ""
		if event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4] and g.meta.starter_kit_active: g.kit_swap_slot = event.keycode - KEY_1
		if event.ctrl_pressed and event.keycode in [KEY_Z, KEY_Y, KEY_C, KEY_V]:
			use_tool(g, [0, 1, 4, 5][[KEY_Z, KEY_Y, KEY_C, KEY_V].find(event.keycode)])
	if click and tab != 0 and ALT_BOX.has_point(p):
		alternate = not alternate
		note = ""
		return true
	if (click and BACK.has_point(p)) or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		g.state = "loadout"
	elif click:
		for i in range(3):
			if tab_box(i).has_point(p): tab = i;note = "";return true
		for i in range(4):
			if g.meta.starter_kit_active and slot_box(i).has_point(p): g.kit_swap_slot = i;return true
		for i in range(6):
			if tool_box(i).has_point(p): use_tool(g, i);return true
		var ids: Array = range(18) if tab == 0 else (g.ACTIVE_ULTIMATES if tab == 1 else g.REACTION_BOOK.keys())
		for i in range(ids.size()):
			if card(i).has_point(p):
				var id: int = ids[i]
				if tab == 0: set_form(g, floori(id / 3.0), id % 3)
				else: apply_preset(g, id)
				return true
	return true


const TRAITS: = [
	["체력 가득한 적", "화상 걸린 적", "적 체력 50% 이하"],
	["느려진 적", "내 주변 75 이내", "얼어붙은 적"],
	["내게서 180 이상", "충전된 적", "정예·보스"],
	["독에 안 걸린 적", "독 2중첩 이상", "느려진 적"],
	["적 체력 75% 이상", "내 보호막 유지 중", "적 체력 40% 이하"],
	["다른 속성이 묻은 적", "나와 분신 사이", "분신 주변 90 이내"]
]
const TRAITS_EN: = [
	["Full HP foe", "Burning foe", "Foe HP ≤ 50%"],
	["Slowed foe", "Within 75", "Frozen foe"],
	["At least 180 away", "Charged foe", "Elite or boss"],
	["No poison", "2+ poison stacks", "Slowed foe"],
	["Foe HP ≥ 75%", "While shielded", "Foe HP ≤ 40%"],
	["Other element on foe", "Along clone link", "Within 90 of clone"]
]

func trait_line(g, el: int, shape: String) -> String:
	var idx: int = g.ATTACK_TYPES.find(shape)
	if g.options84.english: return TRAITS_EN[el][idx] + " · +15% DMG"
	return TRAITS[el][idx] + " · 피해 +15%"
