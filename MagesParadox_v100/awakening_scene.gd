extends RefCounted



const AMBER: = Color("ffde87")
const ICE: = Color("8fe6ff")
const MINT: = Color("8affdd")
const PURPLE: = Color("ceacff")
const WHITE: = Color("fff6e2")
const CORAL: = Color("ff9d95")
const INK: = Color("161630")
const HALF: = 94.0

static func palette(c, id: int) -> Color:
	if id >= c.LINK: return [MINT, AMBER, ICE, MINT, PURPLE, CORAL, ICE, CORAL, AMBER, MINT][id - c.LINK]
	return [MINT, AMBER, CORAL, MINT, AMBER, ICE, PURPLE, AMBER, ICE, MINT][id]

static func beam(g, a: Vector2, b: Vector2, t: float, color: Color, wide: = false):
	g.draw_line(a, b, Color(color, 0.28), 16 if wide else 6)
	g.draw_line(a, b, color, 3 if wide else 1.5)
	for i in 3:
		var p: = a.lerp(b, fposmod(t + i / 3.0, 1))
		g.MoonUI.glint(g, p, 4, WHITE)

static func spark(g, p: Vector2, t: float, color: Color):
	var r: = 2.0 + 17 * smoothstep(0, 0.72, t)
	g.draw_circle(p, r, Color(color, 0.28 * (1 - t)))
	g.draw_arc(p, r, 0, TAU, 18, Color(color, 1 - t), 2)
	g.MoonUI.glint(g, p, roundi(10 * (1 - t)), WHITE)
	for i in 5:
		var ray: = Vector2.from_angle(i * TAU / 5 - 0.6)
		g.draw_line(p + ray * r, p + ray * (r + 6), Color(color, 1 - t), 3)

static func bolt(g, a: Vector2, b: Vector2, t: float, color: Color, scale: = 1.0):
	var p: = a.lerp(b, minf(t * 1.25, 1.0))
	if t > 0.8:
		spark(g, b, (t - 0.8) * 5, color)
		return
	var dir: = a.direction_to(b)
	for i in 4:
		var pos: Vector2 = p - dir * i * 6 * scale
		g.draw_circle(pos, (5 - i) * scale, Color(color, 0.9 - i * 0.2))
	g.MoonUI.glint(g, p, roundi(6 * scale), WHITE)

static func mage(g, p: Vector2, copy: bool, left: bool, t: float, scale: = 1.0, tint: = Color.WHITE):
	p = p.round()
	g.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(26, 6), Vector2(52, 12)), false, Color("0b0924cc"))
	var frame: = 2 if t < 0.15 else (3 if t < 0.29 else 0)
	var src: Rect2 = g.MAGE_REGIONS[frame]
	var k: = 0.124 * scale
	var offset: Vector2 = (src.position - g.MAGE_FEET[frame]) * k
	if left: offset.x = - offset.x - src.size.x * k
	var box: = Rect2(p + offset + Vector2.UP * roundf(absf(sin(t * TAU)) * 2), src.size * k)
	if left: box.size.x = - box.size.x
	if copy: g.echo_art.draw(g, box, frame, tint)
	else: g.draw_texture_rect_region(g.MOON_MAGE, box, src, tint)

static func foe(g, p: Vector2, t: float, frozen: = false):
	g.draw_set_transform(p.round())
	g.lantern_mobs.draw(g, "Skeleton", 0.74, t * TAU, 0, ICE if frozen else Color("ffe2c2"))
	g.draw_set_transform(Vector2.ZERO)
	if not frozen: return
	for i in 3:
		var a: = p + Vector2((i - 1) * 12, 0)
		var peak: = a + Vector2((i - 1) * 5, -32 if i != 1 else -52)
		g.draw_colored_polygon(PackedVector2Array([a + Vector2(-9, 0), peak, a + Vector2(9, 0)]), Color("62d7ffa6"))
		g.draw_line(a + Vector2(-9, 0), peak, ICE, 2)
		g.MoonUI.glint(g, peak, 4, WHITE)

static func stage(g, center: Vector2, color: Color, t: float, hot: bool):
	var rect: = Rect2(center - Vector2(143, 51), Vector2(286, 102))
	g.cute_panel(rect.grow(3), INK, Color(color, 0.65 if hot else 0.25), 11, 1)
	g.draw_texture_rect_region(g.TITLE_SCENE_ART, rect, Rect2(848, 467, 844, 301), Color("b7ade3"))
	g.draw_rect(rect, Color(INK, 0.32))
	g.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2(130, 65), Vector2(260, 130)), false, Color(color, 0.34 if hot else 0.19))
	for i in 11:
		var p: = center + Vector2(i * 26 - 130, sin(i * 2.3) * 14 - 29)
		g.MoonUI.glint(g, p, 3 if i % 4 == 0 else 1, Color(WHITE, 0.52 + 0.32 * sin(t * TAU + i)))
	for i in 13:
		var a: = center + Vector2(i * 22 - 143, 35)
		g.draw_rect(Rect2(a, Vector2(22, 16)), INK)
		g.draw_rect(Rect2(a, Vector2(21, 6)), Color("45406d"))
		g.draw_rect(Rect2(a, Vector2(21, 2)), Color(color, 0.54))

static func paths(g, left: Vector2, right: Vector2, t: float, triangle: bool, blast: bool):
	var top: = left.lerp(right, 0.5) - Vector2(0, 40)
	var points: = [left, right]
	if triangle: points.append(top)
	for i in (3 if triangle else 1):
		var a: Vector2 = points[i] - Vector2(0, 8)
		var b: Vector2 = points[(i + 1) % points.size()] - Vector2(0, 8)
		if not blast:
			beam(g, a, b, t, MINT)
			continue
		g.draw_line(a, b, Color(PURPLE, 0.5), 2)
		for j in 4:
			var p: = a.lerp(b, (j + 0.5) / 4)
			var fire: = fposmod(t * 1.6 - j * 0.21, 1.6)
			g.draw_circle(p, 7, INK)
			g.twin.star(g, p, 6, AMBER)
			if fire < 0.88: spark(g, p, fire / 0.88, PURPLE)
	if triangle: mage(g, top, false, false, t, 0.76, AMBER)
	mage(g, left, false, false, t)
	mage(g, right, true, true, t)

static func actors(g, center: Vector2, id: int, t: float):
	var c = g.clone_growth
	var mid: = center + Vector2(0, 33)
	var left: = mid - Vector2(HALF, 0)
	var right: = mid + Vector2(HALF, 0)
	var hit: = mid - Vector2(0, 20)
	var blue: = right - Vector2(22, 25)
	var pink: = left + Vector2(22, -25)
	var kind: String = g.training.KEYS[id - c.LINK] if id >= c.LINK else ""
	var triangle: bool = c.ranks.has(c.TWIN) or id == c.TWIN
	var blast: bool = id == c.COLLAPSE or (id == c.TWIN and c.ranks.has(c.COLLAPSE))
	if blast or kind == "link" or (id == c.TWIN and c.ranks.has(c.LINK)):
		paths(g, left, right, t, triangle, blast)
		return
	if id == c.TWIN or kind == "spawn":

		var helper: = left + Vector2(35, -34)
		foe(g, mid + Vector2(16, 0), t)
		mage(g, left, false, false, t)
		mage(g, right, true, true, t)
		mage(g, helper, false, false, t, 0.62 if kind == "spawn" else 0.82, AMBER)
		g.MoonUI.glint(g, helper + Vector2(-23, -23), 6, AMBER)
		bolt(g, helper + Vector2(16, -19), hit + Vector2(16, 0), fposmod(t + 0.23, 1), AMBER)
		bolt(g, blue, hit + Vector2(16, 0), t, ICE)
		return
	if id == c.FEED:
		foe(g, left, t)
		mage(g, right, true, true, t)
		for i in 3:
			var shot: = left + Vector2(17, -19)
			var star: = right + Vector2(-48 + i * 21, -57 - 8 * sin(i * PI / 2))
			var phase: = t - 0.11 * i
			if phase < 0: continue
			if phase < 0.22:
				var p: = shot.lerp(blue, phase / 0.22)
				g.draw_circle(p, 7, Color("93204e"))
				g.draw_circle(p, 4, CORAL)
			elif t < 0.57:
				g.twin.star(g, blue.lerp(star, smoothstep(0.22, 0.35, phase)), 9, AMBER)
			else:
				var p: = star.lerp(shot, smoothstep(0.57, 0.87, t))
				if t < 0.87: g.twin.star(g, p, 9, AMBER)
				else: spark(g, shot, (t - 0.87) / 0.13, AMBER)
		return
	if id in [c.SAVE, c.SHIELD]:
		var a: = mid - Vector2(54, 0)
		var b: = mid + Vector2(54, 0)
		mage(g, a, false, false, t)
		mage(g, b, true, true, t, 1.0, Color(WHITE, 0.3 if t > 0.36 and id == c.SAVE else 1.0))
		var p: = a - Vector2(0, 23)
		if id == c.SHIELD:
			g.draw_circle(p, 32, Color(MINT, 0.19))
			g.draw_arc(p, 32, 0, TAU, 20, MINT, 2)
		var item: = p + Vector2(0, -27 - 10 * t) if t > 0.36 else (b - Vector2(0, 29)).lerp(p, t / 0.36)
		g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(item - Vector2.ONE * 15, Vector2.ONE * 30), g.icon_cell(c.icon(g, id)))
		if t > 0.36: spark(g, p, (t - 0.36) / 0.64, MINT if id == c.SHIELD else CORAL)
		return
	if id == c.FREEZE:
		var back: = smoothstep(0.58, 0.84, t)
		beam(g, pink, blue, t, ICE)
		for side in [-1, 1]:
			var p: = mid + Vector2(30 * side, 0)
			var impact: float = 0.68 - 0.045 * side
			foe(g, p, t, t < impact)
			if t < impact: g.MoonUI.glint(g, p + Vector2(-12, -32 + 10 * sin(t * TAU)), 6, ICE)
			else: spark(g, p - Vector2(0, 21), (t - impact) / 0.39, ICE)
		mage(g, left.lerp(right, back), true, back > 0.5, t)
		mage(g, right.lerp(left, back), false, back < 0.5, t)
		return
	if kind in ["step", "width", "burst", "wake"]:
		var swapped: = smoothstep(0.24, 0.43, t)
		beam(g, left - Vector2(0, 10), right - Vector2(0, 10), t, MINT, kind == "width")
		if kind == "wake" or kind == "burst":
			spark(g, pink, t, AMBER)
			if kind == "burst": spark(g, blue, t, AMBER)
		if kind == "width": foe(g, mid, t)
		if kind == "step":
			g.draw_arc(hit, 17, - PI / 2, TAU * t - PI / 2, 24, AMBER, 3)
			g.draw_line(hit, hit + Vector2.from_angle(t * TAU - PI / 2) * 12, WHITE, 2)
		mage(g, left.lerp(right, swapped), false, swapped > 0.5, t)
		mage(g, right.lerp(left, swapped), true, swapped < 0.5, t)
		return

	var fast: = fposmod(t * 3, 1) if kind == "speed" else t
	var delay: = fposmod(t - 0.23, 1)
	var other: bool = id in [c.TRAIL, c.COPY, c.MIRROR, c.RESONANCE]
	foe(g, mid if other else left, t)
	if other:
		if id == c.TRAIL:
			mage(g, left, true, false, t, 0.92, Color(MINT, 0.65))
			mage(g, left - Vector2(12, 3), true, false, t, 0.93, Color(MINT, 0.32))
		else: mage(g, left, false, false, t)
		bolt(g, pink, hit, t, AMBER if id == c.COPY else PURPLE, 1.48 if id == c.COPY else 1.0)
	mage(g, right, true, true, fast)
	var big: bool = kind == "power" or id == c.RESONANCE or id == c.COPY
	bolt(g, blue, hit if other else pink, delay if other else fast, AMBER if id == c.COPY else ICE, 1.54 if big else 1.0)
	if kind == "copy": bolt(g, blue - Vector2(0, 12), pink, delay, MINT)
	if id == c.COPY or kind == "share":
		g.draw_fusion_icon(center - Vector2(0, 22), 14, 36)
		if kind == "share": g.twin.star(g, pink.lerp(center - Vector2(0, 22), t), 7, AMBER)

static func draw(g, center: Vector2, id: int, hot: bool):
	var color: = palette(g.clone_growth, id)
	var t: = 0.51
	if g.options84.skill_fx and hot:
		t = fposmod(g.anim_time * 0.58, 1)
	stage(g, center, color, t, hot)
	actors(g, center, id, t)
