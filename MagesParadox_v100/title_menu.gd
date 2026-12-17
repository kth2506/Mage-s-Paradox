extends RefCounted

const CENTER: = 948
const PAL_SPOT: = Rect2(375, 435, 124, 113)
const PAL_NOTE: = Rect2(326, 341, 222, 61)

const ROUTES: = ["마법사의 탑", "달빛 군도", "천문 시계탑", "꿈왕의 영역", "구름 항구", "먹빛 서고"]
const TINTS: = [Color("ffc682"), Color("7de9de"), Color("e4b2ff"), Color("ffe384"), Color("98eaff"), Color("d9aeff")]
const CREAM: = Color("fff2d6")
const START: = Rect2(708, 441, 480, 77)
const NEW: = Rect2(1016, 441, 172, 77)
var confirm_until: = 0
const BUILD := Rect2(688, 566, 124, 86)
const LEGACIES := Rect2(820, 566, 124, 86)
const UPGRADES := Rect2(952, 566, 124, 86)
const ENTRY_COSTS := [0, 50, 125, 225, 350, 500]
var pending_route := 0
const PAY := Rect2(648, 551, 245, 58)
const CANCEL := Rect2(387, 551, 245, 58)
var previous_screen := "title"
var pending_ult := -1
var pending_focus := -1
const SETTINGS: = Rect2(1056, 24, 89, 39)
const MORE: = Rect2(1155, 24, 102, 39)
const DEFAULT: = Rect2(705, 350, 171, 30)
const TRACK: = Rect2(760, 391, 376, 20)
const MINUS: = Rect2(708, 383, 36, 36)
const PLUS: = Rect2(1152, 383, 36, 36)
const STRIP: = Rect2(700, 273, 496, 77)
const PREV: = Rect2(701, 280, 40, 65)
const NEXT: = Rect2(1155, 280, 40, 65)
var first: = 0
var focus: = 0
var pan_distance: = 0.0
var route_down: = Vector2.INF
var route_moved: = false
var selected: = 0
var dragging: = false

func tab(i: int) -> Rect2:
	return Rect2(747 + (i - first) * 205, 279, 197, 66)

func browse(g, i: int):
	focus = clampi(i, 0, ROUTES.size() - 1)
	first = clampi(first, focus - 1, focus)
	confirm_until = 0
	if enabled(g, focus) and selected != focus:
		selected = focus
		g.sfx("tap")

func route_input(g, event) -> bool:
	if event is InputEventKey and event.pressed and event.keycode in [KEY_UP, KEY_DOWN]:
		browse(g, focus + (1 if event.keycode == KEY_DOWN else -1))
		return true
	if event is InputEventPanGesture and STRIP.has_point(g.make_input_local(event).position):
		var delta: Vector2 = event.delta
		var amount: float = delta.x if absf(delta.x) > absf(delta.y) else delta.y
		if signf(amount) != signf(pan_distance): pan_distance = 0
		pan_distance += amount
		if absf(pan_distance) >= 2:
			browse(g, focus + int(signf(pan_distance)))
			pan_distance = 0
		return true
	if not event is InputEventMouse: return false
	var p: Vector2 = g.make_input_local(event).position
	if event is InputEventMouseMotion:
		if not route_down.is_finite(): return false
		if not event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			route_down = Vector2.INF
			return true
		var diff: = route_down - p
		var shift: = diff.x if absf(diff.x) > absf(diff.y) else diff.y
		if absf(shift) > 15: route_moved = true
		if absf(shift) >= 48:
			var steps: = int(shift / 48)
			browse(g, focus + steps)
			route_down = p
		return true
	if not event is InputEventMouseButton: return false
	if not event.pressed and event.button_index == MOUSE_BUTTON_LEFT and route_down.is_finite():
		if not route_moved and route_down.distance_to(p) < 24:
			if PREV.has_point(p): browse(g, focus - 1)
			elif NEXT.has_point(p): browse(g, focus + 1)
			else:
				for i in range(first, first + 2):
					if tab(i).has_point(p): browse(g, i)
		route_down = Vector2.INF
		return true
	if not event.pressed or not STRIP.has_point(p): return false
	match event.button_index:
		MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT: browse(g, focus + 1)
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT: browse(g, focus - 1)
		MOUSE_BUTTON_LEFT:
			route_down = p
			route_moved = false
		_: return false
	return true

func enabled(g, i: int) -> bool:
	return i == 0 or (i == 1 and g.meta.archipelago_unlocked) or (i == 2 and g.meta.spire_unlocked) or (i == 3 and g.meta.tower_crowned) or (i == 4 and g.meta.dream_crowned) or (i == 5 and g.meta.sky_crowned)

func choose(g, i: int):
	if enabled(g, i): browse(g, i)

func start(g):
	confirm_until = 0
	if g.climb_save.floor_no > 0:
		g.climb_save.resume_run(g)
		return
	new_run(g)

var first_spell: = preload("res://first_spell.gd").new()

func new_run(g):
	# The paid route already confirms replacement together with the fee.
	if selected == 0 and g.climb_save.floor_no > 0 and Time.get_ticks_msec() >= confirm_until:
		confirm_until = Time.get_ticks_msec() + 4000
		return
	confirm_until = 0
	if not enabled(g, selected): return
	g.replay_id = -1
	first_spell.begin(g, selected)

func fee_box(route: int) -> Rect2:
	return Rect2(340 + (route - 1) * 122, 164, 112, 72)

func confirm_shortcut(g, route: int, ult: int, style: int):
	if not enabled(g, route): return
	pending_route = route
	previous_screen = "dead" if g.state == "dead" else "title"
	pending_ult = ult
	pending_focus = style
	g.state = "shortcut_fee"

func fee_input(g, event):
	var key: int = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	var click: bool = event is InputEventMouseButton and event.pressed
	var left: bool = click and event.button_index == MOUSE_BUTTON_LEFT
	var p: Vector2 = g.make_input_local(event).position if left else Vector2.INF
	if key == KEY_ESCAPE or CANCEL.has_point(p) or (click and event.button_index == MOUSE_BUTTON_RIGHT):
		g.state = previous_screen
		return
	for route in range(1, ENTRY_COSTS.size()):
		if fee_box(route).has_point(p) and enabled(g, route):
			pending_route = route
			g.sfx("tap")
			return
	var route := pending_route
	if PAY.has_point(p) and g.meta.shards >= ENTRY_COSTS[route] and enabled(g, route):
		first_spell.route = route
		g.restart(true, route == 1, route == 2, route == 3, route if route >= 4 else 0, pending_ult, pending_focus)

func memory_hint(g, route: int) -> String:
	if g.meta.endless_journal.is_empty(): return ""
	var record = g.meta.endless_journal[0]
	if not record is Dictionary or not record.has("floor") or not record.get("build") is Array or record.build.is_empty(): return ""
	if record.get("retired", false) or record.get("won", false): return ""
	var floor_no: int = g.journal_floor(record)
	var en: bool = g.options84.english
	if floor_no < route * g.TOWER_SPAN:
		return ("This start skips the F%d Memory Room" if en else "이 층에서 시작하면 %d층 기억의 방을 건너뛰어요") % floor_no
	return ("Meet your past self on F%d" if en else "%d층 기억의 방에서 과거의 나를 만날 수 있어요") % floor_no

# Paid routes start on the previous summit.
const SEAL_TIPS := [
	["교대로 사슬을 끊고 발밑에 덫이 생기면 빠져나오세요", "Swap across the chain, then dodge any trap at your feet"],
	["파도가 올 때 분신과 파도 방향으로 나란히 서세요", "Line up with your clone along the wave before it hits"],
	["분신과 양쪽에서 모래시계를 포위해 잠시 붙잡으세요", "Flank the hourglass with your clone and hold briefly"],
	["달이 떨어질 때 착지점을 가로질러 교대하세요", "Swap across the landing mark as the moon falls"],
	["함선 사이의 연결선을 교대로 모두 끊으세요", "Swap through every line connecting the ships"]
]

func summit(g, route: int) -> Dictionary:
	var region := route - 1
	var index := 5 * region + 4
	if region >= 4:
		index = 10 * (region - 4) + 9
		return {"title": g.upper.BOOK.DATA[index][1], "art": g.upper.art.sprite(index)}
	return {"title": g.sovereign.TITLES[index], "art": g.sovereign.portrait(0, index)}

func draw_fee(g):
	var en: bool = g.options84.english
	var fee: int = ENTRY_COSTS[pending_route]
	var balance: int = g.meta.shards - fee
	g.draw_menu_backdrop()
	g.MoonUI.page(g, Rect2(278, 46, 724, 618))
	g.MoonUI.heading(g, 121, ("Start on floor %d" if en else "%d층에서 출발") % (pending_route * g.TOWER_SPAN), 31)
	for i in range(1, ENTRY_COSTS.size()):
		var r := fee_box(i)
		var unlocked := enabled(g, i)
		var active := i == pending_route
		var tint: Color = TINTS[i] if unlocked else Color("9287a4")
		panel(g, r, Color("473356") if active else Color("211b39"), g.MOON_GOLD if active else Color("63547f"), 13, unlocked and g.button_hot(r))
		g.text_center_fit(r.get_center() - Vector2(0, 8), ("%dF" if en else "%d층") % (i * g.TOWER_SPAN), 96, 19, tint)
		if unlocked:
			var ink: Color = CREAM if g.meta.shards >= ENTRY_COSTS[i] else Color("ffada5")
			g.draw_currency_value(Rect2(r.position + Vector2(0, 35), Vector2(112, 30)), g.Currency.SHARD, str(ENTRY_COSTS[i]), 17, ink)
		else: g.text_center_fit(r.get_center() + Vector2(0, 20), "Locked" if en else "잠김", 96, 15, tint)
	var boss := summit(g, pending_route)
	var tint: Color = TINTS[pending_route]
	panel(g, Rect2(340, 255, 600, 108), Color("191932"), tint, 16)
	g.draw_texture_rect(boss.art, Rect2(353, 265, 88, 88), false)
	g.text_center_fit(Vector2(686, 299), ("First boss  ·  " if en else "첫 보스  ·  ") + g.ui_text(boss.title), 470, 23, tint)
	g.text_center_fit(Vector2(686, 334), SEAL_TIPS[pending_route - 1][int(en)], 470, 17, CREAM)
	g.centered(408, ("%d sanctuary picks · %d shards per start" if en else "성소 강화 %d회 · 출발과 재도전마다 파편 %d개") % [pending_route, fee], 20, CREAM)
	g.draw_currency_value(Rect2(493, 420, 294, 48), g.Currency.SHARD, ("%d  →  %d" % [g.meta.shards, balance]) if balance >= 0 else str(g.meta.shards), 26, g.MOON_GOLD)
	var note := "Resuming a saved run is free" if en else "저장한 등반은 무료로 이어갈 수 있어요"
	if g.climb_save.floor_no > 0: note = ("Replaces your F%d save" if en else "기존 %d층 이어하기 기록을 덮어써요") % g.climb_save.floor_no
	if balance < 0: note = ("Need %d more shards" if en else "파편이 %d개 부족해요") % -balance
	var memory := memory_hint(g, pending_route)
	g.centered(490 if not memory.is_empty() else 504, note, 19, Color("ffada5") if balance < 0 else Color("e1d3ff"))
	if not memory.is_empty(): g.text_center_fit(Vector2(640, 523), memory, 612, 17, g.MOON_GOLD)
	g.cute_button(CANCEL, "Back" if en else "돌아가기")
	g.cute_button(PAY, "Pay & start" if en else "파편 사용 후 출발", true, balance >= 0)

func adjust(g, delta: int):
	var value: = clampi(int(g.meta.climb_percent) + delta, 75, 200)
	if value == g.meta.climb_percent: return
	g.meta.climb_percent = value
	g.sfx("tap")
	g.save_meta()

func handle(g, event) -> bool:
	if g.state == "title" and g.title_more_open and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT or (event.button_index == MOUSE_BUTTON_LEFT and not Rect2(413, 193, 454, 338).has_point(g.make_input_local(event).position)):
			g.title_more_open = false
			return true
	if g.state != "title" or g.title_more_open:
		dragging = false
		route_down = Vector2.INF
		return false
	if not g.meta.lord.is_empty():
		var hotkey: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M
		var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and g.memory_lord.ENTRY.has_point(g.make_input_local(event).position)
		if hotkey or clicked:
			g.memory_lord.enter(g)
			return true
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P:
		g.collection.open_friends(g)
		return true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = g.make_input_local(event).position
		var friends = g.collection.rewards
		var waiting: bool = friends.pending(g) != 0
		if (PAL_SPOT.has_point(pos) and (waiting or int(g.meta.climb_pal) >= 0)) or (waiting and PAL_NOTE.has_point(pos)):
			g.collection.open_friends(g)
			return true
	if not dragging and route_input(g, event): return true
	if event is InputEventKey and event.pressed:
		if not event.echo:
			match event.keycode:
				KEY_N: new_run(g);return true
				KEY_L: g.sanctuary.open_legacies(g, true);return true
				KEY_B: g.menu_click(BUILD.get_center());return true
				KEY_U: g.menu_click(UPGRADES.get_center());return true
				KEY_J: g.open_journal("title");return true
				KEY_HOME: adjust(g, 100 - int(g.meta.climb_percent));return true
		if event.keycode in [KEY_LEFT, KEY_RIGHT]:
			adjust(g, -5 if event.keycode == KEY_LEFT else 5)
			return true
		if event.keycode >= KEY_1 and event.keycode <= KEY_6:
			choose(g, event.keycode - KEY_1)
			return true
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
		if TRACK.grow(16).has_point(g.make_input_local(event).position):
			adjust(g, 5 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -5)
			return true
	if event is InputEventMouseMotion and dragging and not event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		dragging = false
		g.save_meta()
		return true
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			if not dragging: return false
			dragging = false
			g.save_meta()
			return true
		var point: Vector2 = g.make_input_local(event).position
		if DEFAULT.has_point(point):
			adjust(g, 100 - int(g.meta.climb_percent))
			return true
		if MINUS.has_point(point) or PLUS.has_point(point):
			adjust(g, 5 if PLUS.has_point(point) else -5)
			return true
		dragging = TRACK.grow(7).has_point(point)
	if not dragging or not event is InputEventMouse: return false
	var x: float = g.make_input_local(event).position.x
	g.meta.climb_percent = 75 + 5 * roundi(25 * clampf((x - TRACK.position.x) / TRACK.size.x, 0, 1))
	return true

func hover(g, r: Rect2) -> bool:
	return not g.title_more_open and g.button_hot(r)

func diamond(g, p: Vector2, size: float, color: Color):
	g.draw_colored_polygon(PackedVector2Array([p - Vector2(0, size), p + Vector2(size * 0.74, 0), p + Vector2(0, size), p - Vector2(size * 0.74, 0)]), color)

func icon(g, p: Vector2, atlas: Texture2D, index: int, side: int, alpha: = 1.0):
	g.draw_texture_rect_region(atlas, Rect2(p - Vector2.ONE * side / 2.0, Vector2.ONE * side), g.icon_cell(index), Color(1, 1, 1, alpha))

func panel(g, r: Rect2, fill: Color, line: Color, rad: int, hot: = false):
	g.cute_panel(Rect2(r.position + Vector2(0, 4), r.size), Color("190f30dc"), Color.TRANSPARENT, rad, 0)
	g.cute_panel(r, fill.lightened(0.13) if hot else fill, CREAM if hot else line, rad, 2 if hot else 1)

func draw_top(g):
	for i in range(2):
		var r: = SETTINGS if i == 0 else MORE
		var hot: = hover(g, r)
		var face: Rect2 = g.button_face(r, false, hot)
		var p: = face.position + Vector2(16, 20)
		if i == 0:
			for j in range(8):
				var d: = Vector2.from_angle(j * PI / 4)
				g.draw_line(p + 6 * d, p + 9 * d, g.MOON_BLUE, 3)
			g.draw_arc(p, 5, 0, TAU, 20, g.MOON_BLUE, 4, true)
		else:
			for j in range(-1, 2): g.draw_circle(p + Vector2(7 * j, 0), 2.3, g.MOON_BLUE)
		g.text_center_fit(face.get_center() + Vector2(14, 5), "설정" if i == 0 else "더 보기", 58, 14, CREAM)

func draw_route(g, i: int):
	var r: = tab(i)
	var active: = i == selected
	var unlocked: = enabled(g, i)
	var hot: = hover(g, r)
	var color: Color = TINTS[i]
	var shade: = Color("31254c") if unlocked else Color("251e40")
	if active: shade = Color("36234a").lerp(color, 0.18)
	g.cute_panel(r, shade.lightened(0.09) if hot else shade, color if active else (CREAM if hot else Color("665684")), 14, 2 if active else 1)
	var boss := summit(g, i) if i > 0 else {}
	var claimed: bool = g.meta.royal_claims.has(str(i))
	var p: = r.position + Vector2(33, 33)
	var portrait: = Rect2(p - Vector2(27, 27), Vector2(54, 54))
	if i == 0:
		const Mage = preload("res://mage_stride.gd")
		g.draw_texture_rect_region(Mage.SHEET, portrait.grow(-1), Mage.REGIONS[0], g.skins.tint(g))
	else:
		g.draw_texture_rect(boss.art, portrait, false, Color.WHITE if unlocked else Color("897eab"))
	var ink: = CREAM if unlocked else Color("bdb1d5")
	g.text_center_fit(r.get_center() + Vector2(27, -3), ROUTES[i], 133, 18, ink)
	var detail: = "%d층 출발" % (maxi(1, i * g.TOWER_SPAN)) if unlocked else "%d층 격파" % (i * g.TOWER_SPAN)
	if unlocked and i > 0:
		g.text_center_fit(r.get_center() + Vector2(-5, 18), ("%dF" if g.options84.english else "%d층") % (i * g.TOWER_SPAN), 58, 15, color)
		g.draw_currency_value(Rect2(r.position + Vector2(126, 34), Vector2(68, 26)), g.Currency.SHARD, str(ENTRY_COSTS[i]), 14, CREAM if g.meta.shards >= ENTRY_COSTS[i] else Color("ffada5"))
	else: g.text_center_fit(r.get_center() + Vector2(27, 18), detail, 127, 15, color if unlocked else ink)
	if not unlocked:
		var lock: = p + Vector2(14, 15)
		g.draw_circle(lock, 12, Color("19142f"))
		g.draw_arc(lock - Vector2(0, 2), 5, PI, TAU, 10, CREAM, 2)
		g.draw_rect(Rect2(lock - Vector2(7, 2), Vector2(14, 10)), CREAM)
		g.draw_rect(Rect2(lock - Vector2(1, 0), Vector2(2, 5)), Color("392349"))
	if claimed:
		var badge: = r.position + Vector2(21, 6)
		g.cute_panel(Rect2(badge - Vector2(12, 9), Vector2(24, 18)), Color("413152"), g.MOON_GOLD, 7, 1)
		g.draw_colored_polygon(PackedVector2Array([badge + Vector2(-7, -3), badge + Vector2(-3, 0), badge + Vector2(0, -5), badge + Vector2(3, 0), badge + Vector2(7, -3), badge + Vector2(5, 4), badge + Vector2(-5, 4)]), g.MOON_GOLD)
	if active: diamond(g, Vector2(r.get_center().x, r.end.y), 6, color)
	elif i == focus: diamond(g, Vector2(r.get_center().x, r.end.y), 5, Color("988cb8"))
	if hot:
		var hint := "Free start" if g.options84.english else "파편 없이 출발"
		if i > 0: hint = ("F%d  %s" if g.options84.english else "%d층  %s") % [i * g.TOWER_SPAN, g.ui_text(boss.title)]
		g.text_center_fit(Vector2(CENTER + 22, 265), hint, 194, 14, color)
		var best: int = [g.meta.endless_best_floor, g.meta.archipelago_best, g.meta.spire_best, g.meta.dream_best, g.meta.high_best[0], g.meta.high_best[1]][i]
		var info: = "첫 정복   ·   비전 핵 +%d" % g.sovereign.FIRST_CORES[i]
		if claimed: info = "정복 완료"
		if best > 0: info += "      이 지역 출발 최고   %d층" % (best + i * g.TOWER_SPAN)
		var goal := ("F%d" if g.options84.english else "%d층") % ((i + 1) * g.TOWER_SPAN)
		var progress: String = goal+"  "+g.ui_text(info)
		if i==5:
			progress = ("180° · Half Moon" if g.options84.english else "180° · 반월의 궤도") + "   /   "+g.ui_text(info)
		g.text_center_fit(Vector2(CENTER,680),progress,460,16,CREAM)

func draw_strip(g):
	for i in range(first, first + 2): draw_route(g, i)
	for side in [-1, 1]:
		var rect: = PREV if side < 0 else NEXT
		var available: bool = focus + side >= 0 and focus + side < ROUTES.size()
		var tint: Color = g.MOON_BLUE if available else Color("5b5078")
		var p: Vector2 = rect.get_center()
		g.cute_panel(rect, Color("403569") if available and hover(g, rect) else Color("211c3e"), tint, 14, 1)
		g.draw_polyline(PackedVector2Array([p + Vector2(-4 * side, -9), p + Vector2(5 * side, 0), p + Vector2(-4 * side, 9)]), tint, 3, true)
	for j in ROUTES.size():
		var p: = Vector2(CENTER - 60 + j * 24, 354)
		g.draw_line(p - Vector2(8, 0), p + Vector2(8, 0), TINTS[j] if focus == j else Color("514468"), 4)

func draw_difficulty(g):
	var value: int = g.meta.climb_percent
	var reset: = hover(g, DEFAULT) and value != 100
	g.label_fit(Vector2(712, 374), "기본값 100%로" if reset else "난이도   %d%%" % value, 178, 17, g.MOON_BLUE if reset else CREAM)
	if value != 100 or dragging or hover(g, TRACK.grow(7)) or hover(g, PLUS) or hover(g, MINUS):
		var detail: String = ("XP, gold and rewards %d%%" if g.options84.english else "경험치 · 골드 · 정산   %d%%") % value
		g.label_fit(Vector2(1184 - g.font.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x, 373), detail, 260, 15, Color("dfc4f6"))
	for r in [MINUS, PLUS]:
		var can_move: bool = value > 75 if r == MINUS else value < 200
		var center: Vector2 = r.get_center()
		var c: = CREAM if can_move else Color("9482a4")
		g.cute_panel(r, Color("54548a") if hover(g, r) and can_move else Color("333560"), Color("9780b5"), 12, 1)
		g.draw_line(center - Vector2(7, 0), center + Vector2(7, 0), c, 2)
		if r == PLUS: g.draw_line(center - Vector2(0, 7), center + Vector2(0, 7), c, 2)
	var a: = TRACK.position + Vector2(0, 10)
	var b: = a + Vector2(TRACK.size.x, 0)
	var knob: = a.lerp(b, (value - 75) / 125.0)
	g.draw_line(a, b, Color("655480"), 7)
	g.draw_line(a, knob, g.MOON_GOLD, 7)
	for i in range(6):
		g.draw_circle(a.lerp(b, i * 0.2), 3.5, Color("fff2d6") if i == 1 else Color("b092c6"))
	var size: = 16 if dragging or hover(g, TRACK.grow(7)) else 13
	diamond(g, knob, size + 3, Color("321c50"))
	diamond(g, knob, size, CREAM)
	diamond(g, knob, size - 4, Color("e68a50"))

func resume_box() -> Rect2:
	return Rect2(708, 441, 296, 77)

func draw_start(g):
	var resume: bool = g.climb_save.floor_no > 0
	var r: = resume_box() if resume else START
	var hot: = hover(g, r)
	var face: Rect2 = g.button_face(r, true, hot)
	var center: = face.get_center()
	var title: = ("Start adventure" if g.options84.english else "모험 시작") if selected == 0 else ("%dF Challenge" if g.options84.english else "%d층부터 도전") % (maxi(1, selected * g.TOWER_SPAN))
	if resume: title = ("%dF · Resume" if g.options84.english else "%d층 이어하기") % g.climb_save.floor_no
	if selected > 0 and enabled(g, selected):
		var fee: int = ENTRY_COSTS[selected]
		var cost := ("New run · %d shards   /   Owned %d" if g.options84.english else "새 출발 · 파편 %d개   /   보유 %d개") % [fee, g.meta.shards]
		if g.meta.shards < fee: cost += ("  (%d short)" if g.options84.english else "  (%d개 부족)") % (fee - g.meta.shards)
		g.text_center_fit(Vector2(CENTER, 538), cost, 455, 16, g.MOON_GOLD if g.meta.shards >= fee else Color("ffada5"))
	elif selected == 0:
		g.text_center_fit(Vector2(CENTER, 538), ("Free start   /   %d shards owned" if g.options84.english else "1층 무료 출발   /   보유 파편 %d개") % g.meta.shards, 455, 16, CREAM)
	var sprite: = int(g.anim_time * 4) % 2 if hot else 0
	var p: = face.position + Vector2(16 if resume else 27, 10)
	g.draw_texture_rect_region(g.MOON_MAGE, Rect2(p, Vector2(68, 57)), g.MAGE_REGIONS[sprite])
	g.text_center_fit(center + Vector2(16 if resume else 0, 8), title, 177 if resume else 280, 22 if resume else 27, g.BUTTON_INK)
	g.button_arrow(Vector2(face.end.x - (26 if resume else 39) + (3 if hot else 0), center.y), g.BUTTON_INK)
	if resume:
		var pending: = Time.get_ticks_msec() < confirm_until
		var other: Rect2 = g.button_face(NEW, false, hover(g, NEW))
		g.text_center_fit(other.get_center() + Vector2(0, -2), "덮어쓸까요?" if pending else "새 등반", 155, 19, Color("ffd498") if pending else g.BUTTON_TEXT)
		g.text_center_fit(other.get_center() + Vector2(0, 21), "다시 눌러 확인" if pending else "%d층 출발" % (maxi(1, selected * g.TOWER_SPAN)), 156, 14, g.MOON_GOLD)

func draw_friend(g):
	var gallery = g.collection.rewards
	var fresh: int = gallery.newest(g)
	var id: int = int(g.meta.climb_pal)
	var waiting: bool = fresh >= 0 and not g.title_more_open
	if waiting and id < 0: id = fresh
	if id < 0 or not gallery.unlocked(g, id): return
	var spot: = Vector2(435, 495)
	gallery.pals.body(g, g, spot, id - gallery.FIRST, gallery.crowned(g, id), 4, g.anim_time - gallery.cheer_at)
	gallery.pals.heart(g, g, spot + Vector2(43, -36), gallery.cheer_at, 3)
	if g.title_more_open: return
	var hot: = hover(g, PAL_SPOT)
	if not waiting and not hot:
		if not g.touch.enabled:
			g.cute_panel(Rect2(480, 491, 27, 27), Color("17162bdd"), Color("a58ebf"), 8, 1)
			g.text_center_fit(Vector2(493, 510), "P", 23, 16, CREAM)
		return
	var box: = PAL_NOTE
	box.position.y += roundf(2 * sin(g.anim_time * 3))
	var tip: = Vector2(box.get_center().x, box.end.y - 1)
	var edge: Color = g.MOON_GOLD if waiting else Color("aaa6db")
	g.cute_panel(box, Color("201a3af8"), edge, 17, 2)
	g.draw_colored_polygon(PackedVector2Array([tip - Vector2(9, 0), tip + Vector2(9, 0), tip + Vector2(0, 9)]), edge)
	var show_id: int = fresh if waiting else id
	gallery.pals.body(g, g, box.position + Vector2(32, 32), show_id - gallery.FIRST, gallery.crowned(g, show_id), 1.95)
	var caption: = "Companions" if g.options84.english else "교대 친구"
	if waiting:
		caption = "New friend" if g.options84.english else "새 친구"
		if gallery.crowned(g, fresh): caption = "New crown" if g.options84.english else "왕관 획득"
	if not g.touch.enabled: caption += "  ·  P"
	g.label_fit(box.position + Vector2(65, 24), caption, 148, 15, edge)
	g.label_fit(box.position + Vector2(65, 48), gallery.name_for(g, show_id), 148, 19, CREAM)
	if hot or hover(g, PAL_NOTE): g.draw_hover_rim(box, 17)

func draw(g):
	g.draw_texture_rect(g.TITLE_SCENE_ART, Rect2(0, 0, g.W, g.H), false)
	draw_friend(g)
	if not g.meta.lord.is_empty():
		var label := "Lord of Memories" if g.options84.english else "기억의 지배자"
		g.cute_button(g.memory_lord.ENTRY, label + ("" if g.touch.enabled else "   M"))
		g.MoonUI.glint(g, g.memory_lord.ENTRY.position + Vector2(28, 32), 10, g.MOON_GOLD)
	for i in range(15):
		var p: = Vector2(150 + (i * 103) % 378, 175 + (i * 67) % 304)
		var pulse: = 0.5 + 0.5 * sin(g.anim_time * 2.4 + i * 1.3)
		g.draw_rect(Rect2(p - Vector2(0, roundf(pulse * 10)), Vector2.ONE * 3), Color(0.94, 0.76, 1, pulse * 0.62))
	draw_top(g)
	if g.climb_save.failed or g.climb_save.recovered:
		var msg: = "저장 실패 · 세이브 폴더 확인" if g.climb_save.failed else "백업 복구 완료"
		panel(g, Rect2(22, 24, 370, 40), Color("271e38"), g.MOON_GOLD, 14)
		g.text_center_fit(Vector2(207, 50), msg, 350, 16, CREAM)
	var logo: = Rect2(CENTER - 279, 51, 558, 186)
	g.draw_texture_rect(g.WORDMARK, Rect2(logo.position + Vector2(1, 5), logo.size), false, Color("170f30"))
	g.draw_texture_rect(g.WORDMARK, logo, false)
	var box: = Rect2(686, 230, 524, 316)
	g.MoonUI.page(g, box)
	g.label_fit(Vector2(712, 265), "출발 지역", 160, 16, CREAM)
	var highest: int = g.best_tower_floor()
	var record: = "최고 %d층" % highest if highest > 1 or not g.meta.endless_journal.is_empty() else ""
	if g.meta.ink_crowned: record = "최고 %d층" % maxi(180, highest)
	elif g.meta.sky_crowned: record = "최고 %d층" % maxi(150, highest)
	elif g.meta.dream_crowned: record = "최고 %d층" % maxi(120, highest)
	elif g.meta.tower_crowned: record = "최고 %d층" % maxi(90, highest)
	record = g.ui_text(record)
	g.label_fit(Vector2(1184 - g.font.get_string_size(record, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, 264), record, 250, 14, Color("e1d3ff"))
	draw_strip(g)
	draw_difficulty(g)
	draw_start(g)
	for i in 4:
		var r: Rect2 = [BUILD, LEGACIES, UPGRADES, g.collection.ENTRY][i]
		var hot: = hover(g, r)
		var face: Rect2 = g.button_face(r, false, hot)
		var center: = face.get_center()
		var labels := ["Spells", "Legacies", "Upgrades", "Journal"] if g.options84.english else ["마법 편성", "유산 선택", "영구 강화", "등반 수첩"]
		icon(g, center - Vector2(0, 13), g.UPGRADE_PIXEL_ICONS, [0, g.UPGRADE_ICON_KEYS.find("mastery"), 5, 16][i], 38)
		g.text_center_fit(center + Vector2(0, 26), labels[i], 108, 17, g.BUTTON_TEXT)
	if hover(g, LEGACIES):
		var hint := ("Equipped %d/%d" if g.options84.english else "장착 %d/%d점") % [g.perk_points(), g.perk_budget()]
		if not g.touch.enabled: hint += "  ·  L"
		g.text_center_fit(Vector2(882, 680), hint, 222, 16, g.MOON_GOLD)
	if hover(g, BUILD):
		var spells: Array = g.starting_spells(g.meta.starter_kit_active, g.meta.equipped46)
		for j in range(spells.size()):
			g.draw_skill_icon(Vector2(BUILD.get_center().x + (j - (spells.size() - 1) * 0.5) * 36, 675), spells[j].element, spells[j].shape, 32)
	if hover(g, UPGRADES):
		g.draw_currency_value(Rect2(936, 658, 156, 35), g.Currency.SHARD, str(int(g.meta.shards)), 17)
	var new_friends: bool = g.collection.rewards.pending(g) != 0
	if hover(g, g.collection.ENTRY):
		var text: = "받을 파편 %d개" % g.collection.pending_total(g)
		if new_friends: text = "New rewards" if g.options84.english else "새로운 특별 보상"
		g.text_center_fit(Vector2(1125, 680), text, 166, 15, CREAM)
	if not g.title_more_open and (new_friends or g.collection.pending_total(g) > 0): g.collection.red_dot(g, g.collection.ENTRY)
	if g.keyboard.active and not g.title_more_open and g.keyboard.current in [START, resume_box(), NEW, TRACK]:
		var tip: = "Arrow keys  Move     Space  Select" if g.options84.english else "방향키  이동     Space  선택"
		if g.keyboard.current == TRACK:
			tip = "←  →   Difficulty     Home  Reset" if g.options84.english else "←  →   난이도 조절     Home  기본값"
		g.text_center_fit(Vector2(CENTER, 680), tip, 480, 16, CREAM)
