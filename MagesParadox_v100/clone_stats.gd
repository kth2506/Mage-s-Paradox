extends RefCounted

const OPEN := Rect2(70, 630, 348, 50)
const FILTER := Rect2(64, 24, 255, 48)
const EXPORT := Rect2(883, 622, 325, 58)
const FILE := "user://clone-stats.csv"
const CAUSES := ["보스 공격", "보스 접촉", "봉인 붕괴", "과거의 나", "접촉 피해", "적 투사체", "근접 공격", "바닥 함정", "화상", "중독", "기타"]
const EN := ["Boss attack", "Boss contact", "Seal collapse", "Past self", "Contact", "Projectile", "Melee", "Trap", "Burn", "Poison", "Other"]
const PIN := Rect2(867,526,326,53)
var selected := -1
var visible := false
var route := -1
var message := ""

func reset():
	selected = -1
	visible = false
	route = -1
	message = ""

# Store whole-run counts independently of the rotating 12-entry journal.
func record(g, entry: Dictionary):
	if g.replay_id >= 0: return
	var c = g.clone_growth
	var builds := []
	var triggers := {}
	for row in c.EVOLUTIONS:
		if c.active(row[0]):
			builds.append(row[3])
			triggers[row[3]] = c.activations.get(row[0],0)
	for row in c.LINKS:
		if c.active(row[0]) and c.active(row[1]):
			builds.append(row[3])
			triggers[row[3]] = c.activations.get(row[3],0)
	entry.clone_triggers = triggers
	var cause := ""
	if not entry.retired and not entry.won:
		cause = g.cues.last_source if g.cues.last_source in CAUSES else "기타"
	entry.clone_builds = builds
	entry.death = cause
	var floor_no: int = g.journal_floor(entry)
	for key in ["all", str(g.start_region())]:
		var stats: Dictionary = g.meta.clone_stats.get(key, {})
		add(stats, "runs", floor_no, cause)
		for build in builds: add(stats, build, floor_no, cause, triggers[build])
		g.meta.clone_stats[key] = stats

func add(stats: Dictionary, key: String, floor_no: int, cause: String, triggers := -1):
	var row: Dictionary = stats.get(key, {"count": 0, "best": 0, "deaths": {}})
	row.count = int(row.count) + 1
	row.best = maxi(int(row.best), floor_no)
	if cause != "": row.deaths[cause] = int(row.deaths.get(cause, 0)) + 1
	if triggers >= 0:
		row.samples = int(row.get("samples",0)) + 1
		row.triggers = int(row.get("triggers",0)) + triggers
		row.unused = int(row.get("unused",0)) + int(triggers == 0)
	stats[key] = row

func route_name(g, index: int) -> String:
	if index < 0: return "All starts" if g.options84.english else "전체 출발층"
	return ("From F%d" if g.options84.english else "%d층 출발") % maxi(1, index * g.TOWER_SPAN)

func cause_name(g, cause: String) -> String:
	if cause not in CAUSES: return "—"
	return EN[CAUSES.find(cause)] if g.options84.english else cause

func report(g, entry: Dictionary) -> String:
	var names := PackedStringArray()
	for row in g.clone_growth.EVOLUTIONS + g.clone_growth.LINKS:
		if row[3] in entry.clone_builds:
			var count: int = entry.get("clone_triggers",{}).get(row[3],-1)
			names.append(row[3 if g.options84.english else 2] + (" ×%d" % count if count >= 0 else ""))
	var end := cause_name(g, entry.death)
	if entry.retired: end = "Retired" if g.options84.english else "귀환"
	elif entry.won: end = "Cleared" if g.options84.english else "완주"
	return end + "  ·  " + (("Base" if g.options84.english else "기본 분신") if names.is_empty() else " / ".join(names))

func export_csv(g) -> bool:
	var file := FileAccess.open(FILE, FileAccess.WRITE)
	if not file: return false
	file.store_string("\ufeff")
	file.store_csv_line(PackedStringArray(["start_floor","build","runs","completed_build","best_floor"] + CAUSES + ["tracked_runs","triggers","zero_trigger_runs"]))
	for index in range(-1, 6):
		var stats: Dictionary = g.meta.clone_stats.get("all" if index < 0 else str(index), {})
		if stats.is_empty(): continue
		var start := "all" if index < 0 else str(maxi(1, index * g.TOWER_SPAN))
		for row in [[0,0,"전체","runs"]] + g.clone_growth.EVOLUTIONS + g.clone_growth.LINKS:
			var data: Dictionary = stats.get(row[3], {})
			var fields := PackedStringArray([start, row[2], str(int(stats.runs.count)), str(int(data.get("count",0))), str(int(data.get("best",0)))])
			for cause in CAUSES: fields.append(str(int(data.get("deaths",{}).get(cause,0))))
			for field in ["samples","triggers","unused"]:
				fields.append(str(int(data[field])) if data.has(field) else "")
			file.store_csv_line(fields)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	return ok

func row_box(index: int) -> Rect2:
	return Rect2(77, 151 + index * 35, 736, 34)

func needed(g, id: int) -> bool:
	var c = g.clone_growth
	if g.meta.clone_goal == "" or c.ranks.has(id): return false
	var pair: Array = c.recipe(id)
	if pair.is_empty(): return false
	var link: Array = c.link_for(id)
	return pair[3] == g.meta.clone_goal or (not link.is_empty() and link[3] == g.meta.clone_goal)

func handle(g, event) -> bool:
	var key := KEY_NONE
	var p := Vector2(-1,-1)
	if event is InputEventKey and event.pressed and not event.echo: key = event.keycode
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		p = g.make_input_local(event).position
	if not visible:
		if key != KEY_B and not OPEN.has_point(p): return false
		reset()
		visible = true
		return true
	var rows: Array = g.clone_growth.EVOLUTIONS + g.clone_growth.LINKS
	for i in rows.size():
		if row_box(i).has_point(p):
			selected = -1 if selected == i else i
			message = ""
			return true
	if key in [KEY_UP, KEY_DOWN]:
		selected = posmod(selected + 1 + (1 if key == KEY_DOWN else -1), rows.size()+1) - 1
		message = ""
	elif selected >= 0 and (key == KEY_P or PIN.has_point(p)):
		var old = g.meta.clone_goal
		g.meta.clone_goal = "" if old == rows[selected][3] else rows[selected][3]
		g.save_meta()
		message = ""
		if g.climb_save.failed:
			g.meta.clone_goal = old
			message = "Save failed" if g.options84.english else "저장 실패"
	elif key in [KEY_ESCAPE, KEY_B] or g.JOURNAL_BACK.has_point(p):
		reset()
	elif key in [KEY_TAB, KEY_RIGHT, KEY_LEFT] or FILTER.has_point(p):
		route = posmod(route + 1 + (-1 if key == KEY_LEFT else 1), 7) - 1
	elif key == KEY_E or EXPORT.has_point(p):
		if export_csv(g):
			message = "Saved clone-stats.csv" if g.options84.english else "clone-stats.csv 저장 완료"
			if OS.has_feature("pc") and OS.get_environment("MAGE_TEST_DATA").is_empty() and DisplayServer.get_name() != "headless":
				OS.shell_show_in_file_manager(ProjectSettings.globalize_path(FILE))
		else: message = "Save failed" if g.options84.english else "저장 실패"
	return true

func draw(g):
	var en: bool = g.options84.english
	var stats: Dictionary = g.meta.clone_stats.get("all" if route < 0 else str(route), {})
	var runs := int(stats.get("runs",{}).get("count",0))
	var gold := Color("ffdb94")
	var lilac := Color("d7c3ef")
	var mint := Color("8df6dc")
	g.centered(62, "Clone records" if en else "분신 전투 기록", 31, gold)
	g.cute_button(FILTER, route_name(g,route) + ("  ›" if g.touch.enabled else "  · Tab"))
	g.cute_button(g.JOURNAL_BACK, "Journal · ESC" if en else "일지로 · ESC")
	g.cute_panel(Rect2(64,95,762,506), Color("282039"), Color("9077a5"), 20, 2)
	g.cute_panel(Rect2(845,95,370,506), Color("282039"), Color("9077a5"), 20, 2)
	g.label_fit(Vector2(92,135), ("Builds  ·  %d runs" if en else "진화와 연계  ·  %d판") % runs, 300, 21, gold)
	g.text_center_fit(Vector2(490,135), "Runs" if en else "완성 횟수", 95, 17, lilac)
	g.text_center_fit(Vector2(603,135), "Pick rate" if en else "선택률", 98, 17, lilac)
	g.text_center_fit(Vector2(738,135), "Best" if en else "최고 도달", 108, 17, lilac)
	var i := 0
	for row in g.clone_growth.EVOLUTIONS + g.clone_growth.LINKS:
		var data: Dictionary = stats.get(row[3], {})
		var count := int(data.get("count",0))
		var rate := float(count) / maxi(1,runs)
		var y := 175 + i * 35
		var tint := mint if i >= 8 else lilac
		if selected == i or row_box(i).has_point(g.ui_cursor.position):
			g.cute_panel(row_box(i),Color("493c61"),tint if selected == i else Color("695782"),9,1)
		if row[3] == g.meta.clone_goal:
			g.draw_target.draw_circle(Vector2(282,y-7),5,gold)
		var tag := ("Link " if en else "연계  ") if i >= 8 else ""
		g.label_fit(Vector2(92,y),tag + row[3 if en else 2],195,18,tint)
		g.draw_target.draw_rect(Rect2(293,y-11,139,6),Color("493c61"))
		if count: g.draw_target.draw_rect(Rect2(293,y-11,139*rate,6),tint)
		g.text_center_fit(Vector2(490,y),str(count),70,18,Color.WHITE)
		g.text_center_fit(Vector2(603,y),"%.1f%%" % (100*rate) if runs else "—",90,18,tint)
		g.text_center_fit(Vector2(738,y),("F%d" if en else "%d층") % int(data.best) if count else "—",100,18,gold)
		i += 1
	var details: Array = (g.clone_growth.EVOLUTIONS + g.clone_growth.LINKS)[selected] if selected >= 0 else []
	var result: Dictionary = stats.get(details[3] if selected >= 0 else "runs",{})
	var deaths: Dictionary = result.get("deaths",{})
	var causes := CAUSES.duplicate()
	causes.sort_custom(func(a,b): return deaths.get(a,0) > deaths.get(b,0))
	var total := 0
	for cause in causes: total += int(deaths.get(cause,0))
	var offset := 0
	if selected >= 0:
		offset = 185
		g.label_fit(Vector2(875,135),details[3 if en else 2],312,23,gold)
		var components := PackedStringArray()
		for id in [details[0],details[1]]:
			var name: String = g.clone_growth.name_for(g,id)
			if details in g.clone_growth.LINKS: name = g.clone_growth.recipe(id)[3 if en else 2]
			components.append(name)
		g.label_fit(Vector2(875,167)," + ".join(components),315,17,mint)
		var samples := int(result.get("samples",0))
		if samples:
			var triggers := int(result.triggers)
			g.label_fit(Vector2(875,211),("%d triggers · %.1f per run" if en else "총 %d회 발동  ·  판당 %.1f회") % [triggers,float(triggers)/samples],315,19,Color.WHITE)
			g.label_fit(Vector2(875,245),("No triggers in %d of %d runs" if en else "발동 0회  ·  %d판 / 측정 %d판") % [int(result.unused),samples],315,17,lilac)
		else:
			g.label_fit(Vector2(875,222),"No trigger data yet" if en else "아직 발동 기록이 없어요",315,18,lilac)
		var goal := "Track build" if en else "목표로 지정"
		if details[3] == g.meta.clone_goal: goal = "Stop tracking" if en else "목표 해제"
		g.cute_button(PIN,goal + ("" if g.touch.enabled else "  · P"),true)
	g.label_fit(Vector2(875,135+offset),("Deaths  ·  %d" if en else "사망 원인  ·  %d회") % total,300,21,gold)
	for j in causes.size():
		if selected >= 0 and (j >= 4 or not deaths.get(causes[j],0)): break
		var y := 177 + offset + j*38
		var tint := Color("ffa8ac") if j == 0 and total else lilac
		g.label_fit(Vector2(875,y),cause_name(g,causes[j]),198,18,tint)
		g.text_center_fit(Vector2(1145,y),str(int(deaths.get(causes[j],0))),80,18,tint)
	var hint := "Share of finished runs with each build. Multiple builds can count." if en else "종료한 등반 중 각 빌드를 완성한 비율이에요. 한 판에 여러 빌드가 집계돼요."
	if not runs: hint = "No finished runs for this start yet." if en else "아직 이 출발층에서 집계한 등반이 없어요."
	if selected >= 0:
		hint = details[5 if en else 4]
	g.label_fit(Vector2(72,680),"Select a row to inspect it · ↑ ↓" if en else "행 선택 · ↑ ↓    /    금색 점은 목표 빌드예요",780,15,lilac)
	g.label_fit(Vector2(72,645),message if message else hint,790,17,lilac)
	g.cute_button(EXPORT, ("Export all CSV" if en else "전체 CSV 저장") + ("" if g.touch.enabled else "  · E"))

# Read ranks directly so a resumed climb, a new goal and repeat upgrades need no separate counter.
func progress(g) -> Dictionary:
	if not g.endless_mode or g.replay_id >= 0 or g.meta.clone_goal == "": return {}
	var c = g.clone_growth
	var target: Array = []
	var pairs := []
	for row in c.EVOLUTIONS:
		if row[3] == g.meta.clone_goal:
			target = row
			pairs = [row]
			break
	if target.is_empty():
		for row in c.LINKS:
			if row[3] == g.meta.clone_goal:
				target = row
				pairs = [c.recipe(row[0]),c.recipe(row[1])]
				break
	if target.is_empty(): return {}
	var ids := []
	var missing := []
	for pair in pairs:
		for id in [pair[0],pair[1]]:
			ids.append(id)
			if not c.ranks.has(id): missing.append(id)
	var key = target[3] if pairs.size() == 2 else target[0]
	var age: float = g.elapsed - c.first_trigger_at[key] if c.first_trigger_at.has(key) else INF
	return {"triggers":c.activations.get(key,0), "celebrate":age >= 0 and age < 2.0,
		"title":target[3 if g.options84.english else 2], "pairs":pairs, "ids":ids,
		"missing":missing, "count":ids.size()-missing.size()}

func goal_hint(g, goal: Dictionary) -> String:
	if goal.is_empty() or not goal.missing.is_empty() or not g.options84.hints: return ""
	if g.room_clear or g.exit_open or g.seal_locked or g.phase_guard > 0 or g.boss_link.in_focus(g): return ""
	var en: bool = g.options84.english
	if goal.celebrate: return "First trigger!" if en else "첫 발동 성공!"
	if goal.triggers > 0 or g.swap_path.danger or g.enemies.is_empty(): return ""
	if not g.double_active: return "Summon your clone" if en else "먼저 분신을 소환하세요"
	var c = g.clone_growth
	var style = c.styles
	var link: bool = goal.pairs.size() == 2
	var owner: int = goal.ids[0]
	if owner == c.BLINK or (link and owner == c.LINK):
		var left: float = minf(style.line_left,style.return_left) if link else style.return_left
		if left <= 0:
			var window: float = style.LINE_TIME if link else style.RETURN_TIME
			return ("Swap twice within %.1fs" if en else "%.1f초 안에 교대로 왕복하세요") % window
		if g.double_position.distance_to(style.anchor) > style.RETURN_RADIUS:
			return "Place clone on the mark" if en else "출발 지점에 분신을 놓으세요"
		if g.double_recharge >= left: return "Start a fresh round trip" if en else "다음 교대부터 다시 왕복하세요"
		var seconds := ceilf(left*10.0)/10.0
		if g.double_recharge > 0: return ("Return window · %.1fs" if en else "귀환 가능 시간 · %.1f초") % seconds
		return ("Swap back now · %.1fs" if en else "지금 교대로 귀환 · %.1f초") % seconds
	if owner == c.SPAWN or (link and owner == c.MIRROR and style.guard_left <= 0):
		return ("Summon gunner · %d more swaps" if en else "사수 소환까지 교대 %d회") % (3-style.swaps)
	if owner == c.MIRROR:
		if link and style.guard_left <= maxf(g.double_recharge, g.ult_cooldown if g.ult_fx <= 0 else 0):
			return "Summon another gunner" if en else "다음 사수에 맞춰 궁극기를 쓰세요"
		if g.ult_fx > 0:
			if g.double_recharge >= g.ult_fx: return "Try on the next ultimate" if en else "다음 궁극기에 맞춰 교대하세요"
			return ("Swap during ult · %.1fs" if en else "궁극기 중 교대 · %.1f초") % (ceilf(g.ult_fx*10.0)/10.0)
		var ult: int = g.ultimate_kind(g.spells)
		if ult < 0: return "Equip an ultimate" if en else "궁극기를 먼저 장착하세요"
		if g.ult_cooldown > 0: return ("Ultimate ready in %.1fs" if en else "궁극기 준비까지 %.1f초") % (ceilf(g.ult_cooldown*10.0)/10.0)
		if ult != 15 and g.ultimate_targets(ult) == 0: return "Move into ultimate range" if en else "적을 궁극기 사거리 안에 두세요"
		return "Cast ultimate, then swap" if en else "궁극기를 쓰고 바로 교대하세요"
	if owner == c.SAVE or (link and owner == c.FEED):
		if g.no_heal: return "Healing blocked" if en else "회복이 차단되어 있어요"
		if link and c.stored >= c.BANK_CAP: return "Swap to spend stored stars" if en else "교대로 저장한 별을 먼저 쓰세요"
		if not link and g.hp >= g.max_hp and not (c.active(c.FEED) and c.stored < c.BANK_CAP):
			return "Ready when hurt" if en else "체력이 줄면 회복할 수 있어요"
		return "Hit one nearby foe together" if en else "가까운 적 하나를 분신과 함께 맞히세요"
	if owner == c.FEED:
		if g.shield_hp >= 24: return "Shield full" if en else "보호막이 가득 찼어요"
		if c.stored == 0: return "Catch mob shots on the thread" if en else "연결선으로 일반 적의 탄을 받으세요"
		return ("Swap to fire · %d stars" if en else "적 근처에서 교대 · 저장한 별 %d개") % c.stored
	if owner == c.TRAIL and not link: return "Swap near an enemy" if en else "적 가까이에서 교대하세요"
	if owner == c.LINK: return "Swap to raise a wall" if en else "교대로 감속 벽을 세우세요"
	return "Swap through an enemy" if en else "적을 가로질러 교대하세요"

func draw_goal(g, goal: Dictionary, hint_y: int):
	var done: bool = goal.missing.is_empty()
	var edge := Color("84f1d2") if done else Color("ffdb94")
	var box := Rect2(16,123,329,30)
	g.cute_panel(box,Color("16132cf5"),edge,10,1)
	var tag := ("Done" if g.options84.english else "완성") if done else ("Goal" if g.options84.english else "목표")
	g.label_fit(Vector2(26,143),tag + " · " + goal.title,156,15,edge)
	g.text_center_fit(Vector2(201,143),"%d/%d" % [goal.count,goal.ids.size()],39,16,Color.WHITE)
	if done:
		var count := ("×%d" if g.options84.english else "발동 %d회") % goal.triggers
		g.text_center_fit(Vector2(279,143),count,112,15,edge if goal.triggers else Color("d6c9e7"))
		var hint := goal_hint(g,goal) if hint_y >= 0 else ""
		if hint != "":
			var tint := edge if goal.celebrate else Color("ffdb94")
			g.cute_panel(Rect2(16,hint_y,329,25),Color("181831f5"),tint,9,1)
			g.text_center_fit(Vector2(180,hint_y+18),hint,311,15,tint)
	for i in range(0 if done else goal.ids.size()):
		var id: int = goal.ids[i]
		var slot := Rect2(225 + i*27 + 4*(i/2),126,24,24)
		var owned: bool = id not in goal.missing
		g.cute_panel(slot,Color("214047") if owned else Color("302a45"),Color("84f1d2") if owned else Color("645877"),6,1)
		g.draw_target.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS,slot.grow(-2),g.icon_cell(g.clone_growth.icon(g,id)),Color.WHITE if owned else Color("a19bb5a0"))
		if owned: g.draw_target.draw_rect(Rect2(slot.position + Vector2(4,21),Vector2(16,3)),Color("84f1d2"))
	if not g.touch.enabled and box.has_point(g.ui_cursor.position):
		var tip := Rect2(350,157,329,12+28*goal.pairs.size())
		g.cute_panel(tip,Color("16132c"),edge,10,1)
		for i in goal.pairs.size():
			draw_pair(g,goal.pairs[i],Vector2(361,182+28*i),306)

func draw_pair(g, pair: Array, pos: Vector2, width: int):
	for i in 2:
		var id: int = pair[i]
		var have: bool = g.clone_growth.ranks.has(id)
		var start := pos + Vector2(i*width/2,0)
		var tint := Color("84f1d2") if have else Color("ffe0ac")
		g.draw_target.draw_circle(start+Vector2(5,-5),4,tint,have,-1.0 if have else 1.5,true)
		g.label_fit(start+Vector2(17,0),g.clone_growth.name_for(g,id),width/2-19,15,tint)

func pause_goal(g):
	var goal := progress(g)
	if goal.is_empty(): return
	for i in goal.pairs.size():
		var pair: Array = goal.pairs[i]
		var x: int = 160 + 658*i
		var title: String = pair[3 if g.options84.english else 2]
		var tint := Color("84f1d2") if g.clone_growth.active(pair[0]) else Color("ffdb94")
		g.cute_panel(Rect2(x,579,302,60),Color("1a1836"),tint,12,1)
		g.text_center_fit(Vector2(x+151,601),goal.title + " · " + title if goal.pairs.size()==2 else title,284,16,tint)
		draw_pair(g,pair,Vector2(x+12,626),278)
