extends RefCounted

const CLONE: = Vector2(1115, 527)
const FLANK: = Vector2(1032, 399)
const MAGIC: = Vector2(965, 540)
const USE: = Vector2(1162, 369)
const PAD: = Vector2(169, 531)
const ICE: = Color("91e9ff")
const GOLD: = Color("ffdc94")
const INK: = Color("17192fc9")
var enabled: = OS.has_feature("android") or OS.has_feature("ios") or "--touch" in OS.get_cmdline_user_args()
var stick: = -1
var center: = PAD
var axis: = Vector2.ZERO
var finger: = -1
var buffered_press: = false
var origin: = Vector2.ZERO
var aim: = Vector2.ZERO
var menu: = -1
var screen: = ""
var down: = Vector2.ZERO
var last: = Vector2.ZERO
var since: = 0
var sliding: = false
var scrolling: = false

func reset(g):
	stick = -1
	axis = Vector2.ZERO
	center = PAD
	finger = -1
	buffered_press = false
	aim = Vector2.ZERO
	menu = -1
	g.catalog_grab_offset = -1
	g.volume_drag = -1
	g.title_menu.dragging = false
	g.title_menu.route_down = Vector2.INF
	g.ui_cursor.position = Vector2(-300, -300)
	g.ui_cursor.hide()

func buzz(g):
	if g.options84.vibration and OS.has_feature("android"): Input.vibrate_handheld(24)

func back(g):
	g.keyboard.pointer(g)
	reset(g)
	if g.state == "title" and not g.title_more_open:
		g.title_more_open = true
		return
	var key: = InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	g.dispatch_input(key)

func interaction(g) -> String:
	if g.at_portal():
		if g.portal_guide.vault(g): return "Sanctuary" if g.options84.english else "성소"
		if g.portal_guide.stairs(g): return "Stairs" if g.options84.english else "계단"
		return "포탈"
	for i in g.services.size():
		if g.services[i] != "" and g.player.distance_to(g.SERVICE_POINTS[i]) <= g.SERVICE_REACH:
			return {"Shop": "상점", "Spring": "회복", "Reforge": "주문 교체"}.get(g.services[i], "사용")
	if g.near_ultimate_shrine(): return "합성"
	if g.has_region_device() and not g.seal_locked and g.player.distance_to(g.gimmick_position83()) <= 95: return "사용"
	return ""

func mouse(g, p: Vector2, button: int, pressed: bool):
	var ev: = InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = pressed
	ev.position = g.get_global_transform_with_canvas() * p
	g.ui_cursor.position = p
	g._unhandled_input(ev)


func menu_event(g, event, p: Vector2):
	if event is InputEventScreenTouch and event.pressed:
		if menu >= 0: return
		menu = event.index
		screen = g.state
		down = p
		last = p
		since = Time.get_ticks_msec()
		scrolling = false
		sliding = (screen == "title" and not g.title_more_open and (g.title_menu.TRACK.grow(7).has_point(p) or g.title_menu.STRIP.has_point(p))) or ((screen == "meta" or (screen == "loadout" and g.sanctuary.expanded)) and g.catalog_track().grow(4).has_point(p))
		if screen == "settings84":
			for i in g.setting_rows84().size():
				if g.has_slider(i) and g.volume_track(i).grow(7).has_point(p): sliding = true
		if sliding: mouse(g, p, MOUSE_BUTTON_LEFT, true)
		else: g.ui_cursor.position = p
		return
	if event.index != menu or screen != g.state: return
	if event is InputEventScreenDrag:
		if sliding:
			var motion: = InputEventMouseMotion.new()
			motion.position = g.get_global_transform_with_canvas() * p
			motion.button_mask = MOUSE_BUTTON_MASK_LEFT
			g._unhandled_input(motion)
		elif absf(p.y - last.y) > 41:
			scrolling = true
			mouse(g, p, MOUSE_BUTTON_WHEEL_UP if p.y > last.y else MOUSE_BUTTON_WHEEL_DOWN, true)
			last = p
		return
	menu = -1
	if sliding:
		if event.canceled: g.title_menu.route_down = Vector2.INF
		mouse(g, p, MOUSE_BUTTON_LEFT, false)
	elif not event.canceled and not scrolling and down.distance_to(p) < 32:
		var hold: = Time.get_ticks_msec() - since >= 460 and screen in ["service", "upgrade", "grimoire", "field_map"]
		var button: = MOUSE_BUTTON_RIGHT if hold else MOUSE_BUTTON_LEFT
		mouse(g, p, button, true)
		if screen == g.state: mouse(g, p, button, false)
	g.ui_cursor.position = Vector2(-300, -300)

func offer_flank(g) -> bool:
	return finger < 0 and not g.twin.queued and g.boss_link.opportunity(g) and not g.boss_link.can_strike(g) and g.boss_link.flank(g).is_finite()

func handle(g, event):
	var p: Vector2 = g.make_input_local(event).position
	if g.state == "clone_growth" and g.clone_growth.in_vault:
		if stick >= 0 or finger >= 0 or menu >= 0: reset(g)
		g.clone_growth.vault.touch(g, event, p)
		return
	if g.state != "play":
		if stick >= 0 or finger >= 0 or (menu >= 0 and screen != g.state): reset(g)
		menu_event(g, event, p)
		return
	if event is InputEventScreenTouch and event.pressed:
		if g.past_mage.offered(g) and g.past_mage.button(g).has_point(p):
			g.past_mage.challenge(g)
		elif g.HUD_PAUSE_BOUNDS.grow(12).has_point(p):
			g.pause_return = "play"
			g.state = "pause"
		elif g.FIELD_MINI.has_point(p): g.state = "field_map"
		elif p.distance_to(FLANK) < 57 and g.seal_locked:
			g.seal_prompt.refresh(g)
			var goal: Vector2 = g.seal_prompt.tap_target(g)
			if goal.is_finite():
				g.mirror.place(g, goal)
				buzz(g)
		elif p.distance_to(FLANK) < 57 and g.exit_open and finger < 0 and g.portal_guide.offer(g):
			g.portal_guide.place(g, false)
			buzz(g)
		elif p.distance_to(FLANK) < 57 and finger < 0 and g.reef_net.offer(g):
			var post: Vector2 = g.reef_net.placement(g)
			if g.double_active: g.mirror.place(g, post)
			else: g.begin_time_double(post)
			buzz(g)
		elif p.distance_to(FLANK) < 57 and finger < 0 and g.dream_lights.offer(g):
			g.mirror.place(g, g.dream_lights.placement(g))
			buzz(g)
		elif p.distance_to(FLANK) < 57 and offer_flank(g):
			g.reposition_double()
			buzz(g)
		elif p.distance_to(CLONE) < 76 and finger < 0 and (g.double_recharge <= 0 or g.twin.can_queue(g) or g.boss_link.can_buffer(g)):
			buffered_press = g.double_recharge > 0 and g.boss_link.placed.is_finite()
			finger = event.index
			origin = p
			aim = Vector2.ZERO
		elif g.tracker_at(p):
			g.open_magic_book()
		elif p.distance_to(MAGIC) < 64 or g.HUD_MAGIC.has_point(p):
			var uses: int = g.ult_uses
			g.press_magic()
			if uses != g.ult_uses: buzz(g)
		elif p.distance_to(USE) < 62 and interaction(g) != "":
			g.interact83()
			buzz(g)
		elif p.x < 535 and p.y > 185 and stick < 0:
			stick = event.index
			center = p.clamp(Vector2(90, 240), Vector2(449, 616))
			axis = Vector2.ZERO
		if g.state != "play": reset(g)
	elif event.index == stick:
		if event is InputEventScreenDrag:
			var offset: = p - center
			axis = offset.normalized() * clampf((offset.length() - 9) / 55, 0, 1)
		else:
			stick = -1
			center = PAD
			axis = Vector2.ZERO
	elif event.index == finger:
		if event is InputEventScreenDrag:
			aim = ((p - origin) * 3.25).limit_length(g.swap_path.RANGE) if p.distance_to(origin) > 16 else Vector2.ZERO
			if buffered_press and aim != Vector2.ZERO: g.boss_link.cancel_request(false)
		else:
			if buffered_press and aim == Vector2.ZERO:
				if not event.canceled and g.boss_link.placed.is_finite():
					g.boss_link.request(g)
					if g.boss_link.queued: buzz(g)
			elif not event.canceled and not g.room_clear and (g.double_recharge <= 0 or (aim == Vector2.ZERO and g.twin.can_queue(g))):
				if aim == Vector2.ZERO: g.begin_time_double()
				elif g.double_active: g.mirror.place(g, landing(g))
				else: g.begin_time_double(landing(g))
				buzz(g)
			finger = -1
			if not g.swap_path.directing: g.swap_path.aiming = false
			buffered_press = false
			aim = Vector2.ZERO

func landing(g) -> Vector2:
	return g.swap_path.landing(g, aim)

func disc(g, p: Vector2, r: float, c: Color, progress: float):
	g.draw_circle(p + Vector2(0, 4), r + 3, Color("100d25a0"))
	g.draw_circle(p, r, INK)
	g.draw_circle(p, r, c if progress >= 1 else Color("716f89"), false, 3, true)
	g.draw_circle(p, r - 6, Color(c, 0.2), false, 2, true)
	if progress > 0 and progress < 1: g.draw_arc(p, r, - PI / 2, TAU * progress - PI / 2, 48, c, 5, true)

func draw(g, u: int, magic_label: String, tone: Color):
	var strike: bool = g.swap_path.strike_ready
	var luring: bool = g.upper.dives.show_lure(g)
	var cutting: bool = g.upper.strokes.show_cut(g)
	var stopping: bool = g.clockfall.prompt(g)
	var risk: bool = g.double_active and g.swap_path.danger
	var tint: Color = Color("ff9080") if risk else g.boss_link.MINT if strike or cutting or luring else GOLD if g.echo_charge == g.ECHO_CAPACITY or not g.swap_path.star_points.is_empty() else ICE
	if g.star_lane.ready(g) and not risk: tint = g.star_lane.SKY
	if stopping: tint = GOLD
	if g.seal_prompt.highlight_swap(g): tint = GOLD if g.island_region == 3 else g.seal_prompt.MINT
	var buffered: String = g.boss_link.input_label(g) if aim == Vector2.ZERO and not strike and ( not risk or g.boss_link.canceled > 0) else ""
	if buffered != "":
		tint = Color("ff9684") if g.boss_link.canceled > 0 else g.boss_link.MINT if g.boss_link.queued or not g.boss_link.seal_mask else GOLD
		if g.boss_link.queued: buffered = "Queued" if g.options84.english else "예약 완료"
	var socket: bool = g.seal_locked and g.seal_prompt.tap_target(g).is_finite()
	var net: bool = finger < 0 and g.reef_net.offer(g)
	var reflect: bool = finger < 0 and g.dream_lights.offer(g)
	var portal: bool = g.exit_open and g.portal_guide.offer(g)
	if net or reflect or portal or socket or (finger < 0 and (g.swap_path.flank_point.is_finite() if g.options84.hints else offer_flank(g))):
		var place_color: Color = g.seal_prompt.MINT if net or reflect or socket or portal else GOLD
		disc(g, FLANK, 48, place_color, 1)
		g.echo_art.draw(g, Rect2(FLANK - Vector2(23, 36), Vector2(46, 39)))
		for side in [-1, 1]:
			var tip: Vector2 = FLANK + Vector2(side * 22, -10)
			g.draw_polyline(PackedVector2Array([tip + Vector2(side * 8, -7), tip, tip + Vector2(side * 8, 7)]), place_color, 3)
		var place_text: = "Flank" if g.options84.english else "협공 배치"
		if portal: place_text = g.portal_guide.placement(g)
		elif net: place_text = "Cast net" if g.options84.english else "그물 펼치기"
		elif reflect: place_text = "Reflect" if g.options84.english else "분신 반사"
		elif socket: place_text = "Place" if g.options84.english else "분신 배치"
		g.text_center_fit(FLANK + Vector2(0, 26), place_text, 83, 17, place_color)
	g.draw_circle(center, 82, Color("11163566"))
	g.draw_circle(center, 81, Color("bcdcff91"), false, 3, true)
	for i in 4:
		var v: = Vector2.RIGHT.rotated(i * PI / 2)
		var at: = center + v * 65
		g.draw_colored_polygon(PackedVector2Array([at + v * 9, at - v * 3 + v.orthogonal() * 8, at - v * 3 - v.orthogonal() * 8]), Color("cbeaffad"))
	var knob: = center + axis * 48
	g.draw_circle(knob, 33, Color("9697e3a9"))
	g.draw_circle(knob, 32, Color("dcf1ffcd"), false, 3, true)
	g.draw_arc(knob, 25, 3.7, 4.8, 12, Color("ffffffae"), 4, true)
	disc(g, CLONE, 67, tint, 1 - g.double_recharge / maxf(0.1, g.SWAP_COOLDOWN * g.tower_echo.cooldown_factor))
	g.echo_art.draw(g, Rect2(CLONE - Vector2(35, 46), Vector2(70, 60)))
	var text: = "교대" if g.double_active else "소환"
	if g.options84.english: text = "Swap" if g.double_active else "Summon"
	if buffered != "":
		text = buffered
	elif g.twin.queued: text = "Queued" if g.options84.english else "예약"
	elif g.options84.hints and not g.boss_spawned and g.twin.can_queue(g): text = g.twin.queue_label(g)
	elif g.double_recharge > 0: text = g.cooldown_label(g.double_recharge)
	elif risk: text = "Risk" if g.options84.english else "위험"
	elif (g.cues.teaching(g) and g.seal_prompt.release_ready(g)) or g.swap_path.strike_aim(g): text = "Release" if g.options84.english else "손 떼기"
	elif aim != Vector2.ZERO: text = "Release" if g.options84.english else "손 떼기"
	elif g.cues.teaching(g) and g.seal_prompt.action == g.seal_prompt.PLACE and not socket: text = "Drag" if g.options84.english else "드래그"
	elif g.seal_prompt.highlight_swap(g): text = "Swap" if g.options84.english else "교대"
	elif g.cues.teaching(g) and g.seal_prompt.action == g.seal_prompt.SWAP: text = "Tap" if g.options84.english else "탭"
	elif stopping: text = "Time stop" if g.options84.english else "시간 정지"
	elif luring: text = "Lure" if g.options84.english else "유인"
	elif cutting: text = "Cut" if g.options84.english else "선 자르기"
	elif strike: text = "Strike" if g.options84.english else "협공"
	elif g.twin.ready(g):
		text = g.twin.action_label(g)
		g.draw_arc(CLONE, 73, - PI / 2, TAU * minf(1, g.twin.left / g.twin.WINDOW) - PI / 2, 56, GOLD, 4)
	elif g.star_lane.ready(g):
		text = g.star_lane.label(g)
		g.draw_arc(CLONE, 73, - PI / 2, TAU * minf(1, g.star_lane.left / g.star_lane.WINDOW) - PI / 2, 56, tint, 4)
	elif not g.swap_path.star_points.is_empty(): text = g.twin.action_label(g)
	elif g.rhythm.stars > 0: text = ("Stars ×%d" if g.options84.english else "별똥별 ×%d") % g.rhythm.stars
	g.text_center_fit(CLONE + Vector2(0, 39), text, 99, 20, tint)
	var preview: int = g.swap_path.projected_charge(g)
	for i in g.ECHO_CAPACITY:
		var pip: = CLONE + Vector2.UP.rotated((i - (g.ECHO_CAPACITY - 1) * 0.5) * 0.245) * 67
		g.draw_circle(pip, 7, INK)
		g.draw_circle(pip, 5, GOLD if i < g.echo_charge else Color("686585"))
		if g.echo_charge <= i and i < g.echo_charge + preview:
			g.draw_circle(pip, 5, g.swap_path.tint(g), false, 2)
	var progress: float = 1 - g.ult_cooldown / g.ultimate_cooldown_duration(u) if u >= 0 else 0.0
	disc(g, MAGIC, 54, tone, g.ult_fx / g.ULT_DURATION if g.ult_fx > 0 else progress)
	if u >= 0: g.draw_fusion_icon(MAGIC - Vector2(0, 11), u, 48)
	else: g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(MAGIC - Vector2(21, 33), Vector2(42, 42)), g.icon_cell(0))
	g.text_center_fit(MAGIC + Vector2(0, 30), magic_label, 88, 17, tone)
	var action: = interaction(g)
	if action != "":
		disc(g, USE, 50, Color("96f3c7"), 1)
		g.text_center_fit(USE + Vector2(0, 7), action, 82, 19, Color("bcffdc"))

	if aim != Vector2.ZERO and not g.swap_path.aiming:
		var a: Vector2 = g.dungeon_view.position + g.project_ground(g.player) * g.dungeon_view.scale
		var b: Vector2 = g.dungeon_view.position + g.project_ground(landing(g)) * g.dungeon_view.scale
		g.draw_dashed_line(a, b, ICE, 3, 10)
		g.draw_circle(b, 25, g.swap_path.DANGER if risk else ICE, false, 3, true)
		g.echo_art.draw(g, Rect2(b - Vector2(32, 54), Vector2(64, 54)), 0, Color("ffffffbe"))
