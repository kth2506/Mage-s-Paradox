extends RefCounted

var fields: = preload("res://field_magic.gd").new()
var marks: = preload("res://element_art.gd").new()

const LEVELS: = [1, 3, 5, 7, 10]
const PALETTE: = [
	["ff673c", "ffcb59", "57caff"],
	["52b8ff", "96faff", "bda1ff"],
	["a276ff", "ffed89", "70efff"],
	["6dc85f", "bffa7c", "ed99ff"],
	["ffbd4b", "fff8ae", "fffde9"],
	["8060d2", "d2a3ff", "ffb961"]
]

const FACES: = [
	["..a../..aa./.aba./aabwa/abbaa/.aaa.",
		"...a.../...aa../..aba../a.abbaa/aaabwba/abaabba/.aaaaa.",
		"......a....../.....aaa...../..a..abaa..../..aa.abba..a./.aabaabbaa.aa/.aabbbbwbaaba/aaabbwwbbbaaa/abbbwwwwwbbba/abbbkwwwkbbba/.abbkwwwkbba./.abbbbbbbbba./..aaabbbaaa../....aaaaa...."],
	["..w../.bba./abbaa/.baa./..a..",
		"...w.../..bwb../.bwbba./bwbbaaa/.bbaaa./..baa../...a...",
		"..w...w...w../..ba.bwb.ab../...bbbbbba.../...awwwbba.../..awwwbbbaa../.bwbbbbbbbbb./wwbbkbbbkbbww/.abbkbbbkbaa./..aabbbbbaa../...aabbbaa.../..ba.aaa.ab../..w...a...w.."],
	["..abb/.abb./abbb./..a../.a...",
		"...abbb/..abwb./.abbb../abwwbba/...aba./..aba../..a....",
		".....abbbbbb./....abwwwwb../...abbbbbba../..abbbbbaa.../.abbbbbba..../.abbkbbbkbaa./abbbkbbbkbbba/.aaabbbbbbaa./....aabbbaa../....abbaa..../...abaa....../...aa......../..a.........."],
	["..b../.aba./abbaa/aabaa/.aaa.",
		"...b.../...a.../..aba../.abbba./abwbbaa/abbbaaa/.aaaaa.",
		".......abb.../....abaab..../.....aaa...../......a....../....bbbbb..../...bwwwbbb.../..bwwbbbbba../..bbbbbbbbba./.abbkbbbkbbba/.abbkbbbkbbba/abbbbbbbbbbba/aaaabbbbbaaaa/..aaaaaaaaa.."],
	["..b../..w../bbwbb/.aba./a...a",
		"...b.../...w.../..bwb../bbwbbbb/.abwwa./..aba../.a...a.",
		"......w....../.....bwb...../.....bwb...../....bwwwb..../bbbbbwwwbbbbb/.bwwwwwwwwba./..abkwwwkba../...akwwwka.../...bwwwwwb.../..abbbabbba../..abaa.aaba../..aa.....aa.."],
	["..bb./.ba../ab.../.bab./..aa.",
		"...bb../..bw.../.bba.../abwa.../abbaa.b/.aabba./..aaa..",
		".....bbbb..../...bbwwb...../..bbwwb....../.abbwb......./.abbb.......b/abbbbb.....b./abbbkbbbkbbb./abbbkbbbkbba./.abbbbbbbbaa./.aabbbbbbaa../..aaabbbaa.../....aaaa....."]
]

const WINGS: = [
	["w...../cw..../ccw.../accw../.accww/w.bbcc/.wwbcc/..awbc/...abb/....aa",
		"....../....../w...../cw..../acww../.accww/w.abbc/.wwbcc/..aabc/....bb"],
	["..w.../..cw../..cbw./w..cb./wcw.bw/.wcbwb/..wbbb/.wcbwb/w..cb./...w..",
		"....../..w.../..cw../w..cw./wcw.bw/.wcbwb/..wbbb/.wcbwb/w..cb./...w.."],
	["www.../.bbw../..bcw./.bbccw/bbwwbc/...wbc/..wbc./.wb.../w...../......",
		"....../....../www.../.bbw../..bcw./.bbccw/bbwwbc/...wbc/..wbc./.wb..."],
	[".ww.../wccw../wcbbw./.wbabw/.wcabb/..wabb/.bbabb/bbab../.bb.../......",
		"....../....../.ww.../wccw../wcbbw./.wbabw/.wcabb/..wabb/.bbabb/bbab.."],
	["w...../ww..../www.../.wwww./..wwww/wwbyyw/.wwwby/..wwww/.wwyy./...ww.",
		"....../....../w...../www.../.wwww./..wwww/wwbyyw/.wwwby/..wwww/.wwyy."],
	["a...../aa..../aba.../abbaa./.acbba/.abbba/.aa.ba/a....a/....../......",
		"....../....../a...../aaa.../abbaa./.acbba/.abbba/.aa.ba/a....a/....a."]
]

var cache: Dictionary = {}

func tier(level: int) -> int:
	return 4 if level >= 10 else 3 if level >= 7 else 2 if level >= 5 else 1 if level >= 3 else 0

func preview(spell: Dictionary, card: Dictionary) -> int:
	if card.kind not in ["power", "geometry"]: return 0
	var next: = mini(10, int(spell.power) + (int(card.value) if card.kind == "power" else 1))
	return next if tier(next) > tier(spell.power) else 0

func paint(img: Image, rows: Array, at: Vector2i, palette: Dictionary, flip: bool = false):
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] == ".": continue
			var p: = at + Vector2i(row.length() - 1 - x if flip else x, y)
			for v in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if img.get_pixelv(p + v).a == 0: img.set_pixelv(p + v, Color("28183e"))
			img.set_pixelv(p, palette[row[x]])

func texture(el: int, rank: int, frame: int) -> Texture2D:
	var key: = el * 10 + rank * 2 + frame
	if cache.has(key): return cache[key]
	var col: Array = PALETTE[el]
	var ink: = {"a": Color(col[0]), "b": Color(col[1]), "c": Color(col[2]), "w": Color("fff9e3"), "k": Color("271836"), "g": Color("ffb439"), "y": Color("fff09c")}
	var img: = Image.create_empty(27, 25, false, Image.FORMAT_RGBA8)
	if rank >= 3:
		var wing: = ["w.....", "cw....", "ccww..", ".cccww", "..accw", ".wwccc", "..ccca", "....aa"] if frame == 0 else ["....ww", "..wwcc", "wwccca", ".cccca", "..wcca", "...cca"]
		if rank == 4: wing = Array(WINGS[el][frame].split("/"))
		for side in [0, 1]: paint(img, wing, Vector2i(1 + side * 19, 9 if rank == 4 else 10 + frame * 4), ink, side == 1)
	var rows: = Array(FACES[el][mini(2, rank)].split("/"))
	var offset: = Vector2i(13 - rows[0].length() / 2, 16 - rows.size() / 2)
	paint(img, rows, offset, ink)
	if rank >= 2:
		for side in [-1, 1]:
			img.set_pixel(13 + side * 3, offset.y + [9, 7, 6, 9, 7, 7][el], Color("ff9f99"))
	if rank == 4:
		paint(img, ["....y....", "y..ygy..y", "gyggwggyg", "gyyyyyyyg", ".gggcggg.", ".yyyyyyy."], Vector2i(9, 1 + frame), ink)

	img.resize(108, 100, Image.INTERPOLATE_NEAREST)
	cache[key] = ImageTexture.create_from_image(img)
	return cache[key]

func spirit(g, p: Vector2, el: int, rank: int, width: float, alpha: float, phase: float = 0):
	var frame: = int(g.anim_time * 7 + phase) % 2
	var span: = Vector2(width, width * 25 / 27)

	var pos: = (p - Vector2(width * 0.5, width * 16.5 / 27)).round()
	g.draw_target.draw_texture_rect(texture(el, rank, frame), Rect2(pos, span.round()), false, Color(Color.WHITE, alpha))

func glint(d, p: Vector2, el: int, w: float, c: Color, fade: float):
	var color: = Color(c, fade)
	var x: = Vector2.RIGHT * w
	var y: = Vector2.DOWN * w
	match el:
		0: d.draw_colored_polygon(PackedVector2Array([p - x, p - y * 1.9, p + x, p + y]), color)
		1:
			for i in 3:
				var v: = x.rotated(i * PI / 3)
				d.draw_line(p - v, p + v, color, 2)
		2: d.draw_polyline(PackedVector2Array([p + x - y, p - x * 0.5, p + x * 0.5, p - x + y]), color, 2)
		3: d.draw_circle(p, w, color, false, 1.5)
		4:
			d.draw_line(p - x, p + x, color, 2)
			d.draw_line(p - y * 1.5, p + y * 1.5, color, 2)
		5: d.draw_arc(p, w, -0.2, PI * 1.43, 7, color, 2)


func rune(g, p: Vector2, el: int, size: float, fade: float):
	spirit(g, p, el, 0, size * 3.8, fade)

func streamers(d, head: Vector2, end: Vector2, side: Vector2, c: Color, tip: Color, phase: float, alpha: float):
	for sign_x in [-1, 1]:
		var edge: = PackedVector2Array()
		for i in 12:
			var t: = i / 11.0
			var width: float = sin(t * PI) * sin(phase + TAU * t) * 15 * sign_x
			edge.append((head.lerp(end, t) + side * width).round())
		d.draw_polyline(edge, Color(c if sign_x > 0 else tip, alpha * 0.52), 6)
		d.draw_polyline(edge, Color(Color("fff5cb") if sign_x > 0 else tip, alpha), 2)

func comet(g, p: Vector2, dir: Vector2, el: int, rank: int, size: float, alpha: float):
	var d = g.draw_target
	var c: = Color(PALETTE[el][0])
	var tip: = Color(PALETTE[el][2 if rank >= 3 else 1])
	var side: = dir.orthogonal()
	var length: = size * (0.48 + rank * 0.44)
	var head: = p - dir * size * 0.18
	var end: = p - dir * length
	if rank == 4 and alpha > 0.7 and g.options84.particles > 0:
		streamers(d, head, end - dir * size * 0.72, side, c, tip, g.anim_time * 8, alpha)
		rune(g, end - dir * size * 0.42, el, 14, alpha * 0.88)
	if rank > 0:
		var path: = PackedVector2Array()
		for i in range(7):
			var t: = i / 6.0
			var sway: = sin(t * 6 + g.anim_time * 10) * 4 * t
			if el == 2: sway = 5 * (1 if i % 2 else -1) * sin(t * PI)
			path.append(head.lerp(end, t) + side * sway)
		d.draw_polyline(path, Color(c, alpha * 0.38), 5 + rank * 2)
		d.draw_polyline(path, Color(tip, alpha * 0.93), 2 + rank)
		if rank >= 3:
			d.draw_polyline(PackedVector2Array([head, head.lerp(end, 0.42) + side * 9, end]), Color(c.lightened(0.4), alpha * 0.8), 2)
		if g.options84.particles > 0:
			for j in rank:
				var t: = fposmod(g.anim_time * 1.9 + j * 0.38, 1)
				glint(d, head.lerp(end, t) + side * (8 if j % 2 else -8), el, 3 + rank * 0.4, tip, alpha * (1 - t))
	if g.options84.glow and rank >= 2:
		d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2.ONE * size, Vector2.ONE * size * 2), false, Color(c, alpha * 0.55))
	if alpha > 0.7 and (rank < 2 or g.options84.particles > 0):
		marks.trail(d, p, dir, el, size, rank, alpha)
	spirit(g, p, el, rank, size * [2.15, 1.95, 1.55, 1.78, 2.42][rank], alpha)

func orbit(g, p: Vector2, r: float, el: int, rank: int, phase: float, fade: float, count: = 4):
	var d = g.draw_target
	var c: = Color(PALETTE[el][0])
	var tip: = Color(PALETTE[el][2 if rank >= 3 else 1])
	for i in count:
		var a: = phase + TAU * i / count
		var dir: = Vector2.from_angle(a)
		var end: = p + dir * r
		var span: = 0.24 + rank * 0.19
		d.draw_arc(p, r, a - span, a, 18, Color(c, 0.68 * fade), 2 + rank, true)
		if rank >= 2:
			d.draw_arc(p, r - 6, a - span * 0.7, a, 15, Color(tip, 0.82 * fade), 2, true)
		if rank >= 1 and g.options84.particles > 0:
			glint(d, p + dir.rotated( - span) * r, el, 3 + rank, tip, fade)
		if rank == 4 and fade > 0.65:
			var sweep: = PackedVector2Array()
			for j in 12:
				var k: = j / 11.0
				sweep.append(p + dir.rotated( - k * 1.24) * r * (1.0 - 0.23 * k))
			d.draw_polyline(sweep, Color(c, 0.38 * fade), 7)
			d.draw_polyline(sweep, Color("ffedac", 0.94 * fade), 2)
			if r > 60:
				rune(g, sweep[11], el, 17, fade)
		if rank < 2 and r >= 65 and fade > 0.6:
			marks.trail(d, end, dir.rotated(PI * 0.5), el, 23.0, rank, fade)
		var width: float = [59, 54, 43, 47, 62][rank]
		spirit(g, end, el, rank, minf(width, r * 1.17), fade, i)

func area(g, v: Dictionary, t: float, fade: float):
	var el: int = v.element
	var rank: = tier(v.power)
	if v.kind == "field":
		fields.draw(g, self, v, rank, t, fade)
		return
	var tip: = Color(PALETTE[el][2 if rank >= 3 else 1])
	var p: Vector2 = v.p
	var d = g.draw_target
	var r: float = v.radius
	if not g.seal_locked and not v.get("companion", false) and fade > 0.18:
		marks.imprint(g, p, r * 0.89, el, t, fade)
	if v.companion: orbit(g, p, r, el, rank, g.anim_time * 2.6, fade)
	for j in 4:
		var a: = j * PI / 2 + t * 2
		d.draw_arc(p, r * (0.53 + t * 0.47), a, a + 1.22, 16, Color(tip, fade * 0.52), 2 + rank, true)

func hit_sparks(g, p: Vector2, el: int, rank: int, t: float, alpha: float, r: float):
	var c: = Color(PALETTE[el][0])
	var tip: = Color(PALETTE[el][2 if rank >= 3 else 1])
	var count: = 3 + rank if g.options84.particles > 0 else 2
	for j in count:
		var dir: = Vector2.from_angle(j * TAU / count + el + 0.4 * t)
		var q: = p + dir * (0.38 + 0.9 * sqrt(t)) * r
		if rank >= 2: g.draw_target.draw_line(q - dir * 10, q, Color(c, alpha * 0.72), 2)
		glint(g.draw_target, q, el, (3 + rank) * alpha + 1, tip if j % 2 else c, alpha)
	if rank == 4: glint(g.draw_target, p, 4, 10 * (1 - t), Color("ffedaf"), alpha)
