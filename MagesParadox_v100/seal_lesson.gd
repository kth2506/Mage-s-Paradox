extends RefCounted



const MINT: = Color("95f9dc")
const GOLD: = Color("ffdd92")
var remaining: = 0.0
var weight: = 0.0
var anchor: = Vector2.ZERO
var zoom: = 1.0
var follow_up: = false

func reset():
	remaining = 0
	weight = 0
	follow_up = false

func begin(g):
	follow_up = false
	remaining = 2.25 if g.options84.hitstop else 0.0

func speed(g, dt: float) -> float:
	if not g.cues.teaching(g) or not g.options84.hitstop:
		remaining = 0
		return 1.0
	if g.phase_guard > 0: return 1.0
	if not follow_up:
		var next: bool = g.stage == 2 and g.boss_link.ember > 0
		if next:
			follow_up = true
			remaining = 1.55
	if remaining <= 0: return 1.0
	var rate: = lerpf(1.0, 0.31, smoothstep(0, 0.45, remaining))
	remaining = maxf(0, remaining - dt)
	return rate



func area(g) -> Rect2:
	var p: Vector2 = g.player
	var box: = Rect2(p, Vector2.ZERO)
	var other: Vector2 = g.swap_path.seal_target(g)
	if g.double_active and p.distance_to(other) < 440: box = box.expand(other)
	match g.stage:
		0:
			if not g.boss_counter_regions.is_empty(): box = box.expand(g.boss_counter_regions[0].pos + Vector2.UP * 58)
		1: box = box.expand(g.seal_spirit).expand(g.seal_spirit + g.paper_direction * (304 - g.paper_distance))
		2: box = box.expand(g.seal_spirit).expand(g.seal_right)
	return box.grow_individual(55, 95, 55, 43)

func frame(g, dt: float):
	if not g.options84.hints or not g.options84.hitstop or g.room_clear:
		reset()
		return
	if g.state == "play":
		var active: bool = remaining > 0 and g.cues.teaching(g)
		if active:
			var box: = area(g)
			var fit: = minf((665.0 if g.touch.enabled else 872.0) / box.size.x, 408.0 / box.size.y)
			var target: = clampf(fit, g.TOP_DOWN_ZOOM, 1.25)
			var blend: = 1.0 if weight == 0 else 1.0 - exp(-9 * dt)
			anchor = anchor.lerp(box.get_center(), blend)
			zoom = lerpf(zoom, target, blend)

			zoom = minf(zoom, target)
		weight = move_toward(weight, 1.0 if active else 0.0, dt / 0.38)
	if weight <= 0: return
	var mix: = smoothstep(0, 1, weight)
	var focus: = Vector2(598 if g.touch.enabled else 640, 362)
	var view = g.dungeon_view
	view.position = view.position.lerp(focus - g.project_ground(anchor) * zoom, mix)
	view.scale = Vector2.ONE * lerpf(g.TOP_DOWN_ZOOM, zoom, mix)

func line(g) -> String:
	var en: bool = g.options84.english
	var cue = g.seal_prompt
	var tap: bool = g.touch.enabled
	var swap: = "R"
	var place: = "Q"
	if tap:
		swap = "Swap" if en else "분신 탭"
		place = "Place" if en else "배치 탭"
	if g.swap_path.aiming and cue.release_ready(g):
		return "Release to place your clone" if en else "손을 떼면 그 자리에 분신이 서"
	if cue.action == cue.WAIT and g.stage != 0:
		if g.double_recharge > 0: return "Wait until swap is ready" if en else "교대가 준비되면 이어서 해 봐"
	if cue.action == cue.OK and g.boss_link.queued: return "Swap queued" if en else "곧 분신과 자리가 바뀌어"
	if cue.action == cue.CLOSER: return "Move closer to the mark" if en else "표시된 곳으로 조금 더 다가가"
	if cue.action == cue.SWAP and g.swap_path.danger: return "Wait for a safe landing" if en else "착지할 곳이 위험해. 잠깐 기다려!"
	match g.stage:
		0:
			if not cue.over_hammer: return "Watch for the hammer" if en else "망치가 떨어질 자리를 봐"
			if cue.action == cue.WAIT: return "Wait for the swap signal" if en else "교대 신호가 뜰 때까지 기다려"
			if cue.action == cue.LEAVE: return "Move out. Leave your clone there" if en else "분신만 남기고 밖으로 나와!"
			if cue.action == cue.OK: return "Your clone will take the hit" if en else "그대로! 분신이 망치를 대신 맞아"
			if cue.action == cue.PLACE: return place + (" · Put your clone under the hammer" if en else " · 망치 밑에 분신을 놓아")
			return swap + (" · Swap out and leave your clone" if en else " · 네 자리에 분신을 남기고 피해!")
		1:
			if g.paper_hit: return g.cues.lesson_line(g)
			if g.book_guarded(): return "Stay behind your clone" if en else "분신 뒤에서 책이 올 때까지 기다려"
			if cue.action == cue.SWAP: return swap + (" · Swap through the book" if en else " · 날아오는 책을 가로질러!")
			if cue.action == cue.PLACE: return place + (" · Block the book with your clone" if en else " · 날아오는 책 앞에 분신을 세워")
			return g.cues.lesson_line(g)
		2:
			if g.boss_link.ember > 0 and cue.action == cue.SWAP: return swap + (" · Carry the ember through the boss" if en else " · 다시 교대해서 보스에게 혼불을 맞혀!")
			if g.boss_link.ember <= 0 and g.boss_link.lure <= 0 and not g.swap_path.danger: return swap + (" · Lure the ember to your clone" if en else " · 혼불을 분신에게 넘겨")
			return g.cues.lesson_line(g)
	return ""

func banner(g):
	var text: = line(g)
	if g.stage == 2:
		text = ("2/2  " if g.boss_link.ember > 0 else "1/2  ") + text
	var size: = 21 if g.touch.enabled else 19
	var width: = clampf(g.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 68, 264, 566)
	var box: = Rect2(640 - width / 2, 82, width, 43)
	var c: = MINT if g.seal_prompt.action in [g.seal_prompt.OK, g.seal_prompt.SWAP, g.seal_prompt.PLACE] else GOLD
	g.cute_panel(box, Color("18172ff7"), c, 15, 2)
	g.cues.glyphs.draw(g, g.stage, box.position + Vector2(24, 21), 1.0, g.anim_time)
	g.text_center_fit(Vector2(655, 110), text, width - 55, size, Color("fff5de"))
