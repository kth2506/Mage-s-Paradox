extends RefCounted

const INK: = Color("24152d")
const HOT: = Color("ff5261")
const GOLD: = Color("ffdb82")
const MINT: = Color("78ffcf")


func guide(g, s, m: Dictionary):
	var d = g.draw_target
	var t: float = maxf(0, s.age(m))
	var ends: PackedVector2Array = m.ends
	var now: int = s.frame(m, t)
	var last: int = s.frame(m, t + 0.57)
	if now >= last: return
	for n in [0.18, 0.82]:
		if m.slit >= 0 and absf(n - m.slit) * ends[now].distance_to(ends[now + 1]) < s.GAP: continue
		var path: = PackedVector2Array()
		for j in range(now, last, 6): path.append(ends[j].lerp(ends[j + 1], n))
		var tip: = ends[last].lerp(ends[last + 1], n)
		path.append(tip)
		if path[0].distance_squared_to(tip) < 24 * 24: continue
		d.draw_polyline(path, Color(INK, 0.65), 6)
		d.draw_polyline(path, Color(HOT, 0.67), 2)
		var dir: Vector2 = path[maxi(0, path.size() - 4)].direction_to(tip)
		var side: = dir.orthogonal() * 8
		var arrow: = PackedVector2Array([tip - dir * 12 + side, tip, tip - dir * 12 - side])
		d.draw_polyline(arrow, INK, 7)
		d.draw_polyline(arrow, GOLD, 4)



func trim(g, m: Dictionary, a: Vector2, b: Vector2, dir: Vector2, side: Vector2):
	var d = g.draw_target
	var n: = floori(a.distance_to(b) / 37.0)
	var tint: = Color(g.battle_art.patterns.MOTIFS[50 + m.stroke][1])
	var line: = Color("ff9b69") if m.active else Color("dd6382")
	var size: = 1.0 if m.active else 0.74
	var t: float = g.anim_time * 5.2
	for i in n:
		var p: = a.lerp(b, (i + 0.5) / n)
		var u: = dir * size
		var v: = side * (size if i % 2 else - size)
		var r: = sin(1.65 * i + t)
		match m.stroke:
			g.upper.strokes.INK:
				var dot: = p + v * (9 + 3 * r)
				d.draw_circle(dot, 9, INK)
				d.draw_circle(dot, 7, Color("9451ca"))
				d.draw_rect(Rect2(dot - Vector2(4, 4), Vector2(4, 4)), tint)
			g.upper.strokes.FOLD:
				d.draw_colored_polygon(PackedVector2Array([p - u * 17, p + u * 16, p + v * 18]), line)
				d.draw_polyline(PackedVector2Array([p - u * 17, p + v * 18, p + u * 16]), GOLD, 2)
				d.draw_line(p + v * 18, p + u * 3, INK, 2)
			g.upper.strokes.WICK:
				var h: = 18 + 6 * r
				d.draw_colored_polygon(PackedVector2Array([p - u * 12, p + Vector2(4 * r, - h - 5), p + u * 12]), Color("fb5634"))
				d.draw_colored_polygon(PackedVector2Array([p - u * 6, p + Vector2(3 * r, - h), p + u * 6]), GOLD)
			g.upper.strokes.QUILL:
				for j in 3:
					var at: = p + u * (j - 1) * 8
					d.draw_line(at, at + u * 11 + v * (19 - 4 * j), tint, 4)
			g.upper.strokes.BUBBLE:
				var dot: = p + v * 9
				d.draw_circle(dot, 10, INK)
				d.draw_circle(dot, 8, Color("4681c9"))
				d.draw_circle(dot, 8, tint, false, 2)
				d.draw_rect(Rect2(dot - Vector2(4, 5), Vector2(4, 4)), Color.WHITE)
			g.upper.strokes.WEB:
				for k in [-1, 1]:
					var strand: = PackedVector2Array([p - u * 19 + v * k * 15, p + v * k * 6, p + u * 19 + v * k * 15])
					d.draw_polyline(strand, Color("ffd4b7"), 2)
			g.upper.strokes.PRESS:
				var teeth: = PackedVector2Array([p - u * 9, p - u * 9 + v * 17, p + u * 9 + v * 17, p + u * 9])
				d.draw_colored_polygon(teeth, Color("795678"))
				d.draw_polyline(teeth, tint, 3)
			g.upper.strokes.EYE:
				d.draw_line(p, p + u * 7 + side * (1 if m.lane == 0 else -1) * size * 21, Color("ed96ff"), 5)
			g.upper.strokes.SAND:
				var grain: = p + v * (8 + 7 * (1 + r))
				d.draw_rect(Rect2(grain - Vector2(3, 3), Vector2(6, 6)), GOLD)
				d.draw_rect(Rect2(grain + u * 8, Vector2(4, 4)), tint)

func band(g, m: Dictionary, a: Vector2, b: Vector2, power: float):
	var d = g.draw_target
	var length: = a.distance_to(b)
	if length < 0.5: return
	var dir: = a.direction_to(b)
	var side: = dir.orthogonal()
	var edge: = side * (9 if m.active else 5)
	d.draw_line(a, b, Color(HOT, 0.28 if m.active else 0.1), 32 if m.active else 21)
	trim(g, m, a, b, dir, side)
	d.draw_line(a, b, INK, 24 if m.active else 15)
	d.draw_line(a, b, Color("ff394e") if m.active else Color("9a3557"), 19 if m.active else 9)
	d.draw_line(a, b, Color("fff4cd") if m.active else HOT, 8 if m.active else 3)
	for sign_y in [-1, 1]:
		var off: Vector2 = edge * sign_y
		d.draw_line(a + off, b + off, Color(GOLD, 0.46 + 0.54 * power), 2)

	var step: = 28.0
	var x: = fposmod(g.anim_time * (82 if m.active else 43), step)
	while x < length:
		var pos: = a + dir * x
		d.draw_line(pos - edge * 0.8, pos + edge * 0.8, Color("ffd46b") if m.active else Color("ffae99"), 3)
		x += step
	if not m.active:
		var end: = a.lerp(b, power)
		d.draw_line(a, end, GOLD, 3)
		d.draw_rect(Rect2(end - Vector2(4, 4), Vector2(8, 8)), Color.WHITE)

func knot(g, m: Dictionary, point: Vector2, power: float):
	var d = g.draw_target
	var r: = 24 + 3 * power
	var diamond: = PackedVector2Array()
	for i in 5: diamond.append(point + Vector2.from_angle(i * PI / 2) * r)
	d.draw_colored_polygon(diamond.slice(0, 4), INK)
	d.draw_polyline(diamond, HOT if m.active else GOLD, 3)
	g.battle_art.patterns.stamp(g, 50 + m.stroke, point, 41 + power * 4, 1.0)

func torn(d, p: Vector2, dir: Vector2):
	var side: = dir.orthogonal() * 13
	var notch: = PackedVector2Array([p + side - dir * 6, p + dir * 5, p - side - dir * 6])
	d.draw_polyline(notch, INK, 10)
	d.draw_polyline(notch, MINT, 5)

func spark(d, p: Vector2, progress: float):
	for j in 8:
		var dir: = Vector2.from_angle(j * TAU / 8)
		var point: = p + dir * (12 + progress * (53 if j % 2 else 38))
		d.draw_line(point, point + dir * (20 * (1 - progress)), MINT if j % 2 else Color.WHITE, 6 * (1 - progress) + 1)

func prompt(g, p: Vector2):
	var d = g.draw_target
	var pos: = p + Vector2(0, -35)
	d.draw_line(pos, p, INK, 7)
	d.draw_line(pos, p, MINT, 3)
	d.draw_circle(pos, 17, INK)
	d.draw_circle(pos, 16, MINT, false, 2)
	if g.touch.enabled:
		for sign_x in [-1, 1]:
			var tip: Vector2 = pos + Vector2(9, 4) * sign_x
			d.draw_line(tip, tip - Vector2(18 * sign_x, 0), MINT, 3)
			d.draw_line(tip, tip - Vector2(5, 5) * sign_x, MINT, 3)
	else:
		g.text_center_fit(pos + Vector2(0, 7), "R", 25, 21, MINT)

func foreground(g, s):
	var d = g.draw_target
	var q: Vector2 = g.swap_path.target if g.swap_path.aiming else g.double_position
	var show: bool = g.options84.hints and g.double_active and g.double_recharge <= 0 and not g.swap_path.danger
	var cue: = Vector2.INF
	for m in g.boss_counter_regions:
		if m.duration <= 0: continue
		var j: int = s.frame(m, s.age(m))
		var a: Vector2 = m.ends[j]
		var b: Vector2 = m.ends[j + 1]
		var length: = a.distance_to(b)
		var dir: Vector2 = (b - a) / length
		var power: float = clampf(1 - m.warning / m.tell, 0, 1)
		if m.slit >= 0:
			var cut: = a.lerp(b, m.slit)
			if m.slit * length > s.GAP:
				band(g, m, a, cut - dir * s.GAP, power)
				knot(g, m, a, power)
				torn(d, cut - dir * s.GAP, dir)
			if (1 - m.slit) * length > s.GAP:
				band(g, m, cut + dir * s.GAP, b, power)
				knot(g, m, b, power)
				torn(d, cut + dir * s.GAP, - dir)
			if m.flash > 0: spark(d, cut, 1.0 - m.flash / 0.34)
			continue
		band(g, m, a, b, power)
		knot(g, m, a, power)
		knot(g, m, b, power)
		if not show: continue
		var fraction: float = s.crossing(m, g.player, q)
		if fraction < 0: continue
		var point: = a.lerp(b, fraction)

		for side in [-1, 1]:
			var cap: Vector2 = point + dir * side * s.GAP
			if (cap - a).dot(cap - b) < 0: torn(d, cap, - dir * side)
		for side in [-1, 1]:
			var v: = Vector2(8, 8 * side)
			d.draw_line(point - v, point + v, INK, 8)
			d.draw_line(point - v, point + v, MINT, 4)
		if not cue.is_finite(): cue = point
	if cue.is_finite(): prompt(g, cue)
