extends RefCounted

const REGIONS: = ["반딧불 연못", "산호 종탑", "유리 별자리", "진주 등대", "조개 왕좌", "태엽 현관", "운석 화로", "오로라 서고", "일식 회랑", "천정의 시계"]
const BOSSES: = ["수련왕 개굴", "종지기 소라", "별실 나방", "진주 해마", "왕관 해파리", "태엽 토끼", "불씨 도롱뇽", "극광 올빼미", "일식 여우", "시계왕 쿠쿠"]
const SIGNATURES: = ["징검잎 세 번 뛰기", "밀물과 썰물", "별실 꿰기", "진주 나선", "해파리 촉수", "태엽 가위", "갈라진 화로", "세 장의 날개", "해를 삼킨 그림자", "자정의 시곗바늘"]
const INK: = ["214346", "423653", "302b50", "264354", "363055", "4a3b3d", "482d39", "273e48", "382c42", "373648"]
const ACCENT: = ["92e5aa", "ffba9d", "adbcff", "99e0d5", "e3acd9", "ffcd8c", "ff9d79", "9ce7d0", "ecc086", "ecdb9c"]
var keepers: = preload("res://tide_keepers.gd").new()

func height(_id: int) -> int:
	return keepers.FEET * keepers.UNIT

func texture(id: int) -> ImageTexture:
	return keepers.texture(id, keepers.IDLE)

func floor_shape(id: int, x: int, y: int) -> bool:
	match id:
		0: return x * x + 2 * y * y <= 675 or (x <= 32 and y <= 7) or (x <= 8 and y <= 20)
		1: return (x <= 28 and y <= 17 and x + y <= 38) or (x <= 33 and y <= 4)
		3: return x <= 10 or y <= 6 or (x <= 26 and y <= 10) or x * x + y * y < 530
		4: return x + 2 * y <= 50 or (x <= 30 and y <= 7)
		5: return x <= 9 or y <= 8 or (x <= 28 and y <= 15)
		6: return x * x + 3 * y * y < 810 or (x <= 5 and y <= 20)
		7: return x <= 30 and (y <= 8 or x <= 6 or absi(x - 20) <= 5)
		8: return x + y <= 32 or (x <= 22 and y <= 15)
		9: return x * x + 2 * y * y < 890 or (x <= 7 and y <= 20)
		_: return x + 2 * y <= 42 or (x <= 25 and y <= 13) or (x <= 5 and y <= 20)

func tile(target: Node2D, p: Vector2, cell: Vector2i, id: int):
	var c: = Color(ACCENT[id])
	var hash_id: = posmod(cell.x * 17 + cell.y * 31 + cell.x * cell.y, 23)
	target.draw_rect(Rect2(p, Vector2(40, 40)), Color(Color(INK[id]), 0.7))
	var q: = p + Vector2(20, 20)
	match id:
		0:
			if posmod(cell.y, 4) == 0:
				target.draw_line(p + Vector2(2, 28), p + Vector2(18, 28), Color(c, 0.26), 2)
			if hash_id < 3:
				target.draw_circle(q, 7, Color("427c65"))
				target.draw_rect(Rect2(q - Vector2(3, 6), Vector2(6, 4)), Color("f4b7cd"))
		1:
			if posmod(cell.x + cell.y, 6) == 0: target.draw_line(p, p + Vector2(40, 40), Color(c, 0.25), 3)
			if hash_id == 1:
				for offset in [-5, 0, 5]:
					target.draw_line(q + Vector2(0, 7), q + Vector2(offset * 2, -7 + absi(offset)), c, 3)
		2:
			if posmod(cell.x - cell.y, 7) == 0:
				target.draw_line(p, p + Vector2(40, 40), Color(c, 0.32), 1)
				target.draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 4)), c)
			elif hash_id == 2: target.draw_rect(Rect2(q, Vector2(2, 2)), Color("ecd9ff"))

		_:
			if posmod(cell.x + cell.y * (id - 5), 8) == 0:
				target.draw_line(p + Vector2(0, 10), p + Vector2(40, 10), Color(c, 0.22), 2)
			if hash_id < 2:
				match id:
					3:
						target.draw_arc(q, 8, 0, PI, 8, c, 2)
						target.draw_circle(q - Vector2(0, 2), 3, Color("fff0de"))
					4:
						target.draw_polyline(PackedVector2Array([q + Vector2(-8, -5), q + Vector2(-5, 5), q + Vector2(5, 5), q + Vector2(8, -5), q + Vector2(2, 0), q + Vector2(0, -6), q + Vector2(-4, 0)]), c, 2)
					5:
						target.draw_arc(q, 6, 0, TAU, 8, c, 2)
						for j in range(4): target.draw_line(q + Vector2.from_angle(j * PI / 2) * 6, q + Vector2.from_angle(j * PI / 2) * 10, c, 3)
					6:
						target.draw_line(q - Vector2(8, -7), q, c, 3)
						target.draw_circle(q, 4, Color("fed0a4"))
					7:
						for j in range(3):
							target.draw_line(q + Vector2(-7 + j * 4, 6), q + Vector2(j * 4, -6), Color(c, 0.45 + j * 0.2), 2)
					8:
						target.draw_circle(q, 7, c)
						target.draw_circle(q + Vector2(3, -2), 6, Color(INK[id]))
					9:
						target.draw_arc(q, 8, 0, TAU, 12, c, 1)
						target.draw_polyline(PackedVector2Array([q + Vector2(0, -6), q, q + Vector2(4, 2)]), c, 2)

func draw_boss(g, e: Dictionary, id: int):
	var step: float = sin(g.anim_time * (3 + id))
	var lift: = absf(step) * (7 if id == 0 else 3) + (7 if id == 2 else 0)
	if id == 0 and g.seal_locked: lift = 0
	var winding: bool = (id != 0 or not g.seal_locked) and g.boss_clock > 0 and g.boss_clock < 0.55 and g.phase_guard <= 0 and g.boss_exposure <= 0 and not e.get("major_casting", false)
	var windup: = smoothstep(0.55, 0.0, g.boss_clock) if winding else 0.0
	var release: = float(e.get("attack_release", 0)) / 0.24
	var aim: Vector2 = e.p.direction_to(g.player)
	var push: = aim * (sin(PI * release) * 10 - windup * 5)
	g.upright98((e.p + push).round(), 0, Vector2(1 + 0.09 * windup, 1 - 0.1 * windup))

	var unit: float = keepers.UNIT
	var h: = height(id)
	var tex: = keepers.texture(id, g.crown.sheet_pose(g, e, keepers.pose(g, id, winding, release)))
	var size: = tex.get_size() * unit
	var tint: = Color("ffc6d4") if e.get("flash", 0) > 0 else Color.WHITE
	g.boss_release.paint(g, tex, Rect2( - size.x / 2, - h - lift, size.x, size.y), Vector2.ZERO, tint)
	g.transform83(Vector2.ZERO)
	if winding: sigil(g, id, e.p + Vector2(0, - h * (1 - 0.1 * windup) - lift - 14), 3)

const ELEMENT: = [3, 1, 4, 1, 5, 2, 0, 4, 5, 2]


const ENDURANCE: = [1.42, 1.4, 1.28, 1.45, 1.36, 1.4, 1.46, 1.32, 1.38, 1.3]
const CADENCE: = [2.45, 2.6, 2.7, 2.8, 2.55, 2.65, 2.15, 2.5, 2.55, 2.25]
const SIGILS: = [
	["...###...", "..#hcc#..", ".#hhccc#.", "#hcc#ccs#", "#cc#ccss#", ".#sssss#.", "...###..."],
	["....##...", "...#hc#..", "..#hhcs#.", ".#hcccss#", "#hccsssc#", "#ccsss##.", ".#####..."],
	["....#....", "...#h#...", ".##hhh##.", "#chhhhhs#", ".##chc##.", "...#s#...", "....#...."],
	["..#####..", ".#hhccc#.", "#hhhhhcc#", "#hhcccss#", "#cccccss#", ".#ssss#..", "..####..."],
	["..#####..", ".#hhccs#.", ".#cc#cs#.", ".#cs#cs#.", ".#hcccs#.", "..##s##..", "...#s#..."],
	["...###...", ".##chc##.", ".#chhhc#.", "##hcsch##", ".#chhhc#.", ".##csc##.", "...###..."],
	["....#....", "..#.#c#..", ".#c#hc#..", ".#chhhc#.", "#chhhccs#", ".#cccss#.", "..#####.."],
	[".....###.", "....#hh#.", "...#hhc#.", "..#hhcs#.", "..#hcs#..", ".#cs##...", "#s#......"],
	["...####..", "..#hc#...", ".#hc#....", ".#cc#....", ".#ccs###.", "..#cccs#.", "...####.."],
	["....#....", "...#h#...", "..#hhc#..", "..#hcc#..", "..#ccs#..", ".#cccss#.", "...#s#..."]
]
var sigil_cache: = {}

func sigil(g, id: int, p: Vector2, scale: int):
	if not sigil_cache.has(id):
		var ink: = Color(ACCENT[id])
		var colors: = {"#": Color("20142f"), "h": Color("fff6d9"), "c": ink, "s": ink.darkened(0.4)}
		var image: = Image.create(9, 7, false, Image.FORMAT_RGBA8)
		for y in range(7):
			for x in range(9):
				var key: String = SIGILS[id][y][x]
				if key != ".": image.set_pixel(x, y, colors[key])
		sigil_cache[id] = ImageTexture.create_from_image(image)
	var size: = Vector2(9, 7) * scale
	g.draw_target.draw_texture_rect(sigil_cache[id], Rect2((p - size * 0.5).round(), size), false)

func draw_volley(g, shot: Dictionary):
	var p: Vector2 = shot.p
	var dir: Vector2 = shot.v.normalized()
	var tail: = dir * clampf(shot.v.length() * 0.09, 13, 29)
	g.draw_target.draw_line(p - tail, p, Color("3c183e"), 6)
	g.draw_target.draw_line(p - tail, p, Color("ff646e"), 3)
	for side in [-1, 1]:
		g.draw_target.draw_line(p - dir * 5 + dir.orthogonal() * side * 9, p + dir * 10, Color("ff817a"), 3)
	sigil(g, shot.island, p, 2)

func volley(g, boss: Dictionary, id: int):
	var aim: Vector2 = Vector2(boss.p).direction_to(g.player)
	if aim.is_zero_approx(): aim = Vector2.RIGHT
	var turn: = int(boss.get("volley_turn", 0))
	boss.volley_turn = turn + 1
	boss.attack_release = 0.24
	var advanced: bool = g.boss_phase > 0 and not g.seal_locked
	g.boss_clock = CADENCE[id] + (0.65 if g.seal_locked else 0.0)
	var side_sign: = 1 if turn % 2 else -1
	match id:
		0:
			for speed in [145, 210, 275]:
				var arc: float = (speed - 210) * 0.003 * side_sign if advanced else 0
				launch(g, boss.p, aim.rotated(arc) * speed, id)
		1:
			for side in [-1, 1]:
				var course: = aim.rotated( - side * 0.12) if advanced and turn % 2 else aim
				launch(g, boss.p + aim.orthogonal() * side * 36, course * 175, id)
		2:
			var spread: = 0.38 if not advanced else (0.25 if turn % 2 else 0.55)
			for wing in [-1, 0, 1]:
				var tip: Vector2 = boss.p + aim.orthogonal() * wing * 49
				launch(g, tip, aim.rotated(wing * spread) * 195, id)
		3:
			for i in range(5): launch(g, boss.p, aim.rotated(turn * (-0.55 if advanced else 0.45) + i * TAU / 5) * 145, id)
		4:
			for side in [-1, 1]:
				var origin: Vector2 = boss.p + aim.orthogonal() * side * (95 if advanced else 60)
				launch(g, origin, origin.direction_to(g.player) * 205, id)
		5:
			for i in range(4): launch(g, boss.p, Vector2.RIGHT.rotated(i * PI / 2 + (turn % 2) * PI / 4 + (turn * 0.2 if advanced else 0.0)) * 230, id)
		6:

			for i in (3 if advanced else 2):
				var vent: Vector2 = boss.p + aim.orthogonal() * side_sign * (28 + i * 46)
				launch(g, vent, aim.rotated(side_sign * (0.07 + i * 0.1)) * (165 + 52 * i), id)
		7:
			for i in range(3): launch(g, boss.p, aim.rotated((i + 1) * 0.19 * side_sign) * (165 + i * 34 if advanced else 205), id)
		8:
			var target: Vector2 = g.double_position if turn % 2 and g.double_active else g.player
			var path: = Vector2(boss.p).direction_to(target)
			if path.is_zero_approx(): path = aim
			for angle in [-0.14, 0.14]: launch(g, boss.p, path.rotated(angle) * 205, id)
			if advanced and turn % 2: launch(g, boss.p, aim * 160, id)
		9:
			for i in range(2): launch(g, boss.p, Vector2.UP.rotated(turn * PI / 6 + i * (PI / 2 if advanced else PI)) * 255, id)

func launch(g, origin: Vector2, velocity: Vector2, id: int):
	g.shots.append({"p": origin, "v": velocity * g.BOSS_PROJECTILE_SPEED, "life": 3.6, "r": 8, "damage": 19 + g.boss_phase * 3,
		"island": id, "color": Color(ACCENT[id]), "element": ELEMENT[id], "shape": "Bolt", "boss_shot": true, "hostile": true})

func signature(g, e: Dictionary, id: int):
	var first: int = g.biome_marks82.size()
	var aim: Vector2 = g.player
	var origin: Vector2 = e.p
	var damage: float = 27 + g.boss_phase * 4
	match id:
		0:
			var path: = origin.direction_to(aim) if origin != aim else Vector2.RIGHT
			for j in range(3):
				var p: Vector2 = g.safe_spawn(aim + path * (j - 1) * 85)
				g.add_biome_mark82(p, 65 + j * 8, 0.9 + j * 0.48, 0.28, Rect2(), damage)
				g.biome_marks82[-1]["leap"] = true
		1:
			if g.seal_locked: g.seal_view.reserve(g, e, g.seal_view.zone([aim], 211))
			var tide_delay: float = g.island_seal.SURGE_DELAY if g.seal_locked else 1.1
			g.add_biome_mark82(aim, 195, tide_delay, 0.32, Rect2(), damage, g.island_seal.EYE_RADIUS)
			if g.seal_locked:
				g.island_seal.progress = 0
				var crest: Dictionary = g.biome_marks82[-1]
				crest.surge = 1
				crest.berth = g.island_seal.ring_point(g, crest)
			g.add_biome_mark82(aim, g.island_seal.EYE_RADIUS if g.seal_locked else 93, tide_delay + g.island_seal.ECHO_DELAY, 0.34, Rect2(), damage)
			if g.seal_locked: g.biome_marks82[-1].surge = 2
		2:
			var anchor: Vector2 = g.double_position if g.double_active else origin
			g.add_biome_mark82(aim, 0, 1.1, 0.3, Rect2(aim.x - 29, g.WIDE_ARENA.position.y, 58, g.WIDE_ARENA.size.y), damage)
			g.add_biome_mark82(anchor, 0, 1.75, 0.3, Rect2(g.WIDE_ARENA.position.x, anchor.y - 29, g.WIDE_ARENA.size.x, 58), damage)
			g.add_biome_mark82(aim.lerp(anchor, 0.5), 86, 2.3, 0.32, Rect2(), damage)
		3:
			for j in range(6):
				var p: = aim + Vector2.from_angle(j * 1.15 * (-1 if g.boss_phase else 1)) * (26 + j * 18)
				g.add_biome_mark82(p, 48, 1.0 + j * 0.24, 0.3, Rect2(), damage)
		4:
			for j in range(3):
				for sign_x in [-1, 1]:
					var x: float = aim.x + sign_x * (155 - j * 52)
					var lane: = Rect2(x - 18, aim.y - 210, 36, 420)
					if g.boss_phase: lane = Rect2(aim.x - 210, aim.y + (x - aim.x) - 18, 420, 36)
					g.add_biome_mark82(aim, 0, 1.1 + j * 0.45, 0.32, lane, damage)
		5:
			for j in range(4):
				var r: = Rect2(aim - Vector2(155, 22), Vector2(310, 44)) if (j + g.boss_phase) % 2 == 0 else Rect2(aim - Vector2(22, 155), Vector2(44, 310))
				g.add_biome_mark82(aim, 0, 1 + j * 0.46, 0.25, r, damage)
		6:
			var path: = origin.direction_to(aim) if origin != aim else Vector2.RIGHT


			g.add_biome_mark82(aim, 73, 1.08, 0.26, Rect2(), damage)
			for side in [-1, 1]:
				var branch: = path.rotated(side * 0.91)
				for j in 2:
					g.add_biome_mark82(aim + branch * (100 + 90 * j), 61, 1.53 + j * 0.37, 0.64, Rect2(), damage)
		7:
			for j in range(3):
				var p: = aim + Vector2.from_angle(j * TAU / 3 + g.boss_phase * PI / 3) * 79
				g.add_biome_mark82(p, 75, 1.1 + j * 0.36, 0.3, Rect2(), damage)
		8:
			var shadow: Vector2 = g.double_position if g.double_active else origin
			g.add_biome_mark82(shadow, 154, 1.25, 0.4, Rect2(), damage, 50)
			g.add_biome_mark82(aim, 64, 1.95, 0.35, Rect2(), damage)
		9:
			for j in range(8):
				var p: = aim + Vector2.from_angle( - PI / 2 + j * TAU / 8 * (-1 if g.boss_phase else 1)) * 100
				g.add_biome_mark82(p, 49, 0.95 + j * 0.23, 0.28, Rect2(), damage)
			g.add_biome_mark82(aim, 88, 3.0, 0.34, Rect2(), damage)
	add_lap_marks(g, aim, damage)
	for j in range(first, g.biome_marks82.size()): g.biome_marks82[j].major = true
	g.register_boss_marks(first, ELEMENT[id])
	g.boss_pattern_hit = false
	g.endless_variation_active = true
	g.mirror.armed_cast = -1
	e.major_clock = 10.0
	e.major_casting = true
	g.boss_clock = 3.0

func environment_wave(g, id: int):
	var aim: Vector2 = g.player
	match id:
		0:

			g.add_biome_mark82(aim, 110, 1.25, 0.45, Rect2(), 10, 48)
		1:

			for offset in [-82, 82]:
				var lane: = Rect2(g.WIDE_ARENA.position.x, aim.y + offset - 23, g.WIDE_ARENA.size.x, 46)
				g.add_biome_mark82(aim, 0, 1.25, 0.5, lane, 11)
		2:

			var anchor: Vector2 = g.double_position if g.double_active else aim + Vector2.RIGHT * 120
			for i in range(3):
				g.add_biome_mark82(aim.lerp(anchor, i * 0.5), 38, 1.1 + i * 0.28, 0.28, Rect2(), 13)

		_:
			var axis: = Vector2.from_angle(id * 0.8 + g.biome_turn82 * 0.9)
			for j in range(2 + (id % 3)):
				g.add_biome_mark82(aim + axis * (j - 1) * 77, 42 + id, 1.1 + j * 0.35, 0.3, Rect2(), 12)

func add_lap_marks(g, aim: Vector2, damage: float):
	var lap: int = posmod(g.tower_floor() - 1, g.TOWER_SPAN) / 15
	if lap < 1: return
	var anchor: Vector2 = g.double_position if g.double_active else aim + Vector2(110, 0)
	g.add_biome_mark82(anchor, 55, 3.5, 0.32, Rect2(), damage)
	if g.tower_floor() > 90 and lap >= 1:
		g.add_biome_mark82(aim.lerp(anchor, 0.5), 95, 4.1, 0.3, Rect2(), damage, 46)
	if g.tower_floor() > 180 and lap >= 1:
		g.add_biome_mark82(aim, 0, 4.7, 0.32, Rect2(aim.x - 24, aim.y - 190, 48, 380), damage)
