extends RefCounted



const LIFT: = 0.18
const DURATION: = 0.4
const GOLD: = Color("ffda77")
const MINT: = Color("77ffe0")
const CREAM: = Color("fffadb")

static func pulse(left: float) -> float:
	var age: = DURATION - left
	return smoothstep(0.0, 0.075, age) * (1.0 - smoothstep(0.096, 0.19, age))

static func glow(g, center: Vector2, size: Vector2, color: Color, alpha: float):
	if g.options84.glow and alpha > 0.0:
		g.draw_target.draw_texture_rect(g.GLOW_ART, Rect2(center - size * 0.5, size), false, Color(color, alpha))

static func behind(g):
	var age: float = DURATION - g.levelup_fx
	var rise: = smoothstep(0.0, LIFT, age)
	var fade: = 1.0 - smoothstep(0.12, 0.26, age)
	if fade <= 0: return
	var d = g.draw_target
	var power: = pulse(g.levelup_fx)
	glow(g, Vector2(0, -5), Vector2(166, 46), GOLD, 0.68 * fade)
	glow(g, Vector2(0, -5 - 57 * rise), Vector2(129, 169), MINT, 0.78 * power)

	for i in range(4 + g.options84.particles * 2):
		var u: = clampf((age - 0.013 * (i * 3 % 5)) / 0.17, 0, 1)
		if u <= 0 or u >= 1: continue
		var side: float = 1 if i % 2 else -1
		var x: float = side * (19 + (i * 11) % 34 + 9 * u * u)
		var y: float = 4 - u * (86 + (i * 17) % 38)
		var h: = roundf(sin(PI * u) * (19 + i % 3 * 9))
		var ink: = MINT if i % 3 == 0 else GOLD
		var p: = Vector2(x, y).round()
		var tail: = Vector2( - side * 6 * u, h)
		d.draw_line(p, p + tail, Color(ink, 0.48 * fade), 2)
		d.draw_line(p, p + tail * 0.45, Color(CREAM, 0.85 * fade), 2)
		g.MoonUI.glint(g, p, 4, Color(ink, fade))

static func in_front(g):
	var age: float = DURATION - g.levelup_fx
	var d = g.draw_target
	var fade: = 1.0 - smoothstep(0.13, 0.23, age)
	var rise: = smoothstep(0.0, 0.16, age)


	if fade > 0:
		var p: = Vector2(0, 1 - 75 * rise)
		var span: = 29.0 + 15.0 * sin(PI * rise)
		glow(g, p, Vector2(116, 48), CREAM, 0.56 * fade)
		var ribbon: = PackedVector2Array()
		var tip: = Vector2.ZERO
		for i in 19:
			var t: = i / 18.0
			var angle: = lerpf(-0.28, PI + 0.42, t) + rise * 1.4 - 0.7
			var v: = Vector2( - cos(angle) * span, sin(angle) * 10 - 21 * (t - 0.5))
			tip = p + v
			ribbon.append(tip)
		d.draw_polyline(ribbon, Color(GOLD, 0.48 * fade), 5)
		d.draw_polyline(ribbon, Color(CREAM, 0.94 * fade), 2)
		g.MoonUI.glint(g, tip, 6, Color(CREAM, fade))
	var scatter: = smoothstep(0.045, DURATION, age)
	for i in range(4 + g.options84.particles * 3):
		var t: = clampf((age - 0.013 * (i % 5)) / 0.31, 0, 1)
		var alpha: = sin(PI * t)
		if alpha <= 0.05: continue
		var side: = 1 if i % 2 else -1
		var pos: = Vector2(side * (21 + (i * 13) % 26 + scatter * 23), -4 - (58 + i * 29 % 67) * (1.0 - (1 - t) * (1 - t)))
		var color: = MINT if i % 3 == 1 else GOLD
		g.MoonUI.glint(g, pos, roundi(2 + alpha * (3 + i % 4)), Color(color, alpha))
		d.draw_rect(Rect2(pos.round() - Vector2.ONE, Vector2(2, 2)), Color(CREAM, alpha))
	var pop: = smoothstep(0.083, 0.135, age) * (1.0 - smoothstep(0.23, DURATION, age))
	if pop <= 0: return
	var top: = Vector2(0, -67 - 23 * rise - 22 * scatter).round()
	glow(g, top, Vector2(84, 84), GOLD, 0.78 * pop)
	var size: = (Vector2(23, 19) * (1.1 + 0.7 * pop)).round()
	var star: Texture2D = g.xp_stars.sprites[4 + int(age > 0.17)]
	d.draw_texture_rect(star, Rect2((top - size * 0.5).round(), size), false, Color(Color.WHITE, pop))
