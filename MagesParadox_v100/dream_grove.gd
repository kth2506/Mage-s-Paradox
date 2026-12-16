extends RefCounted


var sprites: Array[Texture2D] = []
var rng: = RandomNumberGenerator.new()
var im: Image

func box(x: int, y: int, w: int, h: int, c: Color):
	im.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, 64, 64)), c)

func oval(x: int, y: int, w: int, h: int, c: Color):
	for j in range( - h, h + 1):
		var span: = roundi(w * sqrt(maxf(0, 1.0 - float(j * j) / (h * h + 0.5))))
		box(x - span, y + j, span * 2 + 1, 1, c)

func tree(id: int, variant: int):
	var palette: Array = [
		["132932", "184036", "26563c", "38713f", "58934a", "96b758", "eab951"],
		["302237", "562536", "813134", "ad4034", "d95b32", "e48a36", "ffcf68"],
		["201e3e", "422e5c", "694069", "9b547e", "c97994", "ef9faa", "ffe1bb"]][variant]
	var leaf: Array[Color] = []
	for value in palette: leaf.append(Color(value))
	var ink: = leaf[0]
	for side in [-1, 1]:
		for k in 10:
			box(28 + side * k, 48 + k / 2, 8, 4, ink)
			box(29 + side * k, 47 + k / 2, 5, 3, Color("845145"))
	box(25, 25, 14, 26, ink)
	box(27, 25, 9, 26, Color("65403b"))
	box(28, 34, 3, 15, Color("ae7548"))
	box(32, 40, 2, 10, Color("452e35"))
	for k in 9:
		var x: int = 32 + [0, -14, 14, -19, 17, 0, -10, 9, 0][k]
		var y: int = 31 - [0, 1, 1, 10, 10, 8, 17, 17, 23][k] + rng.randi_range(-2, 2)
		var w: = rng.randi_range(9, 12)
		oval(x, y, w + 1, 9, ink)
		for j in 4:
			oval(x - j / 2, y - j, w - j, 8 - j, leaf[1 + j])
		for j in 23:
			var u: = rng.randi_range( - w + 1, w - 2)
			var v: = rng.randi_range(-7, 5)
			if absi(u) + absi(v) > w: continue
			box(x + u, y + v, 2, 1, leaf[clampi(3 - v / 3 + rng.randi_range(-1, 1), 1, 6)])
		if k in [1, 3, 4, 6]:
			box(x - 4, y + 3, 3, 3, leaf[6])
			box(x - 4, y + 2, 3, 1, Color("784737"))
	for j in 8:
		var x: = rng.randi_range(6, 55)
		var y: = rng.randi_range(50, 57)
		box(x, y, 3, 2, leaf[3])
		box(x + 1, y - 1, 1, 2, leaf[5])
	if id == 0:
		for x in [14, 20, 47]:
			box(x, 52, 2, 4, Color("fcd791"))
			oval(x, 51, 3, 2, Color("ea6a40"))
			box(x - 1, 50, 2, 1, Color("ffedc9"))

func bed(id: int, colors: Array[Color]):
	for k in 17:
		var x: = rng.randi_range(6, 57)
		var y: = rng.randi_range(32, 55)
		match id:
			2:
				oval(x, y, 6, 3, Color("133442"))
				oval(x, y - 1, 5, 2, Color("35816b"))
				box(x - 3, y - 2, 3, 1, Color("80c182"))
				if k % 4 == 0:
					box(x - 3, y - 4, 7, 2, Color("ec82ae"))
					box(x - 1, y - 6, 3, 4, Color("ffe1c7"))
			3, 8:
				var h: = rng.randi_range(4, 13)
				for j in h:
					var w: = mini(4, h - j)
					box(x - w, y - j, 2 * w, 1, colors[2])
					box(x - w + 1, y - j, w, 1, colors[3])
					box(x, y - j, w - 1, 1, colors[1])
					if j > h - 4: box(x - 1, y - j, 1, 1, colors[4])
			4, 9:
				box(x - 1, y, 3, 1, colors[3])
				box(x, y - 1, 1, 3, colors[4])
			_:
				box(x, y, 4, 2, colors[2])
				box(x, y - 1, 2, 2, colors[3])
				box(x + 1, y - 2, 1, 1, colors[4])

func bake(id: int, colors: Array[Color]):
	sprites.clear()
	if id < 0: return
	for i in 4:
		im = Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
		rng.seed = 8241 + id * 57 + i
		oval(32, 54, 28, 5, Color("12152659"))
		if id in [0, 5, 7] and i < 2: tree(id, [0, 5, 7].find(id))
		else: bed(id, colors)
		sprites.append(ImageTexture.create_from_image(im))
	im = null

func stamp(d, p: Vector2, i: int, scale: float):
	d.draw_texture_rect(sprites[i], Rect2(p - Vector2(32, 54) * scale, Vector2.ONE * 64 * scale), false)
