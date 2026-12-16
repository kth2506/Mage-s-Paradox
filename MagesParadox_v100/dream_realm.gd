extends RefCounted


const NAMES: = ["도토리 숲길", "초롱 거리", "버들 달못", "눈송이 여울", "잠든 별바다",
	"가시 단풍골", "여우불 야시장", "녹각 정원", "유빙 협곡", "꿈왕의 옥좌",
	"산들 선착장", "풍차 들판", "우편 비행장", "뭉게 양떼목장", "증기 정비소", "하늘덩굴 정원", "금빛 전망대", "천둥 구름길", "오색 종착역", "하늘왕의 기함", "잉크 갯벌", "접힌 책장", "촛불 회랑", "깃펜 복도", "물속 자료실", "봉인 인쇄소", "활자 공장", "금서 보관실", "지워진 연대기", "끝없는 마지막 장"]
var upper_maps: = preload("res://upper_maps.gd").new()

const PAL: = [
	["254039", "6d4937", "172527", "af693c", "ffd487"],
	["35203c", "713040", "1c182e", "cf5a47", "ffe184"],
	["153941", "30554f", "102337", "4baf93", "edffa2"],
	["255077", "467796", "172947", "85bcdc", "d4ffff"],
	["1e1c47", "403071", "100f2e", "846ddf", "f7caef"],
	["49212c", "7d3c30", "271627", "ed603d", "ffcc55"],
	["182843", "30496c", "12162e", "42bfc5", "ffbb89"],
	["19392e", "4e5535", "112720", "94b95a", "ffebae"],
	["113252", "265583", "101733", "40a4ce", "83fff4"],
	["2f1b49", "572864", "1b1226", "c58953", "ffe496"]]
const CHARMS: = [
	[".....a...", "..aaaaa..", ".abbbbba.", "aaaaaaaaa", ".bbbabba.", ".bbbaaa..", "..baaaa..", "...aaa...", "....a...."],
	["...aaa...", "..bbbbb..", ".aabaaba.", "abbbbbbba", "abbbbbbba", ".aabaaba.", "..bbbbb..", "....a....", "...aba..."],
	["....bb...", "...ba....", "..ba...b.", ".baa.....", ".baa.....", ".baaa...b", "..baaaaa.", "...bbbb.."],
	["....b....", ".a..b..a.", "..abbba..", "..baaab..", "bbbaaabbb", "..baaab..", "..abbba..", ".a..b..a.", "....b...."],
	["....b....", "...aba...", "...aba...", ".aabbbaa.", "bbbaaabbb", ".aabbbaa.", "...aba...", "...aba...", "....b...."],
	["....a....", "..a.ab.a.", "a.aaabaaa", "aaabbbaaa", ".aaabaaa.", "..aabaa..", ".a..b..a.", "....b...."],
	[".....bb..", "....baa..", "..b.baa..", ".aabaaa.b", ".aaabaaab", "aaabbbaaa", ".aabbbba.", "..aaaaa.."],
	["b...b...b", "ba.aba.ab", "baa...aab", ".bbb.bbb.", "...aba...", "..aabaa..", ".aabbbaa.", "...aba..."],
	["....b....", "...bba...", "..abbba..", ".aaabbaa.", ".aaabbaa.", "..aaaba..", "...aba...", "....a...."],
	["....b....", "b..aba..b", "ba.aba.ab", "baabbbaab", ".baaaaab.", ".bbbabbb.", ".aaaaaaa."]]
var index: = -1
var colors: Array[Color] = []
var tiles: Dictionary = {}
var charm: Texture2D
var grove: = preload("res://dream_grove.gd").new()

func select(value: int):
	if index == value: return
	index = value
	tiles.clear()
	colors.clear()
	if index < 0: return
	if index >= 10:
		upper_maps.select(index - 10)
		colors = upper_maps.colors.duplicate()
		return
	for hex in PAL[index]: colors.append(Color(hex))
	grove.bake(index, colors)
	var im: = Image.create_empty(11, 11, false, Image.FORMAT_RGBA8)
	for y in range(CHARMS[index].size()):
		var row: String = CHARMS[index][y]
		for x in range(row.length()):
			if row[x] != ".": im.set_pixel(x + 1, y + 1, colors[3 if row[x] == "a" else 4])
	charm = ImageTexture.create_from_image(im)

func shape(x: int, y: int) -> bool:
	if index >= 10: return upper_maps.shape(x, y)
	match index:
		0: return x * x + 3 * y * y <= 1156 or y <= 6
		1: return (x <= 32 and y <= 12) or (x <= 21 and y <= 17) or x <= 7
		2: return (x - 14) * (x - 14) + y * y <= 392 or x * x + y * y <= 400
		3: return x + 2 * y <= 51 or (x <= 29 and y <= 13)
		4: return x + y <= 33 or x + 3 * y <= 43 or 3 * x + y <= 41
		5: return y <= 7 or (x <= 31 and y <= 15) or (x <= 17 and y <= 19)
		6: return x <= 10 or y <= 10 or (x <= 31 and y <= 17 and x + y <= 43)
		7: return x * x + 2 * y * y <= 879 or (x <= 32 and y <= 4)
		8: return x <= 33 and (y <= 8 or x + 2 * y <= 43 or (x <= 24 and y <= 14))
		_: return x <= 8 or y <= 5 or (x <= 29 and y <= 18 and x + y <= 39)

func road(x: int, y: int) -> bool:
	match index:
		0: return absf(y - 3 * sin(x * 0.22)) < 2.8
		1: return absi(x) <= 2 or absi(y) == 6
		2: return absf(y - 4 * cos(x * 0.31)) < 1.7
		3: return posmod(x + y * 2, 14) < 3
		4: return absi(x * x + 2 * y * y - 140) < 28 or absi(x * x + 2 * y * y - 456) < 42
		5: return absi(absi(x) - absi(y) * 2) < 3
		6: return posmod(y, 11) < 3 or posmod(x, 19) < 2
		7: return absi(absi(x) + 2 * absi(y) - 17) <= 2 or absi(x) < 2
		8: return posmod(x - y, 15) <= 2 or posmod(x + y, 15) == 0
		_: return absi(x) < 4 or absi(y) < 2 or maxi(absi(x), absi(y)) == 9

func tile(path: bool, seed_id: int) -> Texture2D:
	var key: = seed_id + int(path) * 32
	if tiles.has(key): return tiles[key]
	var im: = Image.create_empty(20, 20, false, Image.FORMAT_RGBA8)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 871 * index + key
	var c: = colors[int(path)].lerp(colors[2], rng.randf_range(0, 0.18))
	im.fill(c)
	var shade: = c.lerp(colors[2], 0.5)
	var shine: = c.lerp(colors[4], 0.055 if index in [3, 8, 9] else 0.14)
	match index:
		0, 5, 7:
			for i in range(11):
				var x: = rng.randi_range(0, 16)
				var y: = rng.randi_range(1, 18)
				im.fill_rect(Rect2i(x, y, 3, 1), shade)
				im.set_pixel(x + 1, y - 1, shine)
			if not path and seed_id % 3 == 1:
				for j in range(3):
					im.fill_rect(Rect2i(8 + j * 2, 9 + absi(j - 1), 1, 3), c.lerp(colors[3], 0.58))
		1, 6:
			for j in range(4):
				im.fill_rect(Rect2i(0, 5 * j, 20, 1), shade)
				im.fill_rect(Rect2i((seed_id * 3 + j * 11) % 20, 5 * j, 1, 5), shade)
				im.fill_rect(Rect2i(rng.randi_range(1, 9), 5 * j + 1, 8, 1), shine)
		2, 4:
			for j in range(6):
				im.fill_rect(Rect2i(rng.randi_range(1, 12), j * 3 + 1, rng.randi_range(2, 7), 1), shine if j % 2 else shade)
			if index == 4 or seed_id % 3 == 0:
				im.fill_rect(Rect2i(11, 9, 3, 1), shine)
				im.fill_rect(Rect2i(12, 8, 1, 3), c.lerp(colors[4], 0.41))
		3, 8:
			for j in range(20):
				im.fill_rect(Rect2i(j, 0, 1, mini(20, 2 + j / 2)), shine)
				if seed_id % 13 == 0: im.set_pixel(j, 19 - j, c.lerp(colors[4], 0.38))
		9:
			for j in range(20):
				im.set_pixel(0, j, shade)
				im.set_pixel(j, 0, shade)
				im.set_pixel(j, absi(j - 10), shine)
				im.set_pixel(j, mini(19, 19 - absi(j - 10)), shine)
	tiles[key] = ImageTexture.create_from_image(im)
	return tiles[key]


func bank(x: float) -> float:
	return 3 * sin(x * 0.22) if index == 0 else 4 * cos(x * 0.31)

func draw_bank(d, p: Vector2, u: int, v: int, h: int):
	var half: = 2.8 if index == 0 else 1.7
	for i in 10:
		var y: float = 20 + (bank(u - 0.45 + i * 0.1) - v) * 40
		var top: = roundf(y - half * 40)
		var bottom: = roundf(y + half * 40)
		var low: = maxf(0, top)
		var high: = minf(40, bottom)
		var col: = p + Vector2(i * 4, 0)
		if low < high:
			d.draw_texture_rect_region(tile(true, h % 24), Rect2(col + Vector2(0, low), Vector2(4, high - low)), Rect2(i * 2, low / 2, 2, (high - low) / 2))
		for edge in [top, bottom]:
			if edge < 0 or edge >= 40: continue
			var q: = col + Vector2(0, edge)
			d.draw_rect(Rect2(q - Vector2(0, 4), Vector2(4, 8)), colors[2])
			d.draw_rect(Rect2(q - Vector2(0, 2), Vector2(4, 4)), colors[3].darkened(0.25))
			if (h + i) % 4 == 0: d.draw_rect(Rect2(q - Vector2(0, 4), Vector2(4, 3)), colors[4].darkened(0.25))

func floor_art(g, d, grid: Rect2i):
	if index >= 10:
		upper_maps.floor_art(g, d, grid)
		return
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not g.floor_cell(x, y): continue
			var p: Vector2 = g.ARENA.position + Vector2(x, y) * 40
			var u: = x - 13
			var v: = y - 6
			var h: = posmod(x * 29 + y * 97 + x * y * 13, 211)
			var path: = road(u, v)
			var curved: = index in [0, 2]
			var bank_cell: = curved and absf(absf(v - bank(u)) - (2.8 if index == 0 else 1.7)) < 1.25
			d.draw_texture_rect(tile(path and not bank_cell, h % 24), Rect2(p, Vector2(40, 40)), false)
			if bank_cell: draw_bank(d, p, u, v, h)
			if path and not curved:
				for dir in g.DIR85:
					if road(u + dir.x, v + dir.y): continue
					var mid: = p + Vector2(20, 20) + Vector2(dir) * 18
					var w: = Vector2(dir).orthogonal() * 20
					d.draw_line(mid - w, mid + w, Color(colors[3], 0.48), 3)
			if index in [4, 9] and path and h % 6 == 0:
				d.draw_rect(Rect2(p + Vector2(18, 18), Vector2(4, 4)), colors[4])
			if posmod(u + v / 4, 10) == 4 and posmod(v, 8) == 3:
				d.draw_texture_rect(charm, Rect2(p - Vector2(8, 8), Vector2(56, 56)), false, Color(1, 1, 1, 0.46))
			elif h < 8:
				d.draw_texture_rect(charm, Rect2(p + Vector2(9, 9), Vector2(22, 22)), false, Color(1, 1, 1, 0.29))

func draw_walls(g, d, grid: Rect2i):
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not g.floor_cell(x, y): continue
			var p: Vector2 = g.ARENA.position + Vector2(x, y) * 40 + Vector2(20, 20)
			for side in g.DIR85:
				if g.floor_cell(x + side.x, y + side.y): continue
				var edge: = p + Vector2(side) * 20
				var w: = Vector2(side).orthogonal() * 20
				d.draw_line(edge - w, edge + w, colors[2], 18)
				d.draw_line(edge - w, edge + w, colors[3], 5)
				if posmod(x + y, 4) == 0:
					d.draw_texture_rect(charm, Rect2(edge - Vector2(24, 24), Vector2(48, 48)), false)

func scenery(g, grid: Rect2i):
	if index >= 10:
		upper_maps.scenery(g, grid)
		return
	var d = g.draw_target
	if not g.world_draw98: draw_walls(g, d, grid)

	for x in range(-30, 31, 5):
		for y in range(-18, 20, 4):
			var cell: = Vector2i(x + 13, y + 6)
			if not grid.grow(2).has_point(cell) or not g.floor_cell(cell.x, cell.y) or road(x, y): continue
			var h: = posmod(x * 43 + y * 31, 19)
			var p: = Vector2(640 + x * 40 + h * 3, 410 + y * 40 - h * 2)
			if p.distance_to(Vector2(640, 390)) < 220 or not g.on_floor(p, 24): continue
			grove.stamp(d, p, 2 + h % 2, 1.35 if h % 3 else 1.85)
	if index == 4:
		for j in 6:
			var prev: = Vector2.ZERO
			for k in 6:
				var angle: float = j * TAU / 6 + k * 0.14
				var pos: = Vector2(640, 390) + Vector2(cos(angle), sin(angle) * 0.68) * (380 + 42 * sin(k * 7 + j))
				if k > 0: d.draw_line(prev, pos, Color("bb9fee66"), 2)
				d.draw_texture_rect(charm, Rect2(pos - Vector2(12, 12), Vector2(24, 24)), false, Color(1, 1, 1, 0.7))
				prev = pos
	if index == 9:
		for side in [-1, 1]:
			var x: float = 640 + side * 127
			d.draw_line(Vector2(x, -335), Vector2(x, 1110), colors[3].darkened(0.25), 4)
			d.draw_line(Vector2(x - side * 8, -335), Vector2(x - side * 8, 1110), colors[3].darkened(0.45), 2)
			for k in range(-7, 8):
				var p: = Vector2(x, 410 + 92 * k)
				d.draw_colored_polygon(PackedVector2Array([p + Vector2.UP * 13, p + Vector2.RIGHT * 8, p + Vector2.DOWN * 13, p + Vector2.LEFT * 8]), colors[3])
				d.draw_rect(Rect2(p - Vector2(3, 4), Vector2(6, 8)), colors[2])
	for x in [-26, -14, -8, 8, 14, 26]:
		for y in [-15, -7, 8, 16]:
			if absi(x) == 8 and absi(y) < 10:
				var near: = Vector2(640 + x * 40, 390 + signi(y) * 235)
				if index in [0, 5, 7]:
					near += Vector2(40 if x < 0 else -70, 28 if y > 0 else 0)
				if grid.grow(3).has_point(Vector2i(x + 13, y + 6)):
					landmark(g, d, near, g.anim_time + x)
				continue
			var p: = Vector2(640 + x * 40, 390 + y * 40)
			if grid.has_point(Vector2i(x + 13, y + 6)) and g.on_floor(p, 48):
				landmark(g, d, p, g.anim_time + x)
	if g.options84.particles <= 0: return
	var view: = Vector2(grid.position) * 40 + Vector2(g.ARENA.position)
	for j in range(42):
		var t: float = g.anim_time * (0.42 + 0.11 * (j % 4))
		var p: = Vector2(fposmod(j * 371 + sin(t) * 22 - view.x, 2040), fposmod(j * 227 + t * (20 if index in [0, 3, 5, 8] else -19) - view.y, 1300)) + view
		if g.on_floor(p):
			d.draw_rect(Rect2(p, Vector2(4, 4)), Color(colors[4], 0.34 + 0.26 * sin(t + j)))


func landmark(g, d, p: Vector2, phase: float):
	var ink: = colors[2]
	var mid: = colors[3].darkened(0.32)
	var light: = colors[4]
	d.draw_rect(Rect2(p - Vector2(40, 6), Vector2(80, 12)), Color(ink, 0.65))
	match index:
		0, 5, 7:
			var v: = posmod(roundi(p.x / 80) + roundi(p.y / 40), 2)
			grove.stamp(d, p + Vector2(-55, 9), 1 - v, 1.8)
			grove.stamp(d, p + Vector2(43, 21), v, 2.45)
			grove.stamp(d, p + Vector2(-12, 33), 3, 1.5)
		1, 6:
			for j in range(-3, 4):
				var lamp: = p + Vector2(j * 40, -80 + absi(j) * 5)
				if g.options84.glow:
					d.draw_texture_rect(g.GLOW_ART, Rect2(lamp - Vector2(48, 48), Vector2(96, 96)), false, Color(light, 0.25))
				d.draw_texture_rect(charm, Rect2(lamp - Vector2(15, 15), Vector2(30, 30)), false)
			for s in [-1, 1]:
				d.draw_rect(Rect2(p + Vector2(32 * s - 5, -91), Vector2(10, 91)), ink)
				d.draw_rect(Rect2(p + Vector2(32 * s - 2, -87), Vector2(4, 78)), mid)
			for j in range(4):
				var w: = 60 - 9 * j
				d.draw_rect(Rect2(p + Vector2( - w, -94 - j * 6), Vector2(w * 2, 6)), mid if j % 2 else ink)
			for j in [-1, 0, 1]:
				var q: = p + Vector2(32 * j, -59 + sin(phase + j) * 3)
				d.draw_line(q, q - Vector2(0, 35), ink, 3)
				d.draw_texture_rect(charm, Rect2(q - Vector2(19, 19), Vector2(38, 38)), false)
		2:
			for j in range(4):
				var q: = p + Vector2(30 * j - 42, sin(j * 4.0) * 14)
				d.draw_rect(Rect2(q - Vector2(20, 7), Vector2(40, 14)), ink)
				d.draw_rect(Rect2(q - Vector2(14, 10), Vector2(28, 14)), mid)
				for k in range(5):
					var ray: = Vector2.from_angle(PI + k * PI / 4)
					d.draw_rect(Rect2(q + ray * 13 - Vector2(5, 8), Vector2(10, 13)), Color("da9ac2"))
				d.draw_rect(Rect2(q - Vector2(5, 8), Vector2(10, 7)), light)
		3, 8:
			for j in [-1, 1, 0]:
				var height: = 12 - 5 * absi(j) + index / 4
				for k in range(height):
					var w: = mini(4, height - k) * 4
					var q: = p + Vector2(j * (28 + k * 2), - k * 7)
					d.draw_rect(Rect2(q - Vector2(w, 7), Vector2(2 * w, 7)), mid)
					d.draw_rect(Rect2(q - Vector2(w, 7), Vector2(w, 7)), mid.lerp(light, 0.23 + k * 0.03))
		4, 9:
			if index == 9:
				for side in [-1, 1]:
					var post: Vector2 = p + Vector2(side * 54, 0)
					d.draw_rect(Rect2(post - Vector2(10, 100), Vector2(20, 100)), ink)
					d.draw_rect(Rect2(post - Vector2(4, 100), Vector2(8, 100)), mid)
					for k in [0, 1, 11, 12]:
						d.draw_rect(Rect2(post - Vector2(14, k * 8), Vector2(28, 4)), colors[3])
					d.draw_texture_rect(charm, Rect2(post - Vector2(22, 140), Vector2(44, 44)), false)
			for j in range(6):
				var w: = 42 - j * 5
				d.draw_rect(Rect2(p + Vector2( - w, - j * 6), Vector2(w * 2, 6)), mid if j % 2 else ink)
			var q: = p + Vector2(0, -76 + sin(phase) * 5)
			for j in range(-8, 9):
				var w: = (9 - absi(j)) * 4
				d.draw_rect(Rect2(q + Vector2( - w, j * 4), Vector2(w * 2, 4)), colors[1].lerp(mid, 0.18))
				d.draw_rect(Rect2(q + Vector2( - w, j * 4), Vector2(4, 4)), light)
				d.draw_rect(Rect2(q + Vector2(w, j * 4), Vector2(4, 4)), mid)
			d.draw_texture_rect(charm, Rect2(q - Vector2(22, 22), Vector2(44, 44)), false)
