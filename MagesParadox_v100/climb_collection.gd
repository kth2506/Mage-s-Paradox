extends RefCounted

const ENTRY: = Rect2(1084, 566, 124, 86)
const CLAIM_ALL: = Rect2(858, 24, 178, 44)
const REWARDS: = [30, 40, 60, 60, 100, 30, 40, 45]
const BACK: = Rect2(1050, 24, 190, 44)
const GROUPS: = ["주문", "연계", "궁극기", "봉인", "무피격", "원소 사냥", "룬", "등반", "특별 보상", "탑 생물지"]
var return_state: = "title"
var rewards: = preload("res://journal_rewards.gd").new()
var suggested: = ""
var focus_request: = Rect2()
var pages: = []
var goals: = {}
var counts: = {}
var bests_dirty: = false
var receipt: = ""
const REWARDS_PAGE: = 8
const FIELD_PAGE: = 9
var field_region: = 0
var challenge: = 0
var extra_pages: = [[], [], [], []]
const FINISH_GOALS: = {
	0: ["불꽃놀이", "화상 폭발 3명", 3], 1: ["눈사태", "빙결 밀치기 3명", 3],
	3: ["피뢰침", "집중 낙뢰 적중", 1], 7: ["독꽃 만개", "맹독 추가 3명", 3],
	15: ["마지막 종", "보호막 획득 2회", 2], 16: ["그림자 길", "분신 선으로 일반 적 흡인", 1],
	2: ["증기 기관", "근접 증기 폭발 적중", 1], 11: ["감전 실험", "독 3중첩 이상 감전", 1],
	17: ["두 번째 달", "분신 폭발 적중", 1], 14: ["평행세계", "분신과 잇는 균열 적중", 1]}
const SUBTABS: = [["기본", "정예 사냥", "분신 연결", "지역 문장"], ["기본", "마무리"]]

func extra(group: int, key: String, title: String, detail: String, target: int, mask: int):
	goals[key] = {"title": title, "detail": detail, "target": target, "reward": 25 if group == 0 else 35, "mask": mask, "tracking": title + " · " + ["정예", "분신", "마무리"][group]}
	extra_pages[group].append(key)

const LINE_REACH: = 65.0
func line_ready(g) -> bool:
	return g.double_active and g.player.distance_squared_to(g.double_position) >= 1600

func draw_link(g):
	if not str(g.meta.climb_pin).begins_with("line_pair") or not line_ready(g): return
	var mask: int = goals.get(g.meta.climb_pin, {}).get("mask", 0)
	var side: Vector2 = g.player.direction_to(g.double_position).orthogonal() * LINE_REACH
	var d = g.draw_target
	d.draw_line(g.player, g.double_position, Color("a9dcff19"), LINE_REACH * 2)
	for el in range(6):
		if not (mask & (1 << el)): continue
		var tint: Color = g.COLORS[el]
		d.draw_dashed_line(g.player + side, g.double_position + side, Color(tint, 0.58), 2, 8)
		var t: = fposmod(g.anim_time * 0.65, 1)
		var pos: Vector2 = g.player.lerp(g.double_position, t) + side
		d.draw_rect(Rect2(pos.round() - Vector2(2, 2), Vector2(5, 5)), tint)
		side = - side

func combo(g, mask: int, foe: Dictionary):
	record(g, "pair%d" % mask)
	if foe.elite or foe.boss: record(g, "elite_pair%d" % mask)
	if not line_ready(g): return
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(foe.p, g.player, g.double_position)
	if near.distance_squared_to(foe.p) <= LINE_REACH * LINE_REACH: record(g, "line_pair%d" % mask)

func sub_rect(i: int, group: int) -> Rect2:
	return Rect2(640 - SUBTABS[group - 1].size() * 85 + i * 170, 156, 158, 38)

func subset(group: int, index: int) -> Array:
	if index == 0: return pages[group]
	if index == 3: return extra_pages[3]
	return extra_pages[index - 1 if group == 1 else 2]

var page: = 0
var fx_start: = Vector2.ZERO
var fx_end: = Vector2.ZERO
var fx_clock: = -10.0

func add(group: int, key: String, title: String, detail: String, target: int):
	goals[key] = {"title": title, "detail": detail, "target": target, "reward": REWARDS[group] if group < REWARDS.size() else 45}
	pages[group].append(key)

func setup(g):
	for id in range(g.tower_echo.CRESTS.size()):
		var crest: Array = g.tower_echo.CRESTS[id]
		var key: = "crest%d" % id
		var area: String = g.THEMES[id] if id < 5 else g.archipelago.REGIONS[id - 5]
		goals[key] = {"title": crest[0], "detail": area + " · " + crest[2], "target": [4, 3, 3, 1, 2, 6, 5, 1, 3, 4, 2, 2, 4, 5, 1][id], "reward": 35, "crest": id}
		extra_pages[3].append(key)
	for i in range(FIELD_PAGE + g.archipelago.REGIONS.size()): pages.append([])
	for el in range(6):
		for shape in range(3):
			add(0, "form%d" % (el * 3 + shape), g.atelier.NAMES[el][shape], g.atelier.CONDITIONS[el][shape] + " 적중", 12)
		add(5, "hunt%d" % el, g.ko(g.ELEMENTS[el]) + " 사냥", "이 속성으로 마무리", 40)
		add(6, "rune%d" % el, g.ko(g.ELEMENTS[el]) + " 룬 수집", "상점에서 이 룬 구매", 2)
	for pair in g.REACTION_BOOK:
		extra(0, "elite_pair%d" % pair, g.REACTION_BOOK[pair][0], "정예·보스에게 연계 3회", 3, pair)
		extra(1, "line_pair%d" % pair, g.REACTION_BOOK[pair][0], "분신 연결선 위 연계 3회", 3, pair)
		add(1, "pair%d" % pair, g.REACTION_BOOK[pair][0], "전투에서 원소 연계", 8)
	for id in g.ACTIVE_ULTIMATES:
		var target: Array = FINISH_GOALS[id]
		extra(2, "finish%d" % id, target[0], target[1], target[2], 0)
		add(2, "ult%d" % id, g.ULT_NAMES[id], "궁극기 마지막 파동 발동", 1)
	for i in range(5):
		add(3, "seal%d" % i, g.THEMES[i], "보스 봉인 해제", 1)
		add(4, "clean%d" % i, g.THEMES[i], "피해 없이 보스 격파", 1)
	for row in [["kill", "백 마리 사냥", "적 처치", 100], ["elite", "정예 추적", "정예 처치", 5], ["boss", "세 번째 승리", "보스 처치", 3], ["gold", "동전 주머니", "골드 획득", 200], ["buy", "단골 마법사", "상점 구매", 8], ["reroll", "새 진열대", "상점 리롤", 3], ["swap", "자리 바꾸기", "분신 교대 또는 배치", 12], ["line", "한 줄 관통", "한 번의 교대로 적 4마리 적중", 1], ["echo", "메아리 수집", "완충 메아리 방출", 4], ["late", "문 너머의 무리", "포탈 개방 후 증원 처치", 30]]:
		add(7, row[0], row[1], row[2], row[3])

	for region in range(g.archipelago.REGIONS.size()):
		var group: = FIELD_PAGE + region
		for id in range(region * 2, region * 2 + 2):
			var name: String = g.familiars.profile(id)[0]
			var key: = "species%d_" % id
			add(group, key + "hunt", "무리 소탕", name + " 처치", 12)
			add(group, key + "elite", "정예 사냥", "정예 " + name + " 처치", 1)
			add(group, key + "portal", "포탈 사수", "포탈 증원 " + name + " 처치", 5)
			for suffix in ["hunt", "elite", "portal"]:
				var mission: Dictionary = goals[key + suffix]
				mission["tracking"] = name + " · " + str(mission.title)
		add(group, "guardian%d" % region, g.archipelago.BOSSES[region], "지역 수호자 격파", 1)

	rewards.setup(self)

func record_field_kill(g, enemy: Dictionary):
	if enemy.has("familiar"):
		var key: = "species%d_" % int(enemy.familiar)
		record(g, key + "hunt")
		if enemy.get("elite", false): record(g, key + "elite")
		if enemy.get("portal_reinforcement", false): record(g, key + "portal")
	elif enemy.boss and g.island_region >= 0:
		record(g, "guardian%d" % g.island_region)

func visible_keys() -> Array:
	if page in [1, 2]: return subset(page, challenge)
	return pages[FIELD_PAGE + field_region] if page == FIELD_PAGE else pages[page]

func region_box(i: int) -> Rect2:
	return Rect2(30 + i * 122, 153, 116, 40)

func field_header(g):
	for i in range(g.archipelago.REGIONS.size()):
		var bounds: = region_box(i)
		g.moon_frame(bounds, field_region == i, g.button_hot(bounds), true, 0)
		g.text_center_fit(bounds.get_center() + Vector2(0, 5), g.archipelago.REGIONS[i], 108, 14 if g.options84.english else 15, g.MOON_TEXT)
		if pages[FIELD_PAGE + i].any( func(k): return ready_to_claim(g, k)): red_dot(g, bounds)
	for side in range(2):
		var id: = field_region * 2 + side
		var data: Array = g.familiars.profile(id)
		var x: = 31 + side * 612
		g.cute_panel(Rect2(x, 210, 600, 56), Color("282437"), Color(data[3]), 16)
		g.draw_texture_rect(g.familiars.texture(id), Rect2(x + 14, 216, 56, 42), false)
		g.label_fit(Vector2(x + 81, 245), data[0], 195, 21, Color("fff0df"))
		var role: String = "원거리 · " + g.ko(g.ELEMENTS[data[5]]) + " 탄환" if side == 1 else "근접 · 사거리 %d" % roundi(g.enemy_attack_reach({"type": data[2]}))
		g.label_fit(Vector2(x + 292, 244), role, 284, 15, Color("ddd3eb"))

func reset_run():
	rewards.combat.reset(true)
	rewards.combat.guest=-1
	counts.clear()
	fx_clock = -10.0

func record(g, key: String, n: int = 1):
	if not g.endless_mode or g.replay_id >= 0 or n <= 0: return
	if not goals.has(key): return
	var target: int = goals[key].target
	counts[key] = int(counts.get(key, 0)) + n
	if counts[key] > int(g.meta.mission_bests.get(key, 0)):
		g.meta.mission_bests[key] = counts[key]
		bests_dirty = true
	if counts[key] >= target and not g.meta.climb_stamps.has(key):
		g.meta.climb_stamps[key] = true
		if g.meta.climb_pin == key:
			g.announce83("도전 달성 · " + str(goals[key].title))
			g.meta.climb_pin = ""
		g.save_meta()

func ready_to_claim(g, key: String) -> bool:
	return goals.has(key) and g.meta.climb_stamps.has(key) and not g.meta.mission_claims.has(key)

func pending_total(g) -> int:
	var amount: = 0
	for key in g.meta.climb_stamps:
		if ready_to_claim(g, key): amount += int(goals[key].reward)
	return amount

func collect(g, keys: Array):
	var amount: = 0
	for key in keys:
		if not ready_to_claim(g, key): continue
		g.meta.mission_claims[key] = true
		amount += int(goals[key].reward)
	if amount > 0:
		g.meta.shards += amount
		g.save_meta()
		receipt = "마력 파편 +%d · 보유 %d" % [amount, g.meta.shards]
		g.sfx("reward")

func red_dot(g, r: Rect2):
	var p: = Vector2(r.end.x - 7, r.position.y + 7)
	g.draw_circle(p, 6, Color("3f2038"))
	g.draw_circle(p, 4.5, Color("ff5369"))
	g.draw_rect(Rect2(p - Vector2(2, 2), Vector2(2, 2)), Color("ffe1db"))

func tab_box(i: int) -> Rect2:
	return Rect2(30 + i * 122, 97, 116, 43)

func columns() -> int:
	return 5 if page in [3, 4, 7] else 6

func card(i: int) -> Rect2:
	if page == REWARDS_PAGE: return rewards.card(i)
	if page in [3, 4, 5, 6, 7]:
		var width: = 1224.0 / columns()
		return Rect2(33 + (i % columns()) * width, (164 if page == 7 else 198) + (i / columns()) * 184, width - 11, 173 if page == 7 else 221)
	return Rect2(32 + (i % 6) * 204, (283 if page == FIELD_PAGE else 210 if page in [1, 2] else 180) + floori(i / 6.0) * 143, 195, 128)

const RABBIT: = 10
const CAT: = 11


func retire_pairs(g, profile: Dictionary) -> bool:
	var old = profile.get("mirror_pairs", [])
	var badges: = 0
	var converted: = 0
	var changed: = profile.has("mirror_pairs") or profile.has("counter_pairs")
	for i in 6:
		for j in range(i + 1, 6):
			var mask: = (1 << i) | (1 << j)
			var key: = "mirror%d" % mask
			var stamped: bool = g.meta.climb_stamps.erase(key)
			if stamped:
				badges += 1
				if not g.meta.mission_claims.has(key): g.meta.shards += 75
			if stamped or (old is Array and (str(mask) in old or mask in old)): converted += 1
			if g.meta.climb_pin == key:
				g.meta.climb_pin = ""
				changed = true
			if g.meta.mission_bests.erase(key): changed = true
			if g.meta.mission_claims.erase(key): changed = true
	g.meta.retired_stamps = clampi(int(g.meta.retired_stamps) + badges, 0, 15)
	g.meta.twin_strikes = clampi(maxi(g.meta.twin_strikes, converted), 0, 15)
	return changed or badges > 0

func pincer(g):
	if not g.endless_mode or g.replay_id >= 0: return
	counts.pincers = int(counts.get("pincers", 0)) + 1
	rewards.celebrate(g)
	if g.meta.twin_strikes < 15:
		g.meta.twin_strikes += 1
		g.save_meta()

func unlocked_trail(g, id: int) -> bool:
	return rewards.unlocked(g, id)

func suggest(g):
	var key: String = rewards.next_goal(g, self, rewards.focus)
	if key.is_empty(): return
	challenge = 0
	for i in pages.size():
		if pages[i].has(key):
			page = mini(i, FIELD_PAGE)
			if i >= FIELD_PAGE: field_region = i - FIELD_PAGE
			break
	for i in extra_pages.size():
		if extra_pages[i].has(key):
			page = 2 if i == 2 else 1
			challenge = [1, 2, 1, 3][i]
			break
	suggested = key
	if g.keyboard.active: focus_request = card(visible_keys().find(key))
	receipt = ""

func draw(g):
	if page == REWARDS_PAGE and rewards.garden.active:
		rewards.garden.draw(g, self)
		return
	g.draw_menu_backdrop()
	if page==REWARDS_PAGE and pending_total(g)>0:
		g.text_center_fit(Vector2(483,60),"Climb journal" if g.options84.english else "등반 수첩",330,31,g.MOON_TEXT)
	else: g.MoonUI.heading(g, 62, "등반 수첩", 32, 266)
	g.label_fit(Vector2(36, 53), "달성  %d / %d" % [g.meta.climb_stamps.size(), goals.size()], 220, 18, Color("f6dcb8"))
	g.cute_button(BACK, "돌아가기 · ESC")
	var amount: = pending_total(g)
	if page==REWARDS_PAGE and amount>0:
		g.draw_currency_value(Rect2(682,24,168,44),g.Currency.SHARD,str(int(g.meta.shards)),18)
	if amount > 0:
		var claim: Rect2 = g.button_face(CLAIM_ALL, true, g.button_hot(CLAIM_ALL))
		g.draw_currency_value(claim, g.Currency.SHARD, ("Claim %d" if g.options84.english else "모두 받기  %d") % amount, 16, g.BUTTON_INK)
	else: g.draw_currency_value(CLAIM_ALL, g.Currency.SHARD, str(int(g.meta.shards)), 18)
	for i in range(GROUPS.size()):
		g.sanctuary.chip(g, tab_box(i), GROUPS[i], page == i)
		var pending_tab: bool = pages[i].any( func(k): return ready_to_claim(g, k))
		if i in [1, 2]:
			for k in range(1, SUBTABS[i - 1].size()):
				if subset(i, k).any( func(key): return ready_to_claim(g, key)): pending_tab = true
		if i == FIELD_PAGE:
			for group in range(FIELD_PAGE, pages.size()):
				if pages[group].any( func(k): return ready_to_claim(g, k)):
					pending_tab = true
					break
		if pending_tab or (i == REWARDS_PAGE and rewards.pending(g)): red_dot(g, tab_box(i))
	if page == REWARDS_PAGE:
		rewards.draw(g, self)
		return
	if page in [1, 2]:
		for k in range(SUBTABS[page - 1].size()):
			var bounds: = sub_rect(k, page)
			var keys: = subset(page, k)
			var amount_done: = keys.filter( func(key): return g.meta.climb_stamps.has(key)).size()
			g.sanctuary.chip(g, bounds, "%s   %d/%d" % [SUBTABS[page - 1][k], amount_done, keys.size()], challenge == k)
			if keys.any( func(key): return ready_to_claim(g, key)): red_dot(g, bounds)
	if page == FIELD_PAGE: field_header(g)
	var crest_hint: = ""
	var keys_on_page: = visible_keys()
	for i in keys_on_page.size():
		var key: String = keys_on_page[i]
		var goal: Dictionary = goals[key]
		var done: bool = g.meta.climb_stamps.has(key)
		var pinned: bool = g.meta.climb_pin == key
		var r: = card(i)
		var pending: = ready_to_claim(g, key)
		var best: = maxi(int(g.meta.mission_bests.get(key, 0)), int(goal.target) if done else 0)
		g.cute_panel(r, Color("293d48") if done else Color("21213e"), g.MOON_BLUE if key == suggested else g.MOON_GOLD if pinned or pending else Color("65658a"), 16, 3 if key == suggested else 2 if pinned else 1)
		if g.button_hot(r): g.draw_hover_rim(r, 16)
		var c: = r.get_center()
		var offset: = 0
		if page in [3, 4, 5, 6, 7]:
			var compact: = page == 7
			var icon: = c - Vector2(0, 49 if compact else 59)
			if page in [3, 4]:
				g.draw_texture_rect(g.inheritance.portrait(g, i), Rect2(icon - Vector2(38, 38), Vector2(76, 76)), false)
			elif page in [5, 6]:
				g.draw_skill_icon(icon, i, "", 60)
			elif key in ["buy", "reroll"]:
				g.title_menu.icon(g, icon, g.SHOP_PIXEL_ICONS, 15 if key == "reroll" else 5, 42)
			else:
				g.title_menu.icon(g, icon, g.UPGRADE_PIXEL_ICONS, [13, 12, 14, 18, 0, 0, 8, 1, 6, 15][i], 42)
			c.y += 17 if compact else 31
			offset = 10
		elif page == 0:
			var form: = int(key.trim_prefix("form"))
			g.draw_skill_icon(c - Vector2(0, 42), form / 3, g.ATTACK_TYPES[form % 3], 39)
			offset = 14
		elif page in [1, 2]:
			offset = 14
			if goal.has("crest"):
				if r.has_point(g.ui_cursor.position): crest_hint = "R 완충  ·  " + g.tower_echo.CRESTS[goal.crest][1]
				g.tower_echo.stamp(g, goal.crest, c - Vector2(0, 43), 28)
			elif page == 2:
				g.draw_fusion_icon(c - Vector2(0, 43), int(key.trim_prefix("finish").trim_prefix("ult")), 32)
			else:
				var mask: = int(goal.get("mask", key.trim_prefix("pair")))
				var dx: = -16
				for el in range(6):
					if mask & (1 << el):
						g.draw_skill_icon(c + Vector2(dx, -43), el, "", 31)
						dx += 32
		var large: = page in [3, 4, 5, 6, 7]
		g.text_center_fit(c + Vector2(0, -24 + offset), goal.title, r.size.x - 14, 21 if large else 18, g.MOON_TEXT)
		g.text_center_fit(c + Vector2(0, -2 + offset), goal.detail, r.size.x - 17, 16 if large else 14, Color("d6d6ec"))
		g.sanctuary.meter(g, Rect2(c + Vector2(-79, 22), Vector2(158, 5)), float(best) / goal.target, g.MOON_GOLD if pinned or pending else g.MOON_BLUE)
		var progress: = "%d / %d" % [mini(best, goal.target), goal.target]
		if pinned:
			g.MoonUI.glint(g, c + Vector2(-80, 45), 5, g.MOON_GOLD)
		g.text_center_fit(c + Vector2(-42, 51), progress, 76, 15, g.MOON_GOLD if pinned else Color("cec6e6"))
		var reward_box: = Rect2(c + Vector2(4, 32), Vector2(84, 27))
		if done and not pending:
			g.text_center_fit(reward_box.get_center() + Vector2(0, 5), "Claimed" if g.options84.english else "수령 완료", 80, 14, Color("9be1cc"))
		else:
			if pending: g.cute_panel(reward_box, g.MOON_GOLD, Color.TRANSPARENT, 10, 0)
			var reward: = "+%d" % goal.reward
			if pending and not g.options84.english: reward = "%d 받기" % goal.reward
			g.draw_currency_value(reward_box, g.Currency.SHARD, reward, 14, g.BUTTON_INK if pending else Color("c1eaff"))
		if pending: red_dot(g, r)
	if not crest_hint.is_empty():
		g.centered(662, crest_hint, 16, g.MOON_BLUE)
		return
	var hint: = "Select a goal to track it" if g.options84.english else "카드를 누르면 목표를 추적해요"
	if amount > 0: hint = "Select a gold reward to claim it" if g.options84.english else "금색 보상을 눌러 파편을 받으세요"
	if not suggested.is_empty():
		hint = "Select the highlighted goal to track it" if g.options84.english else "하늘색 테두리의 도전을 누르면 추적할 수 있어요"
	rewards.mission_footer(g, self)
	g.centered(662, receipt if not receipt.is_empty() else hint, 17, Color("ead3c7"))

func open_friends(g):
	return_state = g.state
	g.state = "climb_collection"
	rewards.open(g, self)
	if g.keyboard.active: focus_request = card(rewards.focus)
	g.sfx("tap")

func handle(g, event) -> bool:
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var p: Vector2 = g.make_input_local(event).position if click else Vector2.ZERO
	if g.state == "dead" and g.endless_mode and not g.show_score_parts:
		var shortcut: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P
		if (shortcut or (click and rewards.GIFT.has_point(p))) and rewards.pending(g):
			open_friends(g)
			return true
	if g.state == "title" and not g.title_more_open and click and ENTRY.has_point(p):
		return_state = "title"
		g.state = "climb_collection"
		suggested = ""
		if page == REWARDS_PAGE: rewards.open(g, self)
		receipt = ""
		return true
	if g.state != "climb_collection": return false
	if page == REWARDS_PAGE:
		if rewards.garden.active:
			rewards.garden.handle(g, self, event)
			return true
		if rewards.friends and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_V:
			rewards.preview(g)
			return true
		var garden_key: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G
		if (garden_key or (click and rewards.garden.ENTRY.has_point(p))) and rewards.can_visit(g):
			rewards.demo.start = -1
			rewards.previewing=false
			rewards.garden.enter(g, rewards)
			return true
	if (click and BACK.has_point(p)) or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		if page==REWARDS_PAGE and rewards.previewing:
			rewards.previewing=false
			return true
		if page == REWARDS_PAGE and rewards.demo.start >= 0:
			rewards.demo.start = -1
			return true
		if not suggested.is_empty():
			suggested = ""
			page = REWARDS_PAGE
			if g.keyboard.active: focus_request = rewards.card(rewards.focus)
			return true
		g.state = return_state
		return_state = "title"
	elif click:
		if CLAIM_ALL.has_point(p):
			collect(g, g.meta.climb_stamps.keys())
			return true
		for i in range(GROUPS.size()):
			if tab_box(i).has_point(p):
				suggested = ""
				page = i
				if page == REWARDS_PAGE: rewards.open(g, self)
				challenge = 0
				receipt = ""
				return true
		if page in [1, 2]:
			for k in range(SUBTABS[page - 1].size()):
				if sub_rect(k, page).has_point(p):
					suggested = ""
					challenge = k
					receipt = ""
					return true
		if page == FIELD_PAGE:
			for region in range(g.archipelago.REGIONS.size()):
				if region_box(region).has_point(p):
					suggested = ""
					field_region = region
					receipt = ""
					return true
		if page == REWARDS_PAGE:
			if rewards.TRACK.has_point(p) and rewards.has_target(g):
				rewards.previewing=false
				if rewards.focus == CAT: rewards.demo.toggle(g)
				else: suggest(g)
			else: rewards.handle(g, p)
			return true
		if rewards.has_footer(self) and rewards.reward_box(page).has_point(p):
			var id: = rewards.featured(self)
			rewards.open(g, self, id)
			if g.keyboard.active: focus_request = rewards.card(id)
			return true
		for i in visible_keys().size():
			if not card(i).has_point(p): continue
			var key: String = visible_keys()[i]
			if g.meta.climb_stamps.has(key):
				collect(g, [key])
				return true
			suggested = ""
			receipt = ""
			g.meta.climb_pin = "" if g.meta.climb_pin == key else key
			g.save_meta()
			break
	return true

func ornament(g, p: Vector2, id: int, s: float, alpha: float):
	var c: = Color(Color(rewards.COLORS[id]), alpha)
	var d = g.draw_target
	match id:
		0:
			for j in range(4): d.draw_circle(p + Vector2.from_angle(j * PI / 2) * s * 0.55, s * 0.48, c)
		1:
			d.draw_arc(p, s, 0, TAU, 12, c, 2)
			d.draw_circle(p - Vector2(s * 0.3, s * 0.4), s * 0.23, c)
		2:
			d.draw_circle(p, s, c * Color(1, 1, 1, 0.28))
			d.draw_circle(p, s * 0.4, c)
		3: d.draw_arc(p, s, 0, PI * 1.38, 12, c, 3)
		4:
			for j in range(6): d.draw_line(p, p + Vector2.from_angle(j * TAU / 6) * s, c, 2)
		5:
			d.draw_circle(p, s * 0.56, c)
			for j in range(3): d.draw_circle(p + Vector2((j - 1) * s * 0.62, - s * (0.75 if j == 1 else 0.5)), s * 0.23, c)
		6:
			for side in [-1, 1]: d.draw_colored_polygon(PackedVector2Array([p, p + Vector2(side * s, - s * 0.7), p + Vector2(side * s, s * 0.7)]), c)
		7:
			d.draw_line(p - Vector2(s * 2, - s), p, c, 2)
			d.draw_circle(p, s * 0.65, c)
		8: d.draw_colored_polygon(PackedVector2Array([p + Vector2.UP * s, p + Vector2.RIGHT * s * 0.6, p + Vector2.DOWN * s, p + Vector2.LEFT * s * 0.6]), c)
		9:
			for j in range(3): d.draw_arc(p + Vector2(0, j * 2), s, PI, TAU, 10, Color(Color(rewards.COLORS[(9 + j) % 10]), alpha), 2)

func draw_trail(g):
	if not g.options84.skill_fx: return
	var id: int = g.meta.climb_trail
	var t: float = (g.anim_time - fx_clock) / 0.52
	if id < 0 or id >= rewards.FIRST or t < 0 or t >= 1: return
	paint_trail(g, id, fx_start, fx_end, t)

func paint_trail(g, id: int, origin: Vector2, end: Vector2, t: float):
	for i in range(7):
		var p: = origin.lerp(end, (i + t) / 7.0) + Vector2(0, -16 - t * 12 + sin(i + t * PI) * 4)
		ornament(g, p.round(), id, 3.5 + i % 2, 1 - t)
