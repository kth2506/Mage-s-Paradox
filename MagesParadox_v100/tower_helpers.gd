extends RefCounted

const COST: = 10
const QUICK_COST: = 5
const CROSS_RADIUS: = 64.0
const NAMES: = ["빗장", "금서", "혈석", "발전기", "거울", "수련 연못", "산호 종", "별실 베틀", "진주 등대", "산호 왕좌", "태엽 상자", "별똥별 화로", "극광 책장", "그믐 거울", "자정 시계"]
const TIPS: = ["적을 묶고 보호막 +6", "장착 주문을 한 번씩 시전", "체력 +5 · 주변 흡혈", "본체와 분신 동시 방전", "분신 연사 5초 · R 준비", "연꽃 폭발 · 체력 +6", "파도로 밀치고 상태 정화", "분신 연결선 관통 · R 완충", "일반 적탄 제거 · 보호막 +8", "강한 적부터 4연쇄 번개", "R 준비 · 주문 즉시 시전", "가장 강한 적에게 화염 운석", "주변 적 빙결 · 얼음 폭발", "적을 한곳에 모아 폭발", "궁극기 대기 −4초 · 둔화"]
var id: = -1
var charge: = 0
var cooldown: = 0.0
var flash: = 0.0
var casts: = 0
var point: = Vector2.ZERO

func reset():
	id = -1
	charge = 0
	cooldown = 0
	flash = 0
	casts = 0

func region(g) -> int:
	return g.island_region + 5 if g.island_region >= 0 else g.stage

func start(g):
	if not g.endless_mode or g.replay_id >= 0 or id >= 0: return
	id = region(g)
	if id >= 5:
		charge = COST
		tick(g, 0)
	g.sfx("reward")

func kill(g):
	if id >= 0 and not g.exit_open: charge = mini(COST, charge + 1)



func primed(g) -> bool:
	return id >= 0 and charge >= QUICK_COST and charge < COST and cooldown <= 0 and g.double_active and not (g.seal_locked or g.room_clear or g.exit_open)

func spans(g, a: Vector2, b: Vector2) -> bool:
	return primed(g) and g.boss_link.spans(a, b, g.gimmick_position83(), CROSS_RADIUS)

func exchange(g, a: Vector2, b: Vector2):
	if not spans(g, a, b): return
	charge = COST
	tick(g, 0)

func boss_arrived():
	if id >= 0: charge = COST

func strike(g, e: Dictionary, power: float):
	g.damage_with_leech(e, power, 0)
	e.flash = 0.16

func tick(g, dt: float):
	if id < 0: return
	flash = maxf(0, flash - dt)
	cooldown = maxf(0, cooldown - dt)
	if charge < COST or cooldown > 0 or g.seal_locked or g.room_clear or g.exit_open: return
	var origin: Vector2 = g.double_position if g.double_active else g.player
	var foes: Array[Dictionary] = []
	var strongest: Dictionary = {}
	for e in g.enemies:
		if e.hp <= 0 or minf(e.p.distance_to(g.player), e.p.distance_to(origin)) > 420: continue
		foes.append(e)
		if strongest.is_empty() or e.max > strongest.max: strongest = e
	if foes.is_empty():
		cooldown = 0.12
		return
	point = g.player
	if id in [0, 5, 9, 11, 13]: point = strongest.p
	if id in [1, 3, 4, 7, 10]: point = origin
	if id in [4, 7] and not g.double_active:
		g.double_position = g.double_landing()
		g.double_active = true
		g.double_shot_clock = 0.2
		g.double_faces_left = g.double_position.x > g.player.x
		g.past_mage.summon(g, false)
		point = g.double_position
	var power: float = g.spell_damage(g.echo_spell())
	var el: int = [1, 5, 0, 2, 5, 3, 1, 4, 4, 2, 4, 0, 1, 5, 4][id]
	var radius: float = [145, 80, 210, 190, 70, 165, 265, 60, 220, 70, 80, 165, 230, 195, 270][id]
	match id:
		0: g.shield_hp += 6
		1, 10:
			if id == 10: g.double_recharge = 0
			for spell in g.spells: g.cast(spell)
		2: g.heal(5)
		3:
			if g.double_active: g.add_spell_visual(g.player, el, "field", radius, 0.52, Vector2.RIGHT, 5, true)
		4:
			g.device.haste_left = maxf(5, g.device.haste_left)
			g.double_shot_clock = 0
			g.double_recharge = 0
		5: g.heal(6)
		6:
			g.status_burn = 0
			g.status_poison = 0
			g.status_slow = 0
		7:
			g.fill_echo()
			g.add_spell_visual(g.player, 4, "link", 1, 0.55, point - g.player)
		8:
			g.shield_hp += 8
			for i in range(g.shots.size() - 1, -1, -1):
				var shot: Dictionary = g.shots[i]
				if shot.hostile and not shot.get("boss_shot", false) and not shot.get("guardian_volley", false) and shot.p.distance_to(point) <= radius:
					g.add_spell_visual(shot.p, 4, "impact", 24, 0.25)
					g.shots.remove_at(i)
		9:
			var last: Vector2 = g.player
			var target: Dictionary = strongest
			for i in range(mini(4, foes.size())):
				g.add_spell_visual(last, 2, "link", 1, 0.45, target.p - last)
				strike(g, target, power * 1.6)
				last = target.p
				foes.erase(target)
				if foes.is_empty(): break
				target = foes[0]
				for e in foes:
					if last.distance_to(e.p) < last.distance_to(target.p): target = e
		11: g.add_spell_visual(point - Vector2(100, 180), 0, "link", 1, 0.38, Vector2(100, 180))
		14: g.ult_cooldown = maxf(0, g.ult_cooldown - 4)
	if id in [0, 2, 3, 5, 6, 7, 11, 12, 13, 14]:
		for e in foes:
			var dist: float = e.p.distance_to(point)
			if id == 3: dist = minf(dist, e.p.distance_to(g.player))
			if id == 7:
				if not g.swap_path.crosses(e, g.player, point, false, 6.0 * g.training.rank("width")): continue
			elif dist > radius + e.r: continue
			strike(g, e, power * (1.8 if id in [7, 11] else 0.85))
			if id == 11: e.burn = maxf(e.burn, 2.5)
			if e.boss: continue
			match id:
				0, 12: e.freeze = maxf(e.get("freeze", 0), 1.8)
				6: g.traits.displace(g, e, point.direction_to(e.p) * 95)
				13: g.traits.gather(g, e, point, 140)
				14: e.slow = maxf(e.slow, 3)
	g.add_spell_visual(point, el, "field", radius, 0.55, Vector2.RIGHT, 5, true)
	g.sfx("chain", 1.4)
	charge = 0
	cooldown = 3
	flash = 0.85
	casts += 1

func badge(g, index: int, center: Vector2, size: float):
	if index < 5:
		g.battle_art.patterns.stamp(g, index, center, size, 1)
	else:
		var span: = Vector2(size * 1.32, size)
		g.draw_target.draw_texture_rect(g.archipelago.texture(index - 5), Rect2((center - span / 2).round(), span.round()), false)



func platform(g, index: int, tint: Color, near: bool):
	var d = g.draw_target
	var pulse: = sin(g.anim_time * 4) * 0.5 + 0.5
	var ready: = primed(g)
	var linked: bool = ready and g.double_recharge <= 0 and spans(g, g.player, g.double_position)
	var hue: = Color("fff199") if linked else Color("99ffe3") if ready else tint
	var foot: = Vector2(0, 3)
	var dark: = Color("1c1634")
	var ring: = PackedVector2Array()
	for i in 41:
		ring.append(foot + (Vector2.from_angle(i * TAU / 40) * Vector2(69, 24)).snapped(Vector2(2, 2)))
	d.draw_colored_polygon(ring, Color(dark, 0.87))
	d.draw_polyline(ring, dark, 9)
	d.draw_polyline(ring, Color(hue, 0.86 if ready or near else 0.45), 3)
	var lift: = sin(g.anim_time * 3) * 3
	for side in [-1, 1]:
		var end: = foot + Vector2(66 * side, -14 + side * lift)
		if ready or id < 0:
			for i in 3:
				var tip: = end + Vector2(side * (10 + i * 5), -6 + 6 * i - 4 * pulse)
				d.draw_line(tip, tip + Vector2(side * (19 - 5 * i), -6), dark, 9)
				d.draw_line(tip, tip + Vector2(side * (19 - 5 * i), -6), hue, 4)
		g.compass.diamond(d, end, 13, dark)
		g.compass.diamond(d, end, 9, hue)
		g.compass.diamond(d, end + Vector2.UP * 2, 4, Color.WHITE if near or linked else hue.darkened(0.4))
		if id < 0 and g.options84.particles > 0:
			for i in 3:
				var t: = fposmod(i / 3.0 + g.anim_time * 0.46, 1)
				var q: = (end + Vector2(side * sin(t * PI) * 13, - t * 70)).round()
				g.evolution.glint(d, q, [1, 4, 0, 2, 5][index % 5], 5, hue, sin(t * PI))
	if id >= 0:
		for i in COST:
			var a: = PI * (0.06 + 0.88 * i / (COST - 1))
			var p: = (foot + Vector2(cos(a) * 68, sin(a) * 24)).round()
			g.compass.diamond(d, p, 7, dark)
			g.compass.diamond(d, p, 5, hue if i < charge or flash > 0 else Color("585373"))

func pedestal(g, index: int, near: bool):
	var d = g.draw_target
	var tint: = Color(g.archipelago.ACCENT[index - 5])
	var bob: = sin(g.anim_time * 3) * 4
	d.draw_texture_rect(g.SOFT81, Rect2(-48, -12, 96, 25), false, Color(0, 0, 0, 0.85))
	if g.options84.glow: d.draw_texture_rect(g.GLOW_ART, Rect2(-75, -113, 150, 150), false, Color(tint, 0.65 if near else 0.36))
	for row in range(4):
		var w: int = [34, 29, 24, 31][row]
		var y: = -6 - row * 6
		d.draw_rect(Rect2( - w - 2, y - 2, 2 * w + 4, 10), Color("16162b"))
		d.draw_rect(Rect2( - w, y, 2 * w, 6), tint.darkened(0.35 if row % 2 else 0.65))
		d.draw_rect(Rect2( - w, y, 2 * w, 2), tint)
	badge(g, index, Vector2(0, -52 + bob), 57)
	g.battle_art.patterns.stamp(g, index, Vector2(0, -12), 24, 1)
	for sign_x in [-1, 1]:
		g.evolution.glint(d, Vector2(39 * sign_x, -48 - sign_x * bob * 2), 4, 4, tint, 0.95)

func hud(g):
	if id < 0 or g.exit_open or g.room_clear: return
	var tint: = Color(g.tower_echo.CRESTS[id][3])
	var y: = 260 if g.active_encounter_index >= 0 else 186
	if g.device.chain or g.device.copies or g.device.ward or g.device.haste_left > 0 or g.device_pulses: y += 36
	var box: = Rect2(16, y, 204, 44)
	g.cute_panel(box, Color("181b34", 0.94), tint, 13, 2 if flash > 0 else 1)
	badge(g, id, box.position + Vector2(24, 22), 29)
	var state: = "발동!" if flash > 0 else ("준비" if charge == COST else "%d/%d" % [charge, COST])
	if primed(g) and g.double_recharge <= 0 and spans(g, g.player, g.double_position) and not g.swap_path.danger:
		state = ("Swap" if g.options84.english else "교대") if g.touch.enabled else "R"
	g.label_fit(box.position + Vector2(48, 21), NAMES[id], 98, 15, g.MOON_TEXT)
	g.text_center_fit(box.position + Vector2(173, 21), state, 52, 14, tint)
	g.draw_hud_resource(Rect2(box.position + Vector2(48, 29), Vector2(143, 5)), float(charge) / COST, tint)
	if box.has_point(g.ui_cursor.position):
		g.pixel_hud_panel(Rect2(box.position + Vector2(0, 47), Vector2(250, 32)), tint, false, 0.98)
		g.label_fit(box.position + Vector2(12, 68), TIPS[id], 226, 14, g.MOON_TEXT)
