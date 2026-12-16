extends RefCounted

const ENTRY: = Rect2(792, 635, 204, 48)
const CONFIRM: = Rect2(822, 606, 318, 62)
const COST: = 50
var slot: = 0
var choice: = ""

func available(g) -> bool:
	return g.can_change_spell() and not g.general_slots.is_empty()

func open(g):
	slot = 0
	choice = ""
	g.state = "general_change"

func owned_rect(g, i: int) -> Rect2:
	return Rect2(640 - g.general_slots.size() * 102 + i * 204 + 4, 104, 196, 68)

func option_rect(i: int) -> Rect2:
	return Rect2(140 + i % 2 * 508, 226 + floori(i / 2.0) * 72, 492, 62)

func options(g) -> Array:
	return g.GROWTH_UPGRADES.filter( func(c): return g.run_upgrade_level(c.kind) == 0)

func confirm(g):
	if g.state != "general_change" or not available(g) or slot < 0 or slot >= g.general_slots.size() or g.gold < COST: return
	var old: Dictionary = g.general_slots[slot]
	var rank: int = g.run_upgrade_level(old.kind)
	if rank <= 0: return
	for card in options(g):
		if card.kind != choice: continue
		g.apply_general_delta(old.kind, - rank)
		if g.stat_upgrade_levels.has(old.kind): g.stat_upgrade_levels[old.kind] = 0
		g.stat_upgrade_levels[card.kind] = rank
		g.apply_general_delta(card.kind, rank)
		g.general_slots[slot] = card
		g.gold -= COST
		g.evolution_reward.highlights[card.kind] = 0.0
		g.sfx("reward")
		choice = ""
		g.state = "grimoire"
		return

func handle(g, event) -> bool:
	if g.state != "general_change": return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE: g.state = "grimoire"
		elif event.keycode == KEY_ENTER: confirm(g)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = g.make_input_local(event).position
		if g.GRIMOIRE_CLOSE.has_point(p):
			g.state = "grimoire"
		elif CONFIRM.has_point(p):
			confirm(g)
		else:
			for i in g.general_slots.size():
				if owned_rect(g, i).has_point(p):
					slot = i
					choice = ""
			var cards: = options(g)
			for i in cards.size():
				if option_rect(i).has_point(p): choice = cards[i].kind
	return true

func effect(kind: String, n: int) -> String:
	match kind:
		"wind": return "이동 속도 +%d%%" % (3 * n)
		"fortune": return "골드 획득량 +%d%%" % (6 * n)
		"precision": return "치명타 피해 +%d%%" % (8 * n)
		"shell": return "방어력 +%d" % (10 * n)
		"hourglass": return "궁극기 대기 시간 -%d%%" % (2 * n)
		"resonance": return "분신 메아리 피해 +%d%%" % (10 * n)
		"study": return "경험치 +%d%%" % (15 * n)
		"strength": return "공격력 +%d%%" % (12 * n)
		"guard": return "최대 체력 +%d · 방어력 +%d" % [15 * n, 5 * n]
		"magnet": return "획득 범위 +%d" % (45 * n)
	return ""

func badge(g, r: Rect2, card: Dictionary, active: bool):
	g.moon_frame(r, active, r.has_point(g.ui_cursor.position))
	var box: = Rect2(r.position.x + 12, r.get_center().y - 21, 42, 42)
	g.draw_target.draw_texture_rect_region(g.upgrade_atlas(card), box, g.icon_cell(g.upgrade_icon(card)))
	g.label_fit(r.position + Vector2(62, 29 if r.size.x < 200 else 38), card.name, 132 if r.size.x < 200 else 162, 18, Color(card.color))

func draw(g):
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 62, "공용 강화 교체")
	g.cute_button(g.GRIMOIRE_CLOSE, "돌아가기" if g.touch.enabled else "돌아가기 · ESC")
	g.label_fit(Vector2(140, 58), "%d G" % g.gold, 190, 22, g.MOON_GOLD)
	for i in g.general_slots.size():
		var card: Dictionary = g.general_slots[i]
		var r: = owned_rect(g, i)
		badge(g, r, card, i == slot)
		g.label_fit(r.position + Vector2(62, 52), "Lv.%d" % g.run_upgrade_level(card.kind), 105, 16, g.MOON_TEXT)
	var old: Dictionary = g.general_slots[slot]
	var rank: int = g.run_upgrade_level(old.kind)
	g.centered(209, "새 강화도 Lv.%d부터 시작해요" % rank, 19, g.MOON_BLUE)
	var cards: = options(g)
	var preview: = "교체할 강화를 골라 주세요"
	for i in cards.size():
		var card: Dictionary = cards[i]
		var r: = option_rect(i)
		badge(g, r, card, card.kind == choice)
		g.label_fit(r.position + Vector2(224, 38), effect(card.kind, rank), 250, 17, g.MOON_TEXT)
		if card.kind == choice: preview = "%s   →   %s   Lv.%d" % [old.name, card.name, rank]
	g.label_fit(Vector2(145, 631), preview, 650, 22, g.MOON_TEXT)
	var removed: = "사라지는 효과   " + effect(old.kind, rank)
	if old.kind == "guard" and g.hp > g.max_hp - 15 * rank:
		removed = "체력 %d → %d   ·   방어력 -%d" % [g.hp, g.max_hp - 15 * rank, 5 * rank]
	elif old.kind == "threat":
		removed = "적 체력과 받는 피해가 줄고 경험치 보너스 %d%%가 사라져요" % (35 * rank)
	elif old.kind == "horde":
		removed = "다음 웨이브부터 적이 줄고 경험치 보너스 %d%%가 사라져요" % (20 * rank)
	g.label_fit(Vector2(145, 661), removed, 650, 17, g.MOON_GOLD)
	var ready: bool = choice != "" and g.gold >= COST
	g.cute_button(CONFIRM, "교체하기   %d G" % COST if g.gold >= COST else "%d G 부족" % (COST - g.gold), ready, ready)
