extends RefCounted

const GOLD := Color("ffda87")
const ICE := Color("82e8ff")
const MINT := Color("85ffe3")
const ROSE := Color("ff849d")
const INK := Color("18142c")
const PALE := Color("d6cefc")

static func sovereign(g, m, p: Vector2, scale: float):
	var record: Dictionary = g.meta.lord
	var id := int(record.skin)
	var tint: Color = Color.WHITE
	var face := p - Vector2(0, 162 * scale)
	var beat: float = g.anim_time if g.options84.skill_fx else 0.0
	var hue := MINT if m.mode == m.OPEN else GOLD
	for s in [-1, 1]:
		for i in 3:
			var base := face + Vector2(s*90, 40+i*21) * scale
			var tip := face + Vector2(s*(365-i*58), -190+i*146+18*sin(beat*3+i)) * scale
			var ridge := base.lerp(tip, 0.55) - Vector2(0, 62*scale)
			g.draw_colored_polygon(PackedVector2Array([base, ridge, tip, base.lerp(tip, 0.48)+Vector2(0, 27*scale)]), Color("60429c"))
			g.draw_polyline(PackedVector2Array([base, ridge, tip]), hue, 2)
			g.MoonUI.glint(g, tip, scale*22, hue)
	g.draw_circle(face, 192*scale, Color("332257"))
	g.draw_arc(face, 192*scale, 0, TAU, 64, hue, 2)
	for i in 8:
		var a := i * TAU / 8 + beat*0.32
		g.draw_arc(face, 207*scale, a, a+0.51, 12, PALE, 2)
	var frame := 2 if m.mode == m.CAST and not m.paused else 0
	m.stride.part(g, p, scale, tint, m.stride.REGIONS[frame], m.stride.FEET[frame], m.active() and m.hero.x < p.x)
	g.skins.staff.draw(g,p,scale,id,frame,m.active() and m.hero.x < p.x)
	var crown := p - Vector2(0, 437*scale)
	for s in [-1,1]:
		g.draw_polyline(PackedVector2Array([crown, crown+Vector2(s*63,0)*scale, crown+Vector2(s*92,-66)*scale, crown+Vector2(s*31,-27)*scale, crown-Vector2(0,93)*scale]), GOLD, 3)
	g.MoonUI.glint(g, crown-Vector2(0,48)*scale, 20*scale, Color.WHITE)

static func menu(g, m, en: bool):
	var record: Dictionary = g.meta.lord
	g.cute_panel(Rect2(168, 125, 944, 422), Color("18152df5"), Color("9572be"), 26, 2)
	sovereign(g, m, Vector2(389, 425), 0.43)
	g.text_center_fit(Vector2(389, 487), ("Floor %d · %d pts" if en else "%d층   ·   %d점") % [record.floor, record.score], 325, 21, GOLD)
	var heading := "Your strongest build" if en else "역대 최강의 나"
	if m.paused: heading = "Paused" if en else "일시정지"
	elif m.mode == m.WON: heading = "Crown shattered" if en else "기억의 지배자 격파"
	elif m.mode == m.LOST: heading = "Time up" if en else "시간 종료"
	if m.mode == m.LOST and m.life == 0: heading = "Defeated" if en else "도전 실패"
	g.text_center_fit(Vector2(813, 183), heading, 518, 29, GOLD)
	var n: int = record.build.size()
	for i in n:
		var sp: Array = record.build[i]
		var at := Vector2(813 + (i-(n-1)*0.5)*95, 252)
		g.MoonUI.medallion(g, at, 32, g.COLORS[int(sp[0])], true)
		g.draw_skill_icon(at, int(sp[0]), sp[1], 41)
		g.text_center_fit(at+Vector2(0, 57), "Lv.%d" % sp[2], 86, 16, PALE)
	var detail := ("Total spell levels  %d" if en else "주문 레벨 합계  %d") % record.total
	if record.best_ms > 0: detail += ("   ·   Best %.2fs" if en else "   ·   최고 %.2f초") % (record.best_ms/1000.0)
	g.text_center_fit(Vector2(813, 348), detail, 484, 18, ICE)
	var lines := ["Dodge red, then swap through the boss.", "On seals, place your clone on blue.", "Move to gold and swap. Break six bars in 45s."] if en else ["붉은 공격을 피한 뒤 교대로 보스를 관통하세요", "봉인 때는 파란 발판에 분신을 놓고", "금빛 발판에서 교대하세요. 45초 안에 6칸 격파!"]
	if m.mode == m.WON or m.mode == m.LOST:
		lines[0] = ("Broken  %d / 6    ·    %.2fs" if en else "격파  %d / 6    ·    %.2f초") % [m.broken, m.LIMIT-m.left]
		lines[1] = ("First clear  +%d shards" if en else "첫 격파 보상  파편 +%d") % m.reward if m.reward > 0 else ("Your climb is untouched" if en else "등반 기록과 체력은 그대로예요")
		if m.save_error: lines[1] = "Save failed · Reward not saved" if en else "저장 실패 · 기록과 보상을 저장하지 못했어요"
		lines[2] = "Try again for free" if en else "파편 소모 없이 재도전할 수 있어요"
	for i in 3: g.text_center_fit(Vector2(813, 402+i*38), lines[i], 535, 19, MINT if i==1 else Color.WHITE)
	g.cute_button(m.EXIT, "Title" if en else "타이틀로")
	var action := "Challenge" if en else "도전하기"
	if m.paused: action = "Resume" if en else "계속하기"
	elif m.mode != m.PREVIEW: action = "Retry" if en else "다시 도전"
	g.cute_button(m.START, action + ("" if g.touch.enabled else "   Enter"), true)
	var note := "Free challenge · Climb save unaffected" if en else "무료 도전 · 진행 중인 등반은 그대로 유지돼요"
	if not g.meta.lord_paid: note += ("   ·   First win +%d shards" if en else "   ·   최초 승리 파편 +%d") % m.PRIZE
	g.centered(695, note, 17, GOLD)

static func draw(g, m):
	var en: bool = g.options84.english
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 70, "Lord of Memories" if en else "기억의 지배자", 31)
	if not m.active() or m.paused:
		menu(g, m, en)
		return
	g.cute_button(m.PAUSE, "Pause" if en else "일시정지")
	g.text_center_fit(Vector2(191, 65), "%.1f s" % m.left, 156, 24, ROSE if m.left < 10 else GOLD)
	for i in 3: g.MoonUI.glint(g, Vector2(154+i*37, 99), 12, ROSE if m.life > i else Color("4f4267"))
	for i in m.STEPS:
		var r := Rect2(349+i*98, 97, 92, 15)
		g.cute_panel(r, Color("37304f") if i < m.broken else GOLD if i%3==2 else ROSE, INK, 5, 1)
		if i%3==2: g.MoonUI.glint(g, r.get_center(), 7, INK)
	g.cute_panel(m.FIELD, Color("17162ded"), ROSE if m.flash > 0 else Color("68509e"), 20, 2)
	for radius in [96, 146, 182, 189]:
		g.draw_arc(m.CENTER, radius, 0, TAU, 96, Color("443565"), 2)
	for i in 16: g.MoonUI.glint(g, m.CENTER + Vector2.from_angle(i*TAU/16)*182, 5, Color("9678c8"))
	var hint: String
	var color := ROSE
	if m.target.is_finite() and m.hero.distance_to(m.target) > 5:
		g.draw_circle(m.target, 11, GOLD, false, 2)
		g.MoonUI.glint(g, m.target, 5, GOLD)
	if m.mode == m.SEAL:
		color = GOLD
		var blue: Vector2 = m.CENTER - m.axis
		var gold: Vector2 = m.CENTER + m.axis
		g.draw_dashed_line(blue, gold, GOLD, 2, 8)
		for p in [blue, gold]:
			var hue := ICE if p == blue else GOLD
			g.draw_circle(p, m.PAD, Color(hue, 0.23))
			g.draw_circle(p, m.PAD, hue, false, 4)
			g.MoonUI.glint(g, p, 14, hue)
		if m.clone.distance_to(blue) > m.PAD:
			hint = "Stand on blue and place your clone" if en else "파란 발판에 서서 분신 배치"
		else: hint = "Go to gold and swap" if en else "금빛 발판으로 이동해 교대"
	elif m.mode == m.CAST:
		for i in m.attack.areas.size():
			var area: PackedVector2Array = m.attack.areas[i]
			var warning := ROSE if i < m.attack.primary else Color("ffad76")
			g.draw_colored_polygon(area, Color(warning, 0.15 + 0.21*(1-m.clock/m.duration)))
			var outline: PackedVector2Array = area.duplicate()
			outline.append(area[0])
			g.draw_polyline(outline, warning, 2)
		if m.broken >= 3:
			var ghost: Vector2 = 2*m.CENTER - m.boss
			m.stride.part(g, ghost, 0.19, Color("ffad76aa"), m.stride.REGIONS[2], m.stride.FEET[2], m.hero.x >= m.boss.x)
			g.draw_circle(ghost, 16, Color("ffad76"), false, 2)
		var sp: Array = m.attack.spell
		g.draw_skill_icon(Vector2(144, 626), int(sp[0]), sp[1], 43)
		g.text_center_fit(Vector2(144, 668), "Lv.%d" % sp[2], 72, 16, PALE)
		hint = "Dodge the red attack!" if en else "붉은 공격 범위에서 벗어나세요!"
		if m.broken >= 3: hint = "Mirror cast · Dodge both!" if en else "분신 동시 시전 · 두 공격을 피하세요!"
		if not m.danger(m.hero):
			hint = "Safe · Wait for the opening" if en else "안전 · 반격 기회를 기다리세요"
			color = MINT
	else:
		if g.options84.skill_fx:
			var strength := 1.0 - smoothstep(0, 0.23, m.duration - m.clock)
			if strength > 0:
				for area in m.attack.areas:
					var edge: PackedVector2Array = area.duplicate()
					edge.append(edge[0])
					g.draw_polyline(edge, Color(GOLD, strength), 5)
		var gap: Vector2 = m.boss - m.clone
		if g.options84.hints and not m.aligned() and gap.length() > 35:
			var goal: Vector2 = m.boss + gap.normalized()*104
			g.draw_dashed_line(m.boss, goal, MINT, 3, 7)
			g.draw_circle(goal, 18, MINT, false, 2)
			g.MoonUI.glint(g, goal, 11, MINT)
		color = MINT
		hint = "Line up the boss between you and your clone" if en else "본체와 분신 사이에 보스를 두세요"
	if m.aligned():
		hint = "Swap now!" if en else "지금 교대!"
		if m.cooldown > 0: hint = ("Swap in %.1fs" if en else "%.1f초 뒤 교대") % (ceilf(m.cooldown*10)/10)
		color = MINT
	g.draw_dashed_line(m.hero, m.clone, MINT if m.aligned() else PALE, 3, 10)
	sovereign(g, m, m.boss, 0.26)
	m.stride.draw(g, m.clone, 0.17, Color(0.5, 1.8, 2), m.stride.IDLE, true, m.stride.SIDE)
	g.skins.walk(g, m.stride, m.hero, 0.17)
	if m.cut > 0 and g.options84.skill_fx:
		var alpha: float = m.cut/0.34
		g.draw_line(m.cut_start, m.cut_end, Color(GOLD if m.success else ICE, alpha), 12*alpha)
		g.draw_line(m.cut_start, m.cut_end, Color(Color.WHITE, alpha), 2)
	if m.flash > 0: g.draw_circle(m.hero, 36, ROSE, false, 4)
	g.draw_rect(Rect2(112, 574, 1056*m.clock/m.duration, 5), ROSE if m.mode == m.CAST else color)
	g.text_center_fit(Vector2(469, 632), hint, 570, 21, color)
	g.text_center_fit(Vector2(469, 669), "WASD / Tap to move" if en else "WASD 또는 바닥을 눌러 이동", 530, 16, PALE)
	g.cute_button(m.PLACE, ("" if g.touch.enabled else "Q  ") + ("Place" if en else "분신 배치"))
	g.cute_button(m.SWAP, ("" if g.touch.enabled else "R  ") + ("Swap" if en else "교대"), m.aligned(), m.cooldown <= 0)
