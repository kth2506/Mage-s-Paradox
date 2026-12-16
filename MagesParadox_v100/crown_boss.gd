extends RefCounted
const Pursuit: = preload("res://late_pursuit.gd")

const NAMES: = ["밤송이 멧돼지", "등불 고양이", "초승 사슴", "눈꽃 펭귄", "꿈왕 아기용"]
const SIGNATURES: = ["땅울림 행진", "등불 꽃놀이", "달빛 갈래", "유빙 균열", "꿈의 파문"]
const SEAL_NAMES: = {0: "성난 발굽", 2: "사슴을 가로질러 교대"}
const INK: = ["ffac72", "ffdb72", "96efae", "91e3ff", "cbabff"]
const ELEMENT: = [0, 4, 3, 1, 5]
var trace: = preload("res://dream_trace.gd").new()
var id: = -1
var hard: = false
var timer: = 0.0
var count: = 0
var goal: = 1
var start: = Vector2.ZERO
var target: = Vector2.ZERO
var textures: = {}
var echo_delay: = -1.0
var games: = preload("res://dream_games.gd").new()
var cast_origin: = Vector2.ZERO
var turn: = 1

func configure(floor_number: int):
	id = ((floor_number - 91) / 3) % 5 if floor_number > 90 else -1
	hard = floor_number > 105
	echo_delay = -1

func element() -> int:
	return ELEMENT[id]

func title() -> String:
	return ("각성 " if hard else "") + NAMES[id]

func volley(g, e):
	var dir: Vector2 = e.p.direction_to(g.player)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var n: = 5 if hard else 3
	var speed: = 225 if hard else 190
	match id:
		0:
			for i in range(n):
				var flank: = i - n / 2
				var start: Vector2 = e.p + dir.orthogonal() * flank * 54
				g.archipelago.launch(g, start, dir * (speed + 32 * abs(flank)), 6)
		1:
			for i in range(n * 2):
				var ray: = dir.rotated(PI * i / n + g.elapsed)
				g.archipelago.launch(g, e.p + ray * 38, ray * speed, 2)
		2:
			for i in range(n):
				var offset: = dir.orthogonal() * (i - n / 2) * 60
				g.archipelago.launch(g, e.p + offset, dir * speed, 0)
		3:
			for side in [-1, 1]:
				var p: Vector2 = e.p + dir.orthogonal() * side * 90
				for i in range(n - 1): g.archipelago.launch(g, p, p.direction_to(g.player) * (speed + i * 48), 1)
		4:
			for i in range(n + 5):
				var ray: = dir.rotated(TAU * i / (n + 5))
				g.archipelago.launch(g, g.player + ray * 280, - ray * speed, 8)
	g.boss_clock = 1.95 if hard else 2.4
	g.sfx("cast")

func signature(g, e):
	var first: int = g.biome_marks82.size()
	var p: Vector2 = g.player
	var dir: Vector2 = e.p.direction_to(p)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var n: = 6 if hard else 4
	var delay: = 0.95 if hard else 1.15
	cast_origin = p
	echo_delay = delay + 0.24
	match id:
		0:
			for i in range(n):
				var spot: Vector2 = e.p.lerp(p, float(i + 1) / n)
				g.add_biome_mark82(spot, 82, delay + 0.18 * i, 0.22, Rect2(), 23)
				g.biome_marks82[-1]["leap"] = true
		1:
			g.add_biome_mark82(p, 80, delay, 0.28, Rect2(), 19)
			for i in range(n):
				g.add_biome_mark82(p + dir.rotated(TAU * i / n) * 165, 68, delay + 0.6, 0.24, Rect2(), 18)
		2:
			for i in range(n):
				for side in [-1, 1]:
					g.add_biome_mark82(p + dir.rotated(side * 0.62) * i * 76, 51, delay + i * 0.17, 0.32, Rect2(), 18)
					if i == 0: break
		3:
			for i in range(n):
				var size: = Vector2(820, 56) if i % 2 == 0 else Vector2(56, 820)
				var center: Vector2 = p + Vector2(size.y, size.x) * floori(i / 2.0) * 2.2 * (1 if i < 4 else -0.5)
				g.add_biome_mark82(center, 0, delay + i * 0.32, 0.26, Rect2(center - size / 2, size), 20)
		4:
			for i in range(4 if hard else 3):
				var r: = 85.0 + i * 95
				g.add_biome_mark82(p + dir.orthogonal() * i * 59, r, delay + i * 0.58, 0.24, Rect2(), 22, maxf(0, r - 86))
	for j in range(first, g.biome_marks82.size()): g.biome_marks82[j].major = true
	g.register_boss_marks(first, ELEMENT[id])
	g.boss_pattern_hit = false
	g.endless_variation_active = true
	g.mirror.armed_cast = -1
	e.major_clock = 7.0 if hard else 8.0
	e.major_casting = true
	g.boss_clock = 3.0



func follow_up(g, dt: float):
	if echo_delay < 0: return
	if g.seal_locked or g.boss_counter_regions.is_empty() or not g.boss_spawned or g.exit_open:
		echo_delay = -1
		return
	echo_delay -= dt
	if echo_delay > 0: return
	echo_delay = -1
	if posmod(g.tower_floor() - 1, 180) >= 90:
		Pursuit.fire(g)
		return
	var p: Vector2 = g.player
	var dir: = cast_origin.direction_to(p)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var delay: = 0.88 if hard else 1.08
	var first: int = g.biome_marks82.size()
	match id:
		0:
			for i in range(5):
				var spot: = cast_origin.lerp(p, (i + 1) * 0.2)
				g.add_biome_mark82(g.safe_spawn(spot), 64, delay + i * 0.11, 0.22, Rect2(), 17)
				g.biome_marks82[-1]["leap"] = true
		1:
			for i in range(5 if hard else 3):
				var offset: = dir.rotated(i * TAU / (5 if hard else 3)) * 135
				g.add_biome_mark82(p + offset, 57, delay, 0.22, Rect2(), 16)
			g.add_biome_mark82(p, 83, delay + 0.5, 0.25, Rect2(), 18)
		2:
			for i in range(-3, 4):
				g.add_biome_mark82(p + dir.orthogonal() * i * 75, 49, delay + absf(i) * 0.13, 0.25, Rect2(), 16)
		3:
			for i in range(2):
				var size: = Vector2(72, 850) if i == 0 else Vector2(850, 72)
				g.add_biome_mark82(p, 0, delay + i * 0.36, 0.27, Rect2(p - size / 2, size), 18)
		4:
			for i in range(3):
				var r: = 252.0 - i * 84
				g.add_biome_mark82(p, r, delay + i * 0.48, 0.24, Rect2(), 18, r - 84)
	for j in range(first, g.biome_marks82.size()):
		var mark: Dictionary = g.biome_marks82[j]
		mark.major = true
		mark.signature = true
		mark.element = ELEMENT[id]
		g.boss_counter_regions.append(mark)
	g.sfx("warning")



func waypoint(g, origin: Vector2, angle: float, span: float, avoid: Array = [], blocked: = Rect2()) -> Vector2:
	for distance in [span, span + 65.0, span - 65.0, span + 120.0]:
		for i in range(24):
			var offset: = Vector2.from_angle(angle + ceilf(i * 0.5) * (1 if i % 2 else -1) * TAU / 24) * float(distance)
			var end: = origin + offset
			if not g.on_floor(end, 20) or not g.on_floor(origin + offset * 0.5, 16): continue
			var free: = true
			for p in avoid:
				if end.distance_to(p) < 105:
					free = false
					break
			if not free: continue
			if not blocked.has_point(end): return end
	if blocked.has_area(): return Vector2.INF
	return g.safe_spawn(origin + origin.direction_to(Vector2(640, 390)) * span)

func pad_site(g, e, origin: Vector2, angle: float, span: float, avoid: Array = []) -> Vector2:
	var p: = waypoint(g, origin, angle, span, avoid, g.seal_view.silhouette(g, e.p).grow(78))
	if p.is_finite(): return p

	return waypoint(g, origin, angle, span, avoid)

func charge_from(g, e):
	g.seal_view.reserve(g, e, g.seal_view.zone([target], 80))
	start = e.p

func begin(g, e):
	trace.clear()
	echo_delay = -1
	count = 0
	goal = 2 + int(hard)
	timer = 0
	start = e.p
	target = g.player
	var inward: Vector2 = g.player.direction_to(Vector2(640, 390))
	if inward.is_zero_approx(): inward = Vector2.RIGHT
	turn = 1 if g.boss_phase % 2 else -1
	match id:
		0:
			start = waypoint(g, target, inward.angle(), 235)
			e.p = start
			charge_from(g, e)
		2:
			e.p = waypoint(g, target, inward.angle(), 115)
		1, 3, 4: games.begin(g, self, e)

func strike(g, p: Vector2, delay: float):
	g.add_biome_mark82(p, 76, delay, 0.24, Rect2(), 24)
	g.biome_marks82[-1]["dream_strike"] = true
	g.biome_marks82[-1]["major"] = true

func beat() -> float:
	return (1.15 if hard else 1.35) - 0.12 * count



const MOON_WIDTH: = 63.0
func moon_line(g, at: Vector2, p: Vector2, q: Vector2) -> bool:
	return p.distance_to(q) >= 110 and g.boss_link.spans(p, q, at, 44 if hard else 54, 50.0)

func moon_clear(p: Vector2) -> bool:
	return absf((p - trace.point).cross(trace.point.direction_to(trace.other))) >= MOON_WIDTH

func update(g, e, dt: float) -> bool:
	timer += dt
	trace.tick(self, dt)
	var remembered: = trace.active(self)
	match id:
		0:
			var wait: = beat()
			if timer < wait: return false
			var prev: Vector2 = e.p
			e.p = start.lerp(target, clampf((timer - wait) / 0.36, 0, 1))
			var closest: Vector2 = prev if prev == e.p else Geometry2D.get_closest_point_to_segment(g.player, prev, e.p)
			if closest.distance_to(g.player) < 51:
				g.take_boss_hit(15)
			elif remembered and e.p.distance_to(target) < 80:
				g.burst(e.p, 58, Color("dbb5ff"))
				g.double_recharge = 0
				count += 1
				g.sfx("ward")
			elif timer < wait + 0.36: return false
			elif not hard or count < goal - 1 or (g.double_active and g.double_position.distance_to(target) < 68):
				count += 1
				g.sfx("ward")
			else: g.sfx("warning")
			trace.clear()
			timer = 0
			target = g.player
			if count < goal: charge_from(g, e)
		1, 3, 4: return games.tick(g, self, e, dt)
		2:
			if not remembered:
				timer = 0
				return false
			timer = trace.duration - trace.remaining
			if timer < 0.82: return false
			var axis: = trace.point.direction_to(trace.other).orthogonal() * turn
			g.add_spell_visual(trace.point, 4, "link", 1, 0.48, trace.other - trace.point)
			if moon_clear(g.player):
				count += 1
				g.sfx("ward")
				if count < goal:
					var old: Vector2 = e.p
					e.p = waypoint(g, old, axis.angle(), 155)
					g.add_spell_visual(old, 3, "link", 1, 0.4, e.p - old)
			else:
				g.seal_pressure.miss(g, 12)
			timer = 0
			trace.clear()
			g.double_recharge = minf(g.double_recharge, 0.38)
	return count >= goal

func seal_caption() -> String:
	var caption: String = SEAL_NAMES[id] if SEAL_NAMES.has(id) else games.caption(self)
	if id == 2 and trace.active(self): caption = "달빛 선 밖으로!"
	return caption + "  %d/%d" % [count, goal]

func meter() -> float:
	var charge: = minf(1, timer / 0.82) if id == 2 and trace.active(self) else games.partial(self)
	return clampf((count + charge) / goal, 0, 1)

func pad(g, p: Vector2, radius: float):
	var d = g.draw_target
	var c: Color = g.pads.tint(g.pads.occupied(g, p, radius))
	d.draw_circle(p, radius, Color(c, 0.13))
	for i in range(4):
		var a: float = PI * 0.5 * i + g.anim_time * 0.42
		d.draw_arc(p, radius, a, a + 1.15, 14, c, 3)

func draw_seal(g, e):
	var d = g.draw_target
	var c: = Color(INK[id])
	match id:
		0:
			d.draw_line(start, target, Color(c, 0.24), 102)
			d.draw_dashed_line(start, target, c, 4, 14)
			if hard and count == goal - 1: pad(g, target, 68)
			else: d.draw_arc(target, 51, 0, TAU, 40, c, 3)
		1, 3, 4: games.draw(g, self, e)
		2:
			if trace.active(self):
				var safe: = moon_clear(g.player)
				var hue: = Color("88ffce" if safe else "ff886c")
				var axis: = trace.point.direction_to(trace.other)
				var a: = trace.point - axis * 160
				var b: = trace.other + axis * 160
				d.draw_line(a, b, Color("ff6f7b", 0.22), MOON_WIDTH * 2)
				for side in [-1, 1]:
					var v: Vector2 = axis.orthogonal() * side
					d.draw_dashed_line(a + v * MOON_WIDTH, b + v * MOON_WIDTH, hue, 3, 9)
					g.seal_art.arrows(d, trace.other, trace.other + v * 119, hue, fposmod(timer * 2, 1))
				g.seal_art.progress(d, trace.other + Vector2(0, 49), timer / 0.82, hue)
			else:
				var q: Vector2 = g.swap_path.seal_target(g)
				var lined: bool = g.double_active and moon_line(g, e.p, g.player, q)
				g.seal_art.thread(g, g.player, q, Color("89ffdb") if lined else c)
				if lined: g.seal_art.swap_signal(g, g.player - Vector2(0, 83))
	if id == 0:
		var fraction: = clampf(1 - timer / beat(), 0, 1)
		if fraction > 0: d.draw_arc(target, 40, 0, TAU * fraction, 44, Color.WHITE, 4)


const FACES: = [
["...a..a..a...", "..ababbaba...", "aabbbbbbbbbaa", "babbbbbbbbbab", "bbbaaaaaaabbb", ".baaaaaaaaab.", ".baakkaakkab.", ".backaaaakcab", ".bawcpppcwab.", "..awwpkpwwa..", "..baapppaab..", "...bb...bb..."],
[".a.........a.", ".aa.......aa.", ".apaa...aapa.", ".aabbbbbbbaa.", ".abbaaaaabba.", ".abaaaaaaaaa.", ".aakkaaaakka.", ".ackawpwakca.", ".aaawwwwwaaa.", "..bbaagaabb..", "..abaagaaba..", "..awwbbbwwa.."],
["w....g......w", "w.w.ggg...w.w", "www..g....www", "..ww.....ww..", "aa.wwaaaww.aa", "baaabbbbaaaab", "..aaagggaaa..", "..aakagakaa..", "..ackaaakca..", "...awwkwwa...", "...bawwwab...", "...bb...bb..."],
[".....ww......", "...w.ww.w....", "....wwww.....", "...aaaaaaa...", "..aawaaawaa..", "..awwwwwwwa..", ".aawkkwkkwaa.", ".awwcgggcwwa.", "aabwwgggwwbaa", "abbgggggggbba", ".abwwwggwwba.", "..bwwwwwwwb..", "...gg...gg..."],
["..g...w...g..", "..gg.gwg.gg..", "...ggggggg...", "...aaaaaaa...", "g.aabbaabbaa.g", "aaakawaawakaa", "abakcaaaackba", "abbawwwwwabba", ".bbawgggwabb.", "..aabwgwbaa..", "..agawwwaga..", "...bb...bb..."]]

func texture(i: int) -> Texture2D:
	if textures.has(i): return textures[i]
	var image: = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var a: = Color(INK[i])
	var palette: = {"a": a, "b": a.darkened(0.39), "p": Color("ef977f"), "k": Color("211932"), "w": Color("fff4da"), "c": Color("ff8f9d"), "g": Color("ffc34e")}
	for outline in [true, false]:
		for y in range(FACES[i].size()):
			var row: String = FACES[i][y]
			for x in range(row.length()):
				if row[x] == ".": continue
				if outline: image.fill_rect(Rect2i(x, y, 3, 3), Color("191528"))
				else: image.set_pixel(x + 1, y + 1, palette[row[x]])
	textures[i] = ImageTexture.create_from_image(image)
	return textures[i]

func stamp(g, i: int, p: Vector2, size: float, alpha: float):
	g.draw_target.draw_texture_rect(texture(i), Rect2((p - Vector2.ONE * size / 2).round(), Vector2.ONE * size), false, Color(1, 1, 1, alpha))

const Pose := preload("res://upper_portraits.gd")

# Read the same clocks as the combat simulation. An active hit takes priority
# over later warning marks during staggered attacks.
func attack_pose(g, e: Dictionary) -> int:
	if g.seal_locked or g.boss_exposure > 0 or g.phase_guard > 0 or e.get("dive_stun", false):
		return Pose.REST
	if e.get("major_casting", false):
		var remaining := INF
		var age := INF
		for mark in g.boss_counter_regions:
			if mark.active:
				age = minf(age, mark.art_span - mark.duration)
			elif mark.duration > 0:
				remaining = minf(remaining, mark.warning)
		if age < 0.14: return Pose.STRIKE
		if age < 0.24: return Pose.RETURN
		if remaining < 0.28: return Pose.HOLD
		if remaining < INF: return Pose.PREPARE
		return Pose.REST
	var release: float = e.get("attack_release", 0.0)
	if release > 0: return Pose.STRIKE if release > 0.10 else Pose.RETURN
	if g.boss_clock > 0 and g.boss_clock <= 0.43 and g.boss_clock <= e.get("major_clock", INF):
		return Pose.HOLD if g.boss_clock <= 0.18 else Pose.PREPARE
	return Pose.BREATHE if sin(g.anim_time * 4.0) > 0.45 else Pose.REST

func attack_offset(g, e: Dictionary, pose_id: int) -> Vector2:
	if not g.options84.skill_fx: return Vector2.ZERO
	var dir: Vector2 = e.p.direction_to(g.player)
	if pose_id in [Pose.PREPARE, Pose.HOLD]:
		return -dir * (8 if pose_id == Pose.HOLD else 4)
	if pose_id in [Pose.STRIKE, Pose.RETURN]:
		if not e.get("major_casting", false): dir = e.get("attack_aim", dir)
		return dir * (9 if pose_id == Pose.STRIKE else 3)
	return Vector2.ZERO

func draw_boss(g, e):
	var lift: = absf(sin(g.anim_time * (3 + id))) * 5
	var pixel: = 11.0 if hard else 10.0
	var p: Vector2 = e.p - Vector2(0, (FACES[id].size() - 6) * pixel + lift)
	var d = g.draw_target
	var c: = Color(INK[id])
	if g.options84.glow: d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(90, 90), Vector2(180, 180)), false, Color(c, 0.45))
	p += attack_offset(g, e, attack_pose(g, e))
	g.boss_release.paint(g, texture(id), Rect2((p - Vector2.ONE * 8 * pixel).round(), Vector2.ONE * 16 * pixel), e.p, Color.WHITE)
	if hard:
		for j in range(3):
			var gem: = p + Vector2((j - 1) * 20, -8 * pixel - 9 + abs(j - 1) * 7)
			d.draw_rect(Rect2(gem - Vector2(6, 6), Vector2(12, 12)), Color("593756"))
			d.draw_rect(Rect2(gem - Vector2(4, 4), Vector2(8, 8)), Color("ffda6f"))
