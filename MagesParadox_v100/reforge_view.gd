extends RefCounted

const MINT: = Color("91f2d6")
const SOFT: = Color("c6c6e5")
const WARN: = Color("ffb98c")

func slot_rect(i: int, count: int) -> Rect2:
	return Rect2(640 + (i - (count - 1) * 0.5) * 286 - 134, 222, 268, 225)

func element_rect(i: int) -> Rect2:
	return Rect2(52 + (i % 3) * 394, 215 + floori(i / 3.0) * 122, 380, 108)

func shape_rect(i: int) -> Rect2:
	return Rect2(200 + i * 300, 280, 280, 190)

func projection(g, element: int) -> Dictionary:
	var build: Array = g.spells.duplicate()
	var slot: int = g.reforge_slot
	var old: Dictionary = build[slot]
	var next: Dictionary = g.reforged_spell(old, element, old.shape)
	build[slot] = next
	var paths: Array = g.guidebook.viable(g, build)
	var id: int = paths[0] if paths.size() == 1 else -1
	var active: int = g.ultimate_kind(g.spells)
	var lost: bool = active >= 0 and g.ultimate_kind(build) != active
	var en: bool = g.options84.english
	var hint: = ""
	if lost:
		hint = ("Unequips " if en else "장착 해제  ·  ") + g.ui_text(g.ULT_NAMES[active])
	elif id >= 0:
		var progress: Dictionary = g.fusion_progress(id, build, g.mastery(build))
		if progress.slots: hint = ("%d more spells" if en else "주문 %d개 더 필요") % progress.slots
		elif progress.levels: hint = ("%d more mastery" if en else "숙련도 %d 부족") % progress.levels
		elif id in g.fused_ults: hint = "Equipped" if en else "장착"
		else: hint = "Ready to fuse" if en else "합성 가능"
	elif paths.is_empty(): hint = "No matching ultimate" if en else "맞는 궁극기 없음"
	else: hint = ("%d possible ultimates" if en else "궁극기 후보 %d개") % paths.size()
	return {"id": id, "hint": hint, "lost": lost, "spell": next}

const BY_RECIPE: = Rect2(444, 558, 392, 62)
const CONFIRM: = Rect2(440, 581, 400, 66)

func recipe_rect(index: int) -> Rect2:
	return Rect2(47 + 240 * (index % 5), 158 + 201 * floori(index / 5.0), 226, 183)

func draw(g):
	if g.state == "reforge_recipe":
		draw_recipes(g)
		return
	if g.state == "reforge_confirm":
		draw_order(g, g.reforge_cache[g.reforge_sets.selected])
		return
	var en: bool = g.options84.english
	var price: int = g.reforge_price()
	var enough: bool = g.gold >= price
	var title: String
	match g.state:
		"reforge_slot": title = "Choose a spell" if en else "바꿀 주문 선택"
		"reforge_element": title = "Choose an element" if en else "새 속성 선택"
		_: title = "Choose an attack to swap" if en else "공격 방식을 고르면 교체돼요"
	g.MoonUI.heading(g, 103, title, 31)
	if g.state == "reforge_slot":
		g.centered(158, "Spell reforge" if en else "금단의 재구성", 19, SOFT)
		for i in g.spells.size():
			var spell: Dictionary = g.spells[i]
			var box: = slot_rect(i, g.spells.size())
			var face: Rect2 = g.button_face(box, false, g.button_hot(box))
			var c: = face.get_center()
			g.text_center_fit(c - Vector2(0, 78), ("Slot %d" if en else "%d번") % (i + 1), 210, 17, SOFT)
			g.MoonUI.medallion(g, c - Vector2(0, 20), 43, g.COLORS[spell.element], g.button_hot(box))
			g.draw_skill_icon(c - Vector2(0, 20), spell.element, spell.shape, 78)
			var name_text: String = g.ui_text(g.ko(g.ELEMENTS[spell.element])) + " " + g.ui_text(g.ATTACK_LABELS[g.ATTACK_TYPES.find(spell.shape)])
			g.text_center_fit(c + Vector2(0, 48), name_text, 235, 22, g.COLORS[spell.element])
			var level: = "Lv.%d" % spell.power
			if spell.power != g.inherited_power(spell): level += " → Lv.%d" % g.inherited_power(spell)
			g.text_center_fit(c + Vector2(0, 84), level, 222, 18, SOFT)
	elif g.state == "reforge_element":
		var old: Dictionary = g.spells[g.reforge_slot]
		g.centered(161, ("Slot %d  ·  " if en else "%d번  ·  ") % (g.reforge_slot + 1) + g.ui_text(g.ko(g.ELEMENTS[old.element])) + " " + g.ui_text(g.ATTACK_LABELS[g.ATTACK_TYPES.find(old.shape)]), 21, SOFT)
		for i in g.ELEMENTS.size():
			var info: = projection(g, i)
			var box: = element_rect(i)
			var hot: bool = g.button_hot(box)
			var face: Rect2 = g.button_face(box, false, hot)
			var p: = face.position
			g.draw_skill_icon(p + Vector2(45, 54), i, "", 58)
			var relevant: bool = info.id >= 0 or info.lost or g.spells.size() < 4
			if info.id >= 0 and not info.lost: g.cute_panel(face, Color.TRANSPARENT, MINT, 24, 2)
			g.label_fit(p + Vector2(87, 43 if relevant else 62), g.ko(g.ELEMENTS[i]), 188, 23, g.COLORS[i])
			var label: String = g.ULT_NAMES[info.id] if info.id >= 0 and not info.lost else info.hint
			if relevant: g.label_fit(p + Vector2(87, 79), label, 235, 17, WARN if info.lost else MINT if info.id >= 0 else SOFT)
			if info.id >= 0 and not info.lost: g.draw_fusion_icon(p + Vector2(330, 54), info.id, 50)
			if not g.touch.enabled: g.text_center_fit(p + Vector2(362, 24), str(i + 1), 28, 14, SOFT)
	else:
		draw_shapes(g, en, enough, price)
	var balance: = "%d G  →  %d G" % [g.gold, g.gold - price] if enough else ("%d G short" if en else "%d G 부족") % (price - g.gold)
	if g.state == "reforge_slot":
		g.centered(504, (("One spell  %d G" if en else "한 칸 교체  %d G") % price) + "     ·     " + balance, 21, g.MOON_GOLD if enough else WARN)
		if g.reforge_sets.can_open(g):
			g.cute_button(BY_RECIPE, "Swap by ultimate" if en else "궁극기로 한 번에 교체", true, true, "Tab")
		else:
			g.centered(580, "Fill all four slots to swap by ultimate" if en else "주문 네 칸을 채우면 궁극기별로 바꿀 수 있어요", 19, SOFT)
		return
	g.centered(541, balance, 22, g.MOON_GOLD if enough else WARN)
	if g.state != "reforge_shape":
		g.centered(584, ("Swap cost  %d G" if en else "교체 비용  %d G") % price, 18, SOFT)

func draw_shapes(g, en: bool, enough: bool, price: int):
	var old: Dictionary = g.spells[g.reforge_slot]
	var el: int = g.reforge_element_choice
	var info: = projection(g, el)
	var next: Dictionary = info.spell
	var status: String = info.hint
	if info.id >= 0 and not info.lost: status = g.ui_text(g.ULT_NAMES[info.id]) + "  ·  " + status
	g.centered(217, status, 20, WARN if info.lost else MINT if info.id >= 0 else SOFT)
	var label: String = ("Slot %d   " if en else "%d번   ") % (g.reforge_slot + 1)
	label += g.ui_text(g.ko(g.ELEMENTS[old.element])) + " " + g.ui_text(g.ATTACK_LABELS[g.ATTACK_TYPES.find(old.shape)]) + "   →   " + g.ui_text(g.ko(g.ELEMENTS[el]))
	g.centered(163, label, 22, g.MOON_TEXT)
	for i in g.ATTACK_TYPES.size():
		var same: bool = old.element == el and old.shape == g.ATTACK_TYPES[i]
		var enabled: = enough and not same
		var box: = shape_rect(i)
		var face: Rect2 = g.button_face(box, false, g.button_hot(box), enabled)
		var c: = face.get_center()
		g.draw_skill_icon(c - Vector2(0, 48), el, g.ATTACK_TYPES[i], 69)
		g.text_center_fit(c + Vector2(0, 10), g.ATTACK_LABELS[i], 232, 22, g.MOON_TEXT)
		var action: = ("Current" if en else "현재 주문") if same else ("Swap" if en else "교체") + "  %d G" % price
		if not same and not enough: action = "Not enough gold" if en else "골드 부족"
		if not g.touch.enabled: g.text_center_fit(face.position + Vector2(25, 32), str(i + 1), 30, 16, SOFT)
		g.text_center_fit(c + Vector2(0, 57), action, 236, 19, MINT if enabled else SOFT)
	var removed: int = g.spell_supports(old).size() - g.spell_supports(next).size()
	var details: = PackedStringArray()
	if old.power != next.power: details.append("Lv.%d → Lv.%d" % [old.power, next.power])
	if removed > 0: details.append(("Lose %d bonus effects" if en else "추가 효과 %d개 사라짐") % removed)
	for key in ["impact_rank", "size_bonus", "shot_bonus", "pierce_bonus", "attunement"]:
		if old.get(key, 0) > 0:
			details.append("Spell upgrades reset" if en else "주문 강화 초기화")
			break
	if not details.is_empty(): g.centered(587, "    ·    ".join(details), 18, WARN)
	if removed > 0 or old.power > next.power:
		g.centered(622, "Level up to train this slot again" if en else "레벨이 오르면 이 슬롯을 다시 강화할 수 있어요", 17, MINT)

func draw_recipes(g):
	var en: bool = g.options84.english
	g.MoonUI.heading(g, 91, "Choose an ultimate" if en else "궁극기 선택", 32)
	g.centered(132, "Keep attack types. Only mismatched elements change." if en else "공격 방식은 그대로, 다른 속성만 바꿔요", 20, SOFT)
	for i in g.ACTIVE_ULTIMATES.size():
		var id: int = g.ACTIVE_ULTIMATES[i]
		var plan: Dictionary = g.reforge_cache[id]
		var box: = recipe_rect(i)
		var same: bool = plan.changed.is_empty()
		var hot: bool = g.button_hot(box)
		var face: Rect2 = g.button_face(box, false, hot, not same)
		var c: = face.get_center()
		var accent: = Color(g.battle_art.ART[id][1])
		if same: g.cute_panel(face, Color("202239"), MINT, 24, 2)
		g.MoonUI.medallion(g, c - Vector2(0, 47), 34, accent, hot and not same)
		g.draw_fusion_icon(c - Vector2(0, 47), id, 59)
		if not g.touch.enabled:
			g.text_center_fit(face.position + Vector2(22, 29), str((i + 1) % 10), 30, 16, SOFT)
		g.text_center_fit(c + Vector2(0, 13), g.ULT_NAMES[id], 213, 21, g.MOON_TEXT)
		for j in 4:
			g.draw_skill_icon(c + Vector2((j - 1.5) * 32, 37), plan.spells[j].element, "", 29)
		var tag: = ("Current set" if en else "현재 조합") if same else "%d G" % plan.price
		var ink: Color = MINT if same else g.MOON_GOLD if g.gold >= plan.price else WARN
		g.text_center_fit(c + Vector2(0, 77), tag, 207, 18, ink)
	g.centered(610, ("Balance   %d G" if en else "보유 골드   %d G") % g.gold, 22, g.MOON_GOLD)
	g.centered(651, "Select to preview" if en else "선택하면 교체 결과를 미리 볼 수 있어요", 18, SOFT)

func draw_order(g, plan: Dictionary):
	var en: bool = g.options84.english
	var ready: bool = plan.need == 0
	var enough: bool = g.gold >= plan.price
	var accent: = Color(g.battle_art.ART[plan.id][1])
	g.MoonUI.medallion(g, Vector2(640, 72), 45, accent, true)
	g.draw_fusion_icon(Vector2(640, 72), plan.id, 79)
	g.MoonUI.heading(g, 161, g.ULT_NAMES[plan.id], 32)
	var status: = "Equip now" if en else "교체 즉시 장착"
	if not ready:
		var counts: Array = g.mastery(plan.spells)
		var threshold: int = g.mastery_need(g.recipe_shape(plan.id)[0])
		var needs: = PackedStringArray()
		for el in g.ULT_RECIPES[plan.id]:
			if counts[el] < threshold:
				needs.append(g.ui_text(g.ko(g.ELEMENTS[el])) + " +%d" % (threshold - counts[el]))
		status = ("Mastery needed   " if en else "필요 숙련도   ") + "  ·  ".join(needs) + ("   →   Auto-equip" if en else "   →   자동 장착")
	g.centered(205, status, 21, MINT if ready else g.MOON_GOLD)
	for i in 4:
		var old: Dictionary = g.spells[i]
		var next: Dictionary = plan.spells[i]
		var changed: bool = i in plan.changed
		var c: = Vector2(640 + (i - 1.5) * 280, 344)
		var tone: Color = g.COLORS[next.element]
		g.cute_panel(Rect2(c - Vector2(132, 103), Vector2(264, 206)), Color("26223e").lerp(tone, 0.1 if changed else 0.0), tone if changed else Color("656181"), 21, 2)
		var shape: String = g.ui_text(g.ATTACK_LABELS[g.ATTACK_TYPES.find(next.shape)])
		g.text_center_fit(c - Vector2(0, 68), ("Slot %d  ·  " if en else "%d번  ·  ") % (i + 1) + shape, 243, 19, SOFT)
		if changed:
			g.draw_skill_icon(c - Vector2(67, 21), old.element, old.shape, 59)
			g.button_arrow(c - Vector2(0, 21), g.MOON_GOLD)
			g.draw_skill_icon(c + Vector2(67, -21), next.element, next.shape, 63)
			for sign_x in [-1, 1]:
				var el: int = next.element if sign_x > 0 else old.element
				g.text_center_fit(c + Vector2(sign_x * 67, 37), g.ko(g.ELEMENTS[el]), 120, 19, g.COLORS[el])
		else:
			g.draw_skill_icon(c - Vector2(0, 21), old.element, old.shape, 63)
			g.text_center_fit(c + Vector2(0, 37), "Keep" if en else "유지", 219, 19, MINT)
		var lv: = "Lv.%d" % old.power
		if next.power != old.power: lv += "  →  Lv.%d" % next.power
		g.text_center_fit(c + Vector2(0, 80), lv, 230, 20, g.MOON_TEXT)
	var changes: = PackedStringArray()
	changes.append(("Change %d slots" if en else "%d칸 교체") % plan.changed.size())
	if plan.reset: changes.append("Reset upgrades" if en else "교체한 주문 강화 초기화")
	if plan.lost: changes.append(("Lose %d bonus effects" if en else "추가 효과 %d개 사라짐") % plan.lost)
	g.centered(493, "   ·   ".join(changes), 19, WARN if plan.reset or plan.lost else SOFT)
	var balance: = "%d G  →  %d G" % [g.gold, g.gold - plan.price] if enough else ("%d G short" if en else "%d G 부족") % (plan.price - g.gold)
	g.centered(546, balance, 22, g.MOON_GOLD if enough else WARN)
	g.cute_button(CONFIRM, ("Swap   %d G" if en else "교체하기   %d G") % plan.price, true, enough)
