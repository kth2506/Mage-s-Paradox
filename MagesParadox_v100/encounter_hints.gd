extends RefCounted

const TERRAIN: = ["한 번 더 터져!", "옆으로 번져!", "불길이 잠깐 남아", "전기가 흐르는 길을 봐", "조금 뒤에 한 번 더 터져!"]
const SEAL_TIME: = 2.5
const TINT: = Color("ffe3a3")
var lesson: = preload("res://seal_lesson.gd").new()
var glyphs: = preload("res://seal_glyphs.gd").new()
var key: = ""
var caption: = ""
var age: = 0.0
var duration: = 0.0
var point: = Vector2.ZERO
var hits: Array[Dictionary] = []
var last_source: = ""

func reset():
	lesson.reset()
	key = ""
	hits.clear()
	last_source = ""

func start(g, id: String, line: String, pos: Vector2, seconds: float):
	if not g.options84.hints or not g.endless_mode or g.replay_id >= 0 or g.meta.seen_cues.has(id): return
	key = id
	age = 0
	duration = seconds
	caption = line
	point = pos


func teaching(g) -> bool:
	# Profile achievements survive a restart. Only this room's seal can end its lesson.
	if not g.seal_locked or not g.endless_mode or g.replay_id >= 0: return false
	return g.options84.tutorial and not lesson.completed and g.tower_floor() in [3, 6, 9]

func learned(g):
	if not teaching(g): return
	match g.tower_floor():
		3: g.meta.seal_lesson_complete = true
		6: g.meta.lessons.book_block = true
		9: g.meta.lessons.ember_swap = true
	lesson.completed = true
	lesson.remaining = 0.0
	key = ""

func lesson_line(g) -> String:
	var en: bool = g.options84.english
	match g.tower_floor():
		3: return g.hammer_hint()
		6:
			if g.paper_hit: return "Watch for the next book" if en else "다음 책을 노려 봐"
			if g.book_guarded():
				return "Your clone will block it" if en else "분신이 책을 막아 줄 거야"
			if g.boss_link.can_cut_book(g) and g.double_recharge <= 0 and not g.swap_path.danger:
				return "Swap through the book" if en else "교대해서 책을 베어 봐"
			if not g.book_guard_point().is_finite():
				return "Dodge this one" if en else "이번 책은 피해!"
			return "Block the book with your clone" if en else "책 앞에 분신을 세워 봐"
		9:
			if g.boss_link.ember > 0:
				if not g.boss_link.crosses(g.player, g.double_position, g.seal_right):
					return "Move to the far side of the boss" if en else "보스 반대편으로 건너가 봐"
				if g.swap_path.danger: return "Wait for a safe landing" if en else "착지할 곳이 위험해"
				return "Swap through the boss" if en else "보스를 가로질러 다시 교대해 봐"
			if g.boss_link.lure > 0:
				return "The ember follows your clone" if en else "혼불이 분신을 따라가고 있어"
			if g.swap_path.danger: return "Wait for a safe landing" if en else "착지할 곳이 위험해"
			return "Swap to lure the ember" if en else "교대해서 혼불을 분신에게 넘겨 봐"
	return ""

func seal(g):
	key = ""
	if not teaching(g): return
	var index: int = g.tower_floor() / 3 - 1
	var id: = "seal%d" % index
	if not lesson.started: lesson.begin()
	start(g, id, lesson_line(g), g.player, SEAL_TIME)

func terrain(g, mark: Dictionary):
	if g.boss_spawned or g.seal_locked or g.island_region >= 0 or g.crown.id >= 0: return
	if key != "" and not key.begins_with("trap"): return
	if key.begins_with("trap") and age < duration: return
	start(g, "trap%d" % g.stage, TERRAIN[g.stage], mark.pos, minf(mark.warning, 1.25))

func tick(g, dt: float):
	if key != "" and ( not g.options84.hints or (key.begins_with("seal") and not teaching(g)) or (key == "pace" and not g.first_climb.eligible(g)) or g.exit_open):
		key = ""
	if key == "" and g.first_climb.eligible(g) and g.tower_floor() == 1 and not g.boss_spawned and g.elapsed > 10.0 and g.elapsed < 14.0:
		start(g, "pace", "적을 빨리 잡으면 보스도 빨리 와요", Vector2.ZERO, 2.6)
	if key == "": return
	age += dt

	if age >= 0.4: g.meta.seen_cues[key] = true
	if age >= duration: key = ""

func screen(g, p: Vector2) -> Vector2:
	return g.dungeon_view.position + (g.dungeon_camera_offset() + p) * g.dungeon_view.scale

func draw(g):
	if key == "" or not g.options84.hints or g.state != "play": return

	if key.begins_with("seal"): return
	var pace: = key == "pace"
	var center: = Vector2(1176, 109) if pace else screen(g, point)
	var radius: = 79.0
	var alpha: = smoothstep(0.0, 0.12, age) * smoothstep(0.0, 0.23, duration - age)
	var focus: = alpha * (1.0 - smoothstep(0.57, 1.05, age))
	if focus > 0 and not pace:

		radius += 66.0 * (1.0 - smoothstep(0.0, 0.5, age))
		var shade: = Color("09091f", focus * 0.17)
		var size: = Vector2(1280, 720)
		var lo: Vector2 = (center - Vector2.ONE * radius).clamp(Vector2.ZERO, size)
		var hi: Vector2 = (center + Vector2.ONE * radius).clamp(Vector2.ZERO, size)
		g.draw_rect(Rect2(0, 0, 1280, lo.y), shade)
		g.draw_rect(Rect2(0, hi.y, 1280, 720 - hi.y), shade)
		g.draw_rect(Rect2(0, lo.y, lo.x, hi.y - lo.y), shade)
		g.draw_rect(Rect2(hi.x, lo.y, 1280 - hi.x, hi.y - lo.y), shade)
		for v in [Vector2.ONE, Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			var corner: Vector2 = center + v * radius
			g.draw_polyline(PackedVector2Array([corner - Vector2(v.x * 24, 0), corner, corner - Vector2(0, v.y * 24)]), Color(TINT, focus), 4)
	var pos: = Vector2(900, 109) if pace else Vector2(clampf(center.x, 280, 975), clampf(center.y - radius - 42, 176, 462))
	if pace: g.cute_panel(Rect2(1083, 91, 189, 36), Color.TRANSPARENT, Color(TINT, alpha), 14, 2)
	var box: = Rect2(pos - Vector2(166, 21), Vector2(332, 42))
	g.cute_panel(box, Color("191833", 0.96 * alpha), Color(TINT, alpha), 19, 2)
	g.text_center_fit(pos + Vector2(0, 6), caption, 308, 19 if g.touch.enabled else 17, Color(TINT, alpha))

func log_loss(g, source: String, loss: float):
	if loss <= 0 or g.hp <= 0 or not g.endless_mode: return
	last_source = source
	while not hits.is_empty() and hits[0].time < g.elapsed - 2.0: hits.pop_front()
	hits.append({"time": g.elapsed, "amount": minf(g.hp, loss)})

func recap(now: float) -> String:
	var total: = 0.0
	for h in hits:
		if h.time >= now - 2.0: total += h.amount
	if total <= 0: return ""
	return "마지막 피해 · %s    /    최근 2초  −%d HP" % [last_source, ceili(total)]

func retry_tip(g) -> Array:
	var en: bool = g.options84.english
	if g.summit.live(g):
		if g.summit.returning:
			match g.summit.rule(g):
				g.summit.REWRITE: return ["Read the recorded arrow", "Swap from tip to tail"] if en else ["화살표 방향을 확인하고", "끝에서 시작으로 교대해요"]
				g.summit.MOON:
					if g.summit.kind != g.summit.ARCHIVE:
						return ["Watch three moons", "Walk in reverse"] if en else ["마지막에 켜진 달부터", "거꾸로 밟아 보세요"]
				g.summit.FLEET: return ["Anchor the clone", "Aim in reverse order"] if en else ["분신을 가운데에 두고", "걸었던 역순으로 겨눠요"]
		match g.summit.rule(g):
			g.summit.FORGE: return ["Swap before impact", "Leave clone on anvil"] if en else ["망치가 닿기 전 교대해", "모루에 분신을 남겨요"]
			g.summit.TIDE: return ["Clone on blue", "Hide behind it"] if en else ["파란 발판에 분신을 두고", "그 뒤에 숨어요"]
			g.summit.CLOCK: return ["Stand on both pads", "Swap on green"] if en else ["양쪽 발판에 선 뒤", "바늘이 초록일 때 교대"]
			g.summit.MOON: return ["Watch the moons", "Step in that order"] if en else ["달이 빛난 순서대로", "직접 밟아 보세요"]
			g.summit.FLEET: return ["Clone at the center", "Aim the beam"] if en else ["중앙에 분신을 두고", "빛으로 조준해요"]
			g.summit.REWRITE: return ["Reverse the swap", "from the clock trial"] if en else ["시계에서 했던 교대를", "거꾸로 해 보세요"]
	if g.seal_locked:
		if g.crown == g.upper and g.upper.k == 16:
			return ["Center + matching rune", "Swap between them"] if en else ["중앙과 같은 글자에", "하나씩 서서 교대해요"]
		match g.tower_floor():
			3: return ["Leave your clone", "under the hammer"] if en else ["망치가 떨어질 곳에", "분신만 남겨요"]
			6: return ["Hide behind your clone", "until the book hits"] if en else ["책이 날아올 때까지", "분신 뒤에 숨어요"]
			9: return ["Lure the ember", "Swap through the boss"] if en else ["혼불을 분신에게 넘기고", "교대로 보스를 관통해요"]
		if g.endless_mode:
			var clue: String = g.SealClues.line(g)
			var split := clue.find(" ", maxi(0, clue.length() / 2 - 3))
			if split > 0: return [clue.left(split), clue.substr(split + 1)]
	if g.swap_casts == 0:
		if g.touch.enabled: return ["Place behind a foe", "Tap Swap"] if en else ["적 뒤에 분신을 배치하고", "분신 버튼을 눌러요"]
		return ["Q · Place behind foe", "R · Swap through"] if en else ["Q로 적 뒤에 분신 배치", "R로 교대해 관통해요"]
	if g.echo_best_line < 2:
		return ["Line up two enemies", "Pierce both in one swap"] if en else ["적 둘을 한 줄로 유인해", "한 번에 관통해 보세요"]
	return ["Pierce to charge", "Swap at full charge"] if en else ["관통으로 충전을 채우고", "한 번 더 교대해요"]

func draw_retry_tip(g):
	if not g.options84.hints: return
	var lines := retry_tip(g)
	g.cute_panel(Rect2(864, 556, 235, 113), Color("24203b"), Color("756999"), 18, 1)
	g.text_center_fit(Vector2(981, 583), "Next attempt" if g.options84.english else "다음 도전의 힌트", 213, 17, TINT)
	for i in 2:
		g.text_center_fit(Vector2(981, 618 + 25 * i), lines[i], 213, 17, Color("ece6ff"))
