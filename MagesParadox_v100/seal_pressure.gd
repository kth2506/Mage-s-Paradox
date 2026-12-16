extends RefCounted


var clock: = 0.0
var beat: = 0
var region: = 0
var empowered: = false
var sweeps: = preload("res://seal_sweep.gd").new()

func begin(g):
	reset_attempts()
	beat = 0
	region = posmod(g.tower_floor() - 1, 180) / 30
	empowered = g.boss_phase > 1 or g.tower_floor() % 30 == 0 or g.tower_floor() > 180
	clock = 0.3 if empowered else 0.55

	if g.tower_floor() > 3:
		g.journey_boss_reinforce = minf(g.journey_boss_reinforce, 0.8)

func tick(g, dt: float):
	if g.summit.live(g): return
	if g.phase_guard > 0 or g.tower_floor() <= 3: return
	clock -= dt
	if clock > 0: return
	var origin: Vector2 = g.player
	var delay: = 1.3 if empowered else 1.55
	var alt: = beat % 2 == 1


	var rush: = minf(1.0, beat * 0.5) * clampf((region - 2) / 3.0, 0, 1)
	delay -= rush * 0.26
	var first: int = g.biome_marks82.size()
	if not sweeps.cast(g, beat, delay):
		regional_wave(g, origin, alt, delay)
	var clear_after: = 0.0
	for i in range(first, g.biome_marks82.size()):
		var mark: Dictionary = g.biome_marks82[i]
		mark.major = true
		mark.seal_pressure = true
		if mark.has("sweep"):
			mark.duration *= 1.2 - 0.23 * rush
			mark.art_span = mark.duration
		clear_after = maxf(clear_after, mark.warning + mark.duration)
	beat += 1

	clock = maxf(clear_after + 0.45, maxf(3.55, (4.45 if empowered else 5.25) - 0.26 * beat - 0.4 * rush))
	g.sfx("warning")

func regional_wave(g, origin: Vector2, alt: bool, delay: float):
	match region:
		0: opening_wave(g, origin, alt, delay)
		1:
			circle(g, origin, 78, delay + (0.74 if alt else 0.0))
			circle(g, origin, 200, delay + (0.0 if alt else 0.74), 108)
		2:
			lane(g, origin, alt, delay)
			lane(g, origin, not alt, delay + 0.62)
			if empowered: lane(g, origin, alt, delay + 1.24)

func lane(g, p: Vector2, horizontal: bool, delay: float):
	var size: = Vector2(860, 68) if horizontal else Vector2(68, 860)
	g.add_biome_mark82(p, 0, delay, 0.19, Rect2(p - size * 0.5, size), 16)

func circle(g, p: Vector2, radius: float, delay: float, inner: = 0.0):
	g.add_biome_mark82(p, radius, delay, 0.19, Rect2(), 16, inner)

func opening_wave(g, origin: Vector2, alt: bool, delay: float):
	var stage: int = g.stage if g.crown.id < 0 else 0
	match stage:
		1:

			var across: = absf(g.paper_direction.x) > absf(g.paper_direction.y)
			var step: = Vector2.DOWN if across else Vector2.RIGHT
			for side in [-1, 1]: lane(g, origin + step * side * 98, across, delay)
			lane(g, origin, across, delay + 0.85)
		2:

			var dir: Vector2 = g.seal_spirit.direction_to(origin)
			if dir.is_zero_approx(): dir = Vector2.RIGHT
			for j in 3: circle(g, origin + dir * (j - 1) * 100, 57, delay + j * 0.43)
		3:
			var axis: = Vector2.RIGHT if g.boss_phase == 2 else Vector2.DOWN
			for side in [-1, 1]: circle(g, g.relay_position() + axis * side * 144, 59, delay)
		4:
			circle(g, origin, 60, delay)
			circle(g, g.seal_spirit * 2 - origin, 60, delay + 0.64)
		_:
			lane(g, origin, alt, delay)
			var axis: = Vector2.RIGHT if alt else Vector2.DOWN
			for side in [-1, 1]:
				lane(g, origin + axis * side * 112, alt, delay + 0.68)


const WINDOW: = 10.0
const FRACTION: = 0.45
const FLASH: = 0.43
const WIDTH: = 38.0
var misses: = 0
var elapsed: = 0.0
var best: = 0
var milestone: = 0
var warning_left: = 0.0
var impact_left: = 0.0
var flash: = 0.0
var start: = Vector2.ZERO
var end: = Vector2.ZERO
var cuts: = PackedVector2Array()

func clear_link():
	flash = 0
	cuts.clear()

func reset_attempts():
	clear_link()
	misses = 0
	best = 0
	milestone = 0
	elapsed = 0
	warning_left = 0
	impact_left = 0

func progress(g) -> int:
	if g.crown.id >= 0: return g.crown.count
	if g.island_region == 4: return g.island_seal.lamps.count(true) - 1
	if g.island_region >= 0: return mini(g.island_seal.progress, 1)
	return g.seal_relay if g.stage != 0 else 0

func steps(g) -> int:
	if g.crown.id >= 0: return g.crown.goal
	if g.island_region == 4: return 2
	if g.island_region >= 0: return 2 if g.island_region in [1, 3, 5, 6, 7, 8, 9] else 1
	return 2 if g.stage == 3 or (g.stage == 4 and g.boss_phase == 1) else 1

func touches(p: Vector2, radius: float) -> bool:
	var near: = Geometry2D.get_closest_point_to_segment(p, start, end)
	return near.distance_squared_to(p) <= pow(WIDTH + radius, 2)



func cut(g):
	start = g.player
	end = g.double_position
	flash = FLASH
	cuts.clear()
	g.double_recharge = minf(0.35, g.double_recharge)
	if start.distance_squared_to(end) < 1: return
	for i in range(g.shots.size() - 1, -1, -1):
		var shot: Dictionary = g.shots[i]
		if not shot.hostile or shot.has("practice") or not touches(shot.p, shot.r): continue
		if cuts.size() < 8: cuts.append(shot.p)
		g.shots.remove_at(i)
	for m in g.biome_marks82:
		if not m.has("sweep") or not m.active or m.has("blocked") or m.duration <= 0: continue
		if touches(m.pos, m.radius):
			sweeps.stop(m)
			cuts.append(m.pos)

func draw_link(g):
	if flash <= 0 or not g.options84.skill_fx or start.distance_squared_to(end) < 1: return
	var d = g.draw_target
	var t: = 1 - flash / FLASH
	var fade: = 1 - smoothstep(0.25, 1, t)
	var axis: = start.direction_to(end)
	var side: = axis.orthogonal()
	var art = g.seal_art
	var color: = Color(art.MINT, fade)
	var half: = WIDTH * (1 - pow(1 - t, 4))
	var mid: = start.lerp(end, 0.5)
	d.draw_line(start, end, Color(art.MINT, 0.14 * fade), 2 * half + 1)
	d.draw_line(start, end, Color(art.INK, fade), 9)
	d.draw_line(start, end, color, 5)
	d.draw_line(start, end, Color(Color.WHITE, fade), 2)
	for sign_y: float in [-1, 1]:
		var offset: = side * half * sign_y
		var points: = PackedVector2Array([start, start.lerp(end, 0.22) + offset, mid + offset, end.lerp(start, 0.22) + offset, end])
		d.draw_polyline(points, Color(art.SKY, 0.76 * fade), 3)
		g.MoonUI.glint(g, mid.lerp(end if sign_y > 0 else start, smoothstep(0, 0.85, t)), 9, Color(Color.WHITE, fade))
	for p in cuts:
		for i in 4:
			var pt: = p + Vector2.from_angle(PI * (0.25 + i * 0.5)) * (8 + t * 34)
			d.draw_rect(Rect2(pt.round() - Vector2(3, 3), Vector2(6, 6)), color)



func partial(g) -> int:
	if g.crown == g.upper:
		if g.upper.k == 15: return g.upper.archive.shuttle
		if g.upper.k == 1: return int(g.upper.armed)
	elif g.crown == g.sovereign and g.sovereign.key == 16:
		var lit: int = g.sovereign.trial.lasso.lit
		return (lit & 1) + ((lit >> 1) & 1)
	elif g.crown == g.dream_boss and g.crown.id == 2:
		return int(g.crown.trace.active(g.crown))
	elif g.crown.id < 0:
		if g.island_region == 0: return int(g.island_seal.linked)
		if g.island_region == 6: return int(g.island_seal.committed)
	return 0

func watch(g, dt: float):
	if not g.seal_locked or g.phase_guard > 0 or g.state != "play": return
	flash = maxf(0, flash - dt)
	warning_left = maxf(0, warning_left - dt)
	impact_left = maxf(0, impact_left - dt)
	var done: = progress(g)
	if done > best:
		best = done
		milestone = 0
		elapsed = 0
		if g.tower_floor() >= 12 and g.double_active and steps(g) > 1: cut(g)
		return
	var part: = partial(g)
	if done == best and part > milestone:
		milestone = part
		elapsed = 0
		return
	elapsed += dt
	if elapsed >= WINDOW: miss(g)

func miss(g, base: = 0.0):
	if not g.seal_locked or g.phase_guard > 0: return

	if warning_left > 0 or impact_left > 0: return
	elapsed = 0
	misses += 1
	if misses < 3:
		warning_left = 0.7
		if base > 0: g.take_boss_hit(base)
		g.sfx("fracture" if misses == 2 else "warning")
		return
	misses = 0
	impact_left = 1.15
	g.take_damage(g.max_hp * FRACTION, -1, true, "봉인 붕괴", true)
	g.boss_hit_grace = g.BOSS_HIT_GRACE
	g.seal_mob_grace = 0.6
	g.impact_pulse = 1
	g.burst(g.player, 78, Color("ff6868"))
	g.sfx("slam")

func draw_attempts(g):
	if not g.seal_locked or g.phase_guard > 0: return
	var danger: = misses == 2 or impact_left > 0
	var tint: = Color("ff8978") if danger else Color("ffd78a")
	var en: bool = g.options84.english
	var label: = "Seal" if en else "봉인"
	if impact_left > 0: label = "Shattered!" if en else "봉인 붕괴!"
	elif danger: label = "Next miss −45%" if en else "다음 실패 −45%"
	elif warning_left > 0: label = "Miss" if en else "실패"
	var box: = Rect2(930 if g.cues.teaching(g) else 803, 85, 213 if danger else 148, 34)
	g.cute_panel(box, Color("281928"), tint, 14, 1)
	for i in 3:
		var p: = box.position + Vector2(18 + i * 17, 16)
		var points: = PackedVector2Array([p + Vector2.UP * 8, p + Vector2.RIGHT * 6, p + Vector2.DOWN * 8, p + Vector2.LEFT * 6, p + Vector2.UP * 8])
		if i < misses or impact_left > 0: g.draw_colored_polygon(points, Color("ff635d"))
		g.draw_polyline(points, tint, 1.5)
	g.text_center_fit(Vector2(box.position.x + box.size.x / 2 + 31, 107), label, box.size.x - 70, 16, tint)
	g.draw_rect(Rect2(box.position + Vector2(12, 29), Vector2((box.size.x - 24) * clampf(elapsed / WINDOW, 0, 1), 3)), tint)
