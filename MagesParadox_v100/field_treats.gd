extends RefCounted

const KINDS: = ["Berry", "Purse", "Frostcap", "Dice"]
const TINT: = ["ff92ab", "ffdb78", "8beaff", "ceb1ff"]
const NAMES: = ["하트 열매", "금화 주머니", "서리 버섯", "행운 주사위"]
const REACH: = 39.0
const FROST: = 205.0
var items: Array[Dictionary] = []
var notes: Array[Dictionary] = []

func place(g):
	items.clear()
	notes.clear()
	if not g.endless_mode or g.replay_id >= 0: return
	var reserved: Array = [g.ULT_SHRINE_POSITION, g.gimmick_position83()]
	reserved.append_array(g.SERVICE_POINTS)

	var sector: = floori((g.tower_floor() - 1) / 3.0)
	for kind in 4:
		for attempt in 96:
			var angle: = 0.55 + (kind + sector) * PI / 2 + attempt * 2.4
			var distance: = 300 + ((attempt * 71 + sector * 13 + kind * 37) % 240)
			var p: Vector2 = (g.player + Vector2.from_angle(angle) * Vector2(1, 0.77) * distance).round()
			if not g.on_floor(p, 26): continue
			var free: = true
			for other in reserved:
				if p.distance_to(other) < 157:
					free = false
					break
			if free:
				items.append({"p": p, "kind": kind})
				reserved.append(p)
				break

func effect(g, item: Dictionary) -> String:
	match item.kind:
		0:
			var before: float = g.hp
			g.heal(12)
			if g.hp > before: return "체력 +%s" % str(snappedf(g.hp - before, 0.1))
			g.shield_hp += 6
			return "보호막 +6"
		1:
			var amount: int = g.gain_gold(8)
			g.pop.credit(g, item.p, amount)
			return "+%d G" % amount
		2:
			var count: = 0
			for enemy in g.enemies:
				if not freezable(enemy, item.p): continue
				enemy.freeze = maxf(2.5, enemy.get("freeze", 0.0))
				count += 1
			if not count: return ""
			g.add_spell_visual(item.p, 1, "field", FROST, 0.52, Vector2.RIGHT, 5)
			return "빙결 ×%d" % count
		3: return g.give_free_roll()
	return ""

func collect(g, a: Vector2, b: Vector2):
	if g.seal_locked or g.room_clear or g.state != "play": return
	for i in range(items.size() - 1, -1, -1):
		var item: = items[i]
		var near: = a if a.is_equal_approx(b) else Geometry2D.get_closest_point_to_segment(item.p, a, b)
		if near.distance_squared_to(item.p) > REACH * REACH: continue
		var result: = effect(g, item)
		if result.is_empty(): continue
		if g.destination == item.p: g.destination = Vector2.INF
		items.remove_at(i)
		notes.append({"p": item.p, "text": result, "life": 0.86, "kind": item.kind})
		g.spawn_motes81(item.p, Color(TINT[item.kind]), 9, false)
		if item.kind != 1: g.sfx("reward", 1.1)

func tick(g, dt: float):
	for i in range(notes.size() - 1, -1, -1):
		notes[i].life -= dt
		if notes[i].life <= 0: notes.remove_at(i)
	collect(g, g.player, g.player)

func draw(g):
	var d = g.draw_target
	var nearest: Dictionary = {}
	var range_left: = 200.0 if g.touch.enabled else 125.0
	var side: = 108 if g.touch.enabled else 80

	var tips: bool = g.options84.hints and not g.seal_locked and not g.at_portal() and not (g.swap_path.recent_time > 0 and g.swap_path.recent > 0)
	if tips:
		for item in items:
			var dist: float = g.player.distance_to(item.p)
			if dist < range_left:
				range_left = dist
				nearest = item
	for item in items:
		var p: Vector2 = item.p
		var k: int = item.kind
		var tint: = Color(TINT[k])
		var near: bool = item == nearest
		var bob: = roundf(sin(g.anim_time * 3 + p.x * 0.13) * 2)
		d.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(21, 5), Vector2(42, 12)), false, Color(0, 0, 0, 0.7))
		if g.options84.glow and not g.seal_locked:
			d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(43, 61), Vector2(86, 86)), false, Color(tint, 0.65 if near else 0.28))
		d.draw_texture_rect(g.props.texture(KINDS[k]), Rect2(p + Vector2( - side / 2, - side + 3 + bob), Vector2.ONE * side), false, Color(1, 1, 1, 0.35 if g.seal_locked else 1))
		if near:
			var hint: = forecast(g, item)
			g.props.label(g, p, hint, tint, true, -88 if g.touch.enabled else -58)
			g.transform83(Vector2.ZERO)
		elif g.touch.enabled and tips and g.player.distance_squared_to(p) < 135 * 135:
			g.props.label(g, p, NAMES[k], tint, false, -88)
			g.transform83(Vector2.ZERO)
	if g.seal_locked: return
	for note in notes:
		var pos: Vector2 = note.p - Vector2(0, 86 - 35 * note.life)
		g.props.label(g, pos, note.text, Color(TINT[note.kind]), true, 0)
		g.transform83(Vector2.ZERO)

func freezable(enemy: Dictionary, p: Vector2) -> bool:
	return not enemy.boss and enemy.hp > 0 and enemy.p.distance_squared_to(p) <= FROST * FROST

func forecast(g, item: Dictionary) -> String:
	var en: bool = g.options84.english
	match item.kind:
		0:
			if g.no_heal or g.hp >= g.max_hp: return "Heart berry · Shield +6" if en else "하트 열매 · 보호막 +6"
			return ("Heart berry · HP +%s" if en else "하트 열매 · 체력 +%s") % g.combat_notes.number(minf(12, g.max_hp - g.hp))
		1: return ("Coin pouch · +%d G" if en else "금화 주머니 · +%d G") % floori(g.gold_fraction + g.gold_reward(8))
		2:
			var count: = 0
			for foe in g.enemies:
				if freezable(foe, item.p): count += 1
			if not count: return "Frostcap · No targets" if en else "서리 버섯 · 범위 내 적 없음"
			return ("Freeze ×%d · 2.5s" if en else "빙결 ×%d · 2.5초") % count
		3: return g.free_roll_label() if g.rolls_full() else ("Rerolls · %d → %d" if en else "새로고침 · %d → %d") % [g.rerolls, g.rerolls + 1]
	return ""

func mark(g, p: Vector2) -> bool:
	for item in items:
		if g.map_point(item.p, g.FIELD_MAP).distance_to(p) < 26:
			g.choose_destination(item.p, NAMES[item.kind])
			return true
	return false

func draw_map(g):
	var hover: Dictionary = {}
	for item in items:
		var pin: Vector2 = g.map_point(item.p, g.FIELD_MAP)
		var tint: = Color(TINT[item.kind])
		var focus: bool = pin.distance_to(g.ui_cursor.position) < 26
		if focus: hover = item
		g.draw_circle(pin, 19, Color("15142c", 0.95))
		g.draw_arc(pin, 19, 0, TAU, 24, tint, 3 if focus or item.p == g.destination else 1)
		g.props.symbol(g, KINDS[item.kind], Rect2(pin - Vector2.ONE * 18, Vector2.ONE * 36))
	if not hover.is_empty():
		var pos: Vector2 = (g.map_point(hover.p, g.FIELD_MAP) - Vector2(0, 43)).clamp(Vector2(226, 141), Vector2(714, 590))
		g.cute_panel(Rect2(pos - Vector2(144, 16), Vector2(288, 32)), Color("181930"), Color(TINT[hover.kind]), 14, 1)
		g.text_center_fit(pos + Vector2(0, 6), forecast(g, hover), 274, 17, Color.WHITE)

func box(kind: int) -> Rect2:
	return Rect2(80 + kind * 197, 634, 189, 49)

func mark_bar(g, p: Vector2) -> bool:
	for item in items:
		if box(item.kind).has_point(p):
			g.choose_destination(item.p, NAMES[item.kind])
			return true
	return false

func bar(g):
	for item in items:
		var rect: = box(item.kind)
		var focus: bool = rect.has_point(g.ui_cursor.position) or item.p == g.destination
		var ink: = Color(TINT[item.kind])
		g.cute_panel(rect, Color("373253" if focus else "1b1933"), ink if focus else Color(ink, 0.5), 13, 2 if focus else 1)
		g.props.symbol(g, KINDS[item.kind], Rect2(rect.position + Vector2(4, 5), Vector2.ONE * 39))
		var lines: = forecast(g, item).split(" · ")
		g.label_fit(rect.position + Vector2(49, 20), lines[0], 134, 16, ink)
		g.label_fit(rect.position + Vector2(49, 40), lines[1], 133, 15, Color("fff1d4"))
