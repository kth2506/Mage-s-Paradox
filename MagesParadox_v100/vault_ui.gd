extends RefCounted

const X: = 1048
const INK: = Color("17132f")
const GOLD: = Color("ffdf98")
const CREAM: = Color("fff4d9")
const LILAC: = Color("d3c9f4")
const BACK: = Rect2(1101, 37, 133, 48)
const OPEN: = Rect2(882, 535, 332, 64)
const STYLE: = Rect2(882, 459, 332, 52)
const CUSTOM: = Rect2(898, 612, 300, 49)

static func glint(g, p: Vector2, s: float, c: Color):
	p = p.round()
	g.draw_rect(Rect2(p - Vector2(s, 1), Vector2(s * 2, 2)), c)
	g.draw_rect(Rect2(p - Vector2(1, s), Vector2(2, s * 2)), c)
	if s >= 6: g.draw_rect(Rect2(p - Vector2.ONE * 2, Vector2.ONE * 4), c)

static func header(g, v):

	g.cute_panel(Rect2(843, 20, 410, 680), Color("251b40"), Color("967359"), 22, 2)
	g.cute_panel(Rect2(850, 27, 396, 666), INK, Color("52416b"), 16, 1)
	g.draw_texture_rect_region(g.TITLE_SCENE_ART, Rect2(852, 85, 392, 245), Rect2(841, 330, 820, 513), Color("ded7ff"))
	for i in 24:
		g.draw_rect(Rect2(852, 85 + i * 4, 392, 4), Color(INK, 1 - smoothstep(0, 23, i)))
		g.draw_rect(Rect2(852, 210 + i * 5, 392, 5), Color(INK, smoothstep(0, 22, i)))
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			var p: = Vector2(X + sx * 194, 360 + sy * 329)
			g.draw_line(p - Vector2(sx * 6, 0), p - Vector2(sx * 35, 0), GOLD, 2)
			g.draw_line(p - Vector2(0, sy * 6), p - Vector2(0, sy * 35), GOLD, 2)
			glint(g, p, 6, GOLD)
	g.label_fit(Vector2(877, 69), ("%dF · Ultimate" if g.options84.english else "%d층 · 궁극기 선택") % (1 + v.route * g.TOWER_SPAN), 215, 21, GOLD)
	if v.phase in [v.BROWSE, v.WALK]:
		var hot: bool = g.button_hot(BACK)
		if hot: g.cute_panel(BACK, Color("403263"), Color("9279b8"), 13, 1)
		var ink: = CREAM if hot else LILAC
		g.button_arrow(Vector2(1130, 61), ink, true)
		g.text_center_fit(Vector2(1180, 68), "Back" if g.options84.english else "돌아가기", 86, 17, ink)

static func halo(g, center: Vector2, tone: Color):
	g.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2.ONE * 133, Vector2.ONE * 266), false, Color(tone, 0.82))
	for side in [-1, 1]:
		g.draw_line(center + Vector2(76 * side, 0), center + Vector2(142 * side, 0), Color(GOLD, 0.68), 1)
		glint(g, center + Vector2(114 * side, 0), 6, GOLD)
		glint(g, center + Vector2(145 * side, 0), 3, GOLD)
	for i in 2:
		g.draw_arc(center, 63 + i * 8, 0, TAU, 88, Color(GOLD, 0.74 - i * 0.42), 1.3, true)
	for i in 12:
		var u: = Vector2.from_angle(i * TAU / 12)
		if i % 3 == 0: glint(g, center + u * 71, 7, GOLD)
		else: g.draw_line(center + u * 65, center + u * 70, Color(GOLD, 0.75), 1.4, true)
	for i in 16:
		var t: = fposmod(i * 0.61 + g.anim_time * 0.29, 1)
		var p: = center + Vector2.from_angle(i * 2.39) * Vector2(109 + sin(i * 5.6) * 14, 65)
		glint(g, p, 2 + 2 * sin(t * PI), Color(CREAM, sin(PI * t)))

static func key(g, p: Vector2, s: String, light: = false):
	var w: = maxf(30, 14 + s.length() * 10)
	g.cute_panel(Rect2(p - Vector2(w / 2, 15), Vector2(w, 30)), Color("ffefc6") if light else Color("17152e"), Color("d79451") if light else Color("786a9a"), 8, 1)
	g.text_center_fit(p + Vector2(0, 6), s, w - 5, 16, Color("5c321e") if light else LILAC)

static func browse_box(side: int) -> Rect2:
	return Rect2(X + side * 122 - 27, 147, 54, 54)

static func slot_box(slot: int) -> Rect2:
	return Rect2(X - 159 + slot * 86, 361, 60, 60)

static func arrows(g, center: Vector2):
	for side in [-1, 1]:
		var p: = center + Vector2(side * 19, 0)
		g.cute_panel(Rect2(p - Vector2.ONE * 15, Vector2.ONE * 30), INK, Color("9988b9"), 8, 1)
		g.button_arrow(p, GOLD, side < 0)

static func action(g, title: String, enter: bool):
	var hot: bool = g.button_hot(OPEN)
	var r: = OPEN
	r.position.y += 2 if hot and (g.touch.enabled or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) else (-2 if hot else 0)
	g.cute_panel(Rect2(OPEN.position + Vector2(0, 4), OPEN.size), Color("a96543"), Color("67384a"), 16, 1)
	g.cute_panel(r, Color("ffebac") if hot else Color("ffce7e"), Color("fff4c9"), 16, 2)
	var p: = r.get_center()
	if enter: g.button_arrow(p - Vector2(131, 0), INK)
	else: g.draw_texture_rect_region(g.props.texture("Cache"), Rect2(p - Vector2(157, 39), Vector2(54, 54)), Rect2(0, 0, 96, 96))
	g.text_center_fit(p + Vector2(-10, 8), title, 174, 23, Color("3d2334"))
	if g.touch.enabled: g.button_arrow(p + Vector2(130, 0), INK)
	else: key(g, p + Vector2(119, 0), "Space", true)
	if hot: g.draw_hover_rim(r.grow(3), 19)

static func preview(g, v):
	var en: bool = g.options84.english
	var id: int = g.ACTIVE_ULTIMATES[v.preview_index()]
	var tone: = Color(g.battle_art.ART[id][0])
	var p: = Vector2(X, 174)
	halo(g, p, tone)
	g.draw_fusion_icon(p, id, 102)
	var recipe: Array = g.ULT_RECIPES[id]
	var show_hint: bool = recipe.size() <= 2
	g.text_center_fit(Vector2(X, 277 if show_hint else 291), g.ULT_NAMES[id], 352, 30, CREAM)
	g.text_center_fit(Vector2(X, 303 if show_hint else 322), g.ULT_DETAILS[id], 352, 18, LILAC)
	if recipe.size() == 1:
		var el: int = recipe[0]
		var hint: String = g.traits.note(el, "Bolt", en)
		if el == 5: hint = "Pull to clone · Fields push away" if en else "분신 쪽으로 끌고 장판으로 밀어요"
		g.text_center_fit(Vector2(X, 330), hint, 352, 18, g.COLORS[el].lightened(0.3))
	elif recipe.size() == 2:
		for i in 2:
			var el: int = recipe[i]
			var tag: String = g.traits.tag(el, "Bolt", en)
			if el == 5: tag = "Pull & push" if en else "밀고 당기기"
			g.text_center_fit(Vector2(X - 80 + i * 160, 330), tag, 143, 18, g.COLORS[el].lightened(0.3))
		g.text_center_fit(Vector2(X, 330), "+", 23, 17, GOLD)
	for side in [-1, 1]:
		g.draw_line(Vector2(X + side * 11, 346), Vector2(X + side * 162, 346), Color("574468"), 1)
	glint(g, Vector2(X, 346), 5, GOLD)
	var elements: Array = g.atelier.recipe_elements(g, id, true)
	var forms: Array = g.atelier.chest_forms(id, v.focus)
	var flex: int = g.atelier.flex_slot(id)
	var labels: Array = ["Bolt", "Orbit", "Field"] if en else g.ATTACK_LABELS
	for j in 4:
		var rect: = slot_box(j)
		var center: = rect.get_center()
		var c: Color = g.COLORS[elements[j]]
		var active: bool = v.phase == v.BROWSE and j == flex
		var pulse: = sin(PI * v.style_pulse / 0.24) if active else 0.0
		if active and g.button_hot(rect): pulse = maxf(pulse, 0.5)
		g.cute_panel(rect, INK.lerp(c, 0.12 + pulse * 0.24), GOLD if active else INK.lerp(c, 0.54), 14, 2 if active else 1)
		g.draw_skill_icon(center, elements[j], g.ATTACK_TYPES[forms[j]], 54 + pulse * 8)
		if active: glint(g, center + Vector2(24, -24), 6 + 3 * pulse, CREAM)
		g.text_center_fit(center + Vector2(0, 52), labels[forms[j]], 82, 17, GOLD if active else LILAC)
	if v.phase == v.BROWSE:
		for side in [-1, 1]:
			var box: = browse_box(side)
			var hover: bool = g.button_hot(box)
			g.cute_panel(box.grow(-4), Color("473968") if hover else INK, GOLD if hover else Color("9884b9"), 16, 2)
			g.button_arrow(box.get_center(), GOLD if hover else CREAM, side < 0)
		var style: String = labels[forms[flex]]
		var hot: bool = g.button_hot(STYLE)
		g.cute_panel(STYLE, Color("473968") if hot else Color("2c2549"), GOLD if hot else Color("645489"), 14, 1)
		g.button_arrow(Vector2(905, 485), LILAC, true)
		g.button_arrow(Vector2(1191, 485), LILAC)
		g.text_center_fit(Vector2(X - (0 if g.touch.enabled else 22), 492), ("%s focus" if en else "%s 중심") % style, 184, 19, CREAM)
		if not g.touch.enabled: key(g, Vector2(1133, 485), "Tab")
		var label: = "Open chest" if en else "상자 열기"
		if v.queued_open: label = "Opening…" if en else "여는 중…"
		action(g, label, false)
	else:
		g.text_center_fit(Vector2(X, 495), "Grow your spells to awaken it" if en else "네 주문을 키우면 궁극기가 깨어나요", 354, 18, GOLD)
		if v.phase == v.WALK: action(g, "Enter tower" if en else "탑으로 입장", true)

static func draw(g, v):
	header(g, v)
	var en: bool = g.options84.english
	if v.preview_index() >= 0: preview(g, v)
	else:
		halo(g, Vector2(X, 199), Color("83bfff"))
		v.gait.draw(g, Vector2(X + 3, 244 + sin(g.anim_time * 2) * 4), 128.0 / 440.0, Color(0.76, 1.6, 2, 0.94), v.gait.IDLE, true, v.gait.SIDE)
		g.text_center_fit(Vector2(X, 329), "Your future self" if en else "미래의 나", 345, 26, CREAM)
		g.text_center_fit(Vector2(X, 383), "“Take one of my spells." if en else "“내 마법 하나를 가져가.", 355, 22, LILAC)
		g.text_center_fit(Vector2(X, 418), "This time, reach the top.”" if en else "이번엔 꼭 정상까지 가.”", 355, 22, LILAC)
		glint(g, Vector2(X, 466), 6, GOLD)
		if g.touch.enabled:
			g.text_center_fit(Vector2(X, 528), "Tap a chest" if en else "상자를 터치하세요", 342, 20, GOLD)
		else:
			arrows(g, Vector2(X - 91, 517))
			g.label_fit(Vector2(X - 40, 524), "Tap to browse" if en else "짧게 눌러 상자 선택", 205, 19, GOLD)
			key(g, Vector2(X - 91, 563), "WASD")
			g.label_fit(Vector2(X - 40, 570), "Walk or hold arrows" if en else "또는 방향키로 걷기", 205, 19, LILAC)
	if v.phase == v.BROWSE and v.has_build(g):
		var hot: bool = g.button_hot(CUSTOM)
		if hot: g.cute_panel(CUSTOM, Color("31284f"), Color.TRANSPARENT, 12, 0)
		g.text_center_fit(Vector2(X - 12, 643), "Use my loadout" if en else "내 편성으로 출발", 208, 17, CREAM if hot else LILAC)
		if not g.touch.enabled: key(g, Vector2(1123, 636), "B")
		else: g.button_arrow(Vector2(1123, 636), GOLD)
