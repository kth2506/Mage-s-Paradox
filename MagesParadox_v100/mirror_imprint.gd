extends RefCounted


const INK: = Color("17334c")
const SKY: = Color("7affee")
const LIFE: = 0.46
const LEAD: = 1.25
var waiting: = 0.0
var saved_power: = 0.0
var preview: = false
var left: = 0.0
var shape: = {}
var source: = Vector2.ZERO
var target: = Vector2.ZERO

func reset():
	waiting = 0
	saved_power = 0
	preview = false
	left = 0
	shape.clear()

func available(g) -> bool:
	return g.star_loop.allowed(g) and g.boss_spawned and g.phase_guard <= 0

func tick(g, dt: float):
	left = maxf(0, left - dt)
	waiting = maxf(0, waiting - dt) if available(g) else 0.0

func opening(g):
	if waiting <= 0 or not available(g): return
	waiting = 0
	select(g, saved_power)

func select(g, power: float):
	if not available(g): return
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return
	if boss.get("warden_attack", "") in ["charge", "slam"] and boss.get("attack_windup", 0.0) > 0:
		if boss.has("copy_power"): return
		preview = true
		if power > 0:
			boss.copy_power = power
			waiting = 0
		return
	var first: Dictionary = {}
	for m in g.boss_counter_regions:
		if m.has("imprint") or m.get("seal", false) or m.get("lesson", false): return
		if m.has("sweep") or m.active or m.warning <= 0 or not m.get("signature", false): continue
		if first.is_empty() or m.warning < first.warning: first = m
	if first.is_empty():
		if power > 0 and g.boss_counter_regions.is_empty() and g.warden_charge_time <= 0:
			waiting = LEAD
			saved_power = power
		return
	preview = true
	if power > 0:
		first.imprint = power
		waiting = 0

func release_warden(g, boss: Dictionary):
	if not boss.has("copy_power"): return
	var power: float = boss.copy_power
	boss.erase("copy_power")
	if not available(g) or boss.hp <= 0: return
	source = g.double_position
	target = boss.p
	var rush: bool = boss.warden_attack == "charge"
	var direction: = source.direction_to(target)
	if direction.is_zero_approx(): direction = - boss.attack_aim
	var finish: = target + direction * 64
	shape = {"rush": rush, "finish": finish, "pos": target, "radius": g.WARDEN_SLAM_RADIUS, "inner": 0.0}
	left = LIFE
	for e in g.enemies:
		if e.hp <= 0 or e.get("trial83", false) or e.get("map_event", false): continue
		if rush:
			var near: = Geometry2D.get_closest_point_to_segment(e.p, source, finish) if source != finish else finish
			if near.distance_to(e.p) > boss.r + e.r: continue
		elif target.distance_to(e.p) > g.WARDEN_SLAM_RADIUS: continue
		g.damage_with_leech(e, power * (0.75 if e.boss else 1.0), 0)
		e.flash = 0.2
		e.last_element = g.mirror.REGION_ELEMENT[0]
	g.sfx("chain", 1.25)

func fire(g, m: Dictionary):
	if not available(g) or not m.has("imprint") or m.get("spent", false): return
	m.spent = true
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return
	source = g.double_position
	target = boss.p
	var center: = target
	var rect: = Rect2()
	if m.radius <= 0:
		rect = Rect2(center - m.rect.size * 0.5, m.rect.size)
	elif m.inner > 0:

		var axis: = target.direction_to(source)
		if axis.is_zero_approx(): axis = Vector2.RIGHT
		center += axis * (m.radius + m.inner) * 0.5
	shape = {"pos": center, "rect": rect, "radius": m.radius, "inner": m.inner}
	left = LIFE
	for e in g.enemies:
		if e.hp <= 0 or e.get("trial83", false) or e.get("map_event", false): continue
		if not g.mirror.inside(shape, e.p): continue
		g.damage_with_leech(e, m.imprint * (0.75 if e.boss else 1.0), 0)
		e.flash = 0.2
		e.last_element = m.element
	g.sfx("chain", 1.25)

func emblem(g, p: Vector2, alpha: float):
	var art = g.battle_art.patterns
	var box: = Rect2(p.round() - Vector2(14, 14), Vector2(28, 28))
	g.draw_target.draw_texture_rect(art.icon(art.theme(g)), box, false, Color(0.52, 1.45, 1.65, alpha))


func portrait(g, pose: int) -> Texture2D:
	if g.crown == g.upper: return g.upper.art.sprite(g.upper.k)
	if g.crown == g.sovereign: return g.sovereign.portrait(g.boss_phase if g.sovereign.final else 0)
	if g.crown.id >= 0: return g.crown.texture(g.crown.id)
	if g.island_region >= 0: return g.archipelago.texture(g.island_region)
	return g.moon_guardians.texture(g.stage, pose)

func forming(g) -> bool:
	if not available(g): return false
	for m in g.boss_counter_regions:
		if m.has("imprint") and not m.active: return true
	return false

func transformed(g) -> bool:
	if not g.options84.skill_fx or not available(g): return false
	if left > 0 and not shape.has("rush") and source == g.double_position: return true
	return forming(g)

func draw_clone(g):
	var d = g.draw_target
	var casting: bool = left > 0 and not shape.has("rush") and source == g.double_position
	var t: = 1 - left / LIFE if casting else 0.0
	var boss: Dictionary = g.mirror.boss(g)
	var foot: Vector2 = g.double_position
	var aim: Vector2 = target if casting else boss.get("p", foot)
	var dir: = foot.direction_to(aim)
	var pose: = 3 if casting and t < 0.6 else 2
	var tex: = portrait(g, pose)
	var scale_px: = maxi(2, roundi(96.0 / tex.get_height()))
	var size: = tex.get_size() * scale_px
	var lift: = 4.0 + 3 * sin(g.anim_time * 6)
	var push: = sin(PI * t) * 14 if casting else -4.0
	var center: = foot + dir * push - Vector2(0, size.y * 0.48 + lift)

	var gap: = foot.distance_to(aim)
	if gap < 144:
		var away: = aim.direction_to(foot)
		if away.is_zero_approx(): away = Vector2.RIGHT
		var shift: = away * (144 - gap)
		center += shift
		d.draw_dashed_line(foot, foot + shift, Color(SKY, 0.7), 2, 6)
		g.twin.star(d, foot, 8, SKY)

	match g.battle_art.patterns.theme(g):
		1: center.y -= 12 * sin(t * PI)
		2: center += dir.orthogonal() * sin(t * TAU) * 14
		3: center.y += 9 * sin(PI * t)
		4: center.y -= 18 * sin(PI * t)
	var rect: = Rect2((center - size / 2).round(), size)
	if dir.x < 0: rect.size.x = - size.x
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2(83, 83), Vector2(166, 166)), false, Color(SKY, 0.36))

	for side in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP]:
		d.draw_texture_rect(tex, Rect2(rect.position + side * 2, rect.size), false, Color(0.25, 1.85, 2.1, 0.27))
	d.draw_texture_rect(tex, rect, false, Color(0.34, 1.1, 1.34, 0.98))
	for i in 3:
		var phase: float = g.anim_time * 3 + TAU * i / 3
		g.twin.star(d, foot + Vector2(cos(phase) * 46, sin(phase) * 9 - 5), 5, SKY)

func draw_link(g, a: Vector2, b: Vector2, t: float, alpha: float):
	var d = g.draw_target
	var side: = a.direction_to(b).orthogonal()
	var span: = minf(a.distance_to(b) * 0.18, 44)
	var id: int = g.battle_art.patterns.theme(g)
	var style: = id if id < 5 else 1 + id % 4
	var strands: = 2 if style in [2, 4] else 1
	for n in strands:
		var line: = PackedVector2Array()
		for j in 17:
			var f: = j / 16.0
			var p: = a.lerp(b, f)
			var wave: = span * sin(PI * f)
			match style:
				1: p.y -= wave
				2: p += side * wave * (1 if n == 0 else -1)
				3: p += side * wave * 0.38 * sin(j * 2.3 + floor(t * 8))
				4: p += side * wave * sin(f * TAU + t * 5) * (1 if n == 0 else -1)
			line.append(p)
		d.draw_polyline(line, Color(INK, 0.65 * alpha), 6)
		d.draw_polyline(line, Color(SKY, 0.82 * alpha), 2.5)
		for k in 3:
			var j: = floori(fposmod(t * 1.6 + k / 3.0, 1) * 16)
			if k == 0 and style != 0: emblem(g, line[j], alpha)
			else: g.twin.star(d, line[j], 6, Color(SKY, alpha))

func draw(g):
	if not available(g): return
	var d = g.draw_target
	if g.options84.hints:
		var pending: = waiting > 0 or forming(g)
		if not pending and g.stage == 0:
			pending = g.mirror.boss(g).has("copy_power")
		if pending:
			var p: Vector2 = g.double_position - Vector2(0, 128 if transformed(g) else 86)
			emblem(g, p, 1.0)
			for side in [-1, 1]:
				g.twin.star(d, p + Vector2(side * (15 + 8 * waiting / LEAD), 6), 5, SKY)
	if left <= 0 or not g.options84.skill_fx: return
	var t: = 1 - left / LIFE
	var alpha: = 1 - smoothstep(0.32, 1, t)
	var a: = source - Vector2(0, 40)
	var b: = target - Vector2(0, 28)
	if a.distance_to(b) > 32: draw_link(g, a, b, t, alpha)
	if shape.has("rush"):
		var travel: = 1.0 - pow(1.0 - t, 4)
		var side_sign: = 1.0 if source.x >= target.x else -1.0
		var end: Vector2 = shape.finish if shape.rush else target + Vector2(side_sign * 91, 4)
		var dir: = source.direction_to(end) if shape.rush else Vector2( - side_sign, 0)
		if not shape.rush:
			var head: = end + Vector2( - side_sign * 32, -38)
			var path: = PackedVector2Array()
			for j in 12:
				var angle: = lerpf(0.1, 1.6, j / 11.0) * travel
				path.append(head + Vector2( - side_sign * sin(angle), - cos(angle)) * 48)
			d.draw_polyline(path, Color(SKY, 0.8 * alpha), 4)
			g.twin.star(d, path[-1], 11, Color(SKY, alpha))
		for i in [2, 1, 0]:
			var at: = source.lerp(end, maxf(0, travel - i * 0.13))
			if not shape.rush: at.y -= sin(travel * PI) * 72
			var tex: Texture2D = g.moon_guardians.texture(0, 2 if shape.rush or travel < 0.75 else 3)
			var box: = Rect2(at.round() - Vector2(56, 84), Vector2(-112 if dir.x < 0 else 112, 96))
			d.draw_texture_rect(tex, box, false, Color(0.36, 1.6, 1.8, alpha * (0.88 if i == 0 else 0.22)))
		if shape.rush:
			for side in [-1, 1]:
				var offset: Vector2 = dir.orthogonal() * side * 18 - Vector2(0, 20)
				d.draw_line(source + offset, end + offset, Color(SKY, alpha * 0.72), 3)
			return
	if shape.radius > 0:
		var mid: float = (shape.radius + shape.inner) * 0.5
		for i in (6 if mid > 60 else 3):
			var theta: = TAU * i / (6 if mid > 60 else 3) + t * 0.5
			emblem(g, shape.pos + Vector2.from_angle(theta) * mid, alpha)
		for radius in [shape.radius, shape.inner]:
			if radius <= 0: continue
			var n: = clampi(roundi(radius / 6.0), 10, 44)
			for i in n:
				var v: = Vector2.from_angle(i * TAU / n + t * 0.5)
				var p: Vector2 = shape.pos + v * radius
				d.draw_line(p, p - v * 15, Color(SKY, alpha * 0.8), 3)
				if i % 2 == 0: g.twin.star(d, p, 7, Color(SKY, alpha))
	else:
		var axis: = Vector2.RIGHT if shape.rect.size.x > shape.rect.size.y else Vector2.DOWN
		var half: float = minf(shape.rect.size.x, shape.rect.size.y) * 0.5
		var length: = minf(720, maxf(shape.rect.size.x, shape.rect.size.y) * 0.5)
		for i in range(-8, 9):
			emblem(g, target + axis * (i + t) * length / 9, alpha)
		for side in [-1, 1]:
			var p: Vector2 = target + axis.orthogonal() * side * half
			d.draw_line(p - axis * length, p + axis * length, Color(INK, alpha), 7)
			d.draw_line(p - axis * length, p + axis * length, Color(SKY, alpha), 3)
			for j in range(-10, 11):
				g.twin.star(d, p + axis * length * (j + side * t) / 11, 7, Color(SKY, alpha))
