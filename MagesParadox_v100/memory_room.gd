extends RefCounted

const FIELD := Rect2(132, 136, 1016, 438)
const DUEL := Rect2(290, 544, 338, 64)
const TEAM := Rect2(652, 544, 338, 64)
const LEAVE := Rect2(475, 544, 330, 64)
const SWAP := Rect2(935, 609, 208, 68)
const PAUSE := Rect2(1050, 34, 142, 52)
const GOLD := Color("ffdc94")
const MINT := Color("82f7e3")
const ROSE := Color("ff91ab")
const Day := preload("res://shared_day.gd")
var page := 0
var joined_day := 0
var day_time := 0.0
var origin := {}
var hit := false
var paused := false
var target := Vector2.INF
var flash := 0.0
const TRANSFER := 0.48
var transfer_left := 0.0
var trace_time := 0.0
var trace_start := Vector2.ZERO
var trace_end := Vector2.ZERO
var connected := false
var sparks := []
var stride := preload("res://mage_stride.gd").new()

func reset():
	page = 0
	joined_day = 0
	day_time = 0
	origin = {}
	hit = false
	paused = false
	target = Vector2.INF
	flash = 0
	trace_time = 0
	transfer_left = 0
	sparks.clear()
	stride.reset()

func walkable(g, p: Vector2, radius: float) -> bool:
	return FIELD.grow(-radius).has_point(p) if not origin.is_empty() else g.on_floor(p, radius)

func start(g):
	origin = {"player": g.player, "clone": g.double_position, "active": g.double_active, "charge": g.double_recharge}
	# Replay the direction at arena scale, keeping both ends in reach.
	var axis: Vector2 = g.past_mage.recalled_axis
	var reach := lerpf(166, 120, absf(axis.y))
	g.player = FIELD.get_center() - axis * reach
	g.double_position = FIELD.get_center() + axis * reach
	g.double_active = true

func leave(g):
	var past = g.past_mage
	if origin.is_empty():
		past.teamed = true
		g.announce83("I’ll cover you. Swap for a joint volley!" if g.options84.english else "“이번엔 내가 뒤를 봐줄게.”  ·  교대하면 합동 마법")
	else:
		g.player = origin.player
		g.double_position = origin.clone
		g.double_active = origin.active
		g.double_recharge = origin.charge
		reset()
	g.state = "play"
	g.climb_save.capture(g)

func struck(g):
	hit = true
	flash = 0.22
	g.sfx("hit")

func slot(index: int, count: int) -> Rect2:
	return Rect2(640 + (index - count * 0.5) * 92 + 4, 239, 84, 82)

func handle(g, event):
	var key: int = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not click and key == KEY_NONE: return
	var p: Vector2 = g.make_input_local(event).position if click else Vector2.INF
	var past = g.past_mage
	if origin.is_empty():
		if Day.handle(g,self,key,p): return
		for i in past.build.size():
			if key == KEY_1 + i or slot(i, past.build.size()).has_point(p):
				past.chosen = i
				g.sfx("tap")
				return
		if key == KEY_F or DUEL.has_point(p): past.challenge(g)
		elif key in [KEY_E, KEY_ESCAPE] or TEAM.has_point(p): leave(g)
	elif past.duel < 0:
		if key in [KEY_ENTER, KEY_SPACE, KEY_E, KEY_ESCAPE] or LEAVE.has_point(p): leave(g)
	elif key == KEY_ESCAPE or (not paused and PAUSE.has_point(p)) or (paused and (LEAVE.has_point(p) or key in [KEY_ENTER, KEY_SPACE])):
		paused = not paused
	elif not paused:
		if key == KEY_R or SWAP.has_point(p):
			swap(g)
		elif FIELD.has_point(p): target = p.clamp(FIELD.position + Vector2.ONE * 16, FIELD.end - Vector2.ONE * 16)

func swap(g):
	if g.double_recharge > 0: return
	var from: Vector2 = g.player
	g.player = g.double_position
	g.double_position = from
	g.double_recharge = 0.85
	target = Vector2.INF
	g.sfx("snap")
	var crossings: int = g.past_mage.duel
	g.past_mage.on_swap(g, from, g.player, false)
	connected = crossings != g.past_mage.duel
	trace_start = from
	trace_end = g.player
	trace_time = 0.65
	if connected and g.past_mage.inherited >= 0 and g.options84.skill_fx:
		transfer_left = TRANSFER

func tick(g, dt: float):
	var past = g.past_mage
	if page!=0: day_time += dt
	if paused: return
	if transfer_left > 0:
		transfer_left = maxf(0, transfer_left - dt)
		return
	if past.duel < 0: return
	flash = maxf(0, flash - dt)
	trace_time = maxf(0, trace_time - dt)
	for spark in sparks: spark.life -= dt
	sparks = sparks.filter(func(spark): return spark.life > 0)
	g.double_recharge = maxf(0, g.double_recharge - dt)
	var dir: Vector2 = g.move_input().limit_length(1)
	var before: Vector2 = g.player
	if not dir.is_zero_approx(): target = Vector2.INF
	var dest: Vector2 = before.move_toward(target, 305 * dt) if target.is_finite() else before + dir * 305 * dt
	g.player = dest.clamp(FIELD.position + Vector2.ONE * 16, FIELD.end - Vector2.ONE * 16)
	if g.player == target: target = Vector2.INF
	stride.advance(g.player - before)
	for i in range(g.shots.size() - 1, -1, -1):
		var shot: Dictionary = g.shots[i]
		if not shot.get("rival", false): continue
		shot.p += shot.v * dt
		shot.life -= dt
		if shot.p.distance_to(g.player) < 20:
			struck(g)
			g.shots.remove_at(i)
		elif shot.life <= 0 or not FIELD.has_point(shot.p): g.shots.remove_at(i)
	past.update(g, dt)

func draw(g):
	var past = g.past_mage
	var en: bool = g.options84.english
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 75, ("F%d · Memory Room" if en else "%d층 · 기억의 방") % past.floor_number, 32)
	g.cute_panel(FIELD, Color("191731ec"), Color("67588e"), 24, 2)
	if origin.is_empty() and page in Day.pages(g):
		Day.draw(g,self,en)
		return
	var mid := FIELD.get_center()
	for r in [132, 145, 193]:
		g.draw_arc(mid, r, 0, TAU, 96, Color("51426c"), 2)
	for i in 12:
		g.MoonUI.glint(g, mid + Vector2.from_angle(TAU * i / 12) * 145, 5, GOLD)
	if transfer_left > 0:
		draw_transfer(g, en)
		return
	if past.duel < 0 or paused:
		draw_choice(g, en)
		return
	var aligned: bool = past.aligned(g.player, g.double_position)
	var color := MINT if aligned else Color("b1a4ce")
	if target.is_finite():
		g.draw_circle(target, 13, GOLD, false, 2)
		g.MoonUI.glint(g, target, 6, GOLD)
	if trace_time > 0 and g.options84.skill_fx:
		var t := trace_time / 0.65
		var stroke := MINT if connected else ROSE
		g.draw_line(trace_start, trace_end, Color(stroke, t * 0.36), 16 * t)
		g.draw_line(trace_start, trace_end, Color(stroke, t), 5 * t)
	g.draw_dashed_line(g.player, g.double_position, color, 4, 11)
	for spark in sparks:
		var t: float = spark.life / 0.24
		g.draw_arc(spark.p, spark.r * (1.1 - t), 0, TAU, 36, Color(spark.color, t), 4)
	past.draw_hazard(g)
	past.draw_guide(g)
	for shot in g.shots:
		if shot.get("rival", false):
			g.draw_circle(shot.p, 9, shot.color)
			g.draw_circle(shot.p, 4, Color.WHITE)
	stride.draw(g, g.double_position, 0.19, Color(0.55, 1.75, 2.2), stride.IDLE, true, stride.SIDE)
	past.draw(g)
	g.skins.walk(g, stride, g.player, 0.19, true)
	if flash > 0: g.draw_circle(g.player, 32, ROSE, false, 4)
	var name_at: Vector2 = past.point - Vector2(0, 100)
	name_at.y = maxf(155, name_at.y)
	g.text_center_fit(name_at, "Past self" if en else "과거의 나", 154, 18, ROSE)
	g.cute_button(PAUSE, "Pause" if en else "일시정지")
	g.centered(119, ("%.1fs    ·    Cross %d/2    ·    Power %d%%" if en else "남은 시간 %.1f초    ·    관통 %d/2    ·    계승 위력 %d%%") % [past.remaining, past.duel, 65 if hit else 100], 20, GOLD)
	var tip := "Move to line up your past self" if en else "과거의 나가 교대 경로에 오도록 이동하세요"
	if past.in_field(g.player):
		tip = "Dodge the counter!" if en else "반격 범위 밖으로 피하세요!"
		if past.hazard.get("shape") == "Bolt" and past.recalled_count > 0:
			tip = "Step off your old swap line!" if en else "지난 교대선 옆으로 피하세요!"
		elif past.hazard.get("shape") == "Orbit":
			tip = "Dodge the three orbs!" if en else "세 구슬의 범위를 벗어나세요!"
		if trace_time > 0 and connected: tip = ("Hit!  " if en else "관통 성공!  ") + tip
		color = ROSE
	elif aligned:
		tip = "Swap to strike!" if en else "지금 교대하면 관통!"
		if g.double_recharge > 0:
			tip = ("Hold here · Swap in %.1fs" if en else "위치 유지 · %.1f초 뒤 교대") % (ceilf(g.double_recharge * 10) / 10)
	elif trace_time > 0 and not connected:
		tip = "Miss · Line up your past self between you and your clone" if en else "빗나감 · 나와 분신 사이에 과거의 나를 두세요"
		color = ROSE
	g.text_center_fit(Vector2(500, 632), tip, 740, 23, color)
	g.text_center_fit(Vector2(500, 668), "WASD / Tap the floor to move" if en else "WASD 또는 바닥을 눌러 이동", 700, 17, Color("d3cce8"))
	var action := "Swap" if en else "교대"
	if not g.touch.enabled: action = "R · " + action
	g.cute_button(SWAP, action if g.double_recharge <= 0 else "%.1fs" % (ceilf(g.double_recharge * 10) / 10), true, g.double_recharge <= 0)

func draw_transfer(g, en: bool):
	var past = g.past_mage
	var sp: Dictionary = past.build[past.inherited]
	var hue: Color = g.COLORS[sp.element]
	var t := 1.0 - transfer_left / TRANSFER
	var u := smoothstep(0.12, 0.88, t)
	var a: Vector2 = past.point - Vector2(0, 32)
	var b: Vector2 = g.player - Vector2(0, 32)
	var crest := a.lerp(b, 0.5) + Vector2.UP * 115
	crest.y = maxf(FIELD.position.y + 30, crest.y)
	var orb := a.bezier_interpolate(crest, crest, b, u)
	g.draw_line(trace_start, trace_end, Color(GOLD, 1.0 - t), 12 * (1.0 - t))
	g.draw_arc(a, 30 + 78 * t, 0, TAU, 48, Color(hue, 1.0 - t), 5)
	stride.draw(g, past.point, 0.19, Color(g.skins.TINT[past.skin], 1.0 - u), stride.IDLE, true)
	stride.draw(g, g.double_position, 0.19, Color(0.55, 1.75, 2.2, 0.55), stride.IDLE, true)
	g.skins.walk(g, stride, g.player, 0.19, true)
	if g.options84.particles > 0:
		for i in range(1, 8):
			var at := a.bezier_interpolate(crest, crest, b, maxf(0, u - i * 0.045))
			g.MoonUI.glint(g, at, 10 - i, GOLD if i % 2 else hue)
	g.MoonUI.medallion(g, orb, 25 + 8 * sin(PI * u), hue, true)
	g.draw_skill_icon(orb, sp.element, sp.shape, 39)
	g.centered(640, ("Spell inherited · %d%%" if en else "주문 계승 · 위력 %d%%") % past.inherited_power(), 25, GOLD)

func voice(g, en: bool) -> String:
	if paused: return ""
	var past = g.past_mage
	if origin.is_empty():
		if past.recalled_count > 0:
			return ("“I pierced %d in one swap and still fell. Beat my counter and I’ll trust you with my spell.”" if en else "“한 번에 %d마리를 꿰뚫고도 여기서 쓰러졌어. 내 반격을 넘으면 이 주문을 맡길게.”") % past.recalled_count
		return "“I fell here. Show me you can go further, and my spell is yours.”" if en else "“난 여기서 쓰러졌어. 나보다 멀리 갈 수 있다는 걸 보여 주면 내 주문을 줄게.”"
	if past.inherited < 0:
		return "“Next time, watch where I aim.”" if en else "“아직 늦지 않았어. 다음엔 내가 어디를 노리는지 잘 봐.”"
	if joined_day in Day.LINES: return Day.LINES[joined_day][4][int(en)]
	return "“Take my spell. Bring our apprentice home.”" if en else "“내 주문을 가져가. 우리 조수를 꼭 데려와 줘.”"

# Two ends of the same thread. Winning lets the remembered light cross the gap.
func draw_thread(g, hero: Vector2, rival: Vector2):
	var won: bool = not origin.is_empty() and g.past_mage.inherited >= 0
	var t: float = fposmod(g.anim_time*0.52,1.0) if g.options84.skill_fx else 0.5
	for side in [-1,1]:
		var start := (hero if side < 0 else rival) - Vector2(0,32)
		var finish := Vector2(640 + side * (0 if won else 14),414)
		var bend := Vector2(start.x - side*135,414)
		var tint := MINT if side < 0 else ROSE
		var prev := start
		for i in range(1,25):
			var u := i/24.0
			var point := start.bezier_interpolate(bend,bend,finish,u)
			g.draw_line(prev,point,Color(tint,0.40),2,true)
			prev = point
		var pulse := start.bezier_interpolate(bend,bend,finish,t)
		g.MoonUI.glint(g,pulse,5,Color(tint,sin(t*PI)))
		g.MoonUI.glint(g,finish,5,GOLD if won else tint)

func draw_choice(g, en: bool):
	var past = g.past_mage
	var spell: Dictionary = past.build[past.prize()]
	var name: String = g.ELEMENTS[spell.element] + " " + spell.shape if en else g.atelier.NAMES[spell.element][g.ATTACK_TYPES.find(spell.shape)]
	var title := "Choose a spell to inherit" if en else "계승할 주문을 고르세요"
	var line := "Swap through your past self twice in 10s to inherit the spell" if en else "결투는 10초 안에 교대로 과거의 나를 두 번 관통하면 승리해요"
	var detail := "Or team up for 12s and swap for a joint volley" if en else "협력하면 12초 동안 함께 싸우고 교대할 때 합동 마법을 써요"
	if paused:
		title = "Paused" if en else "결투 일시정지"
		detail = "Move out of the counter, then line up the second swap" if en else "첫 관통 후 반격을 피하고 다시 교대할 위치를 잡으세요"
	elif not origin.is_empty():
		var won: bool = past.inherited >= 0
		title = ("Spell inherited!" if en else "결투 승리 · 주문 계승!") if won else ("Time up" if en else "시간 종료 · 계승 실패")
		line = ("Full swap casts at %d%%" if en else "완충 교대 시 계승 주문을 %d%% 위력으로 시전해요") % past.inherited_power() if won else ("The spell stays in memory" if en else "이번에는 주문을 계승하지 못했어요")
		detail = "Return to the same floor with your HP intact" if en else "기존 체력 그대로 같은 층에서 모험을 이어가요"
	if not paused:
		g.text_center_fit(Vector2(640,116),voice(g,en),954,19,ROSE)
	g.centered(180, title, 25, GOLD)
	var hero := Vector2(318, 348)
	var rival := Vector2(962, 348)
	if not paused: draw_thread(g,hero,rival)
	for at in [hero, rival]:
		var hue := MINT if at == hero else ROSE
		g.draw_arc(at, 52, 0, TAU, 48, Color(hue, 0.25), 2)
		g.draw_line(at - Vector2(62, 0), at + Vector2(62, 0), hue, 3)
	stride.draw(g, hero, 0.29, g.skins.tint(g), stride.IDLE)
	g.skins.charm(g, hero, 0.29, g.meta.skin)
	stride.draw(g, rival, 0.29, g.skins.TINT[past.skin], stride.IDLE, true)
	g.skins.charm(g, rival, 0.29, past.skin)
	g.text_center_fit(hero + Vector2(0, 34), "You" if en else "현재의 나", 188, 18, MINT)
	g.text_center_fit(rival + Vector2(0, 34), "Past self" if en else "과거의 나", 188, 18, ROSE)
	if origin.is_empty():
		if not Day.pages(g).is_empty():
			g.cute_button(Day.OPEN,("Compare memories" if en else "기억 비교")+("" if g.touch.enabled else " · M"))
		var record := "Spells from your last climb" if en else "지난 등반에서 내가 쓰던 주문"
		if past.recalled_count > 0 and spell.shape == "Bolt":
			record = "They’ll counter along your old swap line" if en else "지난번 교대 방향을 따라 반격해요"
		g.centered(215, record, 17, Color("d3cce8"))
		if past.recalled_count > 0 and spell.shape == "Bolt":
			var axis: Vector2 = past.recalled_axis
			var tip := Vector2(962, 188) + axis * 16
			g.draw_line(tip - axis * 32, tip, GOLD, 3)
			for side in [-1, 1]:
				g.draw_line(tip, tip - axis.rotated(side * 0.6) * 11, GOLD, 3)
		for i in past.build.size():
			var sp: Dictionary = past.build[i]
			var box := slot(i, past.build.size())
			var active: bool = i == past.prize()
			var shade: Color = g.COLORS[sp.element]
			var rim := GOLD if active else Color("73689b")
			g.cute_panel(box, Color("211c38").lerp(shade, 0.26 if active else 0.07), rim, 12, 3 if active else 1)
			g.draw_skill_icon(box.get_center() - Vector2(0, 8), sp.element, sp.shape, 41)
			g.text_center_fit(box.get_center() + Vector2(0, 29), "Lv.%d" % sp.power, 70, 16, rim)
			if not g.touch.enabled: g.text_center_fit(box.position + Vector2(13, 19), str(i+1), 15, 14, Color.WHITE)
			if active: g.MoonUI.glint(g, box.end - Vector2(7, 74), 8, GOLD)
		var pattern := "Diamond" if en else "마름모 반격"
		if spell.shape == "Bolt" and past.recalled_count > 0: pattern = "Swap line" if en else "교대선 반격"
		if spell.shape == "Orbit": pattern = "Three orbs" if en else "세 구슬 반격"
		g.text_center_fit(Vector2(640, 359), name, 340, 22, GOLD)
		g.text_center_fit(Vector2(640, 391), pattern, 340, 18, ROSE)
	else:
		g.MoonUI.medallion(g, Vector2(640, 282), 44, g.COLORS[spell.element], true)
		g.draw_skill_icon(Vector2(640, 282), spell.element, spell.shape, 58)
		g.text_center_fit(Vector2(640, 378), "%s Lv.%d" % [name, spell.power], 340, 22, GOLD)
	g.centered(452, line, 21, Color.WHITE)
	g.centered(490, detail, 19, MINT)
	if origin.is_empty():
		g.cute_button(DUEL, ("" if g.touch.enabled else "F · ") + ("Duel for the spell" if en else "결투로 주문 계승"), true)
		g.cute_button(TEAM, ("" if g.touch.enabled else "E · ") + ("Fight together" if en else "함께 싸우기"))
		g.centered(664, "No HP loss · Flawless 100% / Hit 65%" if en else "결투 중 체력 손실 없음 · 무피해 계승 100% / 피격 시 65%", 18, GOLD)
	else:
		g.cute_button(LEAVE, ("Resume" if en else "결투 계속") if paused else ("Continue" if en else "모험 계속"), true)
