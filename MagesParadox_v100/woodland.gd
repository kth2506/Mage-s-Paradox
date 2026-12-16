extends RefCounted



const FIRST: = ["이슬 풀밭", "부엉이 책숲", "노을 꽃밭", "꿀빛 과수원", "달거울 호수"]
const NAMES: = FIRST + [
	"밀이삭 언덕", "이끼 비석길", "구름 온천", "비단꽃 정원", "별빛 수문"]

const PALETTE: = [
	["204c47", "516148", "67c381", "fff0ae"], ["20364a", "444267", "4ba694", "c6adff"],
	["462d49", "75414b", "d86762", "ffcd7a"], ["364533", "725331", "a4b960", "ffcf63"],
	["193456", "375581", "54ada9", "f6b6ef"], ["44412f", "70503a", "c49f4d", "ffe28a"],
	["233e41", "455361", "76b978", "92f3ce"], ["29455c", "71535a", "72c1c4", "ffd5ac"],
	["362d58", "654164", "a779be", "ffaad4"], ["163e50", "3b6263", "47b39b", "bcfae8"]]

const BLOOMS: = [
	"..ww..... .wggw...w .wggw..wgw ..ww..e.w ....ezez .ze..ez ..eeee",
	"...lllll ..lwlwlll .llwlwplll .ppppppppp ...bwwb ...bwwb .zzebbeez",
	"..r...r .rhr.rhr rhrghghrr .rrgggrr ..rhrhr .err.rre ze..e..ee .zeeezz",
	"......zze ...beeez ..ggbgg .ghggggg .hgggggo .ggggogo ..goooo",
	"....w .l.lwl.l .plwwwlp ..plglp ..epppee ezzeeeezz .zzzee...z ...eeee",
	"....g ...gg. .g.hg.g ..gggg .gggbggg ..ggbgg ..g.b.g ...gbg ....b",
	"....zz ..zee..zz ..zee.eez z..ee.ee eezeze..z .ezeeezee ...eee",
	"...w..w ..w...w ...w...w ....w ..bb..bb .bggbbggb ebbbeebbb",
	"...l..l .lplllpl plhwlwlhp .llgggll .pllllp .lp..pl zz..eezz .zeee",
	"....w ...wgw ..wwwww ...wgw ..eewee .zzzeeeez zzzeee..ee .eeeee"]
const SHRUB: = "..zz...zzee.. .zeze.zeeezz. .eeezeeeeeeez zezeeeezzeeee eeeedeeeededd .dddedddeddd. ...ddddddd..."
var index: = -1
var colors: Array[Color] = []
var grass: Texture2D
var trail: Texture2D
var flower: Texture2D
var hedge: Texture2D
var ripples: Texture2D

func select(i: int, palette: Array[Color]):
	index = i
	colors = palette
	grass = stamp(".z..e zzeze .eee", 0.42)
	trail = stamp("..bbb .bbbbb bbbbbbb .ddddd", 0.53)
	flower = stamp(BLOOMS[index], 0.82)
	hedge = stamp(SHRUB, 0.89)
	ripples = stamp("..zzzzz..... zz.....z..zz ......ee", 0.47)

func stamp(pattern: String, strength: float) -> Texture2D:
	var paint: = {"d": colors[4], "e": colors[2].darkened(0.43), "z": colors[2], "w": Color("fffaea"),
		"g": colors[3], "l": Color("edb5ff"), "p": Color("c577da"), "b": colors[1].lightened(0.25),
		"h": Color("ffaf86"), "o": Color("cc7040"), "r": Color("ed6683")}
	var rows: = pattern.split(" ")
	var width: = 0
	for row in rows: width = maxi(width, row.length())
	var im: = Image.create_empty(width, rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			var key: = rows[y][x]
			if key != ".": im.set_pixel(x, y, Color(paint[key], strength))
	return ImageTexture.create_from_image(im)



func path(x: float, y: float) -> float:
	match index:
		0: return absf(y - 3 * sin(x * 0.3) - 0.5 * sin(x * 0.6)) - 1.35
		1: return minf(absf(x + sin(y * 0.36) * 3) - 1.8, absf(y + cos(x * 0.35) * 3) - 1.0)
		2: return absf(absf(y + 2 * sin(x * 0.4)) - 4.0) - 1.2
		3: return absf(posmod(roundi((x - y * 0.6) * 10) + 70, 140) * 0.1 - 7) - 1.65
		4: return absf(sqrt(x * x * 0.48 + y * y) - 6.4) - 1.8
		5: return absf(y + 0.38 * x + sin(x * 0.37)) - 1.8
		6: return absf(x + 2 * sin(y * 0.42)) - 2.65
		7: return absf(absf(x - 3 * cos(y * 0.3)) - 7) - 2.25
		8: return absf(absf(y) - absf(5 * sin(x * 0.21))) - 0.9
		_: return absf(y - 2 * sin(x * 0.24)) - 1.85


func draw(g, d, grid: Rect2i):
	var im: = Image.create_empty(grid.size.x * 16, grid.size.y * 16, false, Image.FORMAT_RGBA8)
	var origin: Vector2 = g.ARENA.position + Vector2(grid.position) * 40
	var water: = index in [4, 7, 9]
	var stamps: = []
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not g.floor_cell(x, y): continue
			var h: = hash(Vector3i(x * 79, y * 23, index * 911))
			var base: = (Vector2i(x, y) - grid.position) * 16
			var p: = origin + Vector2(base) * 2.5
			var offset: = Vector2(h % 15, (h >> 6) % 14)
			var center: = path(x - 13, y - 6)
			for j in 4:
				for i in 4:
					var seed: = hash(Vector2i(4 * x + i, 4 * y + j))
					var r: = center if absf(center) > 1.6 else path(x - 13 + i * 0.25 - 0.375, y - 6 + j * 0.25 - 0.375)
					r += (seed % 7 - 3) * 0.05
					var c: = colors[int(r < 0)]
					if absf(r) < 0.2:
						c = colors[2].lerp(colors[0], 0.54) if r < 0 else colors[4].lerp(colors[0], 0.4)
					elif r < 0 and index in [1, 6, 9] and (j == 0 or i == posmod(y, 2) * 2):
						c = c.lerp(colors[4], 0.4)
					var u: = x + i * 0.25
					var v: = y + j * 0.25
					var patch: = sin(u * 0.72 + v * 0.43) + cos(v * 0.93 - u * 0.22) + sin(u * 0.31 - v * 0.68)
					if patch > 1.1 and r > 0.5: c = c.lerp(colors[2], 0.055)
					elif patch < -1.1 and r > 0.5: c = c.lerp(colors[4], 0.17)
					c = c.lerp(colors[4], (seed % 6) * 0.029)
					var cell: = base + Vector2i(i, j) * 4
					im.fill_rect(Rect2i(cell, Vector2i(4, 4)), c)
					if seed % 4 == 0: im.set_pixelv(cell + Vector2i(seed % 3, (seed >> 6) % 3), c.lerp(colors[2], 0.18))
			if center > 0.35:
				if h % 29 == 0:
					stamps.append([flower, p + offset, 3.0])
					stamps.append([flower, p + Vector2(23, 16) - offset, 1.8])
				elif h % 4 == 0:
					stamps.append([ripples if water else grass, p + offset, 2.0])
				elif (h >> 4) % 12 == 1:
					stamps.append([hedge, p + offset, 2.0])
			elif center < -0.4 and h % 5 == 0:
				stamps.append([trail, p + offset, 2.0])
			for v in g.DIR85:
				if g.floor_cell(x + v.x, y + v.y): continue
				var edge: = p + Vector2(20, 20) + Vector2(v) * 13
				var size: = Vector2i(16, 6) if v.y else Vector2i(6, 16)
				var side: = base + Vector2i(8, 8) + Vector2i(v) * 5 - size / 2
				im.fill_rect(Rect2i(side, size), colors[4])
				stamps.append([hedge, edge - Vector2(20, 10), 3.0])
				if h % 3 == 1: stamps.append([flower, edge - Vector2(9, 12), 2.5])
	var surface: = ImageTexture.create_from_image(im)
	d.set_meta(&"woodland_surface", surface)
	d.draw_texture_rect(surface, Rect2(origin, Vector2(grid.size) * 40), false)
	for item in stamps:
		d.draw_texture_rect(item[0], Rect2(item[1].round(), item[0].get_size() * item[2]), false)

func motes(g, grid: Rect2i):
	var t: float = g.anim_time
	for x in range(grid.position.x, grid.end.x):
		var y: = posmod(x * 17, 21) - 10
		var at: = Vector2i(x, 6 + y)
		if not grid.has_point(at) or not g.floor_cell(x, 6 + y): continue
		var pos: Vector2 = g.ARENA.position + Vector2(at) * 40 + Vector2(12 * sin(t + x), 14 * cos(t * 1.3 + x))
		g.draw_target.draw_rect(Rect2(pos.round(), Vector2(3, 3)), Color(colors[3], 0.29 + 0.22 * sin(x + t * 2)))
