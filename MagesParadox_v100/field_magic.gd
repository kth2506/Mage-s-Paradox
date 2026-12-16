extends RefCounted



const EDGE: = 48
const SPOKES: = [5, 6, 5, 7, 8, 3]
const SHADOW: = ["831c40", "194089", "39227c", "1e5549", "ad5926", "251149"]
const GLOW: = ["ff7a32", "5acaff", "af84ff", "86de54", "ffcc5c", "9962ee"]
const RIM: = ["ffe381", "ddffff", "fff397", "e2ff85", "fffde0", "f2b7ff"]
var seals: Dictionary = {}

func stamp(el: int) -> Texture2D:
	if seals.has(el): return seals[el]
	var img: = Image.create_empty(2 * EDGE, 2 * EDGE, false, Image.FORMAT_RGBA8)
	var core: = Color(RIM[el])
	var ink: = Color(SHADOW[el])
	var lit: = Color(GLOW[el])
	for y in 2 * EDGE:
		for x in 2 * EDGE:
			var v: = (Vector2(x, y) + Vector2(0.5, 0.5) - Vector2.ONE * EDGE) / EDGE
			var r: = v.length()
			if r > 1: continue
			var a: = v.angle() + PI / 2
			var f: = fposmod(a * SPOKES[el] / TAU + 0.5, 1) - 0.5
			var h: = absf(f)
			var c: = Color(ink, 0.42)
			var vein: = 1.0
			match el:
				0:
					var t: = fposmod(f - r * 0.95 + 0.5, 1)
					vein = r - 0.31 - 0.57 * pow(t, 1.7)
					if vein < 0: c = Color(lit, 0.44)
				1:
					vein = r - (0.94 if h < 0.32 else 0.6) / (1.0 + (h if h < 0.32 else 0.5 - h) * 4.6)
					if vein < 0: c = Color(lit if f > 0 else core, 0.44)
				2:
					vein = absf(f - (0.42 - r) * 0.58 - (0.23 if r > 0.56 else 0.0)) * r - 0.04
					if r < 0.24 or r > 0.89: vein = 1
					elif absf(r - 0.56) < 0.023 and f > -0.32 and f < 0: vein = 0
				3:
					vein = Vector2(r - 0.62, f * 0.74).length() - 0.265
					if vein < 0: c = Color(lit, 0.33)
				4:
					var span: = 0.93 if cos(a * 4) > 0 else 0.68
					vein = r - span / (1.0 + h * 3.7)
					if vein < 0: c = Color(lit if f > 0 else core, 0.5)
				5:
					vein = absf(fposmod(f + r * 0.94, 1) - 0.5) * r - 0.08
					if r < 0.24 or r > 0.91: vein = 1
					elif vein < 0: c = Color(lit, 0.52)
			if absf(vein) < 0.052: c = Color(lit, 0.76)
			if absf(vein) < 0.018: c = Color(core, 0.96)
			if absf(r - 0.29) < 0.013: c = Color(core, 0.7)
			if r >= 0.91:
				c = Color(ink, 0.88)
				if r > 0.974 or (r < 0.94 and h < 0.37): c = Color(lit, 0.98)
				if h < 0.024: c = core
			img.set_pixel(x, y, c)
	seals[el] = ImageTexture.create_from_image(img)
	return seals[el]

func draw(g, evo, v: Dictionary, rank: int, t: float, fade: float):
	var el: int = v.element
	var r: float = v.radius
	var p: Vector2 = v.p
	var d = g.draw_target
	var echo: bool = v.get("companion", false)
	var c: = Color(GLOW[el])
	var tip: = Color(RIM[el])
	var flash: float = 1 - smoothstep(0, 0.36, t)
	var alpha: = minf(fade * 1.25, 1.0) * (0.74 if echo else 1.0)
	if alpha < 0.018 or r <= 0: return
	var size: = Vector2.ONE * r * 2
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(p - size * 0.58, size * 1.16), false, Color(c, alpha * (0.52 + flash * 0.32)))
	d.draw_texture_rect(stamp(el), Rect2((p - size / 2).round(), size.round()), false, Color(Color.WHITE, alpha))
	var n: int = SPOKES[el]
	var f: float = 1 - pow(1 - t, 3)
	var phase: float = [0.82, 0.0, -0.26, 0.23, 0.1, 1.48][el] * f
	var detailed: bool = not echo and g.options84.particles > 0 and not g.seal_locked
	var spread: = r * (0.35 + 0.6 * f)
	if el == 5: spread = r * (0.93 - 0.6 * f)
	if not echo:
		for j in 3:
			var angle: = TAU * j / 3 + phase * 1.55
			d.draw_arc(p, spread, angle, angle + 1.62, 13, Color(tip, alpha * (0.26 + flash * 0.54)), 2 + rank * 0.55)
	if detailed:
		for j in n:
			var a: float = j * TAU / n - PI / 2 + phase
			var dir: = Vector2.from_angle(a)
			var at: = p + dir * spread
			var wave: = fposmod(t + j * 0.36, 1)
			match el:
				0:
					at.y -= r * 0.18 * wave
					d.draw_line(at + Vector2.DOWN * 13 * wave, at, Color(c, alpha), 4)
				1: evo.marks.crystal(d, p + dir * r * 0.54, dir, r * (0.09 + 0.34 * f), alpha)
				2:
					var bolt: = PackedVector2Array([p + dir * 0.18 * r, p + dir.rotated(0.22) * 0.53 * r, p + dir.rotated(-0.12) * 0.55 * r, at])
					d.draw_polyline(bolt, Color(c, alpha), 6)
					d.draw_polyline(bolt, Color(tip, alpha), 2)
				3:
					at = p + dir * (r * 0.7) - Vector2.DOWN * r * 0.23 * wave
					evo.marks.bubble(d, at, minf(14, r * 0.15) * sin(wave * PI), alpha)
				4:
					var reach: = r * (0.94 if j % 2 == 0 else 0.71)
					at = p + dir * reach
					d.draw_line(p + dir * reach * 0.4, at, Color(tip, alpha * 0.67), 3)
				5:
					d.draw_arc(p, spread, a - 0.95, a, 13, Color(tip, alpha), 4)
			if rank >= 2 or el in [0, 5]:
				evo.marks.icon(d, at.round(), el, clampf(r * 0.014 + rank * 0.21, 0.85, 3.0), alpha)
			else: evo.glint(d, at, el, 4 + rank, tip, alpha)
			if rank >= 3:
				var q: = p + dir.rotated(PI / n) * r * (0.88 + wave * 0.1)
				evo.glint(d, q, el, 4 + rank, Color("ffde87") if rank == 4 else tip, alpha)
	var scale: = minf(1, r / 74)
	evo.spirit(g, p - Vector2(0, (9 + 15 * sin(t * PI)) * scale), el, rank, [77, 68, 65, 73, 96][rank] * scale, minf(1, alpha * 1.28))
