extends RefCounted



const FIRST: = 10
const NAMES: = ["살구 꽃잎", "물방울", "반딧불", "초승달", "서리 결정", "고양이 발자국", "리본 매듭", "혜성 꼬리", "거울 조각", "오로라",
	"달토끼", "거울냥", "꼬마 유령", "단풍여우", "빙하 펭귄", "새싹 젤리", "책방 부엉이", "별빛 아기용"]
const EN: = ["Petals", "Raindrops", "Fireflies", "Crescents", "Frost", "Paw prints", "Ribbons", "Comets", "Mirrors", "Aurora",
	"Moon bunny", "Mirror kitten", "Little ghost", "Maple fox", "Ice penguin", "Sprout jelly", "Book owl", "Star drake"]
const COLORS: = ["ffa8be", "91dfff", "faf69a", "d7acff", "abdfff", "ffb690", "ffacca", "aceadb", "d9befa", "b8fff0",
	"ffe6b5", "c0b4ff", "91f3e5", "ffb36f", "99d8ff", "aaf7b6", "ffd589", "8be4fa"]
const NEED: = [1, 3, 6, 10, 15, 21, 28, 36, 50, 70, 10, 3, 1, 3, 3, 3, 6, 3]

const PINCER: = -2
const CATEGORY: = [-1, PINCER, 7, 3, 2, 5, 0, 9]
const GOAL: = ["도전 달성", "보스 협공", "등반 도전", "봉인 해제", "궁극기 발동", "원소 사냥", "주문 도전", "지역 수호자"]
const GOAL_EN: = ["Goals", "Twin strikes", "Climb goals", "Seals", "Ultimates", "Element hunts", "Spells", "Guardians"]
const GOLD: = Color("ffdf9e")
const MINT: = Color("9ceadf")
const FADED: = Color("c6bedf")
const SKY: = Rect2(49, 188, 361, 251)
var combat := preload("res://pal_combat.gd").new()
var pals: = preload("res://journal_pals.gd").new()
var demo: = preload("res://pincer_preview.gd").new()
var garden: = preload("res://pal_garden.gd").new()
var cheer_at: = -10.0
var friends: = true
var focus: = FIRST
var sources: = []
var counts: = []
var last_size: = -1
var fresh: = 0

func setup(book):

	var basics: Array = book.pages[7]
	sources = [basics + book.goals.keys().filter( func(k): return k not in basics)]
	for page in CATEGORY.slice(1):
		if page == PINCER: sources.append([])
		elif page == book.FIELD_PAGE:
			sources.append(book.goals.keys().filter( func(k): return k.begins_with("guardian")))
		else: sources.append(book.pages[page])
	last_size = -1

func refresh(g):
	var earned: Dictionary = g.meta.climb_stamps
	if earned.size() == last_size: return
	last_size = earned.size()
	counts = [last_size + int(g.meta.retired_stamps)]
	for i in range(1, sources.size()):
		var total: = 0
		for key in sources[i]:
			if earned.has(key): total += 1
		counts.append(total)

func progress(g, id: int) -> int:
	if id == FIRST + 1: return int(g.meta.twin_strikes)
	refresh(g)
	return counts[maxi(0, id - FIRST)]

func unlocked(g, id: int) -> bool:
	return id >= 0 and id < NEED.size() and progress(g, id) >= NEED[id]

func crown_target(id: int) -> int:
	if id == FIRST + 1: return 15
	return 70 if id == FIRST else sources[id - FIRST].size()

func crowned(g, id: int) -> bool:
	return id >= FIRST and progress(g, id) >= crown_target(id)

func name_for(g, id: int) -> String:
	return EN[id] if g.options84.english else NAMES[id]

func equipped(g, id: int) -> bool:
	return int(g.meta.climb_pal if id >= FIRST else g.meta.climb_trail) == id

func normalize(g):
	var old: = int(g.meta.climb_trail)
	if old in [FIRST, FIRST + 1]:
		g.meta.climb_pal = old
	if old < 0 or old >= FIRST: g.meta.climb_trail = -1
	if int(g.meta.climb_pal) < FIRST or int(g.meta.climb_pal) >= NAMES.size(): g.meta.climb_pal = -1
	last_size = -1

func badges(g) -> int:
	var bits: = 0
	for id in range(FIRST, NAMES.size()):
		if unlocked(g, id): bits |= 1 << (id - FIRST)
		if crowned(g, id): bits |= 1 << id
	return bits

func pending(g) -> int:
	return badges(g) & ~ int(g.meta.seen_pals)

func open(g, book, preview: = -1):
	garden.active = false
	demo.start = -1
	book.suggested = ""
	book.page = book.REWARDS_PAGE
	book.challenge = 0
	book.receipt = ""
	friends = true
	fresh = pending(g)
	if fresh:
		g.meta.seen_pals = int(g.meta.seen_pals) | fresh
		g.save_meta()
	focus = preview
	if focus >= FIRST: return
	for id in range(FIRST, NAMES.size()):
		if is_new(id):
			focus = id
			return
	focus = int(g.meta.climb_pal) if int(g.meta.climb_pal) >= FIRST else FIRST

func is_new(id: int) -> bool:
	return id >= FIRST and (fresh & ((1 << (id - FIRST)) | (1 << id))) != 0

func toggle_box(i: int) -> Rect2:
	return Rect2(443 + i * 214, 170, 200, 48)

func columns() -> int:
	return 4 if friends else 5

func visible() -> int:
	return NAMES.size() - FIRST if friends else FIRST

func first_index() -> int:
	return FIRST if friends else 0

func card(id: int) -> Rect2:
	var i: = id - first_index()
	var gap: = 812.0 / columns()
	return Rect2(443 + gap * (i % columns()), 237 + 187 * (i / columns()), gap - 12, 174)

func key_box(i: int) -> Rect2:
	return card(i + first_index())

func keyboard_focus(rect: Rect2):
	for i in visible():
		if rect == key_box(i):
			if focus != first_index() + i: demo.start = -1
			focus = first_index() + i
			return

func choose(g, id: int):
	demo.start = -1
	focus = id
	if not unlocked(g, id): return
	var next: = -1 if equipped(g, id) else id
	if id >= FIRST:
		g.meta.climb_pal = next
		if next >= 0: celebrate(g)
	else: g.meta.climb_trail = next
	g.save_meta()
	g.sfx("tap")

func handle(g, p: Vector2):
	if TRACK.has_point(p):
		choose(g, focus)
		return
	for i in 2:
		if toggle_box(i).has_point(p):
			demo.start = -1
			friends = i == 0
			focus = int(g.meta.climb_pal if friends else g.meta.climb_trail)
			if focus < 0: focus = first_index()
			return
	for i in visible():
		if key_box(i).has_point(p):
			choose(g, first_index() + i)
			return

func companion(g, p: Vector2, scale: float, opening: float = -1.0):
	var id: = int(g.meta.climb_pal)
	if id < FIRST or not unlocked(g, id): return
	g.draw_texture_rect(g.SOFT81, Rect2(p + Vector2(-9, 5) * scale, Vector2(18, 4) * scale), false, Color("100e25b0"))
	pals.body(g, g, p, id - FIRST, crowned(g, id), scale, opening)
	if opening >= 0 and g.options84.particles > 0:
		pals.heart(g, g, p + Vector2(24, -30), g.anim_time - opening, 2.1)

func celebrate(g):
	cheer_at = g.anim_time

const GIFT: = Rect2(183, 561, 235, 99)


func result(g):
	var id: = newest(g)
	if id < 0: return
	var face: Rect2 = g.button_face(GIFT, false, g.button_hot(GIFT))
	var at: = face.get_center()
	var crown: = crowned(g, id)
	pals.body(g, g, at + Vector2(-75, 6), id - FIRST, crown, 3.5)
	var caption: = "New friend" if g.options84.english else "새 친구"
	if crown: caption = "New crown" if g.options84.english else "왕관 획득"
	if not g.touch.enabled: caption += "  ·  P"
	g.text_center_fit(at + Vector2(32, -8), caption, 140, 16, GOLD)
	g.text_center_fit(at + Vector2(32, 21), name_for(g, id), 140, 21, g.MOON_TEXT)
	g.MoonUI.glint(g, face.position + Vector2(18, 17), 5, GOLD)

func newest(g) -> int:
	var bits: = pending(g)
	if bits:
		for id in range(FIRST, NAMES.size()):
			if bits & ((1 << (id - FIRST)) | (1 << id)): return id
	return -1

func progress_line(g, id: int) -> String:
	var i: = maxi(id - FIRST, 0)
	var title: String = GOAL_EN[i] if g.options84.english else GOAL[i]
	var next: int = crown_target(id) if id >= FIRST and unlocked(g, id) else NEED[id]
	return "%s   %d / %d" % [title, mini(progress(g, id), next), next]

func scene(g, book, id: int):
	var center: = SKY.get_center()
	var tone: = Color(COLORS[id])
	g.draw_texture_rect_region(g.TITLE_SCENE_ART, SKY, Rect2(1040, 367, 626, 435), Color("e1ddff"))
	g.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2(123, 123), Vector2(246, 246)), false, Color(tone, 0.6))
	for i in 17:
		var pt: = SKY.position + Vector2(15 + (i * 89) % 329, 17 + (i * 37) % 146 + sin(g.anim_time * 1.8 + i) * 6)
		if absf(pt.x - center.x) > 87 or pt.y < 222:
			g.MoonUI.glint(g, pt, 2 + i % 4, Color(tone, 0.72 + 0.27 * sin(g.anim_time * 2 + i * 1.7)))
	if demo.start >= 0 and id == book.CAT:
		demo.draw(g, SKY)
		g.cute_panel(SKY.grow(1), Color.TRANSPARENT, Color(tone, 0.72), 3, 2)
		return
	var base: = Vector2(229, 399)
	for j in 5:
		var side: = Vector2(115 - j * 9, 10 - j * 0.65)
		g.draw_colored_polygon(PackedVector2Array([base - Vector2(side.x, 0), base - Vector2(0, side.y * 2), base + Vector2(side.x, 0), base + Vector2(0, side.y * 2)]), [Color("181333"), Color("736192"), Color("322552"), tone, Color("45376a")][j])
		base.y -= 3
	for sign_x in [-1, 1]:
		for i in 4:
			var p: = base + Vector2(sign_x * (70 + i * 9), -7 - (i % 2) * 5)
			g.draw_rect(Rect2(p, Vector2(3, 10)), Color("6eb79a"))
			g.MoonUI.glint(g, p, 4, tone if i % 2 else GOLD)
	g.draw_texture_rect(g.SOFT81, Rect2(base - Vector2(64, 10), Vector2(128, 24)), false, Color("120f36cc"))
	if id >= FIRST:
		pals.body(g, g, base - Vector2(0, 68), id - FIRST, crowned(g, id), 8, g.anim_time - cheer_at if equipped(g, id) else -1.0)
		if equipped(g, id): pals.heart(g, g, base + Vector2(94, -120), cheer_at, 3.5)
	else:
		var phase: = fposmod(g.anim_time * 0.48, 1.0)
		var from: = center + Vector2(-135, 45)
		var to: = center + Vector2(135, 45)
		for i in 14:
			var u: float = i / 14.0 + phase / 14
			var point: = from.lerp(to, u) - Vector2(0, 75 * sin(PI * u))
			book.ornament(g, point, id, 6 + i % 3, 0.6 + 0.4 * sin(PI * u))
		var friend: = int(g.meta.climb_pal)
		if friend >= FIRST and unlocked(g, friend):
			var travel: = smoothstep(0, 1, phase if phase < 0.5 else 1 - phase) * 2
			var point: = from.lerp(to, travel) - Vector2(0, 75 * sin(PI * travel))
			pals.body(g, g, point, friend - FIRST, crowned(g, friend), 3.2)
	g.cute_panel(SKY.grow(1), Color.TRANSPARENT, Color(tone, 0.72), 3, 2)

const TRACK: = Rect2(72, 583, 315, 56)

func has_target(g) -> bool:
	return not crowned(g, focus) and (friends or not unlocked(g, focus))


func next_goal(g, book, id: int) -> String:
	if crowned(g, id) or (id < FIRST and unlocked(g, id)): return ""
	var best: = -1.0
	var pick: = ""
	for key in sources[maxi(id - FIRST, 0)]:
		if g.meta.climb_stamps.has(key): continue
		if g.meta.climb_pin == key: return key
		var fraction: float = float(g.meta.mission_bests.get(key, 0)) / book.goals[key].target
		if fraction > best:
			best = fraction
			pick = key
	return pick

func can_visit(g) -> bool:
	return friends and badges(g) != 0

func draw(g, book):
	var en: bool = g.options84.english
	var owned: = 0
	for id in range(FIRST, NAMES.size()):
		if unlocked(g, id): owned += 1
	var trails: = 0
	for i in FIRST:
		if unlocked(g, i): trails += 1
	for i in 2:
		var title: String = (["Friends", "Trails"] if en else ["동행 친구", "교대 흔적"])[i]
		g.sanctuary.chip(g, toggle_box(i), title + "    %d / %d" % ([owned, NAMES.size() - FIRST] if i == 0 else [trails, FIRST]), friends == (i == 0))
	var eq: = int(g.meta.climb_trail if friends else g.meta.climb_pal)
	if can_visit(g):
		var label: = "Moon Garden" if en else "달빛 정원"
		garden.button(g, garden.ENTRY, label if g.touch.enabled else label + "   G")
	elif eq >= 0 and unlocked(g, eq):
		var other: = ("Trail" if friends else "Friend") if en else ("흔적" if friends else "친구")
		g.text_center_fit(Vector2(1087, 200), other + "   ·   " + name_for(g, eq), 300, 17, FADED)
	for i in visible():
		draw_card(g, book, first_index() + i)
	if focus < first_index() or focus >= first_index() + visible(): focus = first_index()
	var owned_focus: = unlocked(g, focus)
	var complete: = not has_target(g)
	var tone: = Color(COLORS[focus])
	g.cute_panel(Rect2(32, 170, 395, 491), Color("191932fa"), Color("6b6894"), 22, 2)
	scene(g, book, focus)
	g.text_center_fit(Vector2(230, 481), name_for(g, focus), 337, 28, g.MOON_TEXT)
	if complete:
		var line: = ("Golden crown" if en else "왕관 획득") if friends else ("Unlocked" if en else "획득 완료")
		g.text_center_fit(Vector2(230, 535), line, 320, 20, GOLD)
		var title: = ("Unequip" if en else "장착 해제") if equipped(g, focus) else ("Equip" if en else "장착")
		var face: Rect2 = g.button_face(TRACK, false, g.button_hot(TRACK))
		g.text_center_fit(face.get_center() + Vector2(0, 7), title, 285, 19, g.MOON_TEXT)
	else:
		var line: = progress_line(g, focus)
		if owned_focus: line = ("Crown   ·   " if en else "왕관   ·   ") + line
		g.text_center_fit(Vector2(230, 524), line, 352, 19, GOLD if owned_focus else g.MOON_TEXT)
		var limit: = crown_target(focus) if owned_focus else int(NEED[focus])
		g.sanctuary.meter(g, Rect2(76, 544, 307, 9), float(progress(g, focus)) / limit, tone)
		var face: Rect2 = g.button_face(TRACK, false, g.button_hot(TRACK))
		var action: = "Find next goal" if en else "다음 목표 보기"
		if focus == book.CAT:
			action = "Watch twin strike" if en else "협공 시범 보기"
			if demo.start >= 0: action = "Back to kitten" if en else "거울냥 보기"
		g.text_center_fit(face.get_center() + Vector2(0, 7), action, 285, 19, g.MOON_TEXT)
	var hint: = "Equip a friend and a trail together." if en else "친구 한 마리와 교대 흔적 하나를 함께 쓸 수 있어요."
	if friends:
		var preview := focus
		if not g.keyboard.active:
			for id in range(FIRST,NAMES.size()):
				if g.button_hot(card(id)): preview=id
		var trait_data: Array = combat.TRAITS[preview-FIRST]
		var summary := ("Every 3 hits · " if en else "3회 명중마다 · ")+str(trait_data[2+int(en)])
		g.text_center_fit(Vector2(842,628),summary,790,19,Color(COLORS[preview]))
		hint = "Every 1.5s · 40% of first spell · Pauses during seals" if en else "기본 공격 1.5초마다 첫 주문 위력의 40% · 봉인 중에는 공격 중지"
	g.text_center_fit(Vector2(842, 658 if friends else 644), hint, 775, 18, FADED)

func draw_card(g, book, id: int):
	var r: = card(id)
	var c: = r.get_center()
	var active: = equipped(g, id)
	var owned: = unlocked(g, id)
	var tone: = Color(COLORS[id])
	var ink: = Color("171629")
	var stroke: = GOLD if active else tone if focus == id else Color("514e78")
	var fill: = Color("23223e").lerp(tone, 0.17 if active else 0.085 if owned else 0)
	g.cute_panel(r, fill, stroke, 19, 3 if active else 2 if focus == id else 1)
	var mid: = c - Vector2(0, 40 if friends else 30)
	g.draw_texture_rect(g.GLOW_ART, Rect2(mid - Vector2(52, 52), Vector2(104, 104)), false, Color(tone, 0.52 if owned else 0.24))
	if id >= FIRST:
		var crown: = crowned(g, id)
		pals.body(g, g, mid, id - FIRST, crown, 3.0 if crown else 3.5, g.anim_time - cheer_at if active else -1.0)
	else:
		book.paint_trail(g, id, mid + Vector2(-56, 14), mid + Vector2(56, -3), fposmod(g.anim_time * 0.84, 1))
	if friends:
		g.text_center_fit(c+Vector2(0,34),combat.TRAITS[id-FIRST][int(g.options84.english)],r.size.x-12,16,tone)
	g.text_center_fit(c + Vector2(0, 12 if friends else 27), name_for(g, id), r.size.x - 14, 20, g.MOON_TEXT if owned else FADED)
	if owned:
		var action: = ("Equipped" if active else "Equip") if g.options84.english else ("장착 중" if active else "장착")
		g.cute_panel(Rect2(c + Vector2(-53, 40), Vector2(106, 32)), GOLD if active else Color("383858"), Color.TRANSPARENT, 14, 0)
		g.text_center_fit(c + Vector2(0, 62), action, 103, 16, ink if active else MINT)
	else:
		g.text_center_fit(c + Vector2(0, 56), progress_line(g, id), r.size.x - 12, 15, FADED)
		var width: = r.size.x - 42
		g.sanctuary.meter(g, Rect2(c + Vector2( - width / 2, 67), Vector2(width, 5)), float(progress(g, id)) / NEED[id], tone)
	if is_new(id):
		g.MoonUI.glint(g, r.position + Vector2(19, 20), 6, GOLD)
	if g.button_hot(r): g.draw_hover_rim(r, 19)


func featured(book) -> int:
	if not book.suggested.is_empty(): return focus
	return FIRST + maxi(CATEGORY.find(book.page), 0)

func has_footer(book) -> bool:
	return book.page in [3, 4, 5, 6, 7] and featured(book) >= FIRST

func reward_box(page: int) -> Rect2:
	return Rect2(319, 537 if page == 7 else 477, 642, 91)

func mission_footer(g, book):
	var id: = featured(book)
	var line: = name_for(g, id)
	var complete: = crowned(g, id)
	if id >= FIRST and unlocked(g, id): line += (" crown" if g.options84.english else " 왕관")
	if has_footer(book) and id >= FIRST:
		var r: = reward_box(book.page)
		var p: = r.get_center()
		g.cute_panel(r, Color("24203e"), Color("766899"), 20, 1)
		pals.body(g, g, p - Vector2(260, 0), id - FIRST, complete, 3)
		g.label_fit(p - Vector2(202, 5), line, 344, 21, GOLD)
		g.label_fit(p + Vector2(-202, 22), progress_line(g, id), 344, 17, FADED)
		var action: = Rect2(p + Vector2(116, -24), Vector2(181, 48))
		g.sanctuary.chip(g, action, "View reward" if g.options84.english else "보상 보기", false)
		if g.button_hot(r): g.draw_hover_rim(r, 20)
	elif not book.suggested.is_empty() or (book.page in CATEGORY and not complete):
		g.centered(627, line + "    ·    " + progress_line(g, id), 18, g.MOON_GOLD)
