extends RefCounted


const INK: = Color("17132f")
const GOLD: = Color("ffda8d")
const CREAM: = Color("fff2d5")

static func glint(g, p: Vector2, span: int, tint: Color):
	p = p.round()
	g.draw_target.draw_rect(Rect2(p - Vector2(span, 1), Vector2(span * 2, 2)), tint)
	g.draw_target.draw_rect(Rect2(p - Vector2(1, span), Vector2(2, span * 2)), tint)
	if span >= 5: g.draw_target.draw_rect(Rect2(p - Vector2.ONE * 2, Vector2.ONE * 4), tint)

static func heading(g, y: float, title: String, size: = 33, limit: = 540):
	var display: String = g.fit_text(title, limit, size)
	var half: float = g.font.get_string_size(display, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	var origin: = Vector2(640, roundf(y - size * 0.35))
	for side in [-1, 1]:
		var p: = origin + Vector2(side * roundf(half + 24), 0)
		var d: = Vector2(side, 0)
		g.draw_target.draw_line(p + d * 9, p + d * 65, Color("ab885e"), 1)
		g.draw_target.draw_line(p + d * 65, p + d * 91, Color("69516b"), 1)
		glint(g, p, 6, GOLD)
		glint(g, p + d * 65, 3, GOLD)
	g.text_center_fit(Vector2(640, y), display, limit, size, CREAM)

static func page(g, r: Rect2, accent: = GOLD):
	g.cute_panel(Rect2(r.position + Vector2(0, 6), r.size), Color("0b071abe"), Color.TRANSPARENT, 24, 0)
	g.cute_panel(r, Color("261e43"), Color("4c3759").lerp(accent, 0.51), 24, 2)
	g.cute_panel(r.grow(-6), INK, Color("584471"), 18, 1)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			var corner: = r.get_center() + Vector2(sx, sy) * (r.size * 0.5 - Vector2.ONE * 12)
			g.draw_target.draw_line(corner - Vector2(sx * 5, 0), corner - Vector2(sx * 27, 0), accent, 1.5)
			g.draw_target.draw_line(corner - Vector2(0, sy * 5), corner - Vector2(0, sy * 27), accent, 1.5)
			glint(g, corner, 5, accent)


static func backdrop(g):
	var full: = Rect2(0, 0, g.W, g.H)
	g.draw_target.draw_texture_rect_region(g.TITLE_SCENE_ART, full, Rect2(690, 131, 980, 552), Color("9991c2"))
	g.draw_target.draw_rect(full, Color("0c0925b8"))
	g.draw_target.draw_texture_rect(g.VIGNETTE_ART, full, false)
	for i in 21:
		var p: = Vector2(17 + (i * 281) % 1240, 15 + (i * 79) % 520)
		glint(g, p, 3 if i % 4 == 0 else 1, Color("d3cbff", 0.35))

static func medallion(g, p: Vector2, r: float, tint: Color, lit: = false):
	var rim: = tint.lerp(GOLD, 0.4) if lit else tint
	g.draw_target.draw_circle(p, r + 2, Color("130f2b"), true, -1, true)
	g.draw_target.draw_circle(p, r, INK.lerp(tint, 0.24 if lit else 0.14), true, -1, true)
	g.draw_target.draw_arc(p, r, 0, TAU, 56, Color(rim, 0.95 if lit else 0.58), 1.8, true)
	if r < 35: return
	g.draw_target.draw_arc(p, r - 5, 0, TAU, 48, Color(tint, 0.27), 1, true)
	for side in [-1, 1]:
		var point: = p + Vector2(side * r, 0)
		g.draw_target.draw_line(point, point + Vector2(side * 39, 0), Color(rim, 0.5), 1)
		glint(g, point + Vector2(side * 21, 0), 6 if lit else 4, rim)
		glint(g, p + Vector2(side * r * 0.71, - r * 0.71), 5, CREAM)
