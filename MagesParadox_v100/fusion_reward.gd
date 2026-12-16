extends RefCounted

const MERGE: = 0.75
const END: = 2.15
const GOLD: = Color("ffe09b")
var id: = -1
var age: = 0.0
var hud_age: = 0.0
var elements: Array[int] = []

func clear():
	id = -1
	age = 0
	hud_age = 0
	elements.clear()

func begin(g, recipe: int):
	clear()
	id = recipe
	for spell in g.spells: elements.append(spell.element)
	g.sfx("fusion", [1.0, 1.12246, 1.25992][g.ULT_RECIPES[id].size() / 2])

func tick(g, dt: float):
	if id < 0: return
	if g.state == "play":
		if g.equipped_ult != id or g.ult_fx > 0:
			clear()
			return
		hud_age += dt
	elif g.state != "grimoire": return
	age += dt
	if hud_age >= 1.45 and age >= END: clear()

func trail_pos(i: int, t: float, scale: float) -> Vector2:
	var u: = smoothstep(0.19, MERGE, t)
	var travel: = 1.0 - u
	var angle: = PI * u + i * PI
	var x: float = [-216, -91, 91, 216][i]
	return Vector2(x * travel, 15 * sin(angle) * travel) * scale

func emblem(g, p: Vector2, scale: float):
	var d = g.draw_target
	var accent: = Color(g.battle_art.ART[id][1])
	if age < MERGE:
		for i in elements.size():
			var el: = elements[i]
			var tint: = Color(g.bloom.INK[el])
			var q: = p + trail_pos(i, age, scale)
			for k in range(1, 7):
				var tail: = p + trail_pos(i, age - k * 0.023, scale)
				d.draw_circle(tail, scale * (7 - k), Color(tint, 0.7 - 0.09 * k))
			g.evolution.spirit(g, q + Vector2(0, 5), el, 3, maxf(52, 60 * scale), 1, i)
		g.evolution.glint(d, p, 4, 5 + age * 11, GOLD, 1)
		return
	var t: = age - MERGE
	var size: = scale * (55 + 18 * sin(PI * minf(1, t / 0.28)))
	if t < 0.85:
		var n: int = [8, 16, 24][int(g.options84.particles)]
		for i in n:
			var el: = elements[i % 4]
			var tint: = Color(g.bloom.INK[el]) if i % 2 else accent
			var ray: = Vector2.from_angle(i * TAU / n + 0.45 * t)
			var q: = p + ray * Vector2(1, 0.31) * scale * (25 + 94 * sqrt(t))
			g.evolution.glint(d, q, el, 3.5 * scale, tint, 1 - t / 0.85)
	g.draw_fusion_icon(p, id, size)

func header(g) -> bool:
	if id < 0 or age >= END or hud_age > 0: return false
	var center: = Vector2(640, 42)
	var tint: = Color(g.battle_art.ART[id][0])
	g.cute_panel(Rect2(344, 6, 592, 72), Color("151630"), tint, 28, 2)
	emblem(g, center, 1)
	if age >= MERGE:
		g.text_center_fit(Vector2(477, 50), "합성 완료", 180, 22, GOLD)
		g.text_center_fit(Vector2(805, 50), g.ULT_NAMES[id], 195, 22, Color("fff2d4"))
	return true

func hud(g, slot: Rect2):
	if id < 0 or g.state != "play" or g.ult_fx > 0: return
	var glow: = 0.65 + 0.33 * sin(hud_age * 11)
	g.cute_panel(slot.grow(3), Color.TRANSPARENT, Color(GOLD, glow), 16, 2)
	if slot.grow_side(SIDE_TOP, 43).has_point(g.ui_cursor.position): return
	var target: = slot.position + Vector2(29, 28)
	if age < MERGE:
		emblem(g, Vector2(target.x, 547), 0.78)
		return
	var t: = minf(age - MERGE, hud_age)
	var u: = smoothstep(0.65, 1.22, t)
	var p: = Vector2(target.x, 545).lerp(target, u)
	p.x -= sin(PI * u) * 54
	if u < 1:
		emblem(g, p, 1.0 - 0.4 * u)
		if u < 0.1:
			g.cute_panel(Rect2(665, 581, 216, 24), Color("1d1937"), GOLD, 12, 1)
			g.text_center_fit(Vector2(773, 598), g.ULT_NAMES[id], 198, 15, GOLD)
