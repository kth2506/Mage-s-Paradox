extends RefCounted

var details: = false
const DETAIL: = Rect2(1030, 96, 210, 49)
const ENTRY: = Rect2(43, 24, 190, 48)
const BACK: = Rect2(1030, 24, 210, 48)
const TABS: = ["전체", "찜", "구매 기록", "진열 중", "지금 구매 가능"]
const ORDER: = Rect2(1000, 106, 218, 43)
var sort_by_cost: = false
var reroll_spent: = 0
var tab: = 0
var row: = 0
var goods: Array = []
var receipts: Dictionary = {}

func setup(g):
	for product in g.SHOP_CATALOG:
		goods.append({"value": product[4], "base": product[3], "id": product[0], "name": product[1], "detail": product[2]})
	for i in range(g.ELEMENTS.size()):
		var element: String = g.ko(g.ELEMENTS[i])
		goods.append({"value": i, "base": 32, "id": "rune_" + g.ELEMENTS[i].to_lower(), "name": element + " 결정", "detail": element + " 주문 피해 +%d%%p" % g.RUNE_DAMAGE_PERCENT})

func record(item: Dictionary):
	var entry: Dictionary = receipts.get(item.id, {"count": 0, "spent": 0})
	entry.count += 1
	entry.spent += int(item.cost)
	receipts[item.id] = entry

func visible_goods(g) -> Array:
	var items: = goods.duplicate()
	match tab:
		1: items = goods.filter( func(item): return item.id in g.meta.shop_pins)
		2: items = goods.filter( func(item): return receipts.has(item.id))
		3, 4:
			var ids: = []
			for item in g.shop_stock:
				if item.sold: continue
				if tab == 4 and (g.gold < item.cost or not g.shop_block_reason(item).is_empty()): continue
				ids.append(item.id)
			items = goods.filter( func(item): return item.id in ids)
	if sort_by_cost:
		items.sort_custom( func(a, b):
			var first: int = g.current_product_price(a.id, a.base)
			var second: int = g.current_product_price(b.id, b.base)
			return first < second or (first == second and a.id < b.id))
	return items

func icon(g, item: Dictionary, p: Vector2, size: int = 34):
	if item.id.begins_with("mastery_") or item.id.begins_with("rune_"):
		g.draw_skill_icon(p, item.value, "", size)
	else:
		var cell: int = g.SHOP_ICON_CELLS.get(item.id, -1)
		var atlas: Texture2D = g.SHOP_PIXEL_ICONS
		if cell < 0:
			cell = g.UPGRADE_ICON_KEYS.find({"pickup": "magnet", "shots": "shots", "orbit": "orbit"}.get(item.id, "power"))
			atlas = g.UPGRADE_PIXEL_ICONS
		g.title_menu.icon(g, p, atlas, cell, size)

func lock_rect(g, i: int) -> Rect2:
	var card: Rect2 = g.card_rect(i)
	return Rect2(card.end.x - 62, card.position.y + 10, 52, 48)

func draw_lock(g, i: int, held: bool):
	var r: = lock_rect(g, i)
	var p: = r.get_center()
	var hot: = r.has_point(g.ui_cursor.position)
	var ink: Color = Color("30263c") if held else g.MOON_TEXT
	g.cute_panel(r, g.MOON_GOLD if held else Color("525485") if hot else Color("343457"), g.MOON_BLUE if hot else Color.TRANSPARENT, 14, 1)
	var bow: = p + Vector2(0 if held else 6, -4)
	g.draw_target.draw_arc(bow, 7, PI, TAU, 14, ink, 3, true)
	for side in [-1, 1]:
		var end: = bow + Vector2(7 * side, 6 if held or side == -1 else 1)
		g.draw_target.draw_line(bow + Vector2(side * 7, 0), end, ink, 3, true)
	g.cute_panel(Rect2(p - Vector2(11, 1), Vector2(22, 15)), ink, Color.TRANSPARENT, 4, 0)
	g.draw_target.draw_circle(p + Vector2(0, 6), 2.5, g.MOON_GOLD if held else Color("343457"))

func product(g, i: int, item: Dictionary, remaining: int):
	var r: Rect2 = g.card_rect(i)
	var mid: = r.get_center().x
	var y: = r.position.y
	var reason: String = g.shop_block_reason(item)
	var can_buy: bool = not item.sold and reason.is_empty() and g.gold >= item.cost
	var held: bool = g.held_product == i
	var hot: bool = g.shop_focus == i or (g.shop_focus < 0 and r.has_point(g.ui_cursor.position) and not lock_rect(g, i).has_point(g.ui_cursor.position))
	var tint: Color = Color("aca3ed")
	if item.id.begins_with("mastery_") or item.id.begins_with("rune_"): tint = g.COLORS[item.value]
	elif item.id in ["heal", "max_hp", "max_hp_large", "revive"]: tint = Color("ff9cab")
	elif item.id in ["shield", "shield_large", "armor", "armor_large"]: tint = Color("85dcff")
	elif item.id in ["gold_gain", "xp", "xp_now"]: tint = g.MOON_GOLD
	var bg: = Color("21203e").lerp(tint, 0.16 if hot else 0.065)
	var edge: Color = g.MOON_GOLD if held else g.MOON_BLUE if hot else Color("63618a")
	g.cute_panel(r, Color("191932") if item.sold else bg, edge, 24, 2 if hot or held else 1)
	var p: = Vector2(mid, y + 84)
	g.MoonUI.medallion(g, p, 49, tint, hot or held)
	icon(g, item, p, 86)
	g.text_center_fit(Vector2(mid, y + 173), item.name, 259, 25, g.MOON_TEXT)
	if item.sold:
		g.cute_panel(r, Color("14142aa0"), Color.TRANSPARENT, 24, 0)
		g.text_center_fit(Vector2(mid, y + 258), "판매 완료", 245, 22, Color("c5c4df"))
		return
	draw_lock(g, i, held)
	if held or item.id in g.meta.shop_pins:
		g.label_fit(r.position + Vector2(17, 40), "고정" if held else "찜", 65, 17, g.MOON_GOLD)
	var desc: String = item.desc
	var preview: = reason
	var warning: = not reason.is_empty()
	if item.id == "heal" and reason.is_empty():
		preview = g.purchase_preview(item)
		warning = g.hp >= g.max_hp
		if not details and not warning:
			desc = "체력 %d 회복" % ceili(minf(item.value, g.max_hp - g.hp))
			preview = ""
	elif item.id.begins_with("rune_"):
		var slots: = PackedStringArray()
		for slot in g.spells.size():
			if g.spells[slot].element == item.value: slots.append(str(slot + 1))
		if not details: desc = "%s 주문 피해 +%d%%p" % [g.ko(g.ELEMENTS[item.value]), g.RUNE_DAMAGE_PERCENT]
		if slots.is_empty():
			preview = "장착 주문 없음"
			warning = true
		elif details: preview = "적용 슬롯  " + ", ".join(slots)
	elif details and reason.is_empty(): preview = g.purchase_preview(item)
	var lines: Array = g.wrap_ui(g.ui_text(desc), 252, 18)
	var start: = y + (219 if preview.is_empty() else 208) - (lines.size() - 1) * 11
	for line in lines:
		g.text_center_fit(Vector2(mid, start), line, 252, 18, Color("e0def5"))
		start += 23
	if not preview.is_empty():
		g.text_center_fit(Vector2(mid, y + 253), preview, 255, 17, Color("ffc397") if warning else Color("96ebdd"))
	var button: = Rect2(r.position.x + 17, r.end.y - 77, r.size.x - 34, 57)
	button = g.button_face(button, can_buy, hot and can_buy, can_buy)
	var label: = "%d G" % item.cost
	if can_buy:
		label = ("구매  " if g.touch.enabled else "%d · 구매   " % (i + 1)) + label
	elif not reason.is_empty(): label = "구매 불가"
	elif g.gold < item.cost: label += "  ·  %d G 부족" % (item.cost - g.gold)
	g.text_center_fit(button.get_center() + Vector2(0, 7), label, 230, 21, g.BUTTON_INK if can_buy else Color("e5d4e2"))
	var note: = ""
	if can_buy and (hot or (details and g.touch.enabled)):
		note = "구매 후 %d G" % (g.gold - item.cost)
	if details and remaining > 1 and reason.is_empty() and (note.is_empty() or g.touch.enabled):
		var later: int = g.current_product_price(item.id, item.base, 1)
		if later > item.cost:
			if note.is_empty(): note = "다른 상품 구매 시 %d G" % later
			else: note = "잔액 %d G · 다음 가격 %d G" % [g.gold - item.cost, later]
	if not note.is_empty(): g.text_center_fit(Vector2(mid, y + 285), note, 250, 16, g.MOON_GOLD)

func box(index: int) -> Rect2:
	return Rect2(50 + index % 4 * 298, 181 + floori(index / 4.0) * 107, 282, 96)

func tab_box(i: int) -> Rect2: return Rect2(50 + i * 185, 106, 174, 43)

func toggle(g, id: String):
	if id in g.meta.shop_pins: g.meta.shop_pins.erase(id)
	else: g.meta.shop_pins.append(id)
	g.save_meta()
	row = clampi(row, 0, max_row(g))

func max_row(g) -> int: return maxi(0, ceili(visible_goods(g).size() / 4.0) - 4)

func draw(g):
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 62, "상점 수첩")
	g.cute_button(BACK, "상점으로 · Esc")
	for i in range(TABS.size()): g.sanctuary.chip(g, tab_box(i), TABS[i], tab == i)
	g.cute_button(ORDER, "낮은 가격순" if sort_by_cost else "기본 순서", sort_by_cost)
	var items: = visible_goods(g)
	var stock: Dictionary = {}
	for item in g.shop_stock: stock[item.id] = item
	var total: = 0
	for entry in receipts.values(): total += int(entry.spent)
	g.label_fit(Vector2(54, 48), "보유  %d G" % g.gold, 300, 19, g.MOON_GOLD)
	g.label_fit(Vector2(54, 77), "구매 %d G   ·   교체 %d G   ·   합계 %d G" % [total, reroll_spent, total + reroll_spent], 440, 15, g.MOON_BLUE)
	var hint: = ""
	for j in range(mini(16, items.size() - row * 4)):
		var item: Dictionary = items[row * 4 + j]
		var r: = box(j)
		var pinned: bool = item.id in g.meta.shop_pins
		var history: Dictionary = receipts.get(item.id, {})
		g.cute_panel(r, Color("242442"), Color("e2ba83") if pinned else Color("796783"), 14, 2)
		if g.button_hot(r): g.draw_hover_rim(r, 14)
		var price: int = g.current_product_price(item.id, item.base)
		var available: Dictionary = stock.get(item.id, {})
		var status: = "예상 %d G" % price
		if not available.is_empty():
			status = "판매 완료" if available.sold else "진열 %d G" % price
		icon(g, item, r.position + Vector2(25, 23))
		g.label_fit(r.position + Vector2(46, 28), item.name, 119, 18, Color("fff1db"))
		g.label_fit(r.position + Vector2(169, 25), status, 78, 13, Color("ffe0a5") if not available.is_empty() else Color("c0b1cb"))
		if pinned: g.label_fit(r.position + Vector2(242, 25), "찜", 28, 14, Color("ffd78b"))
		var item_text: String = g.ui_text(item.detail)
		var line_size: = 15 if g.font.get_string_size(item_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x <= 256 else 14
		var footer: = ""
		if not history.is_empty():
			footer = ("Bought %d · Spent %d G" if g.options84.english else "구매 %d회 · 지출 %d G") % [history.count, history.spent]
		if r.has_point(g.ui_cursor.position):
			var reason: String = g.shop_block_reason(item)
			hint = g.purchase_preview(item)
			if item.id.begins_with("rune_"): hint = "현재 피해 보너스 +%d%%" % g.element_damage_percent(item.value)
			if not reason.is_empty(): hint = reason
		if tab != 2 and r.has_point(g.ui_cursor.position):
			if available.get("sold", false): footer = "다음 진열에서 다시 구매 가능"
			elif not g.shop_block_reason(item).is_empty(): footer = g.shop_block_reason(item)
			elif g.gold < price: footer = "%d G 부족" % (price - g.gold)
			else: footer = "구매 시 잔액 %d G" % (g.gold - price)
		g.label_fit(r.position + Vector2(13, 68 if footer.is_empty() else 55), item_text, 256, line_size, Color("e5dced"))
		if not footer.is_empty(): g.label_fit(r.position + Vector2(13, 81), footer, 256, 14, Color("bfe2d4"))
	if items.is_empty(): g.centered(375, ["", "찜한 품목이 없어요", "이번 등반의 구매 기록이 없어요", "진열된 상품이 없어요", "지금 구매할 수 있는 상품이 없어요"][tab], 22)
	if not hint.is_empty(): g.centered(689, hint, 17, g.MOON_GOLD)
	var span: = "%d–%d / %d · " % [row * 4 + 1, mini(row * 4 + 16, items.size()), items.size()] if items.size() > 16 else ""
	var hint_action: = "Select an item to save it" if g.options84.english else "카드를 눌러 찜하기"
	g.centered(645, span + hint_action, 16, Color("d8c7e0"))
	if max_row(g) > 0:
		g.cute_button(Rect2(885, 614, 115, 45), "위로", false, row > 0)
		g.cute_button(Rect2(1010, 614, 115, 45), "아래로", false, row < max_row(g))

func handle(g, event) -> bool:
	var mouse: bool = event is InputEventMouseButton and event.pressed
	var click: bool = mouse and event.button_index == MOUSE_BUTTON_LEFT
	var p: Vector2 = g.make_input_local(event).position if mouse else Vector2.ZERO
	var key: bool = event is InputEventKey and event.pressed and not event.echo
	if g.state == "service" and g.is_shop_service() and ((key and event.keycode == KEY_TAB) or (click and DETAIL.has_point(p))):
		if key or not event.double_click: details = not details
		return true
	if click and g.state == "service" and g.is_shop_service():
		for i in g.shop_stock.size():
			if lock_rect(g, i).has_point(p):
				if not event.double_click: g.toggle_product_hold(i)
				return true
	if g.state == "service" and g.is_shop_service() and ((click and ENTRY.has_point(p)) or (key and event.keycode == KEY_B)):
		tab = 0
		row = 0
		g.state = "merchant_book"
		return true
	if g.state != "merchant_book": return false
	if (click and BACK.has_point(p)) or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE): g.state = "service"
	elif key:
		match event.keycode:
			KEY_TAB:
				tab = posmod(tab + (-1 if event.shift_pressed else 1), TABS.size())
				row = 0
			KEY_HOME: row = 0
			KEY_END: row = max_row(g)
			KEY_DOWN: row = mini(row + 1, max_row(g))
			KEY_UP: row = maxi(row - 1, 0)
			KEY_B: g.state = "service"
	elif click and ORDER.has_point(p):
		sort_by_cost = not sort_by_cost
		row = 0
	elif mouse:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or (click and Rect2(885, 614, 115, 45).has_point(p)): row = maxi(0, row - 1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN or (click and Rect2(1010, 614, 115, 45).has_point(p)): row = mini(max_row(g), row + 1)
		elif click:
			for i in range(TABS.size()):
				if tab_box(i).has_point(p):
					tab = i
					row = 0
					return true
			var items: = visible_goods(g)
			for j in range(mini(16, items.size() - row * 4)):
				if box(j).has_point(p):
					toggle(g, items[row * 4 + j].id)
					break
	return true
