extends RefCounted

const GROUPS: = ["전체", "강화 가능", "공격", "생존", "원소", "성장", "궁극기", "상점", "완료"]
const IDS: = [[], [], [1, 2, 6, 7, 8, 9, 10, 11, 35], [0, 3, 12, 13, 14, 15, 16, 17, 32, 34], [24, 25, 26, 27, 38, 39], [4, 5, 19, 20, 21, 22, 23], [28, 29, 30, 31], [18, 33, 36, 37], []]
const PERKS: = ["전체", "장착 중", "보유", "해금 가능", "조건 미달", "강화 가능"]
const WHITE: = Color("f6f4ff")
const MINT: = Color("91f2d6")
const MUTED: = Color("c1c5e4")
const BACK: = Rect2(1030, 24, 210, 48)
const LINK: = Rect2(840, 585, 230, 56)
const FOLD: = BACK
const LEGACIES: = Rect2(525, 585, 230, 56)
var expanded: = false
var from_title := false
var editing: = false
var before_auto: = {}
var choosing: = false
var target: = -1
const CHOOSE: = Rect2(735, 268, 196, 51)
const CANCEL_TARGET: = Rect2(339, 428, 136, 54)
const SINGLE: = Rect2(277, 133, 726, 258)
const AUTO: = Rect2(490, 425, 300, 60)
const UNDO_AUTO: = AUTO
const DONE: = Rect2(1010, 473, 190, 54)

func editor_visible(g) -> bool:
	return editing

func solo(g):
	var en: bool = g.options84.english
	var pick: Vector2i = g.atelier.selected(g)
	var tint: Color = g.COLORS[pick.x]
	var hot: bool = g.button_hot(SINGLE)
	var name_text: String = g.ko(g.ELEMENTS[pick.x]) + " " + g.ATTACK_LABELS[pick.y]
	g.MoonUI.page(g, SINGLE, g.MOON_TEXT if hot else g.MOON_GOLD)
	g.MoonUI.medallion(g, Vector2(438, 261), 94, tint, hot)
	g.draw_texture_rect_region(g.MOON_MAGE, Rect2(332, 175, 208, 174), g.MAGE_REGIONS[int(g.anim_time * 4) % 2 if hot else 0])
	g.draw_skill_icon(Vector2(536, 201), pick.x, g.ATTACK_TYPES[pick.y], 68)
	g.label_fit(Vector2(604, 198), g.traits.note(pick.x, g.ATTACK_TYPES[pick.y], en), 340, 18, MUTED)
	g.label_fit(Vector2(604, 247), name_text, 360, 30, tint)
	var face: Rect2 = g.button_face(Rect2(600, 285, 332, 62), true, hot)
	g.text_center_fit(face.get_center() + Vector2(-6, 7), "Change spell" if en else "마법 바꾸기", 254, 21, g.BUTTON_INK)
	g.button_arrow(Vector2(face.end.x - 32, face.get_center().y), g.BUTTON_INK)
	if g.meta.starter_kit_unlocked:
		g.cute_button(g.START_KIT_BUTTON, "Use four spells" if en else "마법 4개로 전환")
	else:
		var missing: int = g.START_KIT_PRICE - int(g.meta.sanctuary_gold)
		var cost: String = ("All six elements · %d seals" if en else "여섯 속성 모두 해금 · 인장 %d개") % g.START_KIT_PRICE
		if missing > 0: cost = ("%d more seals needed" if en else "인장 %d개 더 필요") % missing
		g.cute_button(g.START_KIT_BUTTON, "Unlock four slots" if en else "주문 슬롯 4개 열기", false, missing <= 0, cost)


func replacements(g, id: int, build: Array) -> Dictionary:
	var needed: Array = g.atelier.recipe_elements(g, id, true)
	var extra: = []
	for i in build.size():
		var element: int = build[i].element
		if element in needed: needed.erase(element)
		else: extra.append(i)
	var changes: = {}
	for i in extra.size(): changes[extra[i]] = needed[i]
	return changes

func slots(g):
	for slot in 4:
		var idx: int = g.meta.starter_selection[slot]
		var el: int = g.START_ELEMENTS[idx]
		var box: Rect2 = g.kit_slot_rect(slot)
		var active: bool = editing and g.kit_swap_slot == slot
		var hot: bool = g.button_hot(box)
		var shape: String = g.start_attack_type(idx, slot)
		var tint: Color = g.COLORS[el]
		g.cute_panel(box, Color("273950") if active else Color("423969") if hot else Color("24213f"), MINT if active else WHITE if hot else Color("615883"), 17, 2 if active or hot else 1)
		g.draw_skill_icon(box.position + Vector2(36, 36), el, shape, 53)
		g.label_fit(box.position + Vector2(69, 31), g.ko(g.ELEMENTS[el]), 113, 21, tint)
		g.label_fit(box.position + Vector2(69, 56), g.ATTACK_LABELS[g.ATTACK_TYPES.find(shape)], 140, 16, WHITE if active else MUTED)
		var point: = box.position + Vector2(201, 24)
		g.draw_circle(point, 15, MINT if active else Color("484467"))
		g.text_center_fit(point + Vector2(0, 6), str(slot + 1), 26, 17, g.BUTTON_INK if active else WHITE)
		if active:
			g.draw_colored_polygon(PackedVector2Array([box.end + Vector2(-124, 0), box.end + Vector2(-104, 0), box.end + Vector2(-114, 10)]), MINT)



func suggested_attacks(g, id: int, build: Array) -> Dictionary:
	var pool: = {}
	var elements: Array = g.atelier.recipe_elements(g, id, true)
	for i in elements.size():
		var el: int = elements[i]
		if not pool.has(el): pool[el] = []
		pool[el].append(g.ATTACK_TYPES[g.atelier.ULT_FORMS[id][i]])
	var changes: = {}
	for i in build.size():
		var available: Array = pool[build[i].element]
		if build[i].shape in available: available.erase(build[i].shape)
		else: changes[i] = null
	for i in changes: changes[i] = pool[build[i].element].pop_front()
	return changes

func preview_goal(g, build: Array) -> int:
	if build.size() == 4 and target in g.ACTIVE_ULTIMATES: return target
	return g.guidebook.goal(g, build, false)

func recipe_rect(i: int) -> Rect2:
	return Rect2(85 + 563 * (i % 2), 109 + 111 * floori(i / 2.0), 547, 98)

func draw_recipes(g):
	var en: bool = g.options84.english
	var build: Array = g.starting_spells(true, g.meta.equipped46)
	g.MoonUI.heading(g, 62, "Choose an ultimate" if en else "궁극기 선택")
	g.cute_button(BACK, "Back" if en else "돌아가기")
	for i in g.ACTIVE_ULTIMATES.size():
		var id: int = g.ACTIVE_ULTIMATES[i]
		var r: = recipe_rect(i)
		var hot: bool = g.button_hot(r)
		var count: int = g.guidebook.gaps(g, id, build).size()
		var active: = id == target or (target < 0 and count == 0)
		g.moon_frame(r, active, hot, true, 2)
		var p: = r.position
		g.draw_fusion_icon(p + Vector2(49, 49), id, 68)
		g.label_fit(p + Vector2(94, 41), g.ULT_NAMES[id], 252, 22, WHITE)
		g.label_fit(p + Vector2(94, 72), g.ULT_DETAILS[id], 254, 16, MUTED)
		var elements: Array = g.atelier.recipe_elements(g, id, true)
		for j in 4:
			g.draw_skill_icon(p + Vector2(368 + j * 35, 32), elements[j], "", 34)
		var label: = ("Matched" if en else "조합 완성") if count == 0 else ("Swap %d" if en else "%d개 교체") % count
		g.text_center_fit(p + Vector2(421, 75), label, 158, 16, MINT if count == 0 else MUTED)
		g.button_arrow(p + Vector2(517, 49), MINT if hot else MUTED)

func handle_recipes(g, event) -> bool:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE: choosing = false
	if event is InputEventMouseButton and event.pressed:
		var point: Vector2 = g.make_input_local(event).position
		if event.button_index == MOUSE_BUTTON_RIGHT or (event.button_index == MOUSE_BUTTON_LEFT and BACK.has_point(point)):
			choosing = false
		elif event.button_index == MOUSE_BUTTON_LEFT:
			for i in g.ACTIVE_ULTIMATES.size():
				if not recipe_rect(i).has_point(point): continue
				var id: int = g.ACTIVE_ULTIMATES[i]
				var build: Array = g.starting_spells(true, g.meta.equipped46)
				target = -1 if g.guidebook.gaps(g, id, build).is_empty() else id
				choosing = false
				break
	return true

func preview(g, build: Array, id: int):
	var en: bool = g.options84.english
	var changes: = replacements(g, id, build)
	var matched: = changes.is_empty()
	var applied: = target < 0 and not before_auto.is_empty()
	if matched and not applied: changes = suggested_attacks(g, id, build)
	if g.mono_element(build) >= 0:
		var text: = "Spell damage +%d%%   ·   Clone casts ultimate at %d%% power" if en else "주문 피해 +%d%%   ·   분신도 궁극기를 위력 %d%%로 시전"
		g.centered(218, text % [g.MONO_DAMAGE, g.MONO_COPY], 18, MINT)
	else:
		g.centered(218, "Choose a spell to change" if en else "바꿀 마법을 선택하세요", 18, MUTED)
	var width: = maxi(640, changes.size() * 216 + 40)
	var height: = 220 if changes.is_empty() and not applied else 280
	g.MoonUI.page(g, Rect2(640 - width / 2.0, 239, width, height))
	g.cute_button(CHOOSE, "Choose ultimate" if en else "궁극기 선택", matched and changes.is_empty() and not applied)
	g.draw_fusion_icon(Vector2(393, 294), id, 76)
	var heading: = ("Recipe matched" if en else "속성 조합 완성") if matched else ("Closest recipe" if en else "가장 가까운 조합")
	if target >= 0 and not matched:
		heading = "Target ultimate" if en else "목표 궁극기"
		g.cute_button(CANCEL_TARGET, "Cancel" if en else "취소")
	g.label_fit(Vector2(447, 281), heading, 273, 17, MINT if matched else MUTED)
	g.label_fit(Vector2(447, 317), g.ULT_NAMES[id], 273, 26, g.MOON_GOLD)
	if applied:
		var same: bool = before_auto.slots == g.meta.starter_selection
		var message: = ("Attack types updated" if en else "공격 방식을 바꿨어요") if same else ("Elements updated" if en else "필요한 속성만 바꿨어요")
		g.centered(386, message, 19, WHITE)
		g.cute_button(UNDO_AUTO, "Undo" if en else "되돌리기")
		return
	if changes.is_empty():
		g.centered(378, g.ULT_DETAILS[id], 21, WHITE)
		g.centered(421, "Recommended attacks equipped" if en else "추천 공격 방식 적용 중", 17, MINT)
		return
	var x: = 640.0 - (changes.size() - 1) * 108.0
	for i in changes:
		var old_el: int = build[i].element
		var new_el: int = old_el if matched else changes[i]
		var shape: String = changes[i] if matched else build[i].shape
		var old_name: String = g.ATTACK_LABELS[g.ATTACK_TYPES.find(build[i].shape)] if matched else g.ko(g.ELEMENTS[old_el])
		var new_name: String = g.ATTACK_LABELS[g.ATTACK_TYPES.find(shape)] if matched else g.ko(g.ELEMENTS[new_el])
		g.cute_panel(Rect2(x - 103, 341, 206, 57), Color("292642"), Color.TRANSPARENT, 14, 0)
		g.draw_circle(Vector2(x - 81, 369), 14, Color("484467"))
		g.text_center_fit(Vector2(x - 81, 375), str(i + 1), 24, 16, WHITE)
		g.text_center_fit(Vector2(x - 34, 375), old_name, 60, 16, MUTED)
		g.button_arrow(Vector2(x + 2, 369), MINT)
		g.draw_skill_icon(Vector2(x + 30, 369), new_el, shape, 36)
		g.text_center_fit(Vector2(x + 72, 375), new_name, 59, 17, g.COLORS[new_el])
		x += 216
	var action: = ("Apply suggested attacks" if en else "추천 공격 방식 적용") if matched else ("Match elements" if en else "부족한 속성만 교체")
	g.cute_button(AUTO, action, true)

func loadout(g):
	var en: bool = g.options84.english
	if editor_visible(g):
		if not g.meta.starter_kit_active:
			var pick: Vector2i = g.atelier.selected(g)
			g.draw_skill_icon(Vector2(516, 148), pick.x, g.ATTACK_TYPES[pick.y], 64)
			g.label_fit(Vector2(563, 157), g.ko(g.ELEMENTS[pick.x]) + " " + g.ATTACK_LABELS[pick.y], 334, 26, g.COLORS[pick.x])
		elements(g)
		g.cute_button(DONE, "Done" if en else "편성 완료", true)
	elif not g.meta.starter_kit_active:
		solo(g)
	else:
		var build: Array = g.starting_spells(true, g.meta.equipped46)
		var id: int = preview_goal(g, build)
		preview(g, build, id)
	quick_build(g)

const FILTER: = Rect2(88, 109, 205, 46)
const RESET: = Rect2(542, 450, 196, 48)
const META_LINK: = Rect2(1010, 109, 180, 46)
var filtering: = false
var category: = 0
var legacy: = 0
var cheap: = false

func ids(g) -> Array:
	var result: = []
	if g.state == "meta":
		for id in g.meta_catalog_order:
			var maxed: bool = g.rank46(id) >= g.META_CAP[id]
			if category == 1 and (maxed or g.meta_price(id) > g.meta.shards): continue
			if category == 8 and not maxed: continue
			if category in range(2, 8) and id not in IDS[category]: continue
			result.append(id)
		if cheap:
			result.sort_custom( func(a, b):
				var ca: int = 999999 if g.rank46(a) >= g.META_CAP[a] else g.meta_price(a)
				var cb: int = 999999 if g.rank46(b) >= g.META_CAP[b] else g.meta_price(b)
				return ca < cb or (ca == cb and a < b))
	else:
		for id in range(g.PERK_NAMES.size()):
			var owned: bool = id in g.meta.perks46
			match legacy:
				1: if id not in g.meta.equipped46: continue
				2: if not owned: continue
				3: if owned or g.perk_requirement(id) != "" or g.meta.cores < g.perk_price(id): continue
				4: if owned or g.perk_requirement(id) == "": continue
				5: if not owned or g.forge.price(g, id) == 0 or g.meta.cores < g.forge.price(g, id): continue
			result.append(id)
	return result

func filter_rect(meta: bool, i: int) -> Rect2:
	if meta: return Rect2(330 + i % 3 * 211, 232 + floori(i / 3.0) * 64, 196, 50)
	return Rect2(88 + i * 137, 106, 126, 48)

func clear_scroll(g):
	g.catalog_grab_offset = -1
	g.set_catalog_row(0)
	g.menu_notice = ""

func open_legacies(g, direct := false):
	from_title = direct
	g.state = "loadout"
	editing = false
	choosing = false
	expanded = true
	if direct:
		legacy = 0
		clear_scroll(g)
	g.catalog_grab_offset = -1
	g.menu_notice = ""

func handle(g, event) -> bool:
	if g.state not in ["loadout", "meta"]: return false
	var meta: bool = g.state == "meta"
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var key: bool = event is InputEventKey and event.pressed and not event.echo
	if not meta and choosing: return handle_recipes(g, event)
	if meta and filtering:
		if click:
			var point: Vector2 = g.make_input_local(event).position
			filtering = false
			if RESET.has_point(point):
				cheap = not cheap
				clear_scroll(g)
			for i in GROUPS.size():
				if filter_rect(true, i).has_point(point):
					category = i
					clear_scroll(g)
					break
		elif (key and event.keycode == KEY_ESCAPE) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT):
			filtering = false
		return true
	if not meta and target >= 0 and not editing and ((key and event.keycode == KEY_ESCAPE) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)):
		target = -1
		return true
	if not click and not key: return false
	var p: Vector2 = g.make_input_local(event).position if click else Vector2(-1, -1)
	if not meta and expanded:
		if FOLD.has_point(p) or (key and event.keycode == KEY_ESCAPE) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
			expanded = false
			if from_title:
				from_title = false
				g.state = "title"
			g.catalog_grab_offset = -1
			g.menu_notice = ""
			return true
		for i in PERKS.size():
			if filter_rect(false, i).has_point(p):
				legacy = i
				clear_scroll(g)
				return true
		return key and event.keycode in [KEY_Z, KEY_X, KEY_C, KEY_TAB]
	if not meta:
		if not g.meta.starter_kit_active and not editing and SINGLE.has_point(p):
			editing = true
			return true
		if editing and (DONE.has_point(p) or (key and event.keycode == KEY_ESCAPE)):
			if DONE.has_point(p) and not g.meta.lessons.has("starter"):
				g.meta.lessons.starter = true
				g.save_meta()
			editing = false
			if target >= 0 and g.guidebook.gaps(g, target, g.starting_spells(true, g.meta.equipped46)).is_empty(): target = -1
			g.menu_notice = ""
			return true
		if not editing and g.meta.starter_kit_active:
			if CHOOSE.has_point(p):
				choosing = true
				g.menu_notice = ""
				return true
			if target >= 0 and CANCEL_TARGET.has_point(p):
				target = -1
				return true
		if not editing and g.meta.starter_kit_active and target < 0 and not before_auto.is_empty() and UNDO_AUTO.has_point(p):
			g.atelier.restore(g, before_auto)
			before_auto = {}
			return true
		if not editing and g.meta.starter_kit_active and AUTO.has_point(p):
			var build: Array = g.starting_spells(true, g.meta.equipped46)
			var id: int = preview_goal(g, build)
			var changes: = replacements(g, id, build)
			var matched: = changes.is_empty()
			if matched: changes = suggested_attacks(g, id, build)
			if changes.is_empty(): return true
			target = -1
			before_auto = g.atelier.snapshot(g)
			for slot in changes:
				if matched:
					g.meta.kit_attack_types[slot] = changes[slot]
				else:
					g.meta.kit_attack_types[slot] = build[slot].shape
					g.meta.starter_selection[slot] = g.START_ELEMENTS.find(changes[slot])
			g.save_meta()
			g.menu_notice = ""
			return true
	if not meta and (target >= 0 or not before_auto.is_empty()):
		var leaving: bool = BACK.has_point(p) or LEGACIES.has_point(p) or LINK.has_point(p) or g.atelier.ENTRY.has_point(p) or g.KIT_MODE_RECT.has_point(p)
		if leaving or (key and event.keycode == KEY_TAB): target = -1
		for slot in 4:
			if g.kit_slot_rect(slot).has_point(p): leaving = true
		if leaving or (key and event.keycode in [KEY_ESCAPE, KEY_TAB, KEY_1, KEY_2, KEY_3, KEY_4, KEY_Z, KEY_X, KEY_C]): before_auto = {}
	if BACK.has_point(p):
		editing = false
		g.menu_notice = ""
		g.state = "title"
		return true
	if not meta and LEGACIES.has_point(p):
		open_legacies(g)
		return true
	if (META_LINK if meta else LINK).has_point(p) or (key and event.keycode == KEY_TAB):
		editing = false
		g.state = "loadout" if meta else "meta"
		expanded = false
		g.menu_notice = ""
		g.catalog_grab_offset = -1
		return true
	if meta and FILTER.has_point(p):
		filtering = true
		g.catalog_grab_offset = -1
		return true
	if not meta and key and event.keycode in [KEY_Z, KEY_X, KEY_C]:
		editing = true
		g.menu_click(g.attack_type_rect([KEY_Z, KEY_X, KEY_C].find(event.keycode)).get_center())
		return true
	return false

func chip(g, r: Rect2, title: String, active: bool):
	var hot: bool = g.button_hot(r)
	g.moon_frame(r, active, hot, true, 0)
	g.text_center_fit(r.get_center() + Vector2(0, 5), title, r.size.x - 16, 15, g.MOON_GOLD if active else WHITE)

func filters(g):
	g.draw_rect(Rect2(0, 0, g.W, g.H), Color("080920be"))
	g.MoonUI.page(g, Rect2(292, 142, 696, 400))
	g.MoonUI.heading(g, 199, "Filter" if g.options84.english else "강화 분류", 26, 300)
	g.draw_line(Vector2(931, 176), Vector2(949, 194), WHITE, 3, true)
	g.draw_line(Vector2(949, 176), Vector2(931, 194), WHITE, 3, true)
	for i in GROUPS.size():
		chip(g, filter_rect(true, i), GROUPS[i], i == category)
	g.cute_button(RESET, ("Lowest price" if g.options84.english else "낮은 가격순") + ("  ✓" if cheap else ""), cheap)

func header(g, items: Array):
	var meta: bool = g.state == "meta"
	if meta or not expanded: g.cute_button(BACK, "Back" if g.options84.english else "성소로 돌아가기", true)
	if meta:
		g.MoonUI.heading(g, 62, "영구 강화")
		g.draw_currency_value(Rect2(75, 28, 158, 44), g.Currency.SHARD, str(int(g.meta.shards)), 24, Color("b6edff"))
		g.cute_button(FILTER, GROUPS[category] + ((" · Price" if g.options84.english else " · 가격순") if cheap else "") + "   ▾")
		g.cute_button(META_LINK, "마법 편성")
	else:
		if expanded or editing: g.draw_currency_value(Rect2(55, 25, 128, 48), g.Currency.CORE, str(int(g.meta.cores)), 22)
		if not expanded:
			g.MoonUI.heading(g, 62, "마법 편성")
			if not editing and not g.meta.starter_kit_unlocked:
				g.draw_currency_value(Rect2(182, 25, 128, 48), g.Currency.SEAL, str(int(g.meta.sanctuary_gold)), 22)
			link_button(g, LINK, "영구 강화", "power")
			return
		g.MoonUI.heading(g, 62, "유산 선택")
		g.cute_button(FOLD, "Back" if g.options84.english else ("첫 화면으로" if from_title else "마법 편성으로"), true)
		for i in PERKS.size():
			chip(g, filter_rect(false, i), PERKS[i], i == legacy)
	if items.is_empty():
		var msg: String = ["표시할 유산 없음", "장착한 유산 없음", "보유한 유산 없음", "지금 해금할 유산 없음", "모든 조건 달성", "지금 강화할 유산 없음"][legacy]
		if meta: msg = "지금 강화할 항목 없음" if category == 1 else "완료한 강화 없음"
		g.centered(372 if meta else 452, msg, 21, MUTED)

func meter(g, r: Rect2, fraction: float, color: Color):
	g.cute_panel(r, Color("514064"), Color.TRANSPARENT, 4, 0)
	r.size.x *= clampf(fraction, 0, 1)
	if r.size.x > 0: g.cute_panel(r, color, Color.TRANSPARENT, 4, 0)

func link_button(g, r: Rect2, title: String, key: String):
	var face: Rect2 = g.button_face(r, false, g.button_hot(r))
	g.title_menu.icon(g, face.position + Vector2(36, 28), g.UPGRADE_PIXEL_ICONS, g.UPGRADE_ICON_KEYS.find(key), 36)
	g.text_center_fit(face.get_center() + Vector2(15, 6), title, 147, 18, WHITE)

func quick_build(g):
	var pick: Vector2i = g.atelier.selected(g)
	var shape: int = pick.y
	for i in range(3 if editor_visible(g) else 0):
		var r: Rect2 = g.attack_type_rect(i)
		g.moon_frame(r, i == shape, g.button_hot(r), true, 0)
		g.draw_skill_icon(r.position + Vector2(52, 44), pick.x, g.ATTACK_TYPES[i], 56)
		var shortcut: String = "" if g.touch.enabled else ["   Z", "   X", "   C"][i]
		g.label_fit(r.position + Vector2(97, 37), g.ATTACK_LABELS[i] + shortcut, 200, 22, WHITE)
		var desc: Array = ["Fire at enemies", "Circle around you", "Hit an area"] if g.options84.english else ["적을 향해 쏴요", "내 주위를 돌며 공격해요", "바닥에 깔아 계속 공격해요"]
		g.label_fit(r.position + Vector2(97, 66), desc[i], 236, 17, MUTED)
	link_button(g, LEGACIES, "Legacies" if g.options84.english else "유산 선택", "mastery")
	link_button(g, g.atelier.ENTRY, "마법 연구실", "study")

func element_rect(i: int) -> Rect2:
	return Rect2(71 + i * 191, 222, 181, 84)

func elements(g):
	var pick: Vector2i = g.atelier.selected(g)
	for i in range(6):
		var el: int = g.START_ELEMENTS[i]
		var r: = element_rect(i)
		var hot: bool = g.button_hot(r)
		var tint: Color = g.COLORS[el]
		var active: = pick.x == el
		var owned: bool = g.meta.unlocked[i]
		var fill: = Color("251c3c").lerp(tint, 0.24 if active else 0.12 if hot else 0.04)
		g.cute_panel(r, fill, WHITE if hot else tint if active else Color("685482"), 17, 2 if active or hot else 1)
		var attack: String = g.start_attack_type(i, g.kit_swap_slot if g.meta.starter_kit_active else -1)
		g.draw_skill_icon(r.position + Vector2(34, 42), el, attack, 45)
		g.label_fit(r.position + Vector2(66, 36), g.ko(g.ELEMENTS[el]), 110, 20, tint)
		if owned:
			g.label_fit(r.position + Vector2(66, 64), g.traits.tag(el, attack, g.options84.english), 110, 16, WHITE if active else MUTED)
		else:
			g.draw_currency_value(Rect2(r.position + Vector2(64, 45), Vector2(99, 24)), g.Currency.CORE, "%d  해금" % (i + 1), 16, MINT if g.meta.cores >= i + 1 else g.MOON_GOLD)
	var build: Array = g.starting_spells(g.meta.starter_kit_active, g.meta.equipped46)
	var id: int = preview_goal(g, build)
	var missing: int = g.guidebook.gaps(g, id, build).size()
	var shape: = pick.y
	g.label_fit(Vector2(188, 486), g.traits.note(pick.x, g.ATTACK_TYPES[shape], g.options84.english), 380, 20, WHITE)
	g.label_fit(Vector2(188, 518), g.atelier.CONDITIONS[pick.x][shape] + " 피해 +15%", 390, 19, MINT)
	g.draw_skill_icon(Vector2(140, 491), pick.x, g.ATTACK_TYPES[shape], 62)
	var en: bool = g.options84.english
	var caption: = "Ultimate recipe" if en else "궁극기 조합"
	if build.size() == 1: caption = "Possible ultimate" if en else "조합 예시"
	elif missing > 0: caption = ("Change %d slots" if en else "속성 %d개 교체 필요") % missing
	g.draw_fusion_icon(Vector2(658, 491), id, 59)
	g.label_fit(Vector2(701, 484), caption, 289, 16, MUTED if missing > 0 else MINT)
	g.label_fit(Vector2(701, 515), g.ULT_NAMES[id], 289, 21, g.MOON_GOLD)

func pause(g):
	var floor_no: int = g.tower_floor() if g.endless_mode else g.stage + 1
	var area: String = g.district_name()
	g.MoonUI.page(g, Rect2(132, 73, 1016, 574))
	g.MoonUI.heading(g, 127, "%s   ·   %d층" % [area, floor_no], 31, 700)
	g.centered(160, "Lv.%d     ·     %d분 %02d초     ·     난이도 %d%%" % [g.level, floori(g.elapsed / 60.0), int(g.elapsed) % 60, roundi(g.run_difficulty * 100)], 16, g.MOON_GOLD)
	var left: = Rect2(160, 183, 302, 389)
	var right: = Rect2(818, 183, 302, 389)
	for r in [left, right]: g.cute_panel(r, Color("232443"), Color("535984"), 20, 1)
	g.label_fit(Vector2(187, 224), "내 주문", 90, 20, WHITE)
	var progress: String = "XP " + g.xp_stars.progress(g)
	g.text_center_fit(Vector2(359, 224), progress, 166, g.CombatHUD.fit_size(g, progress, 166, 15), MUTED)
	for i in range(4):
		var p: = Vector2(204, 270 + 63 * i)
		if i >= g.spells.size():
			g.text_center_fit(p + Vector2(107, 5), "빈 슬롯", 230, 15, MUTED)
			continue
		var spell: Dictionary = g.spells[i]
		var el: int = spell.element
		g.draw_skill_icon(p, el, spell.shape, 46)
		g.label_fit(p + Vector2(34, -4), "%s %s   Lv.%d" % [g.ko(g.ELEMENTS[el]), g.ko(spell.shape), spell.power], 205, 17, g.COLORS[el])
		var supports: Array = g.spell_supports(spell)
		g.label_fit(p + Vector2(34, 17), g.spell_stat_summary(spell), 185 - 20 * supports.size(), 13, MUTED)
		for j in supports.size():
			g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(p + Vector2(190 - 20 * j, 4), Vector2(18, 18)), g.icon_cell(g.UPGRADE_ICON_KEYS.find(supports[j].to_lower())))
	var ranks: = 0
	for card in g.general_slots: ranks += g.run_upgrade_level(card.kind)
	var cap: int = g.GENERAL_SLOT_CAP * g.RUN_UPGRADE_CAP
	g.text_center_fit(Vector2(311, 526), "자동 성장 중" if g.training_complete() else "공용 강화   %d / %d" % [ranks, cap], 262, 15, MINT)
	meter(g, Rect2(188, 541, 246, 7), float(ranks) / cap, MINT)
	g.text_center_fit(Vector2(969, 224), "이번 등반", 260, 21, WHITE)
	var score: int = g.current_score()
	var rows: = [["처치", g.kills], ["정예 / 보스", "%d / %d" % [g.elite_kills, g.bosses_killed]], ["최고 층", g.best_tower_floor()] if g.endless_mode else ["원소 연계", g.reaction_count], ["분신 피해", roundi(g.double_damage)], ["자리 교대", g.swap_casts], ["보유 골드", g.gold], ["현재 점수", score]]
	for i in range(rows.size()):
		var y: = 264 + i * 33
		g.label_fit(Vector2(846, y), rows[i][0], 120, 16, MUTED)
		g.text_center_fit(Vector2(1049, y), str(rows[i][1]), 110, 17, WHITE)
	g.draw_line(Vector2(844, 486), Vector2(1094, 486), Color("665070"), 1)
	g.text_center_fit(Vector2(969, 511), "정산 예상", 221, 14, g.MOON_GOLD)
	var rewards: Vector3i = g.run_rewards(score)
	for i in range(3):
		g.draw_currency_value(Rect2(830 + i * 93, 520, 90, 33), [g.Currency.SHARD, g.Currency.CORE, g.Currency.SEAL][i], str(rewards[i]), 16)
	var actions: = ["계속하기", "능력치", "설정", "등반 포기", "게임 종료"]
	var keys: = ["Esc", "Tab", "", "Q", ""]
	if g.can_retire():
		actions[3] = "등반 정산"
		actions.insert(3, "Save & Leave" if g.options84.english else "저장 후 나가기")
		keys.insert(3, "" if g.touch.enabled else "F5")
	for i in actions.size():
		g.cute_button(g.pause_rect84(i), actions[i], i == 0, true, keys[i], i == actions.size() - 1 or (i == 3 and not g.can_retire()))
	var status: = "포탈 개방" if g.exit_open else "보스 전투" if g.boss_spawned else "보스까지 최대 %d초" % ceili(maxf(0, g.BOSS_CYCLE_SECONDS - g.boss_cycle_elapsed - g.clear_bonus))
	if g.endless_mode:
		g.centered(603, status, 17, MINT)
		var save_note: = "Save & Leave keeps your run" if g.options84.english else "저장 후 나가면 이 자리에서 이어할 수 있어요"
		g.centered(628, "저장 실패 · 세이브 폴더 확인" if g.climb_save.failed else save_note, 14, g.MOON_GOLD if g.climb_save.failed else MUTED)
