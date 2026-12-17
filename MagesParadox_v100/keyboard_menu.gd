extends RefCounted



const OFFSCREEN: = Vector2(-200, -200)
const CONFIRM: = [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
const PREV: = [KEY_LEFT, KEY_A]
const NEXT: = [KEY_RIGHT, KEY_D]
const UP: = [KEY_UP, KEY_W]
const DOWN: = [KEY_DOWN, KEY_S]
var active: = false
var page: = ""
var rows: = []
var row: = 0
var col: = 0
var first_list_row: = -1
var last_list_row: = -1
var current: = Rect2()
var pin: = Vector2.INF
var repeat_key: = KEY_NONE
var return_boxes: = {}

func pointer(g):
	if not active: return
	active = false
	repeat_key = KEY_NONE
	pin = Vector2.INF
	page = ""
	current = Rect2()
	return_boxes.clear()
	if g.state == "upgrade": g.upgrade_focus = -1
	if g.state == "service": g.shop_focus = -1

func context(g) -> String:
	match g.state:
		"climb_collection":
			if g.collection.page == g.collection.REWARDS_PAGE and g.collection.rewards.garden.active: return "pal_garden"
		"title": return "more" if g.title_more_open else "title"
		"meta": return "filters" if g.sanctuary.filtering else "meta"
		"loadout":
			if g.forge.selected != -1: return "forge"
			if g.sanctuary.expanded: return "perks"
			if g.sanctuary.choosing: return "recipes"
			if g.sanctuary.editing: return "editor"
		"clone_growth":
			if g.clone_growth.in_vault: return "vault"
		"grimoire":
			if g.reaction_page: return "reactions"
	return g.state

func grid(count: int, columns: int, box: Callable):
	for i in count:
		if i % columns == 0: rows.append([])
		rows.back().append(box.call(i))

func list_rows(count: int, columns: int, box: Callable):
	if count <= 0: return
	first_list_row = rows.size()
	grid(count, columns, box)
	last_list_row = rows.size() - 1

func layout(g, reset: bool):
	var s = g.sanctuary
	var start: = Vector2i.ZERO
	rows.clear()
	first_list_row = -1
	last_list_row = -1
	match page:
		"title":
			var t = g.title_menu
			rows.append([t.SETTINGS, t.MORE])
			rows.append([t.STRIP])
			rows.append([t.TRACK])
			rows.append([t.resume_box(), t.NEW] if g.climb_save.floor_no > 0 else [t.START])
			var actions := [t.BUILD, t.LEGACIES, t.UPGRADES, g.collection.ENTRY]
			if not g.meta.lord.is_empty(): actions.push_front(g.memory_lord.ENTRY)
			rows.append(actions)
			start.y = 3
		"shortcut_fee":
			var routes := []
			for i in range(1, g.title_menu.ENTRY_COSTS.size()):
				if g.title_menu.enabled(g, i): routes.append(g.title_menu.fee_box(i))
			rows = [routes, [g.title_menu.CANCEL, g.title_menu.PAY]]
			start.y = 1
		"more":
			rows = [[g.TITLE_ARCHIVE], [g.TITLE_GRIMOIRE], [g.TITLE_QUIT], [g.TITLE_BACK]]
		"pause": grid(g.pause_count(), 1, g.pause_rect84)
		"dead":
			if not g.endless_mode: return
			var chest: bool = g.chest_retry_available()
			rows = [[g.RESULT_SCORE], [g.RESULT_STATS, g.RESULT_RETRY, g.RESULT_CHEST if chest else g.RESULT_KIT]]
			rows.append([g.first_climb.HOME, g.first_climb.GROW] if g.first_climb.show_result and g.options84.hints else [g.RESULT_HOME])
			if not g.show_score_parts and g.collection.rewards.pending(g):
				rows.back().push_front(g.collection.rewards.GIFT)
			rows.append([g.RESULT_LOG, g.RESULT_EDIT] if chest else [g.JOURNAL_OPEN])
			start = Vector2i(1, 1)
		"service":
			grid(g.offer.size(), 4, g.card_rect)
			if g.is_shop_service(): start.x = maxi(0, g.shop_focus)
		"clone_growth": grid(g.clone_growth.offers.size(), 3, g.clone_growth.rect)
		"reforge_slot":
			grid(g.spells.size(), 4, g.reforge_view.slot_rect.bind(g.spells.size()))
			if g.reforge_sets.can_open(g): rows.append([g.reforge_view.BY_RECIPE])
		"reforge_recipe": grid(g.ACTIVE_ULTIMATES.size(), 5, g.reforge_view.recipe_rect)
		"reforge_confirm": rows.append([g.reforge_view.CONFIRM])
		"reforge_element": grid(g.ELEMENTS.size(), 3, g.reforge_view.element_rect)
		"reforge_shape": grid(g.ATTACK_TYPES.size(), 3, g.reforge_view.shape_rect)
		"general_change":
			var change = g.general_change
			grid(g.general_slots.size(), 5, func(i): return change.owned_rect(g, i))
			grid(change.options(g).size(), 2, change.option_rect)
			rows.append([change.CONFIRM])
		"grimoire":
			var recipes: Array = g.visible_recipes()
			grid(recipes.size(), 5, g.grimoire_rect.bind(recipes.size()))
			if g.grimoire_return != "title":
				var actions: = [g.READY_FILTER, g.guidebook.ALL]
				if g.general_change.available(g): actions.append(g.general_change.ENTRY)
				if g.can_change_spell(): actions.append(g.CHANGE_SPELL)
				rows.append(actions)
		"reactions":
			grid(g.visible_reactions().size(), 3, g.reaction_rect)
		"field_map":
			grid(g.field_places().size(), 1, g.field_row)
			var treats: = []
			for item in g.treats.items: treats.append(g.treats.box(item.kind))
			treats.sort_custom( func(a, b): return a.position.x < b.position.x)
			if not treats.is_empty(): rows.append(treats)
		"merchant_book":
			var book = g.merchant
			grid(book.TABS.size(), book.TABS.size(), book.tab_box)
			rows[0].append(book.ORDER)
			list_rows(mini(16, book.visible_goods(g).size() - 4 * book.row), 4, book.box)
			if first_list_row >= 0: start.y = first_list_row
		"skins":
			grid(g.skins.PRICES.size(), 4, g.skins.card)
			rows.append([g.skins.ACTION, s.BACK])
			start = Vector2i(g.skins.selected%4,int(g.skins.selected/4))
		"meta", "perks":
			var meta: = page == "meta"
			if meta: rows.append([s.FILTER, g.upgrade_guide.OPEN, g.skins.OPEN, s.META_LINK])
			else:
				grid(s.PERKS.size(), s.PERKS.size(), func(i): return s.filter_rect(false, i))
				rows[0].append(g.forge.EXPAND)
			var top: int = g.meta_top_row if meta else g.perk_top_row
			list_rows(mini(2 * g.catalog_rows(), s.ids(g).size() - top * 2), 2, g.meta_rect if meta else g.perk_rect)
			if first_list_row >= 0: start.y = first_list_row
		"filters":
			grid(s.GROUPS.size(), 3, func(i): return s.filter_rect(true, i))
			rows.append([s.RESET])
			start = Vector2i(s.category % 3, floori(s.category / 3.0))
		"forge":
			rows.append([g.forge.EQUIP, g.forge.BUY] if g.forge.selected in g.meta.perks46 else [g.forge.BUY])
		"recipes": grid(g.ACTIVE_ULTIMATES.size(), 2, s.recipe_rect)
		"loadout", "editor":
			if g.meta.starter_kit_active:
				grid(4, 4, g.kit_slot_rect)
				rows[0].push_front(g.KIT_MODE_RECT)
				start.x = g.kit_swap_slot + 1
			if page == "editor":
				start = Vector2i(g.START_ELEMENTS.find(g.atelier.selected(g).x), rows.size())
				grid(g.START_NAMES.size(), 6, s.element_rect)
				grid(g.ATTACK_TYPES.size(), 3, g.attack_type_rect)
				rows.append([s.DONE])
			elif g.meta.starter_kit_active:
				rows.append([s.CHOOSE])
				var build: Array = g.starting_spells(true, g.meta.equipped46)
				var id: int = s.preview_goal(g, build)
				var changes: Dictionary = s.replacements(g, id, build)
				if not changes.is_empty() or not s.before_auto.is_empty() or not s.suggested_attacks(g, id, build).is_empty():
					rows.append([s.CANCEL_TARGET, s.AUTO] if s.target >= 0 and not changes.is_empty() else [s.AUTO])
			else: rows = [[s.SINGLE], [g.START_KIT_BUTTON]]
			rows.append([g.atelier.ENTRY, s.LEGACIES, s.LINK])
		"atelier":
			var a = g.atelier
			grid(3, 3, a.tab_box)
			if a.tab != 0: rows[0].append(a.ALT_BOX)
			if g.meta.starter_kit_active:
				for i in 4: rows[0].append(a.slot_box(i))
			grid(18 if a.tab == 0 else g.ACTIVE_ULTIMATES.size() if a.tab == 1 else g.REACTION_BOOK.size(), 6, a.card)
			grid(6, 6, a.tool_box)
			start.y = 1
		"upgrade_guides":
			var guide = g.upgrade_guide
			rows.append([guide.DEFAULT_ORDER])
			grid(guide.GROUPS.size(), guide.GROUPS.size(), guide.tab)
			grid(guide.GROUPS[guide.group].size(), 2, func(i): return guide.box(guide.GROUPS[guide.group][i]))
			start.y = 2
		"climb_collection":
			var book = g.collection
			if book.pending_total(g) > 0: rows.append([book.CLAIM_ALL])
			grid(book.GROUPS.size(), book.GROUPS.size(), book.tab_box)
			if book.page in [1, 2]:
				grid(book.SUBTABS[book.page - 1].size(), 12, book.sub_rect.bind(book.page))
			elif book.page == book.FIELD_PAGE:
				grid(g.archipelago.REGIONS.size(), 12, book.region_box)
			if book.page == book.REWARDS_PAGE:
				var gallery = book.rewards
				grid(3, 3, gallery.toggle_box)
				if gallery.can_visit(g): rows.back().append(gallery.garden.ENTRY)
				grid(gallery.visible(), gallery.columns(), gallery.key_box)
				if gallery.friends: rows.append([gallery.UPGRADE])
				rows.append([gallery.EQUIP,gallery.TRACK])
			else:
				grid(book.visible_keys().size(), book.columns(), book.card)
				if book.rewards.has_footer(book): rows.append([book.rewards.reward_box(book.page)])
	if reset:
		row = start.y
		col = start.x
	if page == "climb_collection" and g.collection.focus_request.has_area():
		restore(g.collection.focus_request)
		g.collection.focus_request = Rect2()

func apply_focus(g):
	current = Rect2()
	if pin.is_finite():
		g.ui_cursor.position = pin
		return
	if rows.is_empty(): return
	row = clampi(row, 0, rows.size() - 1)
	col = clampi(col, 0, rows[row].size() - 1)
	current = rows[row][col]
	if page == "climb_collection" and g.collection.page == g.collection.REWARDS_PAGE:
		g.collection.rewards.keyboard_focus(current)
	if page == "service" and g.is_shop_service(): g.shop_focus = col

	g.ui_cursor.position = current.get_center()



func restore(box: Rect2):
	if not box.has_area(): return
	for y in rows.size():
		var x: int = rows[y].find(box)
		if x >= 0:
			row = y
			col = x
			return

func sync(g, refresh: = false, key: = KEY_NONE):
	if not active: return
	var next: = context(g)
	if next == page and not refresh: return
	var reset: = page != next
	var back: = Rect2()
	if reset:
		if key == KEY_ESCAPE or (key == KEY_TAB and page in ["stats84", "reactions"]):
			back = return_boxes.get(next, Rect2())
			if page=="pal_garden" and next=="climb_collection": back = Rect2()
			if next == "title" and page == "perks": back = g.title_menu.LEGACIES
			if next == "title" and page in ["loadout", "meta"]:
				back = g.title_menu.BUILD if page == "loadout" else g.title_menu.UPGRADES
		elif current.has_area():
			return_boxes[page] = current
		return_boxes.erase(next)
		if next in ["title", "play", "first_spell", "dead"]: return_boxes.clear()
		page = next
		pin = Vector2.INF
		repeat_key = KEY_NONE
		if page == "upgrade" and g.upgrade_focus < 0: g.upgrade_focus = 0
	g.ui_cursor.hide()
	g.ui_cursor.position = OFFSCREEN
	layout(g, reset)
	restore(back)
	apply_focus(g)

func scroll(g, dy: int) -> bool:
	if first_list_row < 0 or row != (last_list_row if dy > 0 else first_list_row): return false
	if page == "merchant_book":
		var before: int = g.merchant.row
		g.merchant.row = clampi(before + dy, 0, g.merchant.max_row(g))
		return g.merchant.row != before
	var before: int = g.meta_top_row if page == "meta" else g.perk_top_row
	g.set_catalog_row(before + dy)
	return before != (g.meta_top_row if page == "meta" else g.perk_top_row)

func move(g, dx: int, dy: int):
	if dx != 0:
		if page == "title" and row == 1:
			g.title_menu.browse(g, g.title_menu.focus + dx)
		elif page == "title" and row == 2: g.title_menu.adjust(g, dx * 5)
		else: col = posmod(col + dx, rows[row].size())
	elif dy != 0:
		if rows.size() == 1: col = posmod(col + dy, rows[row].size())
		elif not scroll(g, dy):
			row = posmod(row + dy, rows.size())
			var closest: = INF
			for i in rows[row].size():
				var distance: = absf(rows[row][i].get_center().x - current.get_center().x)
				if distance < closest:
					col = i
					closest = distance

func map_key(g, event: InputEventKey, dx: int, dy: int) -> bool:
	if event.keycode in [KEY_DELETE, KEY_BACKSPACE]:
		g.destination = Vector2.INF
		return true
	if event.keycode == KEY_F or (pin.is_finite() and event.keycode == KEY_ESCAPE):
		pin = g.map_point(g.player, g.FIELD_MAP) if not pin.is_finite() else Vector2.INF
		return true
	if not pin.is_finite(): return false
	var bounds: Rect2 = g.FIELD_MAP.grow(-1)
	if dx or dy:
		pin = (pin + Vector2(dx, dy) * (4 if event.shift_pressed else 16)).clamp(bounds.position, bounds.end)
	elif event.keycode in CONFIRM:
		g.mark_map_at(pin)
	else: return false
	return true

func handle(g, event: InputEventKey) -> bool:
	if not event.pressed or event.alt_pressed or event.ctrl_pressed or event.meta_pressed: return false
	var key: = event.keycode
	var dx: = int(key in NEXT) - int(key in PREV)
	var dy: = int(key in DOWN) - int(key in UP)

	if event.echo and (key != repeat_key or page != context(g)): return true
	var was_active: = active
	active = true
	sync(g)
	if not event.echo: repeat_key = key if (dx or dy) and not rows.is_empty() else KEY_NONE
	if page == "field_map" and map_key(g, event, dx, dy): return true
	if rows.is_empty(): return false
	if dx or dy:
		if page == "title" and not was_active and dx:
			row = 2
		move(g, dx, dy)
		return true
	if page == "title" and key == KEY_TAB:
		move(g, 0, -1 if event.shift_pressed else 1)
		return true
	if key not in CONFIRM: return false
	if page == "title" and row in [1, 2]:
		row = 3
		col = 0
		return true
	if page == "more" and not was_active: return true
	if page == "grimoire" and not was_active and key != KEY_SPACE: return false
	if page == "reactions": return true
	var point: = current.get_center()
	if page == "grimoire" and g.grimoire_return != "title":
		var recipes: Array = g.visible_recipes()
		for i in recipes.size():
			if current != g.grimoire_rect(i, recipes.size()): continue
			if event.shift_pressed:
				g.tracked_recipe = -1 if g.tracked_recipe == recipes[i] else int(recipes[i])
				return true
			if recipes.size() <= 3 and g.guidebook.can_mark(g, recipes[i]):
				point = g.guidebook.action_rect(current).get_center()
			break


	var click: = InputEventMouseButton.new()
	click.position = g.get_global_transform_with_canvas() * point
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.shift_pressed = event.shift_pressed
	g.dispatch_input(click)
	return true

func draw(g):
	if not active: return
	var edge: Color = g.MOON_GOLD
	if pin.is_finite():
		g.draw_circle(pin, 13, Color("180f30"), false, 5, true)
		g.draw_circle(pin, 13, edge, false, 2, true)
		g.MoonUI.glint(g, pin, 7, edge)
		return
	if not current.has_area(): return
	var rect: = current.grow(2)
	var radius: = mini(19, int(rect.size.y / 2))
	g.cute_panel(rect, Color.TRANSPARENT, edge, radius, 2)
	g.MoonUI.glint(g, Vector2(rect.position.x + 4, rect.get_center().y), 6, edge)
