extends RefCounted

const TROPHY_TIME: = 2.3
var trophy: = 0.0
var seconds: = 0.0
var clean: = false
var group_time: = 0.0
var group_count: = 0
var active_group: = false
var beat: = 0.0
var burst_time: = 0.0
var burst_count: = 0
var burst_element: = 0
var burst_cooldown: = 0.0
const CROWD_HOLD: = 0.35
var crowd_left: = 0.0
var swarm_left: = 0.0

const LOSS_TIME: = 0.64
var loss_left: = 0.0
var loss_total: = 0.0
var guarded: = false

func hit(g, loss: float, absorbed: float):
	if loss <= 0 and absorbed <= 0: return
	var guard: = loss <= 0
	var amount: = absorbed if guard else loss
	var fresh: = loss_left <= LOSS_TIME - 0.24 or guarded != guard
	if fresh:
		loss_total = 0
		loss_left = LOSS_TIME
	guarded = guard
	loss_total += amount
	if fresh:
		g.hit_flash = 0.18
		if not guard and amount >= 1.0 and g.touch.enabled: g.touch.buzz(g)



func loss_position(g, at: Vector2) -> Vector2:
	var avoid: Array[Rect2] = []
	if g.double_active:
		avoid.append(Rect2(g.cues.screen(g, g.double_position) - Vector2(38, 70), Vector2(76, 82)))
	if g.boss_spawned:
		for p in g.compass.goals:
			var radius: = 41 if g.seal_locked else 68
			avoid.append(Rect2(g.cues.screen(g, p) - Vector2.ONE * radius, Vector2.ONE * radius * 2))
	for delta in [Vector2(0, -82), Vector2(-100, -43), Vector2(100, -43), Vector2(0, 58)]:
		var base: Vector2 = at + delta
		var box: = Rect2(base - Vector2(46, 36), Vector2(92, 54))
		if box.position.x < 6 or box.end.x > g.W - 6 or box.position.y < 8 or box.end.y > g.H - 8: continue
		if overlaps(box, avoid) or g.compass.under_control(g.touch, base): continue
		var covered: = false
		for mask in g.compass.MASKS:
			if box.intersects(mask):
				covered = true
				break
		if not covered: return base + Vector2.UP * 18 * (1 - loss_left / LOSS_TIME)

	return Vector2.INF

func draw_loss(g):
	if loss_left <= 0 or g.state != "play": return
	var d = g.draw_target
	var tint: = Color("72ebff") if guarded else Color("ff6478")
	var pulse: = smoothstep(0, 0.18, g.hit_flash)
	var at: Vector2 = g.cues.screen(g, g.player)
	if pulse > 0 and g.options84.glow and not guarded:
		for i in 6:
			d.draw_rect(Rect2(4 * i, 4 * i, g.W - 8 * i, g.H - 8 * i), Color(tint, 0.44 * pulse * (1 - i / 6.0)), false, 4)
	if pulse > 0:
		for side in [-1, 1]:
			var p: = at + Vector2(side * (54 - 16 * pulse), -24)
			var edge: = PackedVector2Array([p + Vector2(side * 9, -13), p, p + Vector2(side * 9, 13)])
			d.draw_polyline(edge, Color("20142d", pulse), 9)
			d.draw_polyline(edge, Color(tint, pulse), 5)
	if not g.options84.numbers: return
	var center: = loss_position(g, at)
	if not center.is_finite(): return
	var fade: = smoothstep(0, 0.14, loss_left)
	g.cute_panel(Rect2(center - Vector2(45, 17), Vector2(90, 34)), Color(Color("17162f"), fade), Color(tint, fade), 14, 2)
	var icon: = center - Vector2(26, 0)
	var pixels: = ["11111", "10001", "10001", "01110", "00100"] if guarded else ["01010", "11111", "11111", "01110", "00100"]
	for y in 5:
		for x in 5:
			if pixels[y][x] == "1":
				d.draw_rect(Rect2(icon + Vector2(x - 2, y - 2) * 3, Vector2(3, 3)), Color(tint, fade))
	var value: = str(roundi(loss_total)) if loss_total >= 1 else ("<1" if loss_total < 0.1 else "%.1f" % loss_total)
	g.text_center_fit(center + Vector2(9, 7), ("−" if not guarded else "") + value, 61, 21, Color(Color.WHITE, fade))

func reset():
	crowd_left = 0
	swarm_left = 0
	loss_left = 0
	loss_total = 0
	guarded = false
	beat = 0
	trophy = 0
	group_time = 0
	group_count = 0
	active_group = false
	burst_time = 0
	burst_count = 0
	burst_cooldown = 0

func tick(dt: float):
	crowd_left = maxf(0, crowd_left - dt)
	swarm_left = maxf(0, swarm_left - dt)
	loss_left = maxf(0, loss_left - dt)
	beat = maxf(0, beat - dt)
	trophy = maxf(0, trophy - dt)
	group_time = maxf(0, group_time - dt)
	burst_time = maxf(0, burst_time - dt)
	burst_cooldown = maxf(0, burst_cooldown - dt)

func crowd_mode(nearby: int, visible: int) -> bool:

	if nearby >= 4: crowd_left = CROWD_HOLD
	if visible >= 22: swarm_left = CROWD_HOLD
	return crowd_left > 0 or swarm_left > 0

func victory(duration: float, flawless: bool):
	reset()
	seconds = duration
	clean = flawless
	trophy = TROPHY_TIME

func defeated(g, element: int):
	if not g.endless_mode or g.boss_spawned or g.exit_open or trophy > 0: return
	if group_time <= 0:
		group_count = 0
		active_group = false
		group_time = 0.45
	group_count += 1
	if group_count == 4 and burst_cooldown <= 0:
		active_group = true
		burst_cooldown = 1.15
		burst_time = 0.94
		burst_element = clampi(element, 0, 5)
	if active_group:
		burst_count = group_count
		if group_count in [4, 8, 16]:
			beat = 0.22
			burst_time = 0.94

func boss_face(feet: Vector2, h: float) -> Rect2:
	return Rect2(feet - Vector2(h * 0.38, h * 0.86), Vector2(h * 0.76, h * 0.85))


func boss_label(g, feet: Vector2, height: float, side: int) -> Vector2:
	var offset: = clampf(height * 0.38 + 65, 90, 169)
	var best: = feet + Vector2(side * offset, - height * 0.71)
	var best_score: = - INF
	for lift in [0.71, 0.48]:
		for sign_x in [side, - side]:
			var p: = feet + Vector2(sign_x * offset, - height * lift)
			var center: = p + Vector2.UP * 22
			if g.compass.covered(g.cues.screen(g, center)): continue
			var distance: = center.distance_squared_to(g.player + Vector2.UP * 32)
			if g.double_active: distance = minf(distance, center.distance_squared_to(g.double_position + Vector2.UP * 32))
			for mob in g.enemies:
				if not mob.boss: distance = minf(distance, center.distance_squared_to(mob.p + Vector2.UP * 24))
			if distance > 53 * 53: return p
			if distance > best_score:
				best_score = distance
				best = p
	return best


func number(g, e: Dictionary, amount: float, critical: bool):
	if not g.options84.numbers or amount <= 0: return
	var item: Dictionary = e.get("_damage_label", {})
	if item.get("life", 0) > 0.35:
		item.total += amount
		item.crit = item.crit or critical
		item.text = str(maxi(1, roundi(item.total)))
		return
	if g.damage_texts.size() >= 100: return
	var side: int = - int(e.get("_side", 1))
	e["_side"] = side
	item = {"p": e.p + Vector2(side * 19, - e.r * 2 - 10 - (12 if side < 0 else 0)), "total": amount, "text": str(maxi(1, roundi(amount))),
		"life": 0.65, "crit": critical, "damage": true, "drift": side,
		"major": e.get("boss", false) or e.get("elite", false)}
	if e.get("boss", false):

		var h: float = g.boss_release.head
		item.face = boss_face(e.p, h)
		item.p = boss_label(g, e.p, h, side)
		item.drift = signf(item.p.x - e.p.x)
	e["_damage_label"] = item
	g.damage_texts.append(item)

func number_offset(t: Dictionary) -> Vector2:
	var rise: = 1.0 - clampf(t.life / 0.65, 0, 1)
	return Vector2(t.get("drift", 0) * 12, -31) * rise

func number_size(t: Dictionary) -> int:
	var rise: = 1.0 - clampf(t.life / 0.65, 0, 1)
	return (25 if t.crit else 19) + roundi(5.0 * maxf(0.0, 1.0 - rise * 4.0))

func overlaps(area: Rect2, taken: Array[Rect2]) -> bool:
	for box in taken:
		if area.intersects(box): return true
	return false



func visible_numbers(g, bounds: Rect2, crowded: bool, boss_feet: = Vector2.INF) -> Array:
	if not g.options84.numbers: return []
	if g.damage_texts.is_empty(): return []
	if not crowded and not boss_feet.is_finite() and g.damage_texts.size() < 8: return g.damage_texts
	var chosen: = []
	var taken: Array[Rect2] = [Rect2(g.player - Vector2(38, 74), Vector2(76, 85))]
	if g.double_active: taken.append(Rect2(g.double_position - Vector2(38, 74), Vector2(76, 85)))


	if boss_feet.is_finite():
		taken.append(boss_face(boss_feet, g.boss_release.head))
		if g.seal_locked:
			for p in g.seal_view.points:
				taken.append(Rect2(p - Vector2(46, 55), Vector2(92, 100)))
			if g.seal_prompt.action != g.seal_prompt.NONE:
				taken.append(Rect2(g.seal_prompt.point - Vector2(44, 48), Vector2(88, 92)))
		elif g.swap_path.flank_point.is_finite():
			taken.append(Rect2(g.swap_path.flank_point - Vector2(46, 53), Vector2(92, 90)))
	var focus: bool = boss_feet.is_finite() and swarm_left > 0 and (g.seal_locked or g.boss_link.in_focus(g))
	for rank in [2, 1, 0]:
		for t in g.damage_texts:
			var priority: = 2 if t.get("major", false) else (1 if t.crit else 0)
			if rank != priority or t.life <= 0.025 or not bounds.has_point(t.p): continue


			if focus and t.get("damage", false) and not t.get("major", false):
				if not t.crit or g.near_mages(t.p, 125) or t.p.distance_squared_to(boss_feet) < 155 * 155: continue
			var size: = number_size(t)
			var width: float = g.font.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			var pad: = 20 if t.crit else 10
			var box: = Rect2(t.p + number_offset(t) - Vector2(width * 0.5 + pad, size + 3), Vector2(width + pad + 10, size + 10))
			if overlaps(box, taken): continue
			taken.append(box)
			chosen.append(t)
			if t.has("face"): taken.append(t.face)
	return chosen

func portal(g):
	var elapsed: = TROPHY_TIME - trophy
	if trophy <= 0 or elapsed >= 1.55: return
	var id: int = g.tower_echo.region(g.tower_floor())
	var tint: = Color(g.tower_echo.CRESTS[id][3])
	var d = g.draw_target
	var center: = Vector2(0, -39)
	var n: int = [8, 16, 24][int(g.options84.particles)]
	for i in n:
		var t: = clampf((elapsed - 0.055 * (i % 5)) / 1.25, 0, 1)
		if t <= 0 or t >= 1: continue
		var a: = TAU * i / n + 1.5 * t
		var ray: = Vector2.from_angle(a) * Vector2(1, 0.76)
		var radius: = 33 + (68 + i % 4 * 14) * sin(PI * sqrt(t))
		var p: = (center + ray * radius + Vector2.UP * 41 * sin(PI * t)).round()
		var color: = tint if i % 2 else Color("ffdd87")
		var alpha: = minf(1, 4 * sin(PI * t))
		d.draw_line(p - ray * 8, p, Color(color, alpha * 0.65), 3)
		g.evolution.glint(d, p, 4, 3 + i % 4, color, alpha)
		d.draw_rect(Rect2(p - Vector2.ONE, Vector2(3, 3)), Color(Color.WHITE, alpha))

func legacy_caption(g, id: int) -> String:
	var move: String = g.inheritance.NAMES[id]
	return "분신이 배운 기술 · %s Lv.%d" % [move, g.inheritance.ranks[id]]

func legacy_width(g) -> int:
	return 350 if g.options84.english else 332

func hud(g):
	if not g.endless_mode or g.boss_spawned: return
	if trophy > 0 and g.exit_open:
		var id: int = g.tower_echo.region(g.tower_floor())
		var color: = Color(g.tower_echo.CRESTS[id][3])
		var y: = roundf(16 - 100 * (1 - smoothstep(0, 0.18, TROPHY_TIME - trophy) * smoothstep(0, 0.21, trophy)))
		var card: = Rect2(465, y, 350, 68)
		g.cute_panel(card, Color("171b36"), color, 19, 2)
		if g.crown.id >= 0: g.crown.stamp(g, g.crown.id, Vector2(511, y + 34), 50, 1)
		else: g.tower_echo.stamp(g, id, Vector2(511, y + 34), 42)
		var title: String = g.boss_title()
		var result: = title + " 격파"
		if g.pincer.victory:
			result = (g.ui_text(title) + " · Twin KO") if g.options84.english else title + " · 협공 격파"
		g.text_center_fit(Vector2(665, y + 29), result, 255, 21, Color("fff0ce"))
		var line: = "%d층   ·   %.1f초" % [g.tower_floor(), seconds]
		if g.crown == g.upper and g.upper.reward > 0: line = "첫 정복 · 비전 핵 +%d" % g.upper.reward
		elif g.crown == g.sovereign and g.sovereign.reward > 0: line = "첫 정복 · 비전 핵 +%d" % g.sovereign.reward
		elif clean: line += "   ·   무피해"
		g.text_center_fit(Vector2(665, y + 52), line, 250, 15, color)
		id = g.boss_legacy()
		if id in g.inheritance.slots:
			var width: = legacy_width(g)
			var left: = 640 - width * 0.5
			g.pixel_hud_panel(Rect2(left, y + 72, width, 35), color, true, 0.97)
			g.inheritance.stamp(g, id, Vector2(left + 23, y + 89), 25, 1)
			g.text_center_fit(Vector2(652, y + 95), legacy_caption(g, id), width - 52, 15, color)
	elif burst_time > 0 and not g.exit_open and g.notice_time83 <= 0 and g.floor_intro <= 0:
		var t: = 0.94 - burst_time
		var y: = roundf(52 - 12 * smoothstep(0.55, 0.94, t))
		var c: = Color(g.evolution.PALETTE[burst_element][0])
		var a: = smoothstep(0, 0.23, burst_time)
		var tier: = 2 if burst_count >= 16 else (1 if burst_count >= 8 else 0)
		var pulse: = sin(PI * beat / 0.22)
		var tint: = Color("ffda83") if tier == 2 else c
		var box: = Rect2(522, y - 23, 236, 46).grow(3 * pulse)
		g.cute_panel(box, Color("171b36", a * 0.96), Color(tint, a), 18, 1 + tier)
		if tier > 0 and g.options84.particles > 0:
			for side in [-1, 1]:
				for i in tier + 1:
					var q: = Vector2(640 + side * (132 + 14 * i + 7 * pulse), y + (-6 if i % 2 else 5))
					g.evolution.glint(g.draw_target, q, 4, 6 - i, tint, a)
		g.evolution.spirit(g, Vector2(549, y + 2), burst_element, mini(4, 1 + burst_count / 4), 43 + 5 * pulse, a)
		var label: = ("%d down" if g.options84.english else "%d마리 동시 처치") % burst_count
		g.text_center_fit(Vector2(665, y + 7), label, 177, 17 + tier + roundi(3 * pulse), Color("fff0cb", a))
