extends RefCounted


const CENTER: = Vector2(428, 379)
const RADIUS: = 255.0
const STAND_OFF: = 105.0
const Page: = preload("res://vault_ui.gd")
const BACK: = Page.BACK
const OPEN: = Page.OPEN
const STYLE: = Page.STYLE
const GATE: = Vector2(428, 144)
const COLLECT: = 0.82
const UNSEAL: = 0.65
const CROSS: = 0.34
const ARROW_TAP: = 0.15
enum {BROWSE, LOOT, DOOR, WALK, ENTER}
var phase: = BROWSE
var tap_arrow: Key = KEY_NONE
var tap_time: = 0.0

var styles: = {}
var focus: int:
	get: return styles.get(preview_index(), -1)
var style_pulse: = 0.0
const CUSTOM: = Page.CUSTOM
const GOLD: = Color("ffe1a6")
const PALE: = Color("d5d3f1")
var pos: = CENTER
var destination: = Vector2.INF
var near: = -1
var target: = -1
var queued_open: = false
var opening: = 0.0
var escort: = preload("res://journal_pals.gd").Escort.new()
var gait: = preload("res://mage_stride.gd").new()

var meeting := preload("res://pal_meeting.gd").new()
var route := 0

# The letter stays readable while the player browses. No extra screen or input.
const NIGHT := ["조수를 살리려고 시간을 되감았다. 그런데 그 애가 사라졌다.",
	"I rewound time to save my apprentice. Now they’re gone."]
const LETTER := ["내 글씨다. 날짜는 내일이다.", "My handwriting. Tomorrow’s date."]
const CLUE := ["“탑 꼭대기에서 그 애의 목소리를 들었어.”", "“I heard their voice atop the tower.”"]
const PROMISE := ["“내가 네 분신이 될게. 같이 데려오자.”", "“I’ll be your double. Let’s bring them home.”"]

func first_visit(g) -> bool:
	return route == 0 and not g.meta.lessons.has("started") and g.meta.endless_journal.is_empty()

func inscription(g) -> String:
	if first_visit(g): return NIGHT[int(g.options84.english)]
	if route != 0 or g.meta.endless_journal.is_empty(): return ""
	var last = g.meta.endless_journal[0]
	if not last is Dictionary or not last.has("floor") or last.get("retired",false) or last.get("won",false): return ""
	if not last.get("build") is Array or last.build.is_empty(): return ""
	return ("“I’ll wait on F%d. Find our apprentice at the top.”" if g.options84.english else "“난 %d층에서 기다릴게. 탑 꼭대기에서 우리 조수를 찾아 줘.”") % g.journal_floor(last)

func draw_letter(g):
	var lang := int(g.options84.english)
	var text := inscription(g)
	if phase == BROWSE and text != "":
		g.cute_panel(Rect2(94,5,668,43),Color("15122df5"),Color("896b67"),14,1)
		for x in [115,741]: Page.glint(g,Vector2(x,26),5,GOLD)
		g.text_center_fit(Vector2(428,33),text,602,18,Color("fff1d1"))
	if not first_visit(g): return
	if phase == BROWSE and has_build(g):
		g.text_center_fit(Vector2(1048,679),CLUE[lang],364,16,GOLD)
		return
	var opened := phase >= DOOR
	var ink := Color("92f6ff") if opened else GOLD
	var caption: String = ("Future self" if lang else "미래의 나") if opened else LETTER[lang]
	g.text_center_fit(Vector2(1048,632),caption,354,16,ink)
	g.text_center_fit(Vector2(1048,664),PROMISE[lang] if opened else CLUE[lang],364,17,Color("fff1d1"))

func draw_future(g, reveal: float):
	if not first_visit(g) or reveal <= 0: return
	var fx: bool = g.options84.skill_fx
	var lift: float = sin(g.anim_time*2.5)*3 if fx else 0.0
	var feet := Vector2(428,153 + lift)
	var opacity := reveal * smoothstep(52,148,pos.distance_to(GATE))
	if opacity <= 0: return
	var blue := Color("84f4ff")
	if g.options84.glow:
		g.draw_texture_rect(g.GLOW_ART,Rect2(feet-Vector2(95,134),Vector2(190,190)),false,Color(blue,opacity*0.6))
	gait.draw(g,feet,0.18,Color(0.47,1.55,2.0,opacity),gait.IDLE,true,gait.SIDE)
	if not fx or g.options84.particles == 0: return
	var destination_feet := pos + Vector2(0,-22)
	for i in 12:
		var u := fposmod(g.anim_time*0.65+i/12.0,1)
		var at := (feet-Vector2(0,28)).lerp(destination_feet,u)
		at.x += sin(u*TAU)*18
		Page.glint(g,at,2+int(i%3==0)*2,Color(blue,opacity*sin(PI*u)))


func start_climb(g, recipe := -1):
	g.restart(true, route == 1, route == 2, route == 3, route if route >= 4 else 0, recipe, focus if recipe >= 0 else -1, meeting.commit(g) if recipe >= 0 else -1)

func begin(g, start_route := 0, recipe := -1, style := -1):
	route = start_route
	if route > 0:
		var ult: int = recipe if recipe in g.ACTIVE_ULTIMATES else g.ACTIVE_ULTIMATES[0]
		g.title_menu.confirm_shortcut(g, route, ult, style)
		return
	phase = BROWSE
	tap_arrow = KEY_NONE
	styles.clear()
	style_pulse = 0
	pos = CENTER
	destination = Vector2.INF
	near = -1
	target = -1
	queued_open = false
	opening = 0
	gait.reset()
	escort.reset()
	g.state = "first_spell"

func chest(i: int) -> Vector2:
	return CENTER + Vector2.from_angle(TAU * i / 10 - PI / 2) * RADIUS

func has_build(g) -> bool:
	return g.meta.starter_kit_unlocked or g.meta.runs > 0 or g.meta.solo_attack_type != "" or g.meta.start != 0 or g.meta.lessons.has("starter")

func preview_index() -> int:
	return target if target >= 0 else near

func approach(i: int):
	style_pulse = 0
	queued_open = false
	target = i
	destination = chest(i).move_toward(CENTER, STAND_OFF + 2)

func browse(g, direction: int):
	if phase != BROWSE: return
	var i: = preview_index()
	var next: = i + direction if i >= 0 else (0 if direction > 0 else -1)
	approach(posmod(next, g.ACTIVE_ULTIMATES.size()))
	g.sfx("tap")



func arrow_input(g, event: InputEventKey):
	if not event.pressed:
		if event.keycode == tap_arrow and tap_arrow != KEY_NONE:
			if tap_time > 0: browse(g, -1 if tap_arrow == KEY_LEFT else 1)
			tap_arrow = KEY_NONE
		return
	if event.keycode in [KEY_LEFT, KEY_RIGHT]:
		tap_arrow = KEY_NONE
		var other: = KEY_RIGHT if event.keycode == KEY_LEFT else KEY_LEFT
		if Input.is_key_pressed(other) or g.move_input().y != 0: return
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D): return
		tap_arrow = event.keycode
		tap_time = ARROW_TAP
	elif event.keycode in [KEY_UP, KEY_DOWN] or event.physical_keycode in [KEY_W, KEY_A, KEY_S, KEY_D]:
		tap_arrow = KEY_NONE
	elif tap_arrow != KEY_NONE and tap_time > 0 and event.keycode in [KEY_TAB, KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:

		browse(g, -1 if tap_arrow == KEY_LEFT else 1)
		tap_time = 0

func change_style(g, direction: = 1):
	if preview_index() < 0 or phase != BROWSE: return
	var id: int = g.ACTIVE_ULTIMATES[preview_index()]
	var slot: int = g.atelier.flex_slot(id)
	styles[preview_index()] = posmod(int(g.atelier.chest_forms(id, focus)[slot]) + direction, 3)
	style_pulse = 0.24
	g.sfx("tap")

func open(g):
	if phase == WALK:
		destination = GATE
		return
	if target >= 0:
		queued_open = true
		return
	if near < 0 or phase != BROWSE: return
	destination = Vector2.INF
	phase = LOOT
	opening = 0
	gait.stop()
	g.sfx("reward")

func tick(g, dt: float):
	escort.tick(pos.x, 428, dt)
	style_pulse = maxf(0, style_pulse - dt)
	if phase == LOOT:
		opening += dt
		if opening >= COLLECT:
			phase = DOOR
			meeting.prepare(g,self)
			gait.row = gait.BACK
			gait.left = false
			opening = 0
			g.sfx("door")
		return
	if phase == DOOR:
		opening += dt
		if opening >= UNSEAL:
			phase = WALK
			opening = 0
		return
	if phase == ENTER:
		opening += dt
		var before: = pos
		pos = pos.move_toward(GATE - Vector2(0, 54), dt * 260)
		gait.advance(pos - before)
		if opening >= CROSS:
			start_climb(g, g.ACTIVE_ULTIMATES[near])
		return
	var move: Vector2 = g.move_input()
	if phase == BROWSE and tap_arrow != KEY_NONE:
		if not Input.is_key_pressed(tap_arrow) or move.y != 0:
			tap_arrow = KEY_NONE
		elif tap_time > 0:
			tap_time -= dt
			if tap_time > 0: return
			tap_arrow = KEY_NONE
		else:
			move.x = 0
	var old: = pos
	var previous: = preview_index()
	var arrived: = false
	if move != Vector2.ZERO:
		target = -1
		queued_open = false
		destination = Vector2.INF
		pos += move.normalized() * dt * 260
	elif destination.is_finite():
		pos = pos.move_toward(destination, dt * (410 if target >= 0 else 260))
		if pos == destination:
			destination = Vector2.INF
			arrived = true
	if phase == WALK:
		pos = pos.clamp(Vector2(103, 160), Vector2(753, 626))
		gait.advance(pos - old)
		if absf(pos.x - GATE.x) < 49 and pos.y <= GATE.y + 31:
			phase = ENTER
		return
	pos = CENTER + (pos - CENTER).limit_length(RADIUS - STAND_OFF)
	gait.advance(pos - old)
	if arrived: gait.stop()
	var best: = STAND_OFF + 23.0
	near = -1
	for i in 10:
		var dist: = pos.distance_to(chest(i))
		if dist < best:
			best = dist
			near = i
	if arrived:
		target = -1
		if queued_open and near == previous: open(g)
		queued_open = false
	if preview_index() != previous: style_pulse = 0

func handle(g, event):
	if phase not in [BROWSE, WALK]: return
	if phase == BROWSE and event is InputEventKey and not event.echo:
		arrow_input(g, event)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1, KEY_2, KEY_3:
				if phase == BROWSE and preview_index() < 0:
					approach(g.ACTIVE_ULTIMATES.find(Page.PICKS[event.keycode - KEY_1]))
			KEY_ESCAPE: g.state = "title"
			KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: open(g)
			KEY_TAB:
				if phase==WALK: meeting.cycle(g,self,-1 if event.shift_pressed else 1)
				else: change_style(g, -1 if event.shift_pressed else 1)
			KEY_B:
				if phase == BROWSE and has_build(g): start_climb(g)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap_arrow = KEY_NONE
		var point: Vector2 = g.make_input_local(event).position
		if BACK.has_point(point):
			g.state = "title"
			return
		if phase == WALK:
			for side in [-1,1]:
				if Page.browse_box(side).has_point(point):
					meeting.cycle(g,self,side)
					return
			if OPEN.has_point(point) or Rect2(306, 8, 244, 212).has_point(point): open(g)
			return
		if preview_index() < 0:
			for i in Page.PICKS.size():
				if Page.pick_box(i).has_point(point):
					approach(g.ACTIVE_ULTIMATES.find(Page.PICKS[i]))
					return
			if STYLE.has_point(point) or OPEN.has_point(point): return
		else:
			if Page.slot_box(g.atelier.flex_slot(g.ACTIVE_ULTIMATES[preview_index()])).has_point(point):
				change_style(g)
				return
			for side in [-1, 1]:
				if Page.browse_box(side).has_point(point):
					browse(g, side)
					return
		if STYLE.has_point(point):
			change_style(g, -1 if point.x < STYLE.position.x + 58 else 1)
			return
		if has_build(g) and CUSTOM.has_point(point):
			start_climb(g)
			return
		if OPEN.has_point(point):
			open(g)
			return
		for i in 10:
			if Rect2(chest(i) - Vector2(54, 87), Vector2(108, 124)).has_point(point):
				if preview_index() == i: open(g)
				else: approach(i)
				return

func lamp(g, p: Vector2):
	var flicker: = sin(g.anim_time * 8 + p.x + p.y)
	var light: = Vector2.ONE * (225 + flicker * 8)
	g.draw_texture_rect(g.GLOW_ART, Rect2(p - light / 2, light), false, Color("ff9741", 0.52))
	g.draw_rect(Rect2(p + Vector2(-8, 0), Vector2(16, 32)), Color("191428"))
	g.draw_rect(Rect2(p + Vector2(-4, 0), Vector2(8, 26)), Color("a15e43"))
	for j in 3:
		var h: = roundf(20 - j * 5 + flicker * 4)
		g.draw_rect(Rect2(p + Vector2(-10 + j * 3, - h), Vector2(20 - j * 6, h)), [Color("ff652b"), Color("ffb235"), Color("fff4aa")][j])
	g.draw_rect(Rect2(p + Vector2(-14, 0), Vector2(28, 5)), GOLD)
	for k in 3:
		var t: = fposmod(g.anim_time * 0.9 + k / 3.0, 1.0)
		g.draw_rect(Rect2(p + Vector2(10 * sin(k * 2 + t * 5), -22 - t * 30), Vector2.ONE * 3), Color(GOLD, 1 - t))

func room(g, wide: = false):
	var center: = Vector2(640, 379) if wide else CENTER
	var columns: = 30 if wide else 19
	g.draw_rect(Rect2(0, 0, 1280, 720), Color("100f20"))
	for y in 16:
		for x in columns:
			var cell: = Vector2i(x, y)
			var tile: = Rect2((40 if wide else 48) + x * 40, 40 + y * 40, 40, 40)
			var d: = tile.get_center().distance_to(center)
			var tint: = Color("b8b5ef").lerp(Color("685e89"), smoothstep(220, 450, d))
			g.draw_texture_rect_region(g.CAMPAIGN_STONE, tile, g.campaign_stone_sample(cell, 0), tint)
			if x == 0 or x == columns - 1: g.draw_top_down_wall(g, tile.position, cell, Vector2i.LEFT if x == 0 else Vector2i.RIGHT)
			if y == 0 or y == 15: g.draw_top_down_wall(g, tile.position, cell, Vector2i.UP if y == 0 else Vector2i.DOWN)
	for x in ([54, 1226] if wide else [54, 802]):
		for y in [116, 360, 604]: lamp(g, Vector2(x, y))
	g.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2.ONE * 310, Vector2.ONE * 620), false, Color("9556ee", 0.24))
	for r in [96, 102, 235, 256, 277]:
		g.draw_arc(center, r, 0, TAU, 100, Color("b39cff", 0.28), 2, true)
	for i in 10:
		var ray: = CENTER.direction_to(chest(i))
		var node: = center + ray.rotated(PI / 10) * 256
		var rune: = PackedVector2Array()
		for j in 5: rune.append(node + ray.rotated(PI / 10 + PI * j / 2) * (13 if j % 2 == 0 else 8))
		g.draw_colored_polygon(rune.slice(0, 4), Color("281e46"))
		g.draw_polyline(rune, Color("d3bcff", 0.6), 1.5, true)
		Page.glint(g, node, 4, Color("ffe4ae"))
		g.draw_line(center + ray * 102, center + ray * 235, Color("b39cff", 0.15), 1.5, true)
		g.draw_line(center + ray * 96, center + CENTER.direction_to(chest(i + 3)) * 96, Color("a495ff", 0.27), 2)
		for j in 5:
			var p: = center + ray.rotated(j * TAU / 50) * 256
			g.draw_rect(Rect2(p - Vector2.ONE * 2, Vector2.ONE * 4), Color("d3bcff", 0.7))
	for i in 32:
		var p: = center + Vector2.from_angle(i * 2.4) * fposmod(67 * i, 300)
		var t: = fposmod(g.anim_time * 0.28 + i * 0.47, 1)
		g.draw_rect(Rect2(p - Vector2(0, 42 * t), Vector2.ONE * 3), Color(PALE, sin(t * PI) * 0.7))

func treasure(g, i: int):
	var id: int = g.ACTIVE_ULTIMATES[i]
	var p: = chest(i).round()
	var c: = Color(g.battle_art.ART[id][0])
	var hot: = preview_index() == i
	var lift: = smoothstep(0, 0.28, opening) if hot and phase == LOOT else 0.0
	var radius: = 108.0 if hot else 82.0
	g.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2.ONE * radius, Vector2.ONE * radius * 2), false, Color(c, 0.9 if hot else 0.39))
	if hot:
		var base: = p + Vector2(0, 15)
		for ring in 2:
			var loop: = PackedVector2Array()
			for j in 49:
				loop.append(base + Vector2.from_angle(TAU * j / 48) * Vector2(49 + ring * 7, 16 + ring * 4))
			g.draw_polyline(loop, Color(GOLD, 0.98 if ring == 0 else 0.46), 2, true)
		for k in 9:
			var u: = fposmod(g.anim_time * 0.67 + k * 0.38, 1.0)
			var mark: = base + Vector2((39 + sin(k * 2) * 9) * (-1 if k % 2 else 1), - u * 87)
			Page.glint(g, mark, 3 + 3 * sin(u * PI), Color(GOLD, sin(u * PI)))
	cache(g, p, lift)
	var icon: = p - Vector2(0, 48 + sin(g.anim_time * 3 + i) * 3)
	if lift > 0:
		var elements: Array = g.atelier.recipe_elements(g, id, true)
		var shapes: Array = g.atelier.chest_forms(id, focus)
		for j in 4:
			var t: = clampf((opening - 0.05 * j) / 0.65, 0, 1)
			var ray: = Vector2.from_angle(j * TAU / 4 + 0.7 + t * 1.5)
			var orb: = p.lerp(pos, smoothstep(0, 1, t)) + ray * sin(PI * t) * 80
			var color: Color = g.COLORS[elements[j]]
			g.draw_circle(orb, 22, Color(color, 0.21))
			g.draw_skill_icon(orb, elements[j], g.ATTACK_TYPES[shapes[j]], 42 * (1 - smoothstep(0.82, 1, t)))
	else: g.draw_fusion_icon(icon, id, 48 if hot else 39)

func draw(g):
	room(g)
	var selected: = preview_index()
	if phase == BROWSE:
		for i in 10:
			if i != selected: treasure(g, i)
		if target >= 0 and g.options84.particles > 0:
			var gap: = pos.distance_to(destination)
			for j in range(0, int(gap), 20):
				var along: = j + fposmod(g.anim_time * 72, 20)
				if along < gap:
					Page.glint(g, pos.move_toward(destination, along) + Vector2(0, 21), 3, GOLD)
	elif phase >= DOOR: gate(g)
	var feet: = (pos + Vector2(0, 23)).round()
	g.draw_texture_rect(g.SOFT81, Rect2(feet - Vector2(33, 10), Vector2(66, 22)), false, Color("100e25cf"))
	if phase >= DOOR: meeting.beside(g,escort.position(feet))
	else: g.collection.rewards.companion(g, escort.position(feet), 2.25, opening if phase == LOOT else -1.0)
	g.skins.walk(g, gait, feet, 90.0 / 440.0)
	if selected >= 0 and phase <= LOOT: treasure(g, selected)
	Page.draw(g, self)
	draw_letter(g)
	if phase == ENTER: g.draw_rect(Rect2(0, 0, 1280, 720), Color("e1faff", smoothstep(0, CROSS, opening)))

func gate(g):
	var t: = smoothstep(0.08, UNSEAL, opening) if phase == DOOR else 1.0
	var glow: = Color("88efff")
	var ink: = Color("13122b")

	for y in 5:
		var half: = 56 + y * 12
		g.draw_rect(Rect2(428 - half, 8 + y * 10, half * 2, 152 - y * 10), ink)
		g.draw_rect(Rect2(432 - half, 12 + y * 10, half * 2 - 8, 8), Color("645482"))
	g.draw_rect(Rect2(362, 41, 132, 118), Color("393558").lerp(Color("fffbe1"), t))
	for i in 8:
		var w: = 78 + i * 8
		g.draw_rect(Rect2(428 - w / 2, 53 + i * 13, w, 13), Color("dbfdff").lerp(Color("6595e7"), i / 9.0))
		g.draw_rect(Rect2(428 - w / 2, 53 + i * 13, w, 3), Color.WHITE)
	for s in [-1, 1]:
		var edge: int = 428 + s * roundi(65 * t)
		var x: int = edge - 66 if s < 0 else edge
		g.draw_rect(Rect2(x, 40, 66, 120), ink)
		for i in 4:
			g.draw_rect(Rect2(x + 3 + i * 16, 45, 13, 111), Color("5c3963"))
			g.draw_rect(Rect2(x + 3 + i * 16, 45, 3, 111), Color("95628a"))
		for y in [53, 133]:
			g.draw_rect(Rect2(x, y, 66, 9), Color("c78959"))
			g.draw_rect(Rect2(x, y, 66, 3), GOLD)
		g.draw_rect(Rect2(edge - 3, 40, 6, 120), GOLD)
		var post: int = 428 + s * 90
		for y in 5:
			g.draw_rect(Rect2(post - 24, 40 + y * 24, 48, 24), ink)
			g.draw_rect(Rect2(post - 21, 42 + y * 24, 42, 20), Color("48446a"))
			g.draw_rect(Rect2(post - 21, 42 + y * 24, 42, 4), Color("8b83a8"))
		for y in [34, 148]:
			g.draw_rect(Rect2(post - 29, y, 58, 14), Color("292442"))
			g.draw_rect(Rect2(post - 29, y, 58, 4), GOLD)
		lamp(g, Vector2(post, 102))
	for i in 4:
		g.draw_rect(Rect2(384 - i * 6, 160 + i * 9, 88 + i * 12, 8), Color("716796").lerp(glow, t * (4 - i) * 0.22))
	g.draw_fusion_icon(Vector2(428, 35), g.ACTIVE_ULTIMATES[near], 49)
	var light: = PackedVector2Array([Vector2(366, 156), Vector2(490, 156), Vector2(550, 334), Vector2(306, 334)])
	g.draw_colored_polygon(light, Color(glow, t * 0.12))
	for i in 18:
		var u: = fposmod(g.anim_time * 0.66 + i * 0.33, 1)
		var p: = Vector2(428 + sin(i * 31) * 75, 211 - u * 158)
		g.draw_rect(Rect2(p, Vector2.ONE * 4), Color(Color.WHITE, t * sin(PI * u)))
	draw_future(g,t)
	var end: = GATE + Vector2(0, 54)
	for j in 5:
		var u: = fposmod(g.anim_time * 0.65 + j * 0.2, 1)
		var p: = pos.lerp(end, u)
		if p.distance_to(pos) > 46: g.draw_rect(Rect2(p, Vector2.ONE * 5), Color(glow, t))

func cache(g, p: Vector2, lift: float):
	g.draw_rect(Rect2(p + Vector2(-34, 14), Vector2(68, 11)), Color("12112a", 0.75))
	var atlas: Texture2D = g.props.texture("Cache")
	var bottom: = Rect2(p + Vector2(-48, 0), Vector2(96, 24))
	g.draw_texture_rect_region(atlas, bottom, Rect2(0, 72, 96, 24))
	if lift > 0:
		g.draw_texture_rect_region(atlas, Rect2(p + Vector2(-48, -72 - lift * 17), Vector2(96, 72)), Rect2(0, 0, 96, 72))
		g.draw_rect(Rect2(p + Vector2(-25, -13), Vector2(50, 13)), Color("fff2c5"))
		for j in 12:
			var spark: = p + Vector2.from_angle(TAU * j / 12) * lift * 77
			g.draw_rect(Rect2(spark, Vector2.ONE * 5), GOLD)
	else:
		g.draw_texture_rect_region(atlas, Rect2(p + Vector2(-48, -72), Vector2(96, 72)), Rect2(0, 0, 96, 72))
