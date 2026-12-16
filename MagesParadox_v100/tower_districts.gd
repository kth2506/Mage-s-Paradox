extends RefCounted



const Woodland: = preload("res://woodland.gd")
var woodland: = Woodland.new()
const NAMES: = Woodland.NAMES + [
	"진주 모래톱", "산호 성벽", "소용돌이 항구", "심해 해구", "고래의 궁전",
	"태엽 현관", "운석 화로", "오로라 서고", "일식 회랑", "천정의 시계",
	"모래바람 길", "황동 제련소", "노을 절벽", "초침 정원", "시간의 왕좌"]

const PALETTE: = Woodland.PALETTE + [
	["205052", "776053", "e89e87", "ffe8cf"],
	["332443", "75374f", "de655e", "ffc398"], ["193151", "215977", "399ea4", "8af6db"],
	["151631", "2d265b", "6f5aab", "59e3ff"], ["233455", "334681", "9f86c8", "ffdc8c"],
	["182d35", "574035", "c9884e", "ffe19d"], ["321b2d", "822938", "f45e33", "ffcf66"],
	["202948", "23545b", "5ca8aa", "85ffc6"], ["201830", "4e315d", "bf7b64", "ffe699"],
	["20294e", "3a427b", "8f9bda", "ffdb8f"], ["563039", "874b32", "bc7947", "ffd997"],
	["282133", "46333f", "b06b48", "ff953f"], ["382244", "743650", "de7260", "ffc069"],
	["193a39", "215650", "649887", "ffeb9a"], ["271c45", "503177", "9b6595", "fadd97"]]
var k: = -1
var colors: Array[Color] = []
var tiles: = {}
var seal: Texture2D

func slot(floor_number: int) -> int:
	var i: = posmod(floor_number - 1, 180) / 3
	if i < 10: return i
	if i >= 15 and i < 30: return i - 5
	return -1

func select(floor_number: int):
	var next: = slot(floor_number) if floor_number > 0 else -1
	if k == next: return
	k = next
	tiles.clear()
	colors.clear()
	seal = null
	if k < 0: return
	for s in PALETTE[k]: colors.append(Color(s))
	colors.append(colors[0].darkened(0.51))
	if k < 10: woodland.select(k, colors)
	else: seal = insignia()



func shape(x: int, y: int) -> bool:
	var a: = absi(x)
	var b: = absi(y)
	match k:
		5: return (a <= 31 and b <= 11) or (b < 19 and (a <= 8 or absi(a - 22) <= 6))
		6: return a + b <= 37 and (b <= 15 or a <= 13) or (b <= 5 and a <= 33)
		7: return b <= 10 or (a <= 28 and absf(x - 1.1 * y) < 14) or a + 2 * b < 43
		8: return a <= 30 and b <= 11 + absi(posmod(x + 6, 14) - 7) or a <= 4
		9: return (a <= 31 and b <= 15) or (a >= 20 and a <= 30 and b <= 19) or a <= 5
		10: return (a - 16) * (a - 16) + 2 * y * y <= 528 or b <= 6 or a < 6
		11: return (b <= 11 and a <= 33) or a <= 9 or (absi(a - 23) <= 6 and b <= 16 and x * y > 0)
		12: return a + 2 * b <= 48 or (a <= 32 and absf(y - x * 0.22) < 7)
		13: return a <= 32 and (b <= 10 or absf(x + sin(y * 0.19) * 8) < 10 or (a > 23 and b < 17))
		14: return x * x + 3 * y * y <= 1060 or b <= 5 or (b <= 16 and a <= 24)
		15: return (a <= 30 and b <= 13) or a <= 6 or (absi(a - 20) <= 4 and b <= 18) or b <= 4
		16: return x * x + 2 * y * y <= 896 or (y >= -7 and y <= 4 and x > 0) or (x <= -19 and b <= 12)
		17: return b <= 10 or (a <= 29 and b <= 17 and (a <= 7 or a >= 16)) or a <= 3
		18: return (a <= 31 and b <= 10) or (x + 10) * (x + 10) + y * y < 393 or (x > 14 and x < 25 and b < 18)
		19: return x * x + 3 * y * y <= 1015 or b <= 3 or a <= 4 or (b <= 16 and absi(a - 19) <= 3)
		20: return a <= 33 and (b <= 10 or absf(y - 7 * sin(0.15 * x)) < 13)
		21: return (a < 28 and b <= 12) or (b <= 5 and a < 34) or (b <= 19 and absi(a - 12) <= 6)
		22: return b <= 10 or (a <= 30 and absf(y + 0.36 * x) < 11) or a + 2 * b <= 39
		23: return (a <= 31 and b <= 10) or (a - 15) * (a - 15) + (b - 8) * (b - 8) <= 120 or a <= 5
		_: return (a <= 29 and b <= 13) or (a + 2 * b <= 47) or (a <= 32 and y < 0 and b <= 17) or b <= 5

func road(x: int, y: int) -> bool:
	var a: = absi(x)
	var b: = absi(y)
	match k:
		10: return absf(y - 3 * cos(x * 0.4)) <= 2
		11: return absi(a - b - 4) <= 1 or b == 6
		12: return posmod(roundi(sqrt(x * x + 2 * y * y) * 3 + atan2(y, x) * 3.82), 12) < 5
		13: return absi(a - 7) <= 1 or posmod(x + 2 * y, 26) < 2
		14: return b <= 2 or absi(a + b - 9) < 2
		15: return a in [4, 5, 13, 14] or b == 0 or (x * x + y * y <= 27)
		16: return absi(a - 6 - roundi(sin(y * 0.74) * 2)) < 2 or posmod(x + 2 * y, 21) in [3, 4]
		17: return absf(y - 4 * sin(x * 0.26)) < 2.1 or absf(y + 5 - 3 * sin(x * 0.28)) < 1.1
		18: return absi(x * x + y * y - 40) <= 13 or (b <= 1 and a >= 7)
		19: return absi(x * x + y * y - 48) < 13 or x == 0 or (a == b and a > 4)
		20: return posmod(y + roundi(2 * sin(x * 0.4)), 8) < 3
		21: return a <= 2 or b in [4, 5] or a in [10, 11]
		22: return absi(a - 2 * y - 3) <= 2
		23: return absi(a + b - 8) < 2 or a == 1 or posmod(x + 2 * y, 22) == 4
		_: return a <= 2 or absi(a - 6 - b) <= 1 or (y < 0 and absi(a + b - 7) <= 1)


const STAMPS: = [
	"....b.... ..abbaa.. .abbbbba. a.ababa.a a.aaaaa.a .aaabaa.. ..aaaaa..",
	"..b...a.. .aa.a.a.. ..a.a.aa. b.a.a.a.. aa.aaa... ..aaa..a. ...aaaa.. ....a....",
	".....b... ....abb.. ...ba.a.. ..ba..... aaba..baa .aabbbaa. ...aaa...",
	"...aaa... ..a...a.. .a..b..a. .a.bbb.a. .a..b..a. ..a...a.. ...aaa...",
	"....b.... .a..a..a. .ba.b.ab. .abbbba.. ..aaaaa.. ..bbbbb..",
	"...aaa... .aabbbaa. .ab...ba. ab..b..ba ab.bbb.ba ab..b..ba .ab...ba. .aabbbaa. ...aaa...",
	"......bb. ....abb.. ..a.bb... .aaab..b. aabbbba.. aabbbaa.. .aaaaa...",
	"...b..... ..bbb..b. .abbaa.a. ..aa.aaa. .aa.aba.. a...a....",
	"...bbb... ..ba..... .ba...b.. .ba...... .baa...a. ..baaaa.. ...bbb...",
	".bbbbbbb. ..a...a.. ..abbba.. ...aba... ....b.... ...a.a... ..a.b.a.. .bbbbbbb.",
	"..b...b.. .aba.aba. ..aba.a.. ...aba... ...aaa... ..aaaaa..",
	"...bbb... ..aa.aa.. .aa...aa. .a.bbb.a. .a.b.b.a. .a.bbb.a. .aaaaaaa.",
	"......bb. ....aaba. ...baa.a. ..aa.ba.. ..aaba... .aba..... aa.......",
	".b.....b. .aa.b.aa. ..aabaa.. ...aba... .aaabaa.. .b..a..b. ....a....",
	"...bbb... ..baaab.. .ba...ab. .ba.b.ab. .babbbab. ..baaab.. ...aba... ....a...."]
func insignia() -> Texture2D:
	var im: = Image.create_empty(11, 11, false, Image.FORMAT_RGBA8)
	var rows: = str(STAMPS[k - 10]).split(" ")
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != ".": im.set_pixel(x + 1, y + 1, colors[2 if rows[y][x] == "a" else 3])
	return ImageTexture.create_from_image(im)

func tile(path: bool, h: int) -> Texture2D:
	var id: = h + int(path) * 32
	if tiles.has(id): return tiles[id]
	var im: = Image.create_empty(20, 20, false, Image.FORMAT_RGBA8)
	var base: = colors[int(path)].lerp(colors[4], 0.025 * (h % 6))
	var trim: = base.lerp(colors[3], 0.1)
	var ink: = base.lerp(colors[4], 0.53)
	im.fill(base)
	if path and k == 21:

		for y in range(0, 20, 5):
			im.fill_rect(Rect2i(0, y, 20, 1), ink)
			im.fill_rect(Rect2i(1, y + 1, 18, 1), trim)
			im.fill_rect(Rect2i(5, y, 10, 1), colors[3].darkened(0.45))
			for x in [2, 17]: im.set_pixel(x, y + 2, colors[2])
	elif path and k == 16:
		for y in 20:
			var x: = roundi(9 + 2 * sin(0.55 * y) + sin(y + h))
			im.fill_rect(Rect2i(x - 4, y, 8, 1), colors[2].darkened(0.36))
			im.fill_rect(Rect2i(x, y, 2, 1), colors[3].darkened(0.34))
	elif k in [10, 12, 13, 17, 20, 22]:
		for i in 7:
			im.fill_rect(Rect2i(posmod(h + i * 5, 13), 1 + i * 3, 2 + (i + h) % 6, 1), trim if i % 2 else ink)
		if h % 3 == 0: im.set_pixel(10, 10, colors[3].darkened(0.48))
	elif k in [11, 14, 18, 23, 24]:
		for x in 20:
			im.set_pixel(x, absi(10 - x), trim)
			im.set_pixel(x, 19 - absi(10 - x), ink)
	else:
		var step: = 10 if k == 21 else 20
		for y in range(0, 20, step):
			im.fill_rect(Rect2i(0, y, 20, 1), ink)
			im.fill_rect(Rect2i(0, y + 1, 20, 1), trim)
			im.fill_rect(Rect2i(10 if (y / step) % 2 else 0, y, 1, step), ink)
		if step == 20:
			for i in [2, 17]:
				for j in [3, 17]: im.set_pixel(i, j, trim)
	for i in 4: im.fill_rect(Rect2i(posmod(h * 3 + i * 9, 16), posmod(h * 7 + i * 3, 20), 2, 1), ink)
	tiles[id] = ImageTexture.create_from_image(im)
	return tiles[id]

func floor_art(g, d, grid: Rect2i):
	if k < 10:
		woodland.draw(g, d, grid)
		return
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not g.floor_cell(x, y): continue
			var path: = road(x - 13, y - 6)
			var h: = posmod(13 * x + 7 * y + x * y, 23)
			var p: Vector2 = g.ARENA.position + Vector2(x, y) * 40
			d.draw_texture_rect(tile(path, h), Rect2(p, Vector2(40, 40)), false)
			if not path and h in [1, 6] and posmod(x + y, 2) == 0:
				d.draw_texture_rect(seal, Rect2(p + Vector2(2, 2), Vector2(36, 36)), false, Color(1, 1, 1, 0.33))
			for v in g.DIR85:
				var wall: bool = not g.floor_cell(x + v.x, y + v.y)
				if not wall and ( not path or road(x - 13 + v.x, y - 6 + v.y)): continue
				var ray: = Vector2(v)
				var center: = p + Vector2(20, 20)
				var edge: = center + ray * 18
				var side: = ray.orthogonal() * 20
				if wall:
					d.draw_line(edge - side, edge + side, colors[4], 20)
					d.draw_line(edge - side - ray * 3, edge + side - ray * 3, colors[2], 4)
					d.draw_line(edge - side + ray * 3, edge + side + ray * 3, colors[1], 6)
					d.draw_rect(Rect2(edge - Vector2(2, 2), Vector2(4, 4)), colors[3])
				else:
					d.draw_line(edge - side, edge + side, Color(colors[4], 0.7), 6)
					d.draw_line(edge - side, edge + side, Color(colors[2], 0.78), 2)
					if k in [14, 15, 19, 24]:
						d.draw_rect(Rect2(edge - Vector2(3, 3), Vector2(6, 6)), Color(colors[3], 0.74))

func dial(d, p: Vector2, r: float, t: float):
	var metal: = Color(colors[2], 0.55)
	var rim: = Color(colors[3], 0.49)
	d.draw_circle(p, r, Color(colors[4], 0.7))
	d.draw_arc(p, r, 0, TAU, 48, metal, 7)
	d.draw_arc(p, r * 0.82, 0, TAU, 48, rim, 2)
	for j in 12:
		var ray: = Vector2.from_angle(t + TAU * j / 12)
		if k == 19:
			d.draw_line(p + ray * r * 0.71, p + ray * r * 0.9, rim, 6)
		else:
			d.draw_line(p + ray * r * 0.9, p + ray * r * 1.14, metal, r * 0.22)
			if j % 2 == 0: d.draw_line(p + ray * r * 0.33, p + ray * r * 0.82, metal, 6)
	d.draw_circle(p, r * 0.3, metal)
	d.draw_circle(p, r * 0.18, colors[4])

func scenery(g, grid: Rect2i):
	if k < 10:
		woodland.motes(g, grid)
		return
	var d = g.draw_target
	var t: float = g.anim_time
	var visible: = Rect2(g.ARENA.position + Vector2(grid.position) * 40, Vector2(grid.size) * 40).grow(135)
	var middle: = Vector2(640, 390)
	if k in [18, 19, 24] and visible.has_point(middle):
		if k == 19:
			dial(d, middle, 207, 0)
			for n in [1, 5]:
				var hand: = Vector2.from_angle( - PI / 2 + snappedf(t, 1) * 0.105 * n)
				d.draw_line(middle - hand * 32, middle + hand * (100 + 14 * n), Color(colors[3], 0.57), 10 if n == 1 else 5)
		elif k == 18:
			d.draw_circle(middle, 176, colors[4])
			d.draw_circle(middle, 162, Color(colors[3], 0.57))
			d.draw_circle(middle + Vector2(24, -14), 153, colors[4])
			for i in 24:
				var v: = Vector2.from_angle(TAU * i / 24)
				d.draw_line(middle + v * 184, middle + v * (207 if i % 3 == 0 else 194), Color(colors[3], 0.45), 4)
		else:
			for j in 13:
				var v: = Vector2.from_angle(j * PI / 12)
				var at: = middle - v * 210
				d.draw_line(middle, at, Color(colors[2], 0.38), 6)
				d.draw_texture_rect(seal, Rect2(at - Vector2(34, 34), Vector2(68, 68)), false, Color(1, 1, 1, 0.62))
	for x in [-25, -10, 10, 25]:
		for y in [-13, -4, 5, 14]:
			var p: = middle + Vector2(x * 40, y * 40)
			if not visible.has_point(p) or not g.on_floor(p, 67): continue
			var wave: = sin(t * 1.4 + x + y)
			if k == 15:
				dial(d, p, 62, t * 0.14 * signi(x))
				dial(d, p + Vector2( - signi(x) * 82, 49), 30, - t * 0.28 * signi(x))
				continue
			var size: = 92 if k in [11, 14, 22, 24] else 76
			var light: = colors[3]
			if k in [16, 21]:
				for j in 6:
					var offset: = Vector2(sin(j * 17 + x) * 38, 24 - fposmod(t * 24 + j * 17, 87))
					d.draw_rect(Rect2(p + offset, Vector2(4, 4)), Color(light, 0.58))
			elif k in [10, 12, 13]:
				for j in 3:
					d.draw_arc(p + Vector2(sin(j * 2 + x) * 31, - fposmod(t * 15 + j * 23, 75)), j * 3 + 4, 0, TAU, 12, Color(light, 0.27), 2)
			elif k == 17:
				for j in 10:
					d.draw_rect(Rect2(p + Vector2(j * 9 - 46, -38 + sin(x + j * 0.66 + t) * 20), Vector2(8, 57)), Color(light, 0.11))
			elif k in [20, 23]:
				var q: = p + Vector2(0, 4)
				var v: = Vector2(52, 0)
				var h: = Vector2(0, 52)
				d.draw_polyline(PackedVector2Array([q - v, q - h, q + v, q + h, q - v]), Color(colors[2], 0.42), 4)
			d.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(72, 72), Vector2(144, 144)), false, Color(light, 0.1 + 0.035 * wave))
			d.draw_texture_rect(seal, Rect2(p - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(1, 1, 1, 0.57 + wave * 0.07))
