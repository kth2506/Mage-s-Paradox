extends RefCounted

const INK: = Color("21152e")
const MINT: = Color("70ffce")
const HOT: = Color("ff525f")
const GOLD: = Color("ffce74")
const WHITE: = Color("fff6d7")
const MIRROR: = [
	".......w.......",
	"......wmw......",
	"....mmwbwmm....",
	"w..mbbbbbwmm..w",
	"mwmwbwwbbbtmwmm",
	".mtwbbbbbbbtmm.",
	"..mtbbbbbbtm...",
	"....mtbbbtm....",
	".....mtbtm.....",
	"......mtm......",
	".......w......."]

func line(m: Dictionary, index: int) -> PackedVector2Array:
	return m.rays.slice(index, index + m.stride)

func arrows(g, points: PackedVector2Array, color: Color, speed: float):
	var d = g.draw_target
	var dist: = fposmod(g.anim_time * speed, 62)
	for i in range(1, points.size()):
		var a: = points[i - 1]
		var b: = points[i]
		var length: = a.distance_to(b)
		var axis: = a.direction_to(b)
		while dist < length:
			var tip: = a + axis * dist
			var base: = tip - axis * 9
			var wing: = axis.orthogonal() * 7
			var v: = PackedVector2Array([base + wing, tip, base - wing])
			d.draw_polyline(v, INK, 6)
			d.draw_polyline(v, color, 3)
			dist += 62
		dist -= length

func shine(d, p: Vector2, c: Color, r: int):
	d.draw_rect(Rect2(p.round() - Vector2(r, 2), Vector2(2 * r, 4)), c)
	d.draw_rect(Rect2(p.round() - Vector2(2, r), Vector2(4, 2 * r)), c)
	d.draw_rect(Rect2(p.round() - Vector2(2, 2), Vector2(4, 4)), Color(WHITE, c.a))

func ribbon(d, path: PackedVector2Array, c: Color, width: float, fade: = 1.0):
	d.draw_polyline(path, Color(INK, 0.5 * fade), width + 4)
	d.draw_polyline(path, Color(c, 0.52 * fade), width)
	d.draw_polyline(path, Color(c, fade), width * 0.57)
	d.draw_polyline(path, Color(WHITE, fade), width * 0.2)



func reflected(g, s, m: Dictionary):
	var d = g.draw_target
	var fade: = smoothstep(0, s.RETURN * 0.54, m.duration)
	var start: int = m.contact_frame
	var stop: int = m.contact_segment
	var path: PackedVector2Array = m.rays.slice(start, start + stop + 1)
	path.append(m.bounce)
	path.append(m.finish)
	ribbon(d, path, MINT, 19, fade)
	var u: float = clampf(1 - m.duration / s.RETURN, 0, 1)
	var head: Vector2 = m.bounce.lerp(m.finish, minf(1, u * 1.55))
	g.seal_art.glow(g, head, MINT, 76)
	if g.options84.skill_fx:
		var id: int = g.battle_art.patterns.theme(g)
		g.battle_art.patterns.stamp(g, id, head, 49, fade)
		if u > 0.55:
			for i in 8:
				var ray: = Vector2.from_angle(TAU * (i + 0.5) / 8)
				var p: Vector2 = m.finish + ray * (36 + 108 * (u - 0.55))
				d.draw_line(p - ray * 18, p, Color(MINT, fade), 4)
				shine(d, p, Color(WHITE, fade), 7)
	else: shine(d, head, Color(WHITE, fade), 12)
	g.seal_art.tile(d, "prism", MIRROR, m.bounce, 3.7, Color(Color.WHITE, fade))

func guide(g, s, m: Dictionary):
	if m.has("result"):
		if m.result == "return": reflected(g, s, m)
		return
	var d = g.draw_target
	if m.warning > s.WINDUP: return
	var id: int = g.battle_art.patterns.theme(g)
	var colors: Array = g.battle_art.patterns.MOTIFS[id]
	var c: = Color(colors[0])
	var t: float = maxf(0, s.age(m))
	var path: = line(m, s.frame(m, t))


	var lead: float = minf(m.art_span, t + 0.42)
	var next: = line(m, s.frame(m, lead) if m.active else m.aim_index)
	if t < lead:
		d.draw_polyline(next, Color(INK, 0.64), 5)
		d.draw_polyline(next, Color(HOT, 0.74), 2)
		for i in [0, m.stride - 1]:
			if path[i].distance_squared_to(next[i]) < 18 * 18: continue
			for j in 5:
				var u: = fposmod(g.anim_time * 1.5 + j / 5.0, 1)
				var p: = path[i].lerp(next[i], u)
				d.draw_rect(Rect2(p.round() - Vector2(2, 2), Vector2(5, 5)), GOLD)
	if m.active:
		ribbon(d, path, HOT, 2 * s.RADIUS)
		arrows(g, path, WHITE, 195)
	else:
		var power: = 1.0 - smoothstep(0, s.WINDUP, m.warning)
		d.draw_polyline(path, INK, 9)
		d.draw_polyline(path, GOLD.lerp(HOT, power), 5)
		arrows(g, path, GOLD, 79)
		g.seal_art.progress(d, path[0] + Vector2(0, 39), power, GOLD.lerp(HOT, power))
	var root: = path[0]
	g.seal_art.glow(g, root, c, 76)
	g.battle_art.patterns.stamp(g, id, root, 61 if m.active else 52, 1)
	for side in [-1, 1]:
		shine(d, root + Vector2(32 * side, 7 * sin(5 * g.anim_time + side)), c, 5)

func foreground(g, s):
	var m: Dictionary = s.next_light(g)
	if m.is_empty(): return
	var q: Vector2 = g.swap_path.target if g.swap_path.aiming else g.double_position
	if not g.double_active: return
	s.preview(g, m, q)
	if s.guarding:
		var p: = q - Vector2(0, 74)
		g.seal_art.glow(g, p, MINT, 49)
		g.seal_art.tile(g.draw_target, "prism", MIRROR, p, 2.6)
	elif s.show_place(g):
		var p: Vector2 = m.spot
		g.seal_art.glow(g, p, MINT, 68)
		for side in [-1, 1]:
			var tip: Vector2 = p + Vector2(side * (29 + 4 * cos(g.anim_time * 7)), 0)
			var v: = PackedVector2Array([tip + Vector2(side * 8, -7), tip, tip + Vector2(side * 8, 7)])
			g.draw_target.draw_polyline(v, INK, 6)
			g.draw_target.draw_polyline(v, MINT, 3)
		g.seal_art.tile(g.draw_target, "prism", MIRROR, p, 3.1)
