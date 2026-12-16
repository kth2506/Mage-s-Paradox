extends RefCounted



const WARD: = 112.0
const FROST: = 0.64
const STORM: = 0.68
const TICK: = 0.2
const FIRE_STEP: = 43.0
const REACH: = 204.0
var patches: Array[Vector2] = []
var ages: Array[float] = []
var clock: = 0.0
var well: = Vector2.ZERO
var past: = Vector2.ZERO
var shade: = Vector2.ZERO
var glint: = 0.0
var contact: = Vector2.ZERO
var blocks: = 0
var exchanged: = false

func clear():
	patches.clear()
	ages.clear()
	clock = 0
	glint = 0
	blocks = 0
	exchanged = false

func start(g):
	clear()
	past = g.player
	if g.ult_last == 16:
		var target: Dictionary = g.nearest(g.player)
		well = g.traits.shadow_well(g, target.get("p", g.player))
	if g.ult_last == 17 and g.double_active and not g.seal_locked:
		g.double_recharge = 0

func hit(g, foe: Dictionary, ratio: float, element: int):
	if g.boss_damage_scale(foe) <= 0: return
	g.damage_with_leech(foe, g.ult_damage * ratio * (0.55 if foe.boss else 1.0), 0)
	foe.last_element = element
	foe.flash = maxf(foe.get("flash", 0.0), 0.1)

func beat(g):
	match g.ult_last:
		1:
			var radius_sq: = pow(g.ultimate_radius(1), 2)
			for s in g.shots:
				if s.hostile and not s.has("practice") and s.p.distance_squared_to(g.player) <= radius_sq:
					s.frost_time = FROST
		2:
			for e in g.enemies:
				if e.hp <= 0 or e.p.distance_squared_to(g.player) > 150 * 150: continue
				g.traits.displace(g, e, g.traits.outward_dir(g, e.p) * 71)
			g.add_player_visual(g.player, 1, "frost_wave", 150, 0.45)
		11: conduct(g)
		14:

			var element: int = g.ULT_WAVES - g.ult_pulses - 1
			shade = past
			past = g.player
			for spell in g.spells:
				if spell.element != element: continue
				var target: Dictionary = g.traits.target(g, shade, spell, g.DOUBLE_REACH)
				if target.is_empty(): break
				var copy: Dictionary = spell.duplicate()
				copy.double = true
				g.cast_companion(shade, target, copy, 0.68)
				glint = 0.66
				break

func conduct(g):

	var last: Vector2 = g.player
	var seen: Array[int] = []
	for hop in 5:
		var best: = 350.0 * 350 if hop == 0 else 190.0 * 190
		var index: = -1
		for i in g.enemies.size():
			var e: Dictionary = g.enemies[i]
			if e.hp <= 0 or e.poison <= 0 or i in seen or g.boss_damage_scale(e) <= 0: continue
			var dist: float = last.distance_squared_to(e.p)
			if dist >= best: continue
			index = i
			best = dist
		if index < 0: break
		var chosen: Dictionary = g.enemies[index]
		seen.append(index)
		chosen.venom = mini(10, int(chosen.get("venom", 0)) + 1)
		hit(g, chosen, 0.055 + hop * 0.018, 2)
		g.add_player_visual(last, 2, "arc", 1, 0.32, chosen.p - last)
		last = chosen.p

func storm_target(g) -> Dictionary:
	var foe: Dictionary = {}
	var hp: = 0.0
	var reach: = pow(g.ultimate_radius(3), 2)
	for e in g.enemies:
		if e.hp > hp and e.p.distance_squared_to(g.player) <= reach and g.boss_damage_scale(e) > 0:
			foe = e
			hp = e.hp
	return foe

func strike(g):
	var foe: = storm_target(g)
	if foe.is_empty(): return
	hit(g, foe, 0.095, 2)
	contact = foe.p
	glint = 0.34
	g.add_player_visual(contact, 2, "impact", 39, 0.24)

func add_patch(at: Vector2, life: float, limit: int):
	if patches.size() >= limit:
		patches.pop_front()
		ages.pop_front()
	patches.append(at)
	ages.append(life)

func bloom(at: Vector2):
	for q in patches:
		if q.distance_squared_to(at) < 94 * 94: return
	add_patch(at, 2.2, 6)

func field(g):
	var fire: bool = g.ult_last == 0
	var radius_sq: = 54 * 54 if fire else 87 * 87
	for e in g.enemies:
		if e.hp <= 0 or g.boss_damage_scale(e) <= 0: continue
		if g.ult_last == 16:
			if e.p.distance_squared_to(well) < REACH * REACH:
				g.traits.gather(g, e, well, 27, 14)
				e.slow = maxf(e.slow, 0.5)
			continue
		for pos in patches:
			if e.p.distance_squared_to(pos) > radius_sq: continue
			if fire:
				e.burn = maxf(e.burn, 2)
				hit(g, e, 0.028, 0)
			else:
				e.poison = maxf(e.poison, 2.4)
				e.venom = mini(10, int(e.get("venom", 0)) + 1)
				e.poison_power = maxf(e.get("poison_power", 0.0), g.ult_damage * 0.012)
				e.slow = maxf(e.slow, 0.6)
			break

func tick(g, dt: float):
	glint = maxf(0, glint - dt)
	var id: int = g.ult_last
	if id not in [0, 3, 7, 16]: return
	for i in range(ages.size() - 1, -1, -1):
		ages[i] -= dt
		if ages[i] <= 0:
			patches.remove_at(i)
			ages.remove_at(i)
	if id == 0 and (patches.is_empty() or patches.back().distance_to(g.player) >= FIRE_STEP):
		add_patch(g.player, 1.55, 9)
	clock -= dt
	while clock <= 0:
		if id == 3:
			strike(g)
			clock += STORM
		else:
			field(g)
			clock += TICK

func exchange(g, origin: Vector2):
	if exchanged or origin.distance_to(g.player) < 32: return
	exchanged = true
	glint = 0.55
	shade = origin
	contact = g.player
	for e in g.enemies:
		if e.hp <= 0: continue
		if minf(origin.distance_squared_to(e.p), g.player.distance_squared_to(e.p)) <= 135 * 135:
			hit(g, e, 0.43, 4)
	g.add_player_visual(origin, 5, "impact", 135, 0.55)
	g.add_player_visual(g.player, 4, "impact", 135, 0.55)

func block(g, shot: Dictionary, from: Vector2) -> bool:
	var edge: = WARD + float(shot.r)
	var closest: = from if from == shot.p else Geometry2D.get_closest_point_to_segment(g.player, from, shot.p)
	if closest.distance_squared_to(g.player) > edge * edge: return false
	var normal: Vector2 = g.player.direction_to(from)
	if normal.is_zero_approx(): normal = Vector2.UP
	contact = normal
	glint = 0.27
	blocks += 1
	if g.options84.skill_fx and not g.seal_locked: g.add_player_visual(g.player + normal * WARD, 4, "impact", 32, 0.25)
	return true

func ward(g, age: float):
	var d = g.draw_target
	var center: Vector2 = g.player
	var pulse: = sin(age * 4) * 0.5 + 0.5
	var gold: = Color("ffcc62")
	var warm: = Color("fff5ba")
	var flash: = glint / 0.27
	var ring: = PackedVector2Array()
	for i in 13:
		var ray: = Vector2.from_angle(i * TAU / 12 + age * 0.19)
		var p: = center + ray * WARD
		ring.append(p)
		if i == 12: break
		var side: = ray.orthogonal() * 6
		var gem: = PackedVector2Array([p - ray * 10, p + side, p + ray * 10, p - side, p - ray * 10])
		d.draw_colored_polygon(gem.slice(0, 4), gold if i % 3 else warm)
		d.draw_polyline(gem, Color("926054"), 2)
		if i % 3 == 0: g.twin.star(d, p, 13 + pulse * 4, warm)
	d.draw_colored_polygon(ring.slice(0, 12), Color(gold, 0.065 + 0.08 * flash))
	g.battle_art.trail(d, ring, gold, 0.76 + 0.22 * pulse, 4.0)
	d.draw_arc(center, WARD - 9, 0, TAU, 60, Color(warm, 0.53), 2)
	if flash > 0:
		d.draw_arc(center, WARD, contact.angle() - 0.47, contact.angle() + 0.47, 16, Color(warm, flash), 10)
		g.twin.star(d, center + contact * WARD, 13 + flash * 23, warm)

func draw(g):
	if g.ult_fx <= 0 or g.room_clear: return
	var d = g.draw_target
	if g.seal_locked:

		if g.ult_last == 15:
			for i in 8:
				var a: = i * PI / 4
				d.draw_arc(g.player, WARD, a - 0.12, a + 0.12, 5, Color("ffd879aa"), 3)
		return
	var age: float = g.ULT_DURATION - g.ult_fx
	match g.ult_last:
		0, 7:
			var fire: bool = g.ult_last == 0
			var c: = Color("ff8936") if fire else Color("89ed65")
			for i in patches.size():
				var p: = patches[i]
				var opacity: = minf(1.0, ages[i] * 2.4)
				d.draw_circle(p, 54 if fire else 87, Color(c, 0.12 * opacity))
				g.battle_art.stamp(g, g.ult_last, p + Vector2(0, -9 + 4 * sin(i + age * 7)), 36 if fire else 50, opacity)
				if not fire:
					for n in 7:
						var ray: = Vector2.from_angle(n * TAU / 7 + age * 0.5)
						g.twin.star(d, p + ray * 78, 6, Color(c, opacity))
		3:
			if glint <= 0: return
			var top: = contact - Vector2(0, 165)
			g.battle_art.trail(d, [top, contact + Vector2(-22, -69), contact + Vector2(19, -88), contact], Color("ffdf80"), glint / 0.34, 9)
		14:
			if glint <= 0: return
			var glow: = glint / 0.66
			d.draw_texture_rect_region(g.MOON_MAGE, Rect2(shade - Vector2(36, 80), Vector2(72, 60)), g.MAGE_REGIONS[1], Color(1.4, 2.3, 2.6, glow))
			g.twin.star(d, shade - Vector2(0, 87), 12, Color("e2faff", glow))
		15: ward(g, age)
		16:
			d.draw_circle(well, 41, Color("261738", 0.82))
			for arm in 4:
				var curve: = PackedVector2Array()
				for i in 18:
					curve.append(well + Vector2.from_angle(age * 3 + arm * PI / 2 - i * 0.14) * (29 + i * 10))
				g.battle_art.trail(d, curve, Color("be8cff"), 0.67, 4)
		17:
			if not exchanged and g.double_active:
				g.twin.star(d, g.player - Vector2(0, 68), 12, Color("fff1a8"))
				g.twin.star(d, g.double_position - Vector2(0, 68), 12, Color("d1a2ff"))
			elif glint > 0:
				for p in [shade, contact]:
					d.draw_arc(p, 135 * (1 - glint / 0.55), 0, TAU, 32, Color("ffe793" if p == contact else "df98ff", glint / 0.55), 7)
