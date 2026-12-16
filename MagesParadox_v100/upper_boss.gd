extends "res://crown_boss.gd"
const BOOK: = preload("res://highlands.gd")
var art: = BOOK.new()
var k: = -1
var final: = false
var reward: = 0
var wave: = 0
var center: = Vector2.ZERO
var direction: = Vector2.RIGHT
var charge: = 0.0
var armed: = false
var passed: = false
var ink_axis: = Vector2.ZERO

var dives: = preload("res://sky_dives.gd").new()
var strokes: = preload("res://archive_strokes.gd").new()
var archive: = preload("res://archive_trials.gd").new()
var archive_art: = preload("res://archive_trial_art.gd").new()
var sky: = preload("res://sky_trials.gd").new()
var sky_art: = preload("res://sky_trial_art.gd").new()
var badge: = preload("res://seal_trials.gd").new()

func configure(floor_number: int):
	k = (floor_number - 121) / 3
	id = k % 5
	final = k % 10 == 9
	hard = final or k % 10 >= 5 or floor_number > 180
	reward = 0
	wave = 0
	echo_delay = -1

func title() -> String: return BOOK.DATA[k][1]
func element() -> int: return BOOK.DATA[k][11]
func arrive(g, e):
	e.major_clock = 1.65
	if not final: return
	g.region_music.select(49 + k / 10)
	g.phase_guard = 1.25
	g.boss_hit_grace = 1.25
	g.sfx("boss")
	g.burst(e.p, 150, Color(BOOK.DATA[k][10]))

func award(g):
	var token: = str(4 + k / 10)
	if not final or g.meta.royal_claims.has(token): return
	g.meta.royal_claims[token] = true
	reward = 7 + k / 10
	g.meta.cores += reward
	g.save_meta()

func stamp(g, _i: int, p: Vector2, size: float, alpha: float):
	g.draw_target.draw_texture_rect(art.sprite(k), Rect2(p - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(1, 1, 1, alpha))

func draw_boss(g, e):
	var d = g.draw_target
	var size: float = (186 if final else 147) + g.boss_phase * 7
	var rise: float = sin(g.anim_time * (2.8 + 0.12 * (k % 5))) * 6 + 10
	var pose_id := attack_pose(g, e)
	if pose_id == Pose.HOLD: rise += 4
	if pose_id == Pose.STRIKE: rise -= 4
	var diving: = dives.live(g)
	if diving: rise = dives.art.lift(dives, g.boss_counter_regions[0])
	var p: Vector2 = e.p - Vector2(0, size * 0.43 + rise)
	if not diving: p += attack_offset(g, e, pose_id)
	var gold: = Color(BOOK.DATA[k][10])
	d.draw_texture_rect(g.SOFT81, Rect2(e.p - Vector2(74, 14), Vector2(148, 28)), false, Color(0, 0, 0, 0.7))
	if diving: dives.art.trail(g, g.boss_counter_regions[0], size, gold)
	if e.get("dive_stun", false) and g.boss_exposure > 0:
		dives.art.dizzy(g, p - Vector2(0, size * 0.41))
	if final or g.seal_locked:
		for j in 8:
			var v: = Vector2.from_angle(TAU * j / 8 + g.anim_time * 0.6)
			var orb: = p + v * size * 0.56
			d.draw_rect(Rect2(orb - Vector2(4, 4), Vector2(8, 8)), gold)
			if final: d.draw_line(orb, orb + v * 13, gold, 3)
	g.boss_release.paint(g, art.sprite(k, 0, pose_id), Rect2(p - Vector2.ONE * size / 2, Vector2.ONE * size), e.p, Color("ffa6ad") if e.get("flash", 0) > 0 else Color.WHITE, 12)

const FLIGHT_LIFE: = 3.5
const MAX_SPEED_SCALE: = 1.62

func volley(g, e):
	wave += 1
	var aim: Vector2 = e.p.direction_to(g.player)
	if aim.is_zero_approx(): aim = Vector2.DOWN
	var side: = aim.orthogonal()
	var n: = 5 + k % 4 + int(g.boss_phase) + 2 * int(final)
	var flip: = 1 if wave % 2 else -1
	for i in n:
		var step: = i - (n - 1) * 0.5
		var wing: = 1 if i % 2 else -1
		var origin: Vector2 = e.p
		var ray: = aim
		var speed: = 178.0 + 12 * int(g.boss_phase)
		var flight: = ""
		var turn_rate: = 0.0
		match k:
			0:
				origin += side * (step * 40 + signf(step) * 35)
				speed += absf(step) * 13
			1:
				ray = aim.rotated(TAU * i / n)
				turn_rate = flip * 1.42
			2:
				origin += side * step * 46
				ray = origin.direction_to(g.player)
				speed = clampf(origin.distance_to(g.player) / 1.3, 118, 275)
			3:
				origin += side * step * 50
				flight = "rain"
			4:
				ray = aim.rotated(step * 0.19)
				speed += absf(step) * 28
				flight = "return"
			5:
				ray = aim.rotated(wing * 0.68 + step * 0.09)
				turn_rate = - wing * 0.81
			6:
				ray = aim.rotated(TAU * i / n + wave * 0.31)
				flight = "flare"
			7:
				origin += side * step * 42
				flight = "zigzag"
				turn_rate = wing * 0.62
			8:
				ray = aim.rotated(step * 0.1)
				turn_rate = step * 0.26
			9:
				ray = aim.rotated(wing * 0.54 + step * 0.15)
				flight = "dive"
				turn_rate = - wing * 0.54
			10:
				ray = aim.rotated(step * 0.34)
				speed = 260
				flight = "ink"
			11:
				origin += side * wing * 95
				ray = aim.rotated(step * 0.12)
				flight = "fold"
				turn_rate = - wing * 0.89
			12:
				ray = aim.rotated(step * 0.075)
				speed = 122 + i * 31
				flight = "flicker"
				turn_rate = wing * 0.35
			13:
				ray = aim.rotated(step * 0.18 + flip * 0.38)
				turn_rate = - flip * 0.68
				speed += i * 13
			14:
				ray = aim.rotated(TAU * i / n)
				flight = "tide"
				turn_rate = wing * 0.7
			15:
				ray = aim.rotated(TAU * i / n + wave * 0.2)
				flight = "web"
			16:
				origin += side * step * 46 - aim * absf(step) * 32
				speed = 235
			17:
				ray = aim.rotated(step * 0.31)
				flight = "split"
				turn_rate = wing * 0.64
			18:
				ray = aim.rotated(step * 0.26)
				flight = "rewind"
				speed = 215
			19:
				ray = aim.rotated(TAU * i / n + wave * 0.24)
				flight = "riddle"
				turn_rate = wing * flip * 1.12
		if origin.distance_to(g.player) < 84: origin = e.p
		var shot: = {"p": origin, "v": ray * speed * g.BOSS_PROJECTILE_SPEED, "life": FLIGHT_LIFE, "r": 8, "damage": 20 + g.boss_phase * 3, "color": Color(BOOK.DATA[k][10]), "element": element(), "shape": "Bolt", "boss_shot": true, "hostile": true}
		if not flight.is_empty() or turn_rate != 0:
			shot.flight = flight
			shot.initial = shot.v
			shot.turn = turn_rate
		g.shots.append(shot)
	g.boss_clock = 2.25 - 0.2 * g.boss_phase
	g.sfx("cast")


func steer(shot: Dictionary, dt: float):
	shot.v = velocity_at(shot, FLIGHT_LIFE - shot.life + dt * 0.5)

func velocity_at(shot: Dictionary, t: float) -> Vector2:
	var angle: float = shot.turn * t
	var scale: = 1.0
	match shot.flight:
		"rain": scale = lerpf(0.32, MAX_SPEED_SCALE, smoothstep(0.48, 1.1, t))
		"return": scale = 1 - 2 * smoothstep(1.1, 1.65, t)
		"flare": scale = 0.46 + 1.02 * smoothstep(0.85, 1.05, t)
		"zigzag": angle = shot.turn * sin(t * 5.0)
		"dive":
			angle = shot.turn * smoothstep(0.3, 1.0, t)
			scale = 0.55 + smoothstep(0.7, 1.1, t)
		"ink": scale = 1.0 - 0.9 * smoothstep(0.55, 1.4, t)
		"fold": angle = shot.turn * smoothstep(0.68, 0.98, t)
		"flicker": angle = shot.turn * sin(t * 7)
		"tide": angle = shot.turn * sin(t * 2.5)
		"web": scale = 0.07 + 0.93 * (1 - smoothstep(0.72, 1, t) + smoothstep(1.86, 2.1, t))
		"split": angle = shot.turn * smoothstep(0.46, 0.91, t)
		"rewind": scale = 1 - smoothstep(0.86, 1.1, t) - smoothstep(1.65, 1.9, t)
		"riddle": angle = shot.turn * (1.15 - absf(t - 1.15))
	return Vector2(shot.initial).rotated(angle) * scale



const FLIGHT_HZ: = 30
func flight_track(shot: Dictionary) -> PackedVector2Array:
	if not shot.has("track"):
		var points: = PackedVector2Array([Vector2.ZERO])
		for i in ceili(FLIGHT_LIFE * FLIGHT_HZ):
			points.append(points[i] + velocity_at(shot, (i + 0.5) / FLIGHT_HZ) / FLIGHT_HZ)
		shot.track = points
	return shot.track

func on_track(track: PackedVector2Array, age: float) -> Vector2:
	var t: = clampf(age, 0.0, FLIGHT_LIFE) * FLIGHT_HZ
	var i: = mini(floori(t), track.size() - 2)
	return track[i].lerp(track[i + 1], t - i)

func future_point(shot: Dictionary, seconds: float) -> Vector2:
	var track: = flight_track(shot)
	var age: float = FLIGHT_LIFE - shot.life
	return shot.p + (on_track(track, age + seconds) - on_track(track, age))

func signature(g, e):
	var first: int = g.biome_marks82.size()
	var p: Vector2 = g.player
	var axis: Vector2 = e.p.direction_to(p)
	if axis.is_zero_approx(): axis = Vector2.DOWN
	var n: = 5 + k % 3 + int(g.boss_phase)
	for j in n:
		var t: = j / float(n - 1)
		var v: = Vector2.from_angle(t * TAU + wave * 0.58)
		var q: = p
		var delay: = 1.03 + j * 0.22
		var r: = 74.0
		var hole: = 0.0
		match k:
			0: q += axis.orthogonal() * (t - 0.5) * 520
			1: q += v * 145
			2: q = p.lerp(g.double_position, t) if g.double_active else p + axis * t * 310
			3: q += Vector2(96 * (j % 3 - 1), 90 * (j / 3 - 1))
			4:
				r = 88 + j * 48
				hole = maxf(0, r - 62)
			5: q += axis.rotated(sin(t * TAU) * 1.6) * t * 310
			6: q += v * (1 - t) * 270
			7: q += Vector2(64 if j % 2 else -64, (t - 0.5) * 540)
			8: q += v * 185 * (1 if j % 2 else 0.4)
			9: q += axis.orthogonal() * sin(t * TAU) * 195 + axis * (t - 0.5) * 460
			10:
				q += axis * t * 240
				r += t * 65
			11: q += Vector2((t - 0.5) * 500, absf(t - 0.5) * 390)
			12: q += Vector2(100 * cos(PI * j), sin(t * TAU) * 200)
			13: q += Vector2((t - 0.5) * 490, (t - 0.5) * 490 * (1 if j % 2 else -1))
			14:

				var pair: = j / 2
				q += axis.orthogonal() * (1 if j % 2 else -1) * maxf(0, 255 - 83 * pair)
				q += axis * (62 if pair % 2 else -62)
				delay = 1.12 + pair * 0.53
				r = 65 + 8 * pair
			15: q += v * (220 if j % 2 == 0 else 95)
			16: q += Vector2(j % 2 * 145 - 72, j / 2 * 110 - 165)
			17: q += axis.rotated(PI * (t - 0.5)) * 155
			18: q += axis * (1 - t) * 330
			19: q += v * (240 - t * 220)
		g.add_biome_mark82(q, r, delay, 0.26, Rect2(), 22 + g.boss_phase * 2, hole)
	if final:
		for side in [-1, 1]:
			var size: = Vector2(980, 64) if k == 9 else Vector2(64, 980)
			var loc: Vector2 = p + Vector2(size.y, size.x).normalized() * side * 133
			g.add_biome_mark82(loc, 0, 2.55, 0.3, Rect2(loc - size / 2, size), 28)
	for j in range(first, g.biome_marks82.size()): g.biome_marks82[j].major = true
	g.register_boss_marks(first, element())
	g.boss_pattern_hit = false
	g.endless_variation_active = true
	g.mirror.armed_cast = -1
	e.major_clock = 7.4 - 0.5 * g.boss_phase
	e.major_casting = true
	g.boss_clock = 2.4

func begin(g, e):
	e.erase("dive_stun")
	trace.clear()
	count = 0
	goal = 3 if final or k in [3, 8, 11, 16] else 2
	turn = 1 if g.boss_phase == 1 else -1
	center = g.player
	for i in 140:
		var ok: = true
		for j in 16:
			if not g.on_floor(center + Vector2.from_angle(j * TAU / 16) * 194, 24):
				ok = false
				break
		if ok: break
		center = center.move_toward(Vector2(640, 390), 26)
	center = badge.clear_center(g, center)
	badge.hub = center


	var sprite: Rect2 = g.seal_view.silhouette(g, Vector2.ZERO)
	var exclusion: = Rect2(center - sprite.end, sprite.size).grow(218)

	exclusion = exclusion.grow_individual(0, 400, 0, 400)
	var facing: = 0.0 if center.x <= g.player.x else PI
	var reach: float = g.swap_path.RANGE - 70
	var seat: = waypoint(g, g.player, facing, reach, badge.obstacles(g), exclusion)
	if seat.is_finite(): e.p = seat
	else: g.seal_view.reserve(g, e, g.seal_view.zone([center], 218))
	reset_step(g)

func reset_step(g):
	ink_axis = Vector2.ZERO
	armed = false
	passed = false
	charge = 0
	timer = 0
	direction = Vector2.from_angle(k * 0.57 + turn * count * 2.1 + g.boss_phase * 0.45)
	start = center - direction * 139
	target = center + direction * 139
	if k < 10: sky.reset(self)
	else: archive.reset(self)

const SUN_RADIUS: = 64.0
func moving(ahead: = 0.0) -> Vector2:
	return center + direction.rotated((timer + ahead) * turn * 1.24) * 136



func catch_point() -> Vector2:
	return moving().lerp(moving(hold_time()), 0.5)

func stroke_axis() -> Vector2:
	return ink_axis.orthogonal() if armed else direction


func swap_fits(g, origin: Vector2, end: Vector2) -> bool:
	if k < 10: return sky.fits(self, origin, end)
	return archive.fits(g, self, origin, end)

func ready(g) -> bool:
	return g.double_active and g.phase_guard <= 0 and g.double_recharge <= 0 and swap_fits(g, g.player, g.double_position)

func swapped(g, origin: Vector2):
	if not g.seal_locked or g.phase_guard > 0 or not swap_fits(g, origin, g.player): return
	if k < 10:
		sky.swapped(g, self, origin)
	else:
		archive.swapped(g, self, origin)

func hold_time() -> float: return 0.47

func update(g, e, dt: float) -> bool:
	timer += dt
	if not g.double_active: return false
	if k == 9: return sky.fleet(g, self, dt)
	if k >= 10: return archive.tick(g, self, e, dt)
	if not sky.tick(g, self, dt): return false
	return score(g, e, sky.reward_point(self))

func score(g, e, at: Vector2) -> bool:
	g.burst(at, 66, Color(BOOK.DATA[k][10]))
	g.add_spell_visual(at, element(), "reflection", 1, 0.38, e.p - at)
	count += 1
	g.double_recharge = minf(g.double_recharge, 0.35)
	g.sfx("ward" if count >= goal else "chain")
	if count >= goal: return true
	reset_step(g)
	return false

func seal_caption() -> String:
	var label: String = sky.label(self) if k < 10 else archive.label(self)

	var shown: = mini(goal, count + int(passed and k >= 10))
	return "%s  %d/%d" % [label, shown, goal]

func meter() -> float:
	var progress: = sky.progress if k < 10 else archive.progress
	if passed and k >= 10 and count < goal: progress = 1
	return clampf((count + progress) / goal, 0, 1)

func goals() -> Array:
	return sky.goals(self) if k < 10 else archive.goals(self)

func pad_radius() -> float:
	if k >= 10: return archive.radius(self)
	return sky.VANE if k == 1 else 58 if k == 7 else 55


func clone_pad(g) -> Vector2:
	if k >= 10: return archive.destination(g, self)
	var m: = k
	if m == 1:
		if not armed: return moving()
		return target if g.player.distance_to(start) <= sky.VANE else start
	if m == 6:
		if g.player.distance_to(moving()) <= SUN_RADIUS: return center
		return catch_point()
	if m == 2:
		if sky.flight > 0: return Vector2.INF
		return target if armed or g.pads.occupied(g, start, 55) else start
	if m == 7: return target if g.player.distance_to(start) <= 58 else start
	if m == 5 and not armed and g.player.distance_to(start) > 55: return start
	return Vector2.INF

func clone_on_pad(g) -> bool:
	if not g.double_active: return false
	var dest: = clone_pad(g)
	if k == 6:
		if dest == center: return g.double_position.distance_to(center) <= SUN_RADIUS
		return g.double_position.distance_to(moving()) <= SUN_RADIUS and g.double_position.distance_to(moving(hold_time() - charge)) <= SUN_RADIUS
	return dest.is_finite() and g.double_position.distance_to(dest) <= pad_radius()

func assist(g, point: Vector2) -> Vector2:
	if not g.seal_locked or not g.double_active: return point
	var dest: = clone_pad(g)
	if not dest.is_finite(): return point
	var m: = k
	if m == 1:
		if point.distance_to(dest) > sky.VANE + 16: return point
	elif m == 6:
		if point.distance_to(center) <= SUN_RADIUS: dest = center
		elif point.distance_to(moving()) <= SUN_RADIUS or point.distance_to(catch_point()) <= 36: dest = catch_point()
		else: return point
	elif k >= 10:
		for p in archive.anchors(self):
			if point.distance_to(p) < point.distance_to(dest): dest = p
		if point.distance_to(dest) > pad_radius() + 10: return point
	else:
		var use_start: = point.distance_to(start) < point.distance_to(target)
		if not use_start and m == 5: return point
		dest = start if use_start else target
		if point.distance_to(dest) > pad_radius() + 10: return point
	if dest.distance_to(g.player) > g.swap_path.RANGE or not g.on_floor(dest, 13): return point
	return dest

func socket(g, p: Vector2, radius: float):
	var d = g.draw_target
	var occupied: bool = g.pads.occupied(g, p, radius)
	var tint: Color = g.pads.tint(occupied)
	var rim: = Color("16132c")
	var shape: = PackedVector2Array()
	for j in 9: shape.append(p + Vector2.from_angle(PI * (j + 0.5) / 4) * radius)
	d.draw_colored_polygon(shape.slice(0, 8), Color(tint, 0.04 if occupied else 0.08))
	g.seal_art.inset(g, p, radius, occupied)
	d.draw_polyline(shape, rim, 8)
	d.draw_polyline(shape, tint, 4 if occupied else 2)
	for j in 4:
		var ray: = Vector2.from_angle(j * PI / 2)
		var tip: = p + ray * (radius + 5 + 3 * sin(g.anim_time * 5))
		if occupied: d.draw_rect(Rect2(tip - Vector2(4, 4), Vector2(8, 8)), Color.WHITE)
		else: badge.arrow(d, tip, - ray, tint)

func draw_floor(g):
	if k < 10: sky_art.floor_marks(g, self, sky)
	else: archive_art.floor_marks(g, self, archive)

func draw_seal(g, _e):
	if k < 10: sky_art.draw(g, self, sky)
	else: archive_art.draw(g, self, archive)
