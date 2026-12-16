extends RefCounted


const EFFECTS: = [
	[2, 1, "화염 Lv.%d 시작"], [2, 1, "냉기 Lv.%d 시작"], [2, 1, "번개 Lv.%d 시작"], [2, 1, "독 Lv.%d 시작"],
	[1, 1, "두 번째 주문 Lv. +%d · 단일 장착 시 추가"],
	[2, 1, "첫 속성 숙련도 +%d"], [1, 1, "모든 숙련도 +%d"], [12, 6, "복합 궁극기 피해 +%d%%"],
	[12, 4, "공격 +%d%%"], [15, 4, "시전 속도 +%d%%"],
	[0, 5, "첫 주문 폭발 · 피해 +%d%%"], [0, 5, "첫 주문 연쇄 · 피해 +%d%%"], [0, 5, "첫 주문 흡혈 · 피해 +%d%%"],
	[20, 5, "공격 범위 +%d%%"], [10, 2, "치명타 확률 +%d%%p"], [25, 10, "체력 30%% 미만 공격 +%d%%"],
	[50, 10, "부활 +1회 · 체력 %d%% 회복"], [20, 5, "체력 +%d%%"], [15, 3, "이동 속도 +%d%%"],
	[25, 5, "매 방 보호막 +%d"], [20, 5, "경험치 +%d%%"], [150, 50, "시작 골드 +%d"],
	[5, 2, "강화 새로고침 +%d회"], [2, 1, "레벨 3 시작 · 첫 주문 Lv. +%d"],
	[60, 8, "공격 +%d%% / 체력 -50%%"], [40, 6, "시전 속도 +%d%% / 자연 회복 불가"],
	[25, 8, "공격 +%d%% · 단일 시 주문 추가 / 적 체력 +25%%"],
	[55, 10, "치명타 피해 +%d%% / 피격 +25%%"],
	[35, 4, "궁극기 쿨 -%d%% / 일반 피해 -20%%"],
	[100, 20, "골드 +%d%% / 상점 가격 +30%%"],
	[55, 10, "첫 주문 피해 +%d%% / 단일 장착 시 슬롯 2개"],
	[55, 10, "궁극기 피해 +%d%% / 최종 보스 피격 +50%%"],
	[1, 1, "상점 무료 교체 +%d회 · 첫 재구성 무료"],
	[5, 3, "상점 할인 %d%% · 재구성 효과 계승"],
	[2, 1, "빛 Lv.%d 시작"], [2, 1, "어둠 Lv.%d 시작"]
]
const ELEMENT_IDS: = [0, 1, 2, 3, 34, 35]
const CAPACITY: = -2
const EXPAND: = Rect2(926, 106, 264, 48)
const PANEL: = Rect2(340, 137, 600, 523)
const CLOSE: = Rect2(868, 158, 48, 42)
const BUY: = Rect2(642, 565, 263, 60)
const EQUIP: = Rect2(375, 565, 249, 60)
const MINT: = Color("96f2da")
const LILAC: = Color("c4adff")
const WHITE: = Color("f3efff")
var selected: = -1

func value(i: int, rank: int) -> int:
	return EFFECTS[i][0] + EFFECTS[i][1] * rank

func detail(i: int, rank: int) -> String:
	if i in [10, 11, 12] and rank == 0: return EFFECTS[i][2].split(" · ")[0]
	return EFFECTS[i][2] %value(i, rank)

func normalize(g):
	var clean: = {}
	if g.meta.legacy_ranks is Dictionary:
		for i in g.meta.perks46:
			var n = g.meta.legacy_ranks.get(str(i), 0)
			if n is float or n is int: clean[str(i)] = clampi(int(n), 0, 3)
	g.meta.legacy_ranks = clean
	g.meta.legacy_capacity = clampi(int(g.meta.legacy_capacity), 0, 2)

func rank_of(g, i: int) -> int:
	return g.meta.legacy_capacity if i == CAPACITY else int(g.meta.legacy_ranks.get(str(i), 0))

func price(g, i: int) -> int:
	var n: = rank_of(g, i)
	if i == CAPACITY: return [15, 30, 0][n]
	if i not in g.meta.perks46: return g.perk_price(i)
	return [3, 6, 10][n] + g.PERK_COST[i] - 1 if n < 3 else 0

func purchase(g, i: int) -> bool:
	if i != CAPACITY and (i < 0 or i >= EFFECTS.size()): return false
	var cost: = price(g, i)
	if cost <= 0 or g.meta.cores < cost or g.climb_save.blocked: return false
	var before: = {}
	for field in ["legacy_capacity", "legacy_ranks", "perks46", "cores"]: before[field] = g.meta[field]
	before = before.duplicate(true)
	if i == CAPACITY: g.meta.legacy_capacity += 1
	elif i not in g.meta.perks46:
		if g.perk_requirement(i) != "": return false
		g.meta.perks46.append(i)
	else: g.meta.legacy_ranks[str(i)] = rank_of(g, i) + 1
	g.meta.cores -= cost
	g.save_meta()
	if g.climb_save.failed:
		g.meta.merge(before, true)
		return false
	g.set_catalog_row(g.perk_top_row)
	g.sfx("snap")
	return true

func handle(g, event) -> bool:
	if g.state != "loadout" or selected == -1: return false
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		selected = -1
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT: selected = -1
		elif event.button_index == MOUSE_BUTTON_LEFT: click(g, g.make_input_local(event).position)
	return true

func click(g, p: Vector2):
	if CLOSE.has_point(p) or not PANEL.has_point(p): selected = -1
	elif BUY.has_point(p): purchase(g, selected)
	elif EQUIP.has_point(p) and selected in g.meta.perks46:
		g.toggle_perk(selected)
		g.set_catalog_row(g.perk_top_row)

func pips(g, at: Vector2, n: int, count: int, width: float):
	for j in count:
		var r: = Rect2(at + Vector2(j * width, 0), Vector2(width - 4, 7))
		g.cute_panel(r, MINT if j < n else Color("514972"), Color.TRANSPARENT, 4, 0)

func missing_element(g, i: int) -> bool:
	if not g.meta.starter_kit_active or i not in ELEMENT_IDS: return false
	return not g.meta.starter_selection.any( func(slot): return g.START_ELEMENTS[slot] == ELEMENT_IDS.find(i))

func card(g, r: Rect2, i: int):
	var owned: bool = i in g.meta.perks46
	var active: bool = i in g.meta.equipped46
	var n: = rank_of(g, i)
	var req: String = "" if owned else g.perk_requirement(i)
	var tag: String = ("장착 중" if active else "보유") + " · %d점" % g.PERK_COST[i] if owned else (req if req != "" else str(price(g, i)))
	if active and missing_element(g, i): tag = "교대만 적용"
	g.draw_sanctuary_item(r, g.PERK_NAMES[i], detail(i, n), tag, g.PERK_ICONS[i], owned or (req == "" and g.meta.cores >= price(g, i)), g.Currency.CORE if not owned and req == "" else g.Currency.NONE, price(g, i) - int(g.meta.cores), ELEMENT_IDS.find(i))
	var category: String = (GROUP_EN if g.options84.english else GROUP_NAMES)[group(i)]
	g.text_center_fit(r.position + Vector2(314, 39), category, 118, 16, MINT if active else LILAC)
	if active: g.cute_panel(r, Color.TRANSPARENT, MINT, 12, 2)
	if owned: pips(g, r.end - Vector2(104, 18), n, 3, 25)

func draw(g):
	var i: = selected
	var expand: = i == CAPACITY
	var owned: bool = expand or i in g.meta.perks46
	var equipped: bool = i in g.meta.equipped46
	var n: = rank_of(g, i)
	var cost: = price(g, i)
	var need: int = cost - g.meta.cores
	var req: String = "" if owned else g.perk_requirement(i)
	var cap: = 2 if expand else 3
	g.draw_target.draw_rect(Rect2(0, 0, 1280, 720), Color("080825cf"))
	g.cute_panel(PANEL, Color("222242"), LILAC, 30, 2)
	g.sanctuary.chip(g, CLOSE, "×", false)
	g.draw_currency_value(Rect2(367, 160, 123, 40), g.Currency.CORE, str(int(g.meta.cores)), 20)
	var icon: int = g.UPGRADE_ICON_KEYS.find("mastery" if expand else g.PERK_ICONS[i])
	g.draw_target.draw_circle(Vector2(640, 203), 45, Color("413768"))
	if i in ELEMENT_IDS: g.draw_skill_icon(Vector2(640, 203), ELEMENT_IDS.find(i), "", 76)
	else: g.draw_target.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(602, 165, 76, 76), Rect2(icon % 5 * 72, floori(icon / 5.0) * 72, 72, 72))
	g.centered(284, "장착 한도 확장" if expand else g.PERK_NAMES[i], 28, WHITE)
	pips(g, Vector2(562, 302), n, cap, 160.0 / cap)
	for j in 2:
		var y: = 330 + j * 59
		var current: = j == 0
		var tint: = WHITE if current else MINT
		g.cute_panel(Rect2(374, y, 532, 52), Color("303054") if current else Color("253e50"), Color.TRANSPARENT, 15, 0)
		g.label_fit(Vector2(392, y + 32), "현재" if current else ("다음" if owned else "해금"), 68, 16, tint)
		var line: String = "장착 한도  %d점" % (g.perk_budget() + j) if expand else detail(i, mini(3, n + j) if owned else 0)
		if current and not owned: line = req if req != "" else "미보유"
		if not current and n == cap: line = "최대 강화"
		g.label_fit(Vector2(467, y + 32), line, 425, 18, tint)
	if not expand:
		var en: bool = g.options84.english
		var kind: = group(i)
		var tag: String = GROUP_EN[kind] if en else GROUP_NAMES[kind]
		g.cute_panel(Rect2(374, 452, 532, 96), Color("191934"), Color("53487a"), 16, 1)
		g.label_fit(Vector2(392, 478), ("Swap through a foe · " if en else "적을 가로질러 교대하면  ·  ") + tag, 494, 16, LILAC)
		g.label_fit(Vector2(392, 508), trigger_detail(i, n, en), 490, 19, MINT)
		g.label_fit(Vector2(392, 533), "Only the highest rank of each swap effect applies" if en else "같은 교대 효과는 가장 높은 단계만 적용돼요", 490, 14, WHITE)
	if expand: g.text_center_fit(EQUIP.get_center() + Vector2(0, 6), "영구 적용 · 최대 +2점", 235, 17, LILAC)
	else:
		var equip_text: String = "해제" if equipped else "장착 · %d점" % g.PERK_COST[i]
		var error: String = g.perk_block(i) if owned and not equipped else ""
		g.cute_button(EQUIP, error if error != "" else equip_text, false, owned and error == "")
	var action: = "확장" if expand else ("강화" if owned else "해금")
	var enabled: bool = cost > 0 and req == "" and need <= 0 and not g.climb_save.blocked
	if cost == 0: action = "최대 강화"
	elif req != "": action = "조건 미달"
	elif need > 0: action = "비전 핵 %d개 부족" % need
	else: action += "   ·   %d 비전 핵" % cost
	g.cute_button(BUY, action, enabled, enabled)
	if missing_element(g, i): g.centered(322, "시작 주문에 해당 속성이 없어 교대 효과만 적용돼요", 13, Color("ffce96"))
	if g.climb_save.failed: g.centered(648, "저장 실패", 14, Color("ffbba4"))


enum {ELEMENT, VOLLEY, WARD, GATHER, MAGIC, HASTE}
const GROUP_NAMES: = ["속성 폭발", "추가 사격", "탄 막기", "전리품 수집", "궁극기 충전", "빠른 교대"]
const GROUP_EN: = ["Burst", "Volley", "Block", "Collect", "Ultimate", "Swap"]

func group(i: int) -> int:
	if i in ELEMENT_IDS: return ELEMENT
	if i in [4, 8, 10, 11, 13, 14, 15, 23, 24, 26, 27, 30]: return VOLLEY
	if i in [12, 16, 17, 19]: return WARD
	if i in [20, 21, 22, 29, 32, 33]: return GATHER
	if i in [5, 6, 7, 28, 31]: return MAGIC
	return HASTE

func trigger_detail(i: int, n: int, en: bool) -> String:
	match group(i):
		ELEMENT:
			var el: = ELEMENT_IDS.find(i)
			var action: String = (["Burn", "Freeze", "Lightning", "Poison", "Shield", "Repel"] if en else ["화상", "빙결", "연쇄 번개", "중독", "보호막", "밀어내기"])[el]
			return ("%s at landing · %d%% power" if en else "도착 지점에 %s · 위력 %d%%") % [action, 60 + 20 * n]
		VOLLEY: return ("Clone casts again at %d%% power" if en else "분신이 위력 %d%%로 추가 공격") % (65 + 15 * n)
		WARD: return ("Block up to %d regular shots" if en else "경로 위의 일반 적탄 최대 %d발 제거") % (2 + n)
		GATHER: return ("Pull loot within %d px of path" if en else "경로 양옆 %d 안의 전리품 수집") % (90 + 30 * n)
		MAGIC: return ("Ultimate cooldown −%.1fs" if en else "궁극기 대기 시간 %.1f초 단축") % (0.6 + 0.2 * n)
		_: return ("Swap cooldown −%.2fs" if en else "다음 교대까지 %.2f초 단축") % (0.25 + 0.1 * n)

func swap(g, origin: Vector2, end: Vector2, spell: Dictionary):
	if g.active_perks.is_empty() or origin.is_equal_approx(end): return
	var best: = {}
	for id in g.active_perks:
		var kind: = group(id)
		var rank: int = g.active_legacy_ranks.get(str(id), 0)
		if not best.has(kind) or rank > best[kind].rank: best[kind] = {"rank": rank, "id": id}
	for kind in best:
		var n: int = best[kind].rank
		match kind:
			ELEMENT:
				g.echo_burst_at(end, ELEMENT_IDS.find(best[kind].id), g.spell_damage(spell) * (0.6 + 0.2 * n))
			VOLLEY:
				var target: Dictionary = g.nearest(origin)
				if not target.is_empty() and origin.distance_to(target.p) <= g.DOUBLE_REACH:
					var copy: = spell.duplicate()
					copy["double"] = true
					g.cast_companion(origin, target, copy, 0.65 + 0.15 * n)
			WARD:
				var left: = 2 + n
				for j in range(g.shots.size() - 1, -1, -1):
					var shot: Dictionary = g.shots[j]
					if not shot.hostile or shot.get("boss_shot", false) or shot.get("guardian_volley", false) or shot.has("flight"): continue
					if Geometry2D.get_closest_point_to_segment(shot.p, origin, end).distance_to(shot.p) > 48 + shot.r: continue
					g.add_player_visual(shot.p, 1, "impact", 34, 0.25)
					g.shots.remove_at(j)
					left -= 1
					if left == 0: break
			GATHER:
				var reach: = 90 + 30 * n
				for drop in g.gems:
					if drop.kind == "magnet" or drop.get("magnetized", false): continue
					if Geometry2D.get_closest_point_to_segment(drop.p, origin, end).distance_squared_to(drop.p) <= reach * reach:
						drop["magnetized"] = true
			MAGIC: g.ult_cooldown = maxf(0, g.ult_cooldown - 0.6 - 0.2 * n)
			HASTE:
				g.double_recharge = maxf(0, g.double_recharge - 0.25 - 0.1 * n)
				g.tower_echo.cooldown_factor = maxf(0.01, g.double_recharge / g.SWAP_COOLDOWN)
