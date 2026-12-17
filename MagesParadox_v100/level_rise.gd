extends RefCounted



const LIFT := 0.36
const DURATION := 0.96
const GOLD: = Color("ffda77")
const MINT: = Color("77ffe0")
const CREAM: = Color("fffadb")

static func lift_time(g) -> float:
	return LIFT if g.options84.skill_fx else 0.18

# Keep the shadow and collision point on the ground.
static func offset(g) -> Vector2:
	if g.awakening <= 0 or g.levelup_fx <= 0: return Vector2.ZERO
	var t := beat(g) / LIFT
	return Vector2.UP * roundf((18.0 if g.options84.skill_fx else 9.0) * sin(PI * t))

static func beat(g) -> float:
	var age: float = DURATION - g.levelup_fx
	# Keep the phase frozen while paused, including across a change of graphics settings.
	return age * LIFT / (age + g.awakening) if g.awakening > 0 else age

static func pulse(left: float) -> float:
	var age: = DURATION - left
	return smoothstep(0.0, 0.11, age) * (1.0 - smoothstep(0.16, LIFT, age))

static func glow(g, center: Vector2, size: Vector2, color: Color, alpha: float):
	if g.options84.glow and alpha > 0.0:
		g.draw_target.draw_texture_rect(g.GLOW_ART, Rect2(center - size * 0.5, size), false, Color(color, alpha))

# Staggered pixel streaks. Both edges travel up, so the bases lift off the floor.
static func sweep(g, age: float):
	for lane in range(3 if g.options84.skill_fx else 1):
		var t := age - lane * 0.025
		var head := smoothstep(0.0, 0.24, t)
		var tail := smoothstep(0.09, 0.36, t)
		if head - tail < 0.025: continue
		var height := 144 - lane * 24
		var ink := MINT if lane == 1 else GOLD
		var fade := 1.0 - smoothstep(0.22, 0.36, age)
		for y in range(int(tail * height / 4) * 4, int(head * height), 4):
			var u := float(y) / height
			var x := roundf(14 + lane * 15 + 23 * sin(PI * u) + 15 * u)
			var w := roundf((6 - lane) * sin(PI * clampf((u - tail) / (head - tail), 0, 1)))
			for side in [-1, 1]:
				var p := Vector2(side * x, -y)
				g.draw_target.draw_rect(Rect2(p - Vector2(w + 2, 0), Vector2(2 * w + 4, 4)), Color(ink, 0.85 * fade))
				if w > 1:
					g.draw_target.draw_rect(Rect2(p - Vector2(w - 1, 0), Vector2(2 * w - 2, 4)), Color(CREAM, fade))

static func behind(g):
	if g.state == "upgrade": return
	var age := beat(g)
	var rise: = smoothstep(0.0, LIFT, age)
	var fade: = 1.0 - smoothstep(0.21, 0.44, age)
	if fade <= 0: return
	var d = g.draw_target
	var power: = pulse(DURATION - age)
	glow(g, Vector2(0, -5), Vector2(166, 46), GOLD, 0.68 * fade)
	glow(g, Vector2(0, -5 - 57 * rise), Vector2(129, 169), MINT, 0.78 * power)
	sweep(g, age)
	if not g.options84.skill_fx: return

	for i in range(g.options84.particles * 4):
		var u: = clampf((age - 0.018 * (i * 3 % 5)) / 0.32, 0, 1)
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
	if g.state == "upgrade": return
	var age := beat(g)
	var d = g.draw_target
	var fade: = 1.0 - smoothstep(0.2, 0.36, age)
	var rise: = smoothstep(0.0, 0.27, age)


	if fade > 0 and g.options84.skill_fx:
		var p: = Vector2(0, 1 - 100 * rise)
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
		d.draw_polyline(ribbon, Color(GOLD, 0.62 * fade), 7)
		d.draw_polyline(ribbon, Color(CREAM, 0.94 * fade), 3)
		g.MoonUI.glint(g, tip, 6, Color(CREAM, fade))
	var scatter: = smoothstep(0.045, DURATION, age)
	for i in range(g.options84.particles * 5 if g.options84.skill_fx else 0):
		var t: = clampf((age - 0.023 * (i % 5)) / 0.49, 0, 1)
		var alpha: = sin(PI * t)
		if alpha <= 0.05: continue
		var side: = 1 if i % 2 else -1
		var pos: = Vector2(side * (21 + (i * 13) % 26 + scatter * 23), -4 - (58 + i * 29 % 67) * (1.0 - (1 - t) * (1 - t)))
		var color: = MINT if i % 3 == 1 else GOLD
		g.MoonUI.glint(g, pos, roundi(2 + alpha * (3 + i % 4)), Color(color, alpha))
		d.draw_rect(Rect2(pos.round() - Vector2.ONE, Vector2(2, 2)), Color(CREAM, alpha))
	var pop: = smoothstep(0.06, 0.16, age) * (1.0 - smoothstep(0.38, 0.64, age))
	if pop <= 0: return
	var top: = Vector2(0, -82 - 22 * rise - 16 * scatter).round()
	glow(g, top, Vector2(84, 84), GOLD, 0.78 * pop)
	var size: = (Vector2(23, 19) * (1.1 + 0.7 * pop)).round()
	var star: Texture2D = g.xp_stars.sprites[4 + int(age > 0.22)]
	d.draw_texture_rect(star, Rect2((top - size * 0.5).round(), size), false, Color(Color.WHITE, pop))

# Draw over the battle, outside the camera transform and combat number layers.
static func banner(g):
	var auto: bool = g.state == "play"
	if auto and (g.seal_locked or g.boss_spawned): return
	var age: float = DURATION - g.levelup_fx
	var fade := 1.0 - smoothstep(0.62, DURATION, age)
	var lift := smoothstep(0, 0.24, age) if g.options84.skill_fx else 1.0
	var hero: Vector2 = g.cues.screen(g, g.player)
	var center := hero - Vector2(0, 105 + lift * 20)
	if center.y < 128: center.y = hero.y + 67 - lift * 12
	center = center.clamp(Vector2(121, 119), Vector2(1159, 574)).round()
	var label := ("Auto growth" if g.options84.english else "자동 성장") if auto else ("Level up" if g.options84.english else "레벨업")
	var words := "%s   Lv.%d" % [label, g.level]
	var span := clampf(g.font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 48, 156, 220)
	var rect := Rect2(center - Vector2(roundf(span / 2), 19), Vector2(span, 38))
	g.cute_panel(rect, Color("1b1435", 0.96 * fade), Color(GOLD, fade), 8, 2)
	g.text_center_fit(center + Vector2(0, 7), words, span - 22, 21, Color(CREAM, fade))
	for side in [-1, 1]:
		g.MoonUI.glint(g, center + Vector2(side * span / 2, 0), 7, Color(GOLD, fade))

static func heading(g, baseline: float):
	var title := "레벨업   Lv. %d" % g.level
	var age: float = DURATION - g.levelup_fx
	var start := 0.0 if not g.chain_pick.is_empty() else lift_time(g)
	var t := clampf((age - start) / (DURATION - start), 0, 1)
	var power := 1.0 - smoothstep(0, 1, t)
	var center := Vector2(640, baseline - 12)
	if power > 0:
		glow(g, center, Vector2(375, 82), GOLD, 0.55 * power)
		var half: float = g.font.get_string_size(g.ui_text(title), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x / 2
		for side in [-1, 1]:
			var p := center + Vector2(side * (half + 146 + 18 * (1 - power)), -5 - 10 * sin(PI * t))
			var star: Texture2D = g.xp_stars.sprites[4 + int(t > 0.28)]
			g.draw_target.draw_texture_rect(star, Rect2(p.round() - Vector2(23, 19), Vector2(46, 38)), false, Color(Color.WHITE, power))
			for i in range(g.options84.particles * 2 if g.options84.skill_fx else 0):
				var offset := Vector2(side * (i * 9 - 13), (1 if i % 2 else -1) * (12 + t * 29))
				g.MoonUI.glint(g, p + offset, 3 + i % 3, Color(MINT if i % 2 else CREAM, power))
	g.MoonUI.heading(g, baseline, title, 34)
