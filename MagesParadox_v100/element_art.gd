extends RefCounted


const PIXELS: = [
	[".....l...", "....ll...", "..l.llo..", "..olllo.l", ".oolwwolo", ".olwwlllo", "olwwwwllo", "olwwwwlo.", ".ollwlo..", "..oooo..."],
	[".....w.....", ".l..lwl..l.", ".wl.lwl.lw.", ".wwlowolww.", ".lwlowolwl.", "..olwwwlo..", "..llololl..", "..olololo..", "...ooooo..."],
	[".....wwll", "....wwll.", "...wwll..", "..wwwwww.", "..llllwl.", "....lwl..", "...lwl...", "..lw.....", ".l......."],
	["....ll....", "..llwwll..", ".lwwlllol.", "lwwllwwlol", "llolllllol", "oolllloooo", "..owwwo...", "..owowo...", "...ooo...."],
	[".....w.....", ".....w.....", "....lwl....", "....lwl....", "...lwwwl...", "wwwlwwwlwww", "...lwwwl...", "....lwl....", "....lwl....", ".....w.....", ".....w....."],
	["....llll..", "..llwoo...", "..lwo.....", ".lwo......", ".lwo....l.", ".lwo...lll", ".lwo....l.", "..lwo....w", "...lwwwwl.", "....ollo.."]
]
const INK: = "211934"
const DARK: = ["d13a39", "3383d8", "7150cb", "408450", "e58d34", "6136ad"]
const LIGHT: = ["ff8637", "77e5ff", "bc95ff", "a0e75a", "ffd756", "b189ff"]
const CORE: = ["fff59d", "e4ffff", "fff790", "eeffc3", "fffde0", "e7dbff"]
var sprites: Dictionary = {}

func icon(d, p: Vector2, el: int, pixel: float, alpha: float):
	if alpha <= 0: return
	if not sprites.has(el):
		var rows: Array = PIXELS[el]
		var img: = Image.create_empty(rows[0].length() + 2, rows.size() + 2, false, Image.FORMAT_RGBA8)
		var colors: = {"o": Color(DARK[el]), "l": Color(LIGHT[el]), "w": Color(CORE[el])}
		for y in rows.size():
			for x in rows[y].length():
				if rows[y][x] == ".": continue
				var at: = Vector2i(x + 1, y + 1)
				for v in [Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT]:
					if img.get_pixelv(at + v).a == 0: img.set_pixelv(at + v, Color(INK))
				img.set_pixelv(at, colors[rows[y][x]])
		img.resize(img.get_width() * 4, img.get_height() * 4, Image.INTERPOLATE_NEAREST)
		sprites[el] = ImageTexture.create_from_image(img)
	var tex: Texture2D = sprites[el]
	var size: Vector2 = (tex.get_size() * (pixel / 4)).round()
	d.draw_texture_rect(tex, Rect2((p - size * 0.5).round(), size), false, Color(Color.WHITE, alpha))

func status(g, e: Dictionary, compact: bool):
	if not g.options84.skill_fx or g.seal_locked: return
	var d = g.draw_target
	var p: Vector2 = e.p
	var clock: float = g.anim_time * 5 + p.x * 0.03
	var chilled: bool = e.get("freeze", 0.0) > 0 and not e.boss
	if chilled and compact:
		icon(d, p, 1, 1.6, 1.0)
		return
	if chilled:

		for side in [-1, 1]:
			crystal(d, p + Vector2(13 * side, 1), Vector2(0.27 * side, -1), 21 + int(e.elite) * 12, 0.92)
		icon(d, p - Vector2(0, 5), 1, 1.6, 1.0)
		return
	if compact: return
	var el: int = e.get("last_element", -1)
	if el == 4 and e.get("flash", 0) > 0: return
	if el == 1 and e.slow > 0:
		icon(d, p + Vector2(0, 2), 1, 1.45, 0.92)
	elif el == 5 and e.slow > 0:
		icon(d, p + Vector2(0, 2), 5, 1.5, 0.88)
	elif e.poison > 0 and (el == 3 or e.burn <= 0):
		icon(d, p + Vector2(11, -6 + sin(clock) * 2), 3, 1.45, 0.96)
		for i in mini(3, e.get("venom", 0)):
			var t: = fposmod(clock * 0.26 + i * 0.37, 1)
			d.draw_rect(Rect2((p + Vector2(13 - i * 7, -15 - t * 21)).round(), Vector2.ONE * 4), Color("bdff78", 1 - t))
	elif e.burn > 0:
		icon(d, p + Vector2(-11, -7 - absf(sin(clock)) * 4), 0, 1.6, 0.95)
	elif el == 2 and e.get("charge", 0) > 0:
		icon(d, p, 2, 1.35, 0.85)

func crystal(d, p: Vector2, axis: Vector2, height: float, alpha: float):
	var a: = axis * height
	var s: = a.orthogonal() * 0.26
	var edge: = p + a * 0.32
	var pts: = PackedVector2Array([p.round(), (edge + s).round(), (p + a).round(), (edge - s).round(), p.round()])
	d.draw_colored_polygon(pts.slice(0, 4), Color("418aff", alpha))
	d.draw_colored_polygon(PackedVector2Array([p, edge + s, p + a]), Color("83eaff", alpha))
	d.draw_polyline(pts, Color("d9ffff", alpha), 1.7)

func bubble(d, p: Vector2, r: float, fade: float):
	d.draw_circle(p, r, Color("589c33", fade * 0.8))
	d.draw_circle(p, r, Color("c5ff77", fade), false, 2)
	d.draw_rect(Rect2((p - Vector2.ONE * r * 0.57).round(), Vector2.ONE * maxf(2, r * 0.35)), Color("f1ffc5", fade))


func trail(d, p: Vector2, dir: Vector2, el: int, size: float, rank: int, fade: float):
	var side: = dir.orthogonal()
	var span: = size * (0.98 + rank * 0.18)
	var tail: = p - dir * span
	var bright: = Color(CORE[el], fade)
	var tint: = Color(LIGHT[el], fade * 0.82)
	match el:
		0:
			for i in 3:
				var pos: = p.lerp(tail, 0.47 + i * 0.33) + side * ((i % 2) * 2 - 1) * 4
				var w: = 9 - i * 2
				d.draw_rect(Rect2((pos - Vector2.ONE * w / 2).round(), Vector2.ONE * w), bright if i == 1 else tint)
		1:
			crystal(d, tail, dir, span * 1.24, fade)
		2:
			var path: = PackedVector2Array([tail, tail.lerp(p, 0.41) + side * 6, tail.lerp(p, 0.54) - side * 6, p])
			d.draw_polyline(path, tint, 5)
			d.draw_polyline(path, bright, 2)
		3:
			bubble(d, tail + side * 4, 4.5, fade)
			bubble(d, tail.lerp(p, 0.43) - side * 4, 3, fade)
		4:
			d.draw_line(tail - dir * 12, p, tint, 5)
			d.draw_line(tail - dir * 12, p, bright, 2)
			d.draw_line(tail - side * 6, tail + side * 6, bright, 2)
		5:
			for i in 2:
				var tip: = tail + dir * 9 * i
				d.draw_polyline(PackedVector2Array([tip + side * 8, tip - dir * 5, tip - side * 8]), bright if i else tint, 2)


func imprint(g, p: Vector2, r: float, el: int, t: float, fade: float):
	var d = g.draw_target
	var tint: = Color(LIGHT[el], fade * 0.85)
	var light: = Color(CORE[el], fade)
	var n: int = [7, 6, 5, 6, 4, 3][el]
	for j in n:
		var dir: = Vector2.from_angle(j * TAU / n)
		match el:
			0:
				var tip: = p + dir * r * (0.35 + 0.4 * t)
				icon(d, tip - Vector2(0, r * 0.18 * t), 0, minf(2.6, r * 0.024), fade)
			1:
				crystal(d, p + dir * r * 0.29, dir, r * 0.56, fade)
			2:
				var mid: = p + dir * r * 0.83
				var path: = PackedVector2Array([p + dir * r * 0.12, p + dir * r * 0.52, mid - dir.rotated(0.54) * r * 0.34, mid])
				d.draw_polyline(path, tint, 4)
				d.draw_polyline(path, light, 1.5)
			3:
				var u: = fposmod(t * 1.45 + j * 0.38, 1)
				var pos: = p + dir * r * (0.64 if j % 2 else 0.46) - Vector2(0, u * r * 0.22)
				bubble(d, pos, minf(17, r * 0.16) * (0.58 + 0.42 * u), fade * (1 - u * 0.4))
				if j % 2 == 0: icon(d, pos, 3, minf(1.75, r / 60), fade)
			4:
				var s: = dir.orthogonal() * r * 0.09
				var core: = p + dir * r * 0.36
				d.draw_colored_polygon(PackedVector2Array([p, core + s, p + dir * r * 0.92, core - s]), tint)
				d.draw_line(p, p + dir * r * 0.86, light, 2)
			5:
				var path: = PackedVector2Array()
				for k in 11:
					var u: = k / 10.0
					path.append(p + dir.rotated(u * 1.85 - t * 2.8) * r * (0.86 - 0.64 * u))
				d.draw_polyline(path, Color("220e47", fade), minf(16, r * 0.16))
				d.draw_polyline(path, Color("7136c5", fade), minf(10, r * 0.09))
				d.draw_polyline(path, tint, 2.5)
				icon(d, path[3], 5, minf(2.4, r * 0.023), fade)

func impact(g, v: Dictionary, t: float, alpha: float):
	var p: Vector2 = v.p
	var d = g.draw_target
	var delta: Vector2 = v.direction
	match v.kind:
		"arc":
			var u: = clampf((t - v.power * 0.15) * 3.6, 0, 1)
			if u <= 0: return
			var end: = p + delta * u
			g.draw_bolt_branch(p, end, Color("af88ff"), alpha, 4)
			icon(d, end, 2, 1.8, alpha)
		"flare":
			if t <= 0: return
			var reach: float = v.radius * sqrt(t)
			var center: = p - Vector2(0, 12 * t)
			d.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2.ONE * 76, Vector2.ONE * 152), false, Color("ff7228", alpha * 0.8))
			var flash: = PackedVector2Array()
			for j in 16:
				var dir: = Vector2.from_angle(j * TAU / 16.0)
				flash.append(center + dir * reach * (0.95 if j % 2 else 0.42))
			d.draw_colored_polygon(flash, Color("ff782e", alpha * 0.75))
			flash.append(flash[0])
			d.draw_polyline(flash, Color("ffe589", alpha), 2)
			for i in 5:
				var dir: = Vector2.from_angle(i * TAU / 5)
				var tip: = p + dir * reach
				d.draw_line(tip - dir * reach * 0.46, tip, Color("ff973c", alpha), 4)
				icon(d, tip - Vector2(0, 17 * t), 0, 2.1, alpha)
			icon(d, center, 0, 3.4, alpha)
		"frost_wave":
			if g.seal_locked: return
			if delta.is_zero_approx():
				for side in [-1, 1]:
					var dir: = Vector2(side * 0.9, -0.44)
					crystal(d, p + dir * (10 + t * 18), dir, 14.0 * (1.0 - t), alpha)
			else:
				var axis: = delta.normalized()
				for side in [-1, 1]:
					var offset: Vector2 = axis.orthogonal() * side * 12
					var edge: = p + offset + delta * sqrt(t)
					d.draw_line(p + offset + delta * t * t, edge, Color("93eaff", alpha), 3)
					crystal(d, edge, axis.rotated(side * 0.42), 21.0 * (1.0 - t), alpha)
		"shatter":
			for i in 6:
				var dir: = Vector2.from_angle(i * TAU / 6 + 0.35)
				crystal(d, p - Vector2(0, 18) + dir * (9 + t * 22), dir, 18 * (1.0 - 0.58 * t), alpha)
		"spore":
			if t <= 0: return
			var path: = PackedVector2Array()
			for j in 9:
				var u: = clampf(t * 1.6, 0, 1) * j / 8.0
				path.append(p + delta * u - Vector2(0, 12 + sin(u * PI) * 42))
			d.draw_polyline(path, Color("5ec53e", 0.6 * alpha), 6)
			d.draw_polyline(path, Color("dbff92", alpha), 2)
			for i in 3:
				var u: = clampf((t - i * 0.1) * 1.6, 0, 1)
				var q: = p + delta * u - Vector2(0, 12 + sin(u * PI) * 42)
				if i == 0: icon(d, q, 3, 2.9, alpha)
				else: bubble(d, q, 7.0 - i, alpha)
		"sunbeam":
			var height: = 127.0 * (1.0 - t * t)
			var foot: = p - Vector2(0, 8)
			var top: = foot - Vector2(0, height)
			d.draw_line(top, foot, Color("ffb53e", alpha * 0.42), 22 * (1 - t) + 1)
			d.draw_line(top, foot, Color("fff7bc", alpha), 6 * (1 - t) + 1)
			icon(d, top, 4, 2.3, alpha)
			g.evolution.glint(d, foot, 4, 23, Color("fffacd"), alpha)
		"drag":
			var dir: = delta.normalized()
			var side: = dir.orthogonal() * 8
			for i in 2:
				var q: = p + delta * t - dir * (12 - i * 10)
				var arrow: = PackedVector2Array([q + side - dir * 7, q, q - side - dir * 7])
				d.draw_polyline(arrow, Color("201432", alpha), 5)
				d.draw_polyline(arrow, Color("d19aff" if i == 0 else "fff1ff", alpha), 2)
