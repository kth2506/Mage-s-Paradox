extends RefCounted
const BOOK: = preload("res://highlands.gd")
var k: = 0
var colors: Array[Color] = []
var tiles: = {}
func select(i: int):
	k = i
	tiles.clear()
	colors.clear()
	for j in [7, 8, 7, 9, 10]: colors.append(Color(BOOK.DATA[k][j]))
	colors[2] = colors[0].darkened(0.52)

func shape(x: int, y: int) -> bool:

	var ridge: = 31 - k % 5
	var edge: = 17 - k % 4
	match k / 5:
		0: return x * x + (2 + k % 3) * y * y <= ridge * ridge or y <= 4 + k % 5 or x <= 5
		1: return x + 2 * y <= 46 + k % 5 or (y <= edge and x <= ridge) or x <= 5 + k % 5
		2: return (x <= ridge and y <= edge) or y <= 5 or x <= 7 + k % 5
		_: return x + 2 * y <= 47 + k % 5 or (x <= ridge and y <= 9 + k % 5) or (x <= 12 + k % 5 and y <= 18)

func road(x: int, y: int) -> bool:
	match k:
		0: return absf(y - 3 * sin(x * 0.27)) < 2 or absi(x) == 11
		1: return absi(x + y) < 2 or absi(x - y) < 2
		2: return posmod(x + 3, 11) < 3 or y == 0
		3: return absi(x * x + y * y - 67) < 22 or absi(x) < 2
		4: return posmod(y, 7) < 2 or posmod(x, 13) < 2
		5: return absf(x - 6 * cos(y * 0.4)) < 3
		6: return absi(absi(x) + absi(y) - 10) < 2 or absi(y) <= 1
		7: return posmod(2 * x + y, 15) < 4
		8: return posmod(x * x + y * y, 63) < 14
		9: return absi(y) < 3 or absi(absi(x) - 9) < 2
		10: return absf(x + 4 * sin(y * 0.38)) < 2.5
		11: return posmod(absi(x) + absi(y), 11) < 2
		12: return absi(x) == 6 or absi(y) < 2
		13: return posmod(x - 2 * y, 12) < 3 or absi(y) == 9
		14: return absi(x * x + 2 * y * y - 125) < 36 or absi(x) < 2
		15: return maxi(absi(x), absi(y)) in [5, 6, 12, 13]
		16: return posmod(x, 9) < 2 or posmod(y, 8) < 2
		17: return absi(y - 4 * signi(x)) < 2 or absi(x) <= 2
		18: return posmod(absi(x) - absi(y), 8) < 2
		_: return absi(x) <= 3 or absi(y) == 6 or absi(x) + absi(y) == 12

func tile(h: int, path: bool) -> Texture2D:
	var key: = h + 32 * int(path)
	if tiles.has(key): return tiles[key]
	var im: = Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	var col: = colors[int(path)].lerp(colors[2], 0.015 * (h % 8))
	im.fill(col)
	var rim: = col.lerp(colors[2], 0.35)
	var glow: = col.lerp(colors[4], 0.12)
	for j in 16:
		if k in [0, 2, 4, 9, 11, 12, 16, 19]:
			im.set_pixel(j, 0, rim)
			im.set_pixel(0, j, rim)
			im.set_pixel(j, 1, glow)
			if k % 2 == 0: im.set_pixel(j, 8, rim)
		elif k in [1, 5, 6, 8, 13, 15, 18]:
			im.set_pixel(j, absi(j - 8), rim)
			im.set_pixel(j, mini(15, 15 - absi(j - 8)), glow)
		else: im.fill_rect(Rect2i((h * j + j * 3) % 12, j, 4, 1), glow if j % 5 == 0 else col.lerp(rim, 0.32))
	if h % 3 == 0:
		im.fill_rect(Rect2i(6, 7, 5, 1), glow)
		im.fill_rect(Rect2i(8, 5, 1, 5), glow)
	tiles[key] = ImageTexture.create_from_image(im)
	return tiles[key]

func floor_art(g, d, grid: Rect2i):
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not g.floor_cell(x, y): continue
			var p: Vector2 = g.ARENA.position + Vector2(x, y) * 40
			var path: = road(x - 13, y - 6)
			var seed_id: = posmod(23 * x + 17 * y + x * y, 23)
			d.draw_texture_rect(tile(seed_id, path), Rect2(p, Vector2(40, 40)), false)
			for dir in g.DIR85:
				var wall: bool = not g.floor_cell(x + dir.x, y + dir.y)
				if not wall and ( not path or road(x - 13 + dir.x, y - 6 + dir.y)): continue
				var mid: = p + Vector2(20, 20) + Vector2(dir) * 18
				var v: = Vector2(dir).orthogonal() * 20
				if wall: d.draw_line(mid - v, mid + v, colors[2], 15)
				d.draw_line(mid - v, mid + v, colors[3] if wall else Color(colors[4], 0.33), 4 if wall else 2)

func scenery(g, grid: Rect2i):
	var d = g.draw_target
	for x in [-28, -18, -9, 9, 18, 28]:
		for y in [-13, -5, 7, 15]:
			if not grid.grow(3).has_point(Vector2i(x + 13, y + 6)): continue
			var p: = Vector2(640 + x * 40, 390 + y * 40)
			if not g.on_floor(p, 42): continue
			var t: float = g.anim_time + x * 0.8 + y
			var ink: = colors[2]
			var light: = colors[4]
			d.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(70, 16), Vector2(140, 32)), false, Color(ink, 0.7))
			if k < 10:

				d.draw_rect(Rect2(p - Vector2(6, 82), Vector2(12, 86)), ink)
				d.draw_rect(Rect2(p - Vector2(3, 82), Vector2(4, 83)), colors[1])
				var top: = p - Vector2(0, 78)
				if k in [1, 4, 6, 8]:
					for j in 4 + k % 3:
						var v: = Vector2.from_angle(t * 0.5 + j * TAU / (4 + k % 3))
						var tip: = top + v * 55
						d.draw_line(top, tip, ink, 7)
						d.draw_colored_polygon(PackedVector2Array([top + v * 12, tip, tip + v.orthogonal() * 16]), colors[3])
					d.draw_circle(top, 9, light)
				elif k in [0, 3, 7]:
					top.y += sin(t) * 6
					for j in range(-7, 8):
						var w: = roundi(6 * sqrt(52 - j * j))
						d.draw_rect(Rect2(top + Vector2( - w, j * 6), Vector2(2 * w, 6)), colors[3].darkened(0.23 + j * 0.025))
						d.draw_rect(Rect2(top + Vector2( - w * 0.6, j * 6), Vector2(w * 0.45, 6)), light)
					for side in [-1, 1]: d.draw_line(top + Vector2(24 * side, 36), p + Vector2(side * 12, -7), light, 2)
					d.draw_rect(Rect2(p - Vector2(20, 15), Vector2(40, 20)), colors[1])
				else:
					for j in 11:
						var w: = 55 - j * 3
						d.draw_rect(Rect2(top + Vector2(4, j * 5), Vector2(w, 5)), colors[3] if j % 4 else light)
					d.draw_rect(Rect2(top - Vector2(7, 9), Vector2(14, 14)), light)
			elif k in [10, 12, 14, 18] and (absi(x) != 18 or k == 12):

				for j in 16:
					var w: int = 20
					match k:
						10: w = 9 if j > 10 else 31 - absi(j - 5) * 3
						12: w = 17 if j < 14 else 3
						14: w = 23 + int(cos(j * 0.46) * 8)
						18: w = 6 + absi(8 - j) * 3
					var row: = p - Vector2(w + 3, j * 5)
					d.draw_rect(Rect2(row, Vector2(2 * w + 6, 5)), ink)
					var fill: = colors[3] if j < 9 else colors[1]
					if k == 12: fill = Color("ffda99")
					if k == 18: fill = light if j < 5 or j in [10, 11, 12] else colors[0]
					d.draw_rect(Rect2(row + Vector2(3, 0), Vector2(2 * w, 5)), fill)
					d.draw_rect(Rect2(row + Vector2(5, 0), Vector2(4, 5)), Color.WHITE if k == 12 else light)
				for side in [0, 1]:
					d.draw_rect(Rect2(p - Vector2(33, side * 80), Vector2(66, 6)), colors[1])
				if k == 12:
					for j in 5:
						var w: = 11 - j * 2
						d.draw_rect(Rect2(p - Vector2(w + sin(t * 6) * j, 83 + j * 6), Vector2(2 * w, 7)), Color("ff9c45") if j > 1 else light)
					d.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(66, 162), Vector2(132, 132)), false, Color(light, 0.29))
				elif k == 10:
					d.draw_line(p - Vector2(0, 68), p + Vector2(34, -126), light, 5)
					d.draw_colored_polygon(PackedVector2Array([p + Vector2(14, -96), p + Vector2(17, -117), p + Vector2(42, -140), p + Vector2(38, -110)]), colors[3])
				elif k == 14:
					for j in 5:
						var bubble: = p + Vector2(16 * sin(t + j * 2), - fposmod(j * 29 + t * 29, 129))
						d.draw_arc(bubble, 5 + j, 0, TAU, 12, light, 2)
			else:
				for j in range(-3, 4):
					var h: = 45 + posmod(j * 13 + k * 17, 37)
					var base: = p + Vector2(j * 15, 0)
					d.draw_rect(Rect2(base - Vector2(7, h), Vector2(15, h)), ink)
					d.draw_rect(Rect2(base - Vector2(5, h - 2), Vector2(11, h - 4)), colors[1 if j % 2 else 3])
					for q in [8, 14, h - 8]: d.draw_rect(Rect2(base - Vector2(5, q), Vector2(11, 3)), light)
				var center: = p - Vector2(0, 105 + sin(t) * 5)
				for j in 4 + k % 4:
					var v: = Vector2.from_angle(j * TAU / (4 + k % 4) + t * 0.4)
					d.draw_rect(Rect2(center + v * 22 - Vector2(3, 3), Vector2(6, 6)), light)
				g.draw_skill_icon(center, BOOK.DATA[k][11], "", 42)
	if g.options84.particles <= 0: return
	for j in 65:
		var speed: float = g.anim_time * (16 + j % 5 * 6)
		var pos: = Vector2(fposmod(j * 311 + speed, 2600) - 660, fposmod(j * 137 - speed * 0.45, 1440) - 330)
		if g.on_floor(pos):
			d.draw_rect(Rect2(pos, Vector2(9, 3) if k < 10 else Vector2(4, 5)), Color(colors[4], 0.38))
