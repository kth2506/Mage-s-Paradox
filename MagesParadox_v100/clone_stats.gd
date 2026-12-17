extends RefCounted

const OPEN := Rect2(70, 630, 348, 50)
const FILTER := Rect2(64, 24, 255, 48)
const EXPORT := Rect2(883, 622, 325, 58)
const FILE := "user://clone-stats.csv"
const CAUSES := ["보스 공격", "보스 접촉", "봉인 붕괴", "과거의 나", "접촉 피해", "적 투사체", "근접 공격", "바닥 함정", "화상", "중독", "기타"]
const EN := ["Boss attack", "Boss contact", "Seal collapse", "Past self", "Contact", "Projectile", "Melee", "Trap", "Burn", "Poison", "Other"]
var visible := false
var route := -1
var message := ""

func reset():
	visible = false
	route = -1
	message = ""

# Store whole-run counts independently of the rotating 12-entry journal.
func record(g, entry: Dictionary):
	if g.replay_id >= 0: return
	var c = g.clone_growth
	var builds := []
	for row in c.EVOLUTIONS:
		if c.active(row[0]): builds.append(row[3])
	for row in c.LINKS:
		if c.active(row[0]) and c.active(row[1]): builds.append(row[3])
	var cause := ""
	if not entry.retired and not entry.won:
		cause = g.cues.last_source if g.cues.last_source in CAUSES else "기타"
	entry.clone_builds = builds
	entry.death = cause
	var floor_no: int = g.journal_floor(entry)
	for key in ["all", str(g.start_region())]:
		var stats: Dictionary = g.meta.clone_stats.get(key, {})
		add(stats, "runs", floor_no, cause)
		for build in builds: add(stats, build, floor_no, cause)
		g.meta.clone_stats[key] = stats

func add(stats: Dictionary, key: String, floor_no: int, cause: String):
	var row: Dictionary = stats.get(key, {"count": 0, "best": 0, "deaths": {}})
	row.count = int(row.count) + 1
	row.best = maxi(int(row.best), floor_no)
	if cause != "": row.deaths[cause] = int(row.deaths.get(cause, 0)) + 1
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
		if row[3] in entry.clone_builds: names.append(row[3 if g.options84.english else 2])
	var end := cause_name(g, entry.death)
	if entry.retired: end = "Retired" if g.options84.english else "귀환"
	elif entry.won: end = "Cleared" if g.options84.english else "완주"
	return end + "  ·  " + (("Base" if g.options84.english else "기본 분신") if names.is_empty() else " / ".join(names))

func export_csv(g) -> bool:
	var file := FileAccess.open(FILE, FileAccess.WRITE)
	if not file: return false
	file.store_string("\ufeff")
	file.store_csv_line(PackedStringArray(["start_floor","build","runs","completed_build","best_floor"] + CAUSES))
	for index in range(-1, 6):
		var stats: Dictionary = g.meta.clone_stats.get("all" if index < 0 else str(index), {})
		if stats.is_empty(): continue
		var start := "all" if index < 0 else str(maxi(1, index * g.TOWER_SPAN))
		for row in [[0,0,"전체","runs"]] + g.clone_growth.EVOLUTIONS + g.clone_growth.LINKS:
			var data: Dictionary = stats.get(row[3], {})
			var fields := PackedStringArray([start, row[2], str(int(stats.runs.count)), str(int(data.get("count",0))), str(int(data.get("best",0)))])
			for cause in CAUSES: fields.append(str(int(data.get("deaths",{}).get(cause,0))))
			file.store_csv_line(fields)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	return ok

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
	if key in [KEY_ESCAPE, KEY_B] or g.JOURNAL_BACK.has_point(p):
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
		var tag := ("Link " if en else "연계  ") if i >= 8 else ""
		g.label_fit(Vector2(92,y),tag + row[3 if en else 2],195,18,tint)
		g.draw_target.draw_rect(Rect2(293,y-11,139,6),Color("493c61"))
		if count: g.draw_target.draw_rect(Rect2(293,y-11,139*rate,6),tint)
		g.text_center_fit(Vector2(490,y),str(count),70,18,Color.WHITE)
		g.text_center_fit(Vector2(603,y),"%.1f%%" % (100*rate) if runs else "—",90,18,tint)
		g.text_center_fit(Vector2(738,y),("F%d" if en else "%d층") % int(data.best) if count else "—",100,18,gold)
		i += 1
	var deaths: Dictionary = stats.get("runs",{}).get("deaths",{})
	var causes := CAUSES.duplicate()
	causes.sort_custom(func(a,b): return deaths.get(a,0) > deaths.get(b,0))
	var total := 0
	for cause in causes: total += int(deaths.get(cause,0))
	g.label_fit(Vector2(875,135),("Deaths  ·  %d" if en else "사망 원인  ·  %d회") % total,300,21,gold)
	for j in causes.size():
		var y := 177 + j*38
		var tint := Color("ffa8ac") if j == 0 and total else lilac
		g.label_fit(Vector2(875,y),cause_name(g,causes[j]),198,18,tint)
		g.text_center_fit(Vector2(1145,y),str(int(deaths.get(causes[j],0))),80,18,tint)
	var hint := "Share of finished runs with each build. Multiple builds can count." if en else "종료한 등반 중 각 빌드를 완성한 비율이에요. 한 판에 여러 빌드가 집계돼요."
	if not runs: hint = "No finished runs for this start yet." if en else "아직 이 출발층에서 집계한 등반이 없어요."
	g.label_fit(Vector2(72,655),message if message else hint,790,17,lilac)
	g.cute_button(EXPORT, ("Export all CSV" if en else "전체 CSV 저장") + ("" if g.touch.enabled else "  · E"))
