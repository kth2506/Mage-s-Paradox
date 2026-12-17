extends RefCounted

const STEP_REDUCTION := 0.09
const KEYS: = ["link", "power", "speed", "step", "width", "burst", "copy", "wake", "share", "spawn"]
const NAMES: = ["영혼 연결", "분신 마력", "신속한 분신", "공간 도약", "차원 절단", "마력 폭주", "주문 복제", "잔상 폭발", "마력 공유", "분신 증식"]
const EN: = ["Soul Thread", "Clone Power", "Quick Cast", "Blink", "Rift Slash", "Twin Nova", "Spell Copy", "Aftershock", "Mana Share", "Little Echo"]
const ICONS: = ["chain", "power", "haste", "bolt", "pierce", "blast", "shots", "field", "study", "mastery"]
const TINT: = Color("88ebf9")
var ranks: = {}
var thread_clock: = 0.0
var duplicate_delay: = 0.0
var duplicate_slot: = -1
var swaps: = 0
var little_left: = 0.0
var little_clock: = 0.0

func reset():
	ranks.clear()
	swaps = 0
	clear_room()

func clear_room():
	thread_clock = 0
	duplicate_slot = -1
	little_left = 0
	little_clock = 0

func rank(key: String) -> int:
	return ranks.get(key, 0)

func total() -> int:
	var n: = 0
	for value in ranks.values(): n += value
	return n

func desc(key: String, n: int, en: bool) -> String:
	match key:
		"link": return ("Thread hits every 0.4s\n%d%% spell damage" if en else "연결선에 닿은 적에게\n0.4초마다 주문 피해 %d%%") % (20 + 10 * n)
		"power": return ("Clone damage +%d%%" if en else "분신 주문 피해 +%d%%") % (10 * n)
		"speed": return ("Clone cast speed +%d%%" if en else "분신 시전 속도 +%d%%") % (10 * n)
		"step": return ("Swap cooldown −%.2fs" if en else "교대 대기 시간 −%.2f초") % (STEP_REDUCTION * n)
		"width": return ("Swap path width +%d" if en else "교대 공격 폭 +%d") % (12 * n)
		"burst": return ("Twin burst radius +%d%%" if en else "쌍성 폭발 반경 +%d%%") % (10 * n)
		"copy": return ("Main clone repeats a spell\n%d%% chance" if en else "분신이 %d%% 확률로\n주문을 한 번 더 시전") % (8 * n)
		"wake": return ("Blast where you left\n%d%% spell damage" if en else "교대 전 자리에 폭발\n주문 피해 %d%%") % (45 + 15 * n)
		"share": return ("Clone kill reduces ultimate\ncooldown by %.2fs" if en else "분신이 처치하면 궁극기\n대기 시간 −%.2f초") % (0.06 * n)
		_: return ("Every 3 swaps summon\na helper for %ds" if en else "교대 3번마다 꼬마 분신이\n%d초 동안 함께 공격") % (2 + n)

func icon(g, key: String) -> int:
	return g.UPGRADE_ICON_KEYS.find(ICONS[KEYS.find(key)])

func credit(g):
	g.ult_cooldown = maxf(0, g.ult_cooldown - 0.06 * rank("share"))

func strike(g, e: Dictionary, damage: float):
	var before: float = e.hp
	g.damage_with_leech(e, damage, 0)
	g.double_damage += before - maxf(0, e.hp)
	if before > 0 and e.hp <= 0: credit(g)
	e.flash = 0.12
	e.last_element = g.echo_spell().element

func swapped(g, origin: Vector2):
	if rank("spawn") > 0:
		swaps += 1
		if swaps >= 3:
			swaps = 0
			little_left = 2 + rank("spawn")
			little_clock = 0
	if rank("wake") > 0:
		var power: float = g.spell_damage(g.echo_spell()) * (0.45 + 0.15 * rank("wake"))
		g.add_player_visual(origin, g.echo_spell().element, "field", 110, 0.44)
		for e in g.enemies:
			if e.hp > 0 and not (e.boss and g.seal_locked) and origin.distance_squared_to(e.p) <= 12100: strike(g, e, power)

func little_pos(g) -> Vector2:
	return g.double_position + Vector2(39, -16 + sin(g.anim_time * 4) * 3)

func tick(g, dt: float):
	if not g.double_active or g.room_clear: return
	if duplicate_slot >= 0:
		duplicate_delay -= dt
		if duplicate_delay <= 0:
			if duplicate_slot < g.spells.size():
				g.clone_growth.fire(g, g.double_position, 0.4 if g.clone_growth.ranks.has(g.clone_growth.TWIN) else 0.55, g.spells[duplicate_slot])
			duplicate_slot = -1
	if little_left > 0:
		little_left = maxf(0, little_left - dt)
		little_clock -= dt
		if little_clock <= 0 and little_left > 0:
			g.clone_growth.fire(g, little_pos(g), 0.4)
			little_clock = 1.1 / (1 + 0.1 * rank("speed"))
	if not ranks.has("link"): return
	thread_clock -= dt
	if thread_clock > 0: return
	thread_clock = 0.4
	for edge in paths(g): hit_line(g, edge[0], edge[1])

func paths(g) -> Array:
	var edges: = [[g.player, g.double_position]]
	if g.clone_growth.ranks.has(g.clone_growth.TWIN):
		var twin: Vector2 = g.clone_growth.twin_pos(g)
		edges.append([g.player, twin])
		edges.append([twin, g.double_position])
	return edges

func hit_line(g, a: Vector2, b: Vector2):
	if a.distance_squared_to(b) < 64: return
	var damage: float = g.spell_damage(g.echo_spell()) * (0.2 + 0.1 * rank("link"))
	var sparks: = 0
	for e in g.enemies:
		if e.hp <= 0 or (e.boss and g.seal_locked): continue
		var closest: = Geometry2D.get_closest_point_to_segment(e.p, a, b)
		if closest.distance_squared_to(e.p) > pow(e.r + 8, 2): continue
		strike(g, e, damage)
		if sparks < 5:
			g.add_player_visual(closest, 1, "impact", 24, 0.18)
			sparks += 1

func draw_links(g):
	if not g.double_active: return
	var d = g.draw_target
	if ranks.has("link"):
		for edge in paths(g):
			var a: Vector2 = edge[0] - Vector2(0, 9)
			var b: Vector2 = edge[1] - Vector2(0, 9)
			d.draw_line(a, b, Color("69eeff55"), 12)
			d.draw_line(a, b, TINT, 2)
			if g.options84.skill_fx:
				for k in 5:
					g.twin.star(d, a.lerp(b, fposmod(g.anim_time * 0.48 + k * 0.2, 1)), 4, TINT)

func draw(g):
	if ranks.is_empty() and g.clone_growth.ranks.is_empty(): return
	var d = g.draw_target
	var tier: int = g.clone_growth.ranks.size() * 3 + g.clone_growth.overflow
	if little_left > 0:
		g.upright98(little_pos(g), 0, Vector2.ONE * 0.61)
		g.draw_moon_mage(2, 0, Color("97ffe8"), g.clone_growth.attire.fabric(g, g.clone_growth.attire.current(g.clone_growth)))
	var side: float = -1 if g.double_faces_left else 1
	g.upright98(g.double_position, 0, Vector2(side, 1))
	if tier >= 9:
		var count: = mini(8, 1 + tier / 3)
		for k in count:
			var angle: float = g.anim_time * 2 + TAU * k / count
			g.twin.star(d, Vector2(cos(angle) * 31, -24 + sin(angle) * 21), 5, g.MOON_GOLD)
	if tier >= 5:
		for k in 4:
			d.draw_rect(Rect2(-21 - k * 4, -22 + k * 2 + roundf(sin(g.anim_time * 4 + k) * 2), 6, 5), TINT)
	g.twin.star(d, Vector2(22, -37), 5 if tier < 15 else 9, TINT if tier < 15 else g.MOON_GOLD)
	g.transform83(Vector2.ZERO)
