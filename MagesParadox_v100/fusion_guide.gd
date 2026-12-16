extends RefCounted

const ALL: = Rect2(246, 635, 178, 42)
const MINT: = Color("90f1d6")
const INK: = Color("1b1b38")
var show_all: = false



func gaps(g, id: int, build: Array) -> Array:
	var missing: = []
	for el in g.ULT_RECIPES[id]:
		for j in range(4 / g.ULT_RECIPES[id].size()): missing.append(el)
	for spell in build: missing.erase(int(spell.element))
	return missing

func viable(g, build: Array) -> Array:
	var ids: = []
	for id in g.ACTIVE_ULTIMATES:
		if gaps(g, id, build).size() + build.size() == 4: ids.append(id)
	return ids

func goal(g, build: Array, manual: bool = true) -> int:
	if manual and g.tracked_recipe in g.ACTIVE_ULTIMATES: return g.tracked_recipe
	var best: = -1
	var score: = 999
	for id in g.ACTIVE_ULTIMATES:
		var cost: = gaps(g, id, build).size()

		if cost < score:
			best = id
			score = cost
	return best

func next_step(g, id: int) -> String:
	if g.run_slot_cap < 4: return "Unlock all 4 spell slots" if g.options84.english else "궁극기에는 슬롯 4개 필요"
	var need: = gaps(g, id, g.spells)
	if need.size() + g.spells.size() > 4:
		var allowed: Array = g.ULT_RECIPES[id]
		var copies: Array = g.recipe_shape(id)
		for j in g.spells.size():
			var idx: int = allowed.find(g.spells[j].element)
			if idx < 0 or copies[idx] == 0:
				if g.options84.english: return "Swap slot %d to %s" % [j + 1, g.ELEMENTS[need[0]]]
				return "주문 교체 · %d번을 %s 주문으로" % [j + 1, g.ko(g.ELEMENTS[need[0]])]
			copies[idx] -= 1
	if not need.is_empty():
		if g.options84.english: return "Learn %s on level up" % g.ELEMENTS[need[0]]
		return "레벨업 때 " + g.ko(g.ELEMENTS[need[0]]) + " 주문 배우기"
	var counts: Array = g.mastery(g.spells)
	for el in g.ULT_RECIPES[id]:
		var threshold: int = g.mastery_need(g.recipe_shape(id)[0])
		if counts[el] < threshold:
			if g.options84.english: return "%s mastery %d/%d" % [g.ELEMENTS[el], counts[el], threshold]
			return "%s 강화 · 숙련도 %d/%d" % [g.ko(g.ELEMENTS[el]), counts[el], threshold]
	if g.options84.english: return "Equipped" if id == g.ultimate_kind(g.spells) else ("Equip" if id in g.fused_ults else "Fuse at the altar")
	return "장착 중" if id == g.ultimate_kind(g.spells) else ("장착 가능" if id in g.fused_ults else "제단에서 합성")

func helps(g, id: int, card: Dictionary) -> bool:
	if card.kind == "unlock": return card.value in gaps(g, id, g.spells)
	if card.kind not in ["geometry", "mastery", "power"]: return false
	var el: int = g.spells[card.slot].element
	if el not in g.ULT_RECIPES[id]: return false
	return g.mastery(g.spells)[el] < g.mastery_need(g.recipe_shape(id)[0])

func prioritize(g, upgrades: Array, pool: Array):
	if g.run_slot_cap < 4 or g.ultimate_kind(g.spells) >= 0: return
	var id: = goal(g, g.spells)
	for cards in [upgrades, pool]:
		for i in cards.size():
			if helps(g, id, cards[i]):
				cards.push_back(cards.pop_at(i))
				return

func offer(g, pool: Array):
	var id: = goal(g, g.spells)
	var wanted: = gaps(g, id, g.spells)
	var routes: = viable(g, g.spells)
	if not routes.is_empty() and id not in routes: wanted = gaps(g, goal(g, g.spells, false), g.spells)
	var alternate: = []
	for route in routes:
		for el in gaps(g, route, g.spells):
			if el not in wanted and el not in alternate: alternate.append(el)
	var pick: Dictionary = pool[0]
	for card in pool:
		if card.value in wanted:
			pick = card
			break
	g.choices.push_front(pick)

	if not alternate.is_empty() and g.tracked_recipe < 0 and g.run_slot_cap == 4:
		for card in pool:
			if card.value in alternate:
				g.choices.insert(1, card)
				if g.choices.size() > 3: g.choices.pop_back()
				break

func slots(g, id: int, center: Vector2, step: float):
	var missing: = gaps(g, id, g.spells)
	var copies: int = g.recipe_shape(id)[0]
	for i in 4:
		var el: int = g.ULT_RECIPES[id][i / copies]
		var empty: bool = i % copies >= copies - missing.count(el)
		var pos: = center + Vector2((i - 1.5) * step, 0)
		var size: = step - 7
		var tint: Color = g.COLORS[el]
		g.cute_panel(Rect2(pos - Vector2.ONE * size / 2, Vector2.ONE * size), INK if empty else INK.lerp(tint, 0.21), Color("625e80") if empty else tint, 12, 1 if empty else 2)
		g.draw_skill_icon(pos, el, "", size - 5, Color(1, 1, 1, 0.39) if empty else Color.WHITE)
		if empty:
			var dot: = pos + Vector2(size * 0.37, size * 0.37)
			g.draw_target.draw_circle(dot, 8, INK)
			g.draw_target.draw_line(dot - Vector2(4, 0), dot + Vector2(4, 0), MINT, 2)
			g.draw_target.draw_line(dot - Vector2(0, 4), dot + Vector2(0, 4), MINT, 2)

func choice_hint(g, id: int) -> String:
	var missing: = gaps(g, id, g.spells)
	if missing.is_empty() or missing.size() + g.spells.size() > 4 or g.run_slot_cap < 4:
		return next_step(g, id)
	for card in g.choices:
		if card.kind == "unlock" and card.value in missing:
			return g.ko(g.ELEMENTS[card.value]) + (" spell" if g.options84.english else " 주문 배우기")
	var need: int = g.mastery_need(g.recipe_shape(id)[0])
	var counts: Array = g.mastery(g.spells)
	for card in g.choices:
		if card.kind in ["power", "geometry", "mastery"] and helps(g, id, card):
			var el: int = g.spells[card.slot].element
			return "%s %s %d/%d" % [g.ko(g.ELEMENTS[el]), "Mastery" if g.options84.english else "숙련도", counts[el], need]
	return g.recipe_rule(id)


func ready_recipe(g) -> int:
	if g.replay_id >= 0 or g.spells.size() != 4: return -1
	for id in g.available_ults(g.spells):
		if id not in g.fused_ults: return id
	return -1

func guiding(g) -> bool:
	if g.state != "play" or g.seal_locked or g.at_portal(): return false
	if g.destination.is_finite(): return g.destination == g.ULT_SHRINE_POSITION
	return g.options84.hints and not g.boss_spawned

func shrine_marker(g, id: int):
	var here: Vector2 = g.cues.screen(g, g.player)
	var altar: Vector2 = g.cues.screen(g, g.ULT_SHRINE_POSITION)
	var safe: = Rect2(81, 166, 918 if g.touch.enabled else 940, 360)
	var pos: = altar - Vector2(0, 103)
	var onscreen: = safe.has_point(pos)
	var dir: = here.direction_to(altar)
	if not onscreen:

		var origin: = here.clamp(safe.position + Vector2.ONE, safe.end - Vector2.ONE)
		dir = origin.direction_to(altar)
		var dx: = ((safe.end.x if dir.x > 0 else safe.position.x) - origin.x) / dir.x if absf(dir.x) > 0.0001 else INF
		var dy: = ((safe.end.y if dir.y > 0 else safe.position.y) - origin.y) / dir.y if absf(dir.y) > 0.0001 else INF
		pos = origin + dir * minf(origin.distance_to(altar), minf(dx, dy))
	else:
		dir = Vector2.DOWN
	pos = pos.round()
	var gold: Color = g.MOON_GOLD
	var d = g.draw_target
	d.draw_circle(pos, 26, INK)
	d.draw_arc(pos, 25, 0, TAU, 40, gold, 2, true)
	g.draw_fusion_icon(pos, id, 40)
	var tip: = pos + dir * (38 + sin(g.anim_time * 4) * 2)
	var side: = dir.orthogonal() * 9
	var arrow: = PackedVector2Array([tip - dir * 9 + side, tip, tip - dir * 9 - side])
	d.draw_polyline(arrow, INK, 8, true)
	d.draw_polyline(arrow, gold, 4, true)
	if not onscreen:
		var text: = "%d m" % ceili(g.player.distance_to(g.ULT_SHRINE_POSITION) / 40)
		var center: = pos + Vector2(0, 46 if dir.y < 0.55 else -46)
		g.cute_panel(Rect2(center - Vector2(35, 14), Vector2(70, 28)), INK, Color.TRANSPARENT, 12, 0)
		g.text_center_fit(center + Vector2(0, 5), text, 65, 16, gold)



func draw_tracker(g, id: int):
	var chip: Rect2 = g.HUD_RECIPE
	var origin: = chip.position
	g.cute_panel(chip, Color("242039"), Color("89799f"), 14, 1)
	if chip.has_point(g.ui_cursor.position): g.draw_hover_rim(chip, 14)
	g.draw_fusion_icon(origin + Vector2(24, 27), id, 34)
	g.label_fit(origin + Vector2(48, 21), g.ULT_NAMES[id], 159, 15, Color("ffecd6"))
	var missing: = gaps(g, id, g.spells)
	var start: = origin + Vector2(48, 38)
	if not missing.is_empty():
		g.label_fit(start + Vector2(0, 5), "Need" if g.options84.english else "필요 주문", 61, 14, g.MOON_BLUE)
		for i in missing.size(): g.draw_skill_icon(start + Vector2(75 + 24 * i, 0), missing[i], "", 24)
		return
	var levels: Array = g.mastery(g.spells)
	var recipe: Array = g.ULT_RECIPES[id]
	var need: int = g.mastery_need(g.recipe_shape(id)[0])
	if g.fusion_progress(id, g.spells, levels).levels == 0:
		g.label_fit(start + Vector2(0, 5), g.combat_notes.recipe_hint(g, id), 158, 14, MINT)
		return
	var step: = 160.0 / recipe.size()
	for i in recipe.size():
		var el: int = recipe[i]
		var p: = start + Vector2(i * step + 10, 0)
		var n: = mini(need, levels[el])
		g.draw_skill_icon(p, el, "", 24)
		if n == need:
			var tick: = PackedVector2Array([p + Vector2(13, 0), p + Vector2(17, 4), p + Vector2(24, -4)])
			g.draw_target.draw_polyline(tick, MINT, 2.5, true)
		elif recipe.size() == 4:
			for j in need:
				g.draw_target.draw_rect(Rect2(p + Vector2(13 + 7 * j, -3), Vector2(5, 7)), g.COLORS[el] if j < n else Color("615779"))
		else:
			g.label_fit(p + Vector2(14, 5), "%d/%d" % [n, need], 49, 14, g.MOON_BLUE)
			if recipe.size() == 1:
				g.CombatHUD.gauge(g, Rect2(p + Vector2(69, -3), Vector2(74, 6)), float(n) / need, g.COLORS[el])

func level_recipe(g) -> int:
	if g.run_slot_cap != 4 or g.spells.size() != 4 or g.guardian_reward_pending: return -1
	if not g.options84.hints and g.tracked_recipe < 0: return -1
	if g.ultimate_kind(g.spells) >= 0: return -1
	var id: = goal(g, g.spells)
	return id if gaps(g, id, g.spells).is_empty() else -1

func gain_for(g, card: Dictionary) -> int:
	match card.kind:
		"geometry": return 1
		"mastery": return 2
		"power": return mini(card.value, g.SPELL_POWER_CAP - g.spells[card.slot].power)
	return 0



func level_meter(g, id: int):
	var levels: Array = g.mastery(g.spells)
	var recipe: Array = g.ULT_RECIPES[id]
	var need: int = g.mastery_need(g.recipe_shape(id)[0])
	var ready: bool = g.fusion_progress(id, g.spells, levels).levels == 0
	var focus: int = g.focused_card(g.upgrade_focus, g.choices.size()) if not g.touch.enabled else -1
	var gain: = 0
	var element: = -1
	if focus >= 0:
		var card: Dictionary = g.choices[focus]
		gain = gain_for(g, card)
		if gain > 0: element = g.spells[card.slot].element
	var step: = minf(165, 448.0 / recipe.size())
	var width: = 240.0 + (205.0 if ready else recipe.size() * step)
	var box: = Rect2(640 - width / 2, 105, width, 77)
	g.cute_panel(box, Color("1c1b37"), g.MOON_GOLD if ready else Color("56517c"), 22, 1)
	var p: = box.position
	g.draw_fusion_icon(p + Vector2(42, 38), id, 54)
	g.label_fit(p + Vector2(83, 46), g.ULT_NAMES[id], 147, 19, g.MOON_GOLD)
	if ready:
		g.text_center_fit(p + Vector2(331, 45), next_step(g, id), 190, 18, MINT)
		return
	for i in recipe.size():
		var el: int = recipe[i]
		var n: = mini(levels[el], need)
		var projected: = mini(n + gain, need) if element == el else n
		var tint: Color = g.COLORS[el]
		var pos: = p + Vector2(239 + i * step, 0)
		g.draw_skill_icon(pos + Vector2(17, 29), el, "", 36)
		g.text_center_fit(pos + Vector2(step / 2 + 10, 36), "%d/%d" % [n, need], step - 48, 18, MINT if n == need else Color.WHITE)
		var track: = Rect2(pos + Vector2(0, 53), Vector2(step - 20, 7))
		g.cute_panel(track, Color("494260"), Color.TRANSPARENT, 3, 0)
		if projected > n:
			g.cute_panel(Rect2(track.position, Vector2(track.size.x * projected / need, 7)), Color.WHITE, Color.TRANSPARENT, 3, 0)
		if n > 0:
			g.cute_panel(Rect2(track.position, Vector2(track.size.x * n / need, 7)), tint, Color.TRANSPARENT, 3, 0)

func compact_hint(g, card: Dictionary, ready: int) -> Dictionary:
	if g.run_slot_cap != 4 or g.guardian_reward_pending or g.ultimate_kind(g.spells) >= 0: return {}
	var en: bool = g.options84.english
	if ready >= 0:
		var ready_label: String = g.ULT_NAMES[ready]
		if g.spells.size() == 4 and (g.options84.hints or g.tracked_recipe >= 0):
			ready_label = "Unlock fusion" if en else "선택 시 합성 가능"
		if ready in [g.chest_ult, g.reforge_target]: ready_label = "Awaken ultimate" if en else "궁극기 각성"
		return {"id": ready, "text": ready_label, "color": g.MOON_GOLD}
	if not g.options84.hints and g.tracked_recipe < 0: return {}
	if card.kind == "unlock":
		var paths: = viable(g, g.spells + [{"element": card.value}])
		if paths.is_empty():
			return {"id": -1, "text": "Swap a spell to fuse" if en else "합성하려면 주문 교체 필요", "color": g.MOON_GOLD}
		if g.tracked_recipe >= 0 and g.tracked_recipe not in paths:
			return {"id": -1, "text": "Changes your recipe" if en else "추적 중인 조합이 바뀌어요", "color": g.MOON_GOLD}
		if paths.size() > 1 and g.tracked_recipe < 0:
			return {"id": -1, "text": ("%d possible ultimates" if en else "궁극기 후보 %d개") % paths.size(), "color": MINT}
		var route: int = g.tracked_recipe if g.tracked_recipe >= 0 else paths[0]
		return {"id": route, "text": ("Goal  " if en else "목표  ") + g.ULT_NAMES[route], "color": MINT}
	if card.kind not in ["geometry", "power", "mastery"]: return {}
	var id: int = g.tracked_recipe
	if id < 0:
		if g.spells.size() != 4: return {}
		var paths: = viable(g, g.spells)
		if paths.size() != 1: return {}
		id = paths[0]
	if not helps(g, id, card) or gaps(g, id, g.spells).size() + g.spells.size() > 4: return {}
	var need: int = g.mastery_need(g.recipe_shape(id)[0])
	var current: int = g.mastery(g.spells)[g.spells[card.slot].element]
	var gain: = gain_for(g, card)
	var label: = ("Mastery  %d → %d / %d" if en else "숙련도  %d → %d / %d") % [current, current + gain, need]
	if current + gain >= need: label = "Mastery reached" if en else "이 속성 숙련도 달성"
	if g.spells.size() == 4:
		var el: int = g.spells[card.slot].element
		label = ("Mastery +%d" if en else "숙련도 +%d") % gain
		if current + gain >= need: label = "Mastery complete" if en else "숙련도 달성"
		return {"id": id, "element": el, "text": label, "color": MINT}
	return {"id": id, "text": label, "color": MINT}

func draw_compact_hint(g, r: Rect2, hint: Dictionary):
	if hint.is_empty(): return
	var center: = Vector2(r.get_center().x, r.position.y + 262)
	var width: = clampf(g.font.get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 56, 152, r.size.x - 24)
	var box: = Rect2(center - Vector2(width / 2, 17), Vector2(width, 34))
	g.cute_panel(box, INK, Color.TRANSPARENT, 16, 0)
	if hint.has("element"):
		g.draw_skill_icon(box.position + Vector2(20, 17), hint.element, "", 30)
		center.x += 14
	elif hint.id >= 0:
		g.draw_fusion_icon(box.position + Vector2(20, 17), hint.id, 25)
		center.x += 14
	g.text_center_fit(center + Vector2(0, 6), hint.text, width - 40, 16, hint.color)

func banner(g, id: int):
	g.cute_panel(Rect2(272, 99, 736, 77), Color("232343"), Color("545481"), 20, 1)
	g.draw_fusion_icon(Vector2(319, 137), id, 54)
	g.label_fit(Vector2(363, 145), g.ULT_NAMES[id], 164, 21, Color("fff0cf"))
	slots(g, id, Vector2(618, 137), 43)
	g.text_center_fit(Vector2(849, 144), choice_hint(g, id), 276, 18, MINT)

func badge(g, r: Rect2, id: int, card: Dictionary, ready: int):
	var label: = ""
	if ready >= 0: label = "합성 가능 · " + g.ULT_NAMES[ready]
	elif helps(g, id, card):
		if card.kind == "unlock":
			var el: int = card.value
			var total: int = g.recipe_shape(id)[0]
			label = "합성 재료 · %s %d/%d" % [g.ko(g.ELEMENTS[el]), total - gaps(g, id, g.spells).count(el) + 1, total]
		else:
			var gain: = gain_for(g, card)
			var el: int = g.spells[card.slot].element
			label = "%s 숙련도 +%d" % [g.ko(g.ELEMENTS[el]), gain]
	elif card.kind == "unlock":
		var build: Array = g.spells + [{"element": card.value}]
		var paths: = viable(g, build)
		if not paths.is_empty():
			label = g.recipe_rule(goal(g, build, false))
		else:
			label = "Reforge needed" if g.options84.english else "합성하려면 재구성 필요"
	if label == "": return
	var color: Color = g.MOON_GOLD if ready >= 0 else (MINT if card.kind != "unlock" or helps(g, id, card) else Color("c2b6ef"))
	var chip: = Rect2(r.position + Vector2(11, 259), Vector2(r.size.x - 22, 24))
	g.cute_panel(chip, INK, color, 12, 1)
	g.text_center_fit(chip.get_center() + Vector2(0, 5), label, chip.size.x - 14, 16 if g.touch.enabled else 14, color)

func action_rect(r: Rect2) -> Rect2:
	return Rect2(r.position + Vector2(18, 346), Vector2(r.size.x - 36, 50))

func can_mark(g, id: int) -> bool:
	return g.grimoire_return == "play" and g.replay_id < 0 and id not in g.fused_ults and not g.near_ultimate_shrine() and id in g.available_ults(g.spells)

func recipe_card(g, r: Rect2, id: int, counts: Array, tracked: bool, ready: bool, equipped: bool, at_shrine: bool):
	var tint: Color = g.COLORS[g.ULT_ELEMENTS[id]]
	var edge: Color = g.MOON_GOLD if equipped else g.MOON_BLUE if tracked else Color("666591")
	g.cute_panel(r, Color("20203e").lerp(tint, 0.1), edge, 24, 2)
	if r.has_point(g.ui_cursor.position): g.draw_hover_rim(r, 24, ready)
	var mid: = r.get_center().x
	g.text_center_fit(Vector2(r.end.x - 58, r.position.y + 35), "%ds" % ceili(g.ultimate_cooldown_duration(id)) if g.options84.english else "쿨타임 %d초" % ceili(g.ultimate_cooldown_duration(id)), 100, 16, Color("ccc6e8"))
	g.draw_fusion_icon(Vector2(mid, r.position.y + 57), id, 84)
	if g.tracked_recipe == id and not equipped:
		g.label_fit(r.position + Vector2(21, 35), "추적 중", 90, 16, g.MOON_BLUE)
	g.text_center_fit(Vector2(mid, r.position.y + 134), g.ULT_NAMES[id], 328, 27, g.MOON_TEXT)
	g.text_center_fit(Vector2(mid, r.position.y + 167), g.ULT_DETAILS[id], 330, 19, tint)
	slots(g, id, Vector2(mid, r.position.y + 215), 59)
	g.text_center_fit(Vector2(mid, r.position.y + 273), "Mastery" if g.options84.english else "속성별 숙련도", 335, 17, Color("ccc6e8"))
	var recipe: Array = g.ULT_RECIPES[id]
	var need: int = g.mastery_need(g.recipe_shape(id)[0])
	var step: = minf(124, 328.0 / recipe.size())
	for j in recipe.size():
		var el: int = recipe[j]
		var pos: = Vector2(mid + (j - (recipe.size() - 1) * 0.5) * step, r.position.y + 310)
		g.draw_skill_icon(pos - Vector2(24, 0), el, "", 26)
		g.text_center_fit(pos + Vector2(13, 6), "%d/%d" % [mini(counts[el], need), need], 49, 17, MINT if counts[el] >= need else g.MOON_GOLD)
	var can_equip: bool = id in g.fused_ults or g.replay_id >= 0
	var enabled: = ready and not equipped and (at_shrine or can_equip)
	var action: = next_step(g, id)
	if not ready and g.run_slot_cap >= 4 and gaps(g, id, g.spells).is_empty():
		var shortfalls: = PackedStringArray()
		for el in recipe:
			if counts[el] < need:
				shortfalls.append("%s +%d" % [g.ko(g.ELEMENTS[el]), need - counts[el]])
		if shortfalls.size() > 2:
			action = "Improve highlighted mastery" if g.options84.english else "금색 숫자가 뜬 속성을 강화하세요"
		elif not shortfalls.is_empty():
			action = ("Needed   " if g.options84.english else "필요   ") + "   ".join(shortfalls)
	if equipped: action = "장착 중"
	elif enabled: action = "장착하기" if can_equip else "합성하기"
	var button: = action_rect(r)
	if ready and can_mark(g, id):
		enabled = true
		action = "Mark altar" if g.options84.english else "제단 위치 표시"
	if enabled: g.cute_panel(button, MINT, Color.TRANSPARENT, 16, 0)
	g.text_center_fit(button.get_center() + Vector2(0, 7), action, 318, 20, INK if enabled else g.MOON_GOLD if equipped else MINT)
