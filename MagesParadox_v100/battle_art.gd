extends RefCounted


const ART: = {
	0: ["ff7644", "ffd257", [
		".......a.....", "......aa.....", "...a.aa...a..", "...aaaa..aa..", ".a.aabaaaaa..", ".aaabbbabaa..", "..aabbbbbbaa.", ".aabbwwwbbba.", ".abbwkwwkwba.", ".abbwwwwwwba.", "..abbbbbbaa..", "...aaaaaaa..."]],
	1: ["5aafff", "8bfaff", [
		"......w......", ".....wbw.....", "....wbbba....", "...wbbbaaa...", "...wbbbaaa...", "w..bbbaaa..w.", "bw.bwwbba.wa.", "abawbbbaaaba.", "abwbbkbaakba.", "abbbbaaaaaba.", ".aabbbbaaaa..", "...aaabba...."]],
	3: ["9474ff", "ffdc68", [
		"....aaaa.....", "...awwwaa....", ".aawwwwwaaa..", "awwwwwwwwwaa.", "awwkwwwwkwaa.", "aawwwwwwwaaa.", ".aaaaabaaaa..", ".....bbw....b", "....bbww...b.", "...bbbbbbb...", "......wbb....", ".....wbb.....", ".....bb......", "....b........"]],
	7: ["6ed964", "f8bdff", [
		".....bbb.....", "....bwwwb....", ".bbbwwwbbbbb.", "bwwbbaaaawwb.", "bbbaawwwwabb.", ".bbawkwwkabb.", "..bbawwwabb..", ".bwwbaaaawwb.", ".bbbbbabbabb.", "...a..a..a...", "..awa.a.awa..", "...aaaaaaa...", "......a......"]],
	15: ["ffab49", "ffe97d", [
		".....bbb.....", ".....b.b.....", "....aaaaa....", "...abbwbba...", "..abwwbbbba..", "..abwbbbbba..", "..abkbbbkba..", ".aabbbbbbbba.", "abwwwwwwwwwba.", "aaaaaaaaaaaaa", ".....bbb.....", "......a......"]],
	16: ["8756e4", "dda2ff", [
		"......aab....", "...aabb......", "..aabw.......", ".aabw.....b..", ".aabw....bwb.", "aabb.....bwb.", "aabbk.....b..", "aabbbk.......", ".aabbbw....w.", ".aaabbbwwwwb.", "..aaaabbbbb..", "....aaaaa...."]],
	17: ["8b68e1", "ffd369", [
		"......w......", "..b.bbbbb.b..", "...bbaaabb...", "..bbaaaaabb..", ".bbaakkkkaab.", ".baakkkkkaab.", "wbaakkkkkaabw", ".baakkkkkaab.", ".bbaakkkkaab.", "..bbaaaaabb..", "...bbaaabb...", "..b.bbbbb.b..", "......w......"]],
	2: ["ff8655", "69deff", [
		"..aa.....bb..", ".awaa...bbwb.", "..awaa.bbwbb.", "..aaaawbbbb..", ".aaawwwwbbbb.", "aawwawwwbwwbb", "aawkawwwbkwbb", ".aawwwwwwwbb.", "..aaawwwbbb..", "...aa.w.bb...", "......w......"]],
	11: ["94ee70", "bb8aff", [
		"...a.....a...", "....a...a....", "...aaaaaaa...", "..awwwwaaaa..", ".awwwaaaaaaa.", ".awkaaaaakaa.", ".aaaaaaaaaaa.", "bbbbbbbbbbbbb", "..b...b...b..", ".bw..bw..bw..", "..bb..bb..bb.", "..b...b...b.."]],
	14: ["887aff", "ffc477", [
		"......w......", ".....bwb.....", "....bwwwb....", ".....bwb.....", "aab...w...baa", "awwwb...bwwwa", "abwwwwbwwwwba", "abbbwwbwwbbba", "abwwbwbwbwwba", "abbbwwbwwbbba", "aaabbbbbbaaaa", "...aaabaaa..."]],

	-2: ["ff485d", "ffb943", [
		"..aaaaaaaaa..", ".abwwbbbbbbba", "..akkkkkkka..", "..awbbbbbaa..", "...awbbbaa...", "....awbaa....", ".....aba.....", "....akbka....", "...akkwkka...", "..akkbbbkaa..", "..akbbbbbaa..", ".abbbbbbbbwwa", "..aaaaaaaaa.."]],
	-3: ["ff485d", "ffb943", [
		"..aaaaaaaaa..", ".abwwbbbbbbba", "..akkkkkkka..", "..akkkkkkaa..", "...akwkka....", "....akba.....", ".....aba.....", "....awbaa....", "...awbbbaa...", "..awbbbbbaa..", "..abbbbbbba..", ".abbbbbbbbwwa", "..aaaaaaaaa.."]],
	-1: ["fa5243", "ffbc55", ["..aaa..", ".abbba.", "aabwbaa", "aabwbaa", ".abwaa.", "..aa...", "..w...."]],

	-4: ["ff3653", "ff9e52", [
		".....aaaa.....", "...aaaaaaaa...", "..aaabbbbaaa..", "..aabbbbbbaa..",
		".aabbwwwwbbaa.", ".aabbwwwwbbaa.", ".aaabbbbbbaaa.", ".aaaabbbbaaaa.",
		"..aaaaaaaaaa..", "..aaaaaaaaaa..", "...aaaaaaaa...", ".....aaaa....."]],
	-5: ["ff284d", "ff8a3c", [
		"......aa......", ".....abba.....", "....aabbaa....", "...aabbbbaa...",
		"..aabbwwbbaa..", ".aabbwwwwbbaa.", "aabbwwwwwwbbaa", "aabbwwwwwwbbaa",
		".aabbwwwwbbaa.", "..aabbwwbbaa..", "...aabbbbaa...", "....aabbaa....",
		".....abba.....", "......aa......"]]
}
var cache: Dictionary = {}
var focus: = Vector2.ZERO
var caster: = Vector2.ZERO
var other: = Vector2.ZERO
var copied: = false

func sprite(id: int) -> Texture2D:
	if cache.has(id): return cache[id]
	var art: Array = ART[id]
	var pixels: = {"a": Color(art[0]), "b": Color(art[1]), "w": Color("fff9dc"), "k": Color("211534")}
	var img: = Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	var outline: = Color("26183d")
	for y in range(art[2].size()):
		var row: String = art[2][y]
		for x in range(row.length()):
			if row[x] == ".": continue
			var p: = Vector2i(x + (4 if id == -1 else 1), y + (16 - art[2].size()) / 2)
			for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if img.get_pixelv(p + step).a == 0: img.set_pixelv(p + step, outline)
			img.set_pixelv(p, pixels[row[x]])
	img.resize(64, 64, Image.INTERPOLATE_NEAREST)
	cache[id] = ImageTexture.create_from_image(img)
	return cache[id]

func stamp(g, id: int, p: Vector2, size: float, alpha: float):
	var s: = Vector2.ONE * roundf(size)
	if g.options84.glow:
		g.draw_target.draw_texture_rect(g.GLOW_ART, Rect2(p - s, s * 2), false, Color(ART[id][0], alpha * 0.48))
	g.draw_target.draw_texture_rect(sprite(id), Rect2((p - s / 2).round(), s), false, Color(Color.WHITE, alpha))

func trail(d, points: PackedVector2Array, c: Color, alpha: float, width: float):
	d.draw_polyline(points, Color(c, alpha * 0.18), width * 3)
	d.draw_polyline(points, Color(c, alpha * 0.9), width)
	d.draw_polyline(points, Color(c.lightened(0.8), alpha), width * 0.35)

func pulse(g, id: int, well: Vector2, echo: = false):
	caster = g.player
	focus = well
	other = g.double_position if g.double_active else caster
	copied = echo
	if id == 3:
		var e: Dictionary = g.ult_traits.storm_target(g)
		if not e.is_empty() and caster.distance_to(e.p) <= g.ultimate_radius(id): focus = e.p



func snowflake(g, center: Vector2, t: float, wave: int, echo: bool):
	var d = g.draw_target
	var final: bool = wave == g.ULT_WAVES - 1
	var size: float = (0.58 if echo else 1.0) * (1.17 if final else 1.0)
	var extend: float = 1.0 - pow(1.0 - clampf(t * 1.65, 0, 1), 3)
	var radius: float = (43.0 + (157 + wave * 15) * extend) * size
	var fade: float = (1.0 - smoothstep(0.5, 0.98, t)) * (0.7 if echo else 1.0) * g.boss_link.ally_opacity(g)
	if fade <= 0: return
	var tint: = Color("92faff") if echo else Color("78cfff")
	var light: = Color("e6ffff", fade)
	var angle: = wave * PI / 6 + PI / 6 * int(echo)
	for i in 6:
		var dir: = Vector2.from_angle(angle + i * TAU / 6)
		var tip: = center + dir * radius
		var root: = center + dir * (20 + smoothstep(0.43, 0.99, t) * radius * 0.84)
		trail(d, [root, tip], tint, fade * 0.76, 4.0 if final else 3.0)
		for j in (2 if g.options84.particles > 0 and not echo else 1):
			var joint: = center + dir * radius * (0.66 - j * 0.23)
			var wing: = radius * (0.21 + j * 0.05)
			var forks: = PackedVector2Array([joint + dir.rotated(-0.84) * wing, joint, joint + dir.rotated(0.84) * wing])
			d.draw_polyline(forks, Color("409cf6", fade * 0.65), 6)
			d.draw_polyline(forks, light, 2)
		g.evolution.marks.crystal(d, tip - dir * 6, dir, (17 if echo else 30) * size, fade)
		if not echo and g.options84.particles > 0:
			var spark: = center + dir.rotated(PI / 6) * (radius * 0.58 + 42 * t)
			g.twin.star(d, spark, 6 + 3 * sin(t * PI), light)

func magic(g):
	var id: int = g.ult_last
	if g.ult_fx <= 0 or g.seal_locked or not ART.has(id): return
	var d = g.draw_target
	var phase: float = (1.0 - g.ult_fx / g.ULT_DURATION) * g.ULT_WAVES
	var wave: = floori(phase)
	var t: = phase - wave
	if id == 1:
		snowflake(g, caster, t, wave, false)
		if copied and other.distance_to(caster) > 52: snowflake(g, other, t, wave, true)
		return
	var last: bool = wave == g.ULT_WAVES - 1
	var alpha: = 1.0 - smoothstep(0.63, 1, t)
	var strength: = 1.22 if last else 1.0
	var c: = Color(ART[id][0])
	var alt: = Color(ART[id][1])
	var count: int = 8 if g.options84.particles > 0 else (5 if id == 14 else 4)
	if id == 15: count = 1
	var mid: = caster
	var end: = caster.move_toward(other, g.ultimate_radius(id))
	if id == 17 and last: mid = other
	for i in range(count):
		var a: = TAU * i / count + wave * 0.53
		var u: = Vector2.from_angle(a)
		var p: = mid + u * Vector2(205, 142)
		var f: = clampf(t * 1.6 - i % 3 * 0.09, 0, 1)
		var size: = 55 * strength
		match id:
			0:
				p += Vector2(86, -159) * (1 - f) * (1 - f)
				trail(d, [p + Vector2(46, -86), p + Vector2(16, -37), p], c, alpha * (1 - f * 0.5), 10)
				if f > 0.8: size *= 1.24
			3:
				if i >= 3: continue
				p = (focus if i == 0 else mid + Vector2(165 if i == 1 else -165, 40))
				var cloud: = p + Vector2(0, -123 + 12 * sin(i + t * TAU))
				cloud.y = maxf(cloud.y, mid.y - 194)
				if t > i * 0.08 and t < 0.71:
					trail(d, [cloud, cloud + Vector2(-24, 57), p + Vector2(18, -74), p], alt, alpha, 8 if i == 0 else 4)
				p = cloud
				size *= 1.55 if i == 0 else 0.85
			7:
				var sprout: = p
				p.y -= 58 * sin(f * PI / 2)
				trail(d, [sprout, sprout + Vector2(14, -18) * f, p], c, alpha, 5)
				size *= 0.3 + 0.9 * f
			15:
				if i == 0:
					p = mid + Vector2(0, -123 + 10 * sin(t * TAU))
					size *= 1.72
				else:
					var side: = 1 if i % 2 else -1
					p = mid + Vector2(side * (52 + f * 161), -82 + floori((i - 1) / 2.0) * 61)
					trail(d, [p - Vector2(side * 48, 20), p], alt, alpha, 4)
					size *= 0.58
			16:
				p = focus + u.rotated(t * 2.6) * (220 - 176 * f)
				var tail: Vector2 = focus + u.rotated(t * 2.6 - 0.6) * (245 - 151 * f)
				trail(d, [tail, tail.lerp(p, 0.5) + u.rotated(t * 2.6 - 0.3) * 16, p], c, alpha, 6)
			17:
				if i == 0:
					p = mid - Vector2(0, 117)
					size *= 1.85
				else:
					var dir: = Vector2.from_angle(TAU * (i - 1) / (count - 1) + t)
					p = mid + dir * (60 + f * 135)
					trail(d, [p - dir * 33, p], alt if i % 2 else c, alpha, 6)
					size *= 0.47
			2:
				var side: = 1 if i % 2 else -1
				p = mid + Vector2(side * (230 - 166 * f), (floori(i / 2.0) - (count / 2.0 - 1) / 2) * 77)
				trail(d, [p + Vector2(side * 87, side * 28), p + Vector2(side * 43, -7), p], alt if i % 2 else c, alpha, 9)
			11:
				p.y -= 32 * sin(t * PI + i)
				var q: = mid + Vector2.from_angle(a - TAU / count) * Vector2(205, 142)
				q.y -= 32 * sin(t * PI + posmod(i - 1, count))
				trail(d, [p, p.lerp(q, 0.44) + u * 18, p.lerp(q, 0.6) - u * 8, q], alt, alpha, 4)
			14:
				if i == 0:
					p = mid + Vector2(0, -119)
					size *= 1.7
				else:
					var hue: Color = g.COLORS[i % 4]
					var dir: = u.rotated(t * 1.7)
					p = mid + dir * (83 + 116 * sin(t * PI))
					trail(d, [p - dir.orthogonal() * 62 - dir * 22, p - dir.orthogonal() * 35, p], hue, alpha, 9)
					g.draw_spell_spirit(p, i % 4, 40, i % 2, alpha)
					continue
		stamp(g, id, p, size, alpha)
		if g.options84.particles > 0:
			for j in range(3):
				var mote: = p + Vector2.from_angle(j * 2.1 + a + t) * size * (0.35 + t * 0.5)
				d.draw_rect(Rect2(mote.round(), Vector2.ONE * (5 - j)), Color(alt, alpha))
	if last and id in [14, 16] and not caster.is_equal_approx(end):
		for side: float in [-1.0, 1.0]:
			var bend: = caster.direction_to(end).orthogonal() * side * 42 * sin(PI * t)
			trail(d, [caster, caster.lerp(end, 0.5) + bend, end], c if side == 1 else alt, alpha, 7)

var patterns: = preload("res://boss_pattern_art.gd").new()
const DANGER: = Color("ff624d")
const HOT: = Color("ffe29c")



func trap(g, m: Dictionary):
	var d = g.draw_target
	var active: bool = m.active
	var t: = 1.0 - clampf(m.warning / maxf(m.terrain_span, 0.001), 0, 1)
	var fade: = 0.6 + 0.4 * t
	var rim: = Color("ff6758").lerp(Color("ffd774"), t * t)
	var edge: = Color("361229")
	var id: = patterns.theme(g)
	var p: Vector2 = m.pos
	if m.radius <= 0:
		var rect: Rect2 = m.rect
		var dir: = Vector2.RIGHT if rect.size.x > rect.size.y else Vector2.DOWN
		var side: = dir.orthogonal()
		var half: = side.abs().dot(rect.size) * 0.5
		var length: = dir.dot(rect.size) * 0.5
		var mid: = rect.get_center()
		d.draw_rect(rect, Color("dc384c", 0.16 + 0.14 * t))
		for sign_y: float in [-1, 1]:
			var at: = mid + side * half * sign_y
			d.draw_line(at - dir * length, at + dir * length, edge, 7)
			d.draw_line(at - dir * length, at + dir * length, rim, 3)
		for i in range( - floori(length / 72), floori(length / 72) + 1):
			var q: = mid + dir * i * 72
			if q.distance_squared_to(g.player) > 1100 * 1100: continue
			if i % 3 == 0: patterns.stamp(g, id, q, 32, fade)
			else:
				for sign_y: float in [-1, 1]:
					var tooth: = q + side * sign_y * half * (0.8 - 0.66 * t)
					d.draw_polyline(PackedVector2Array([tooth - dir * 12 + side * sign_y * 7, tooth, tooth + dir * 12 + side * sign_y * 7]), rim, 4)
			if active:
				var bend: = side * sin(g.anim_time * 24 + i) * half * 0.48
				trail(d, [q - dir * 36, q - dir * 9 + bend, q + dir * 9 - bend, q + dir * 36], rim, 0.82, 5)
		return
	if m.inner > 0:
		patterns.attack(g, m)
		return
	var r: float = m.radius
	var ring: = PackedVector2Array()
	for i in 17: ring.append((p + Vector2.from_angle(i * TAU / 16) * r).snapped(Vector2(2, 2)))
	d.draw_colored_polygon(ring, Color("dc3048", 0.13 + 0.22 * t))
	d.draw_polyline(ring, edge, 8)
	d.draw_polyline(ring, Color("ff604e", fade), 4)
	for i in 8:
		var u: = Vector2.from_angle(i * PI / 4)
		var q: = p + u * (r - 5)
		var side: = u.orthogonal() * r * 0.13
		var tooth: = PackedVector2Array([q - side, q - u * r * (0.09 + 0.18 * t), q + side])
		d.draw_colored_polygon(tooth, edge)
		d.draw_polyline(tooth, rim, 3)
		var ember: = p + u * r * (0.78 - 0.47 * t)
		if not active:
			d.draw_rect(Rect2(ember.round() - Vector2(2, 2), Vector2(4, 4)), rim)
		else:
			var rise: = fposmod((m.art_span - m.duration) * 2.7 + i * 0.36, 1)
			var root: = p + u * r * 0.7
			trail(d, [root, root + Vector2.UP * (12 + rise * 32)], rim, 1.0 - rise, 5)
	patterns.stamp(g, id, p, minf(r, 38 + 13 * t), fade)
	if g.options84.glow: d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color("ff542f", 0.25 * t))

func attack(g, m: Dictionary, accent: Color):
	if m.has("shoal"):
		g.reef_net.art.trail(g, m)
		return
	if m.has("clockwork"):
		g.clockfall.art.trail(g, m)
		return
	if m.has("prism"):
		g.dream_lights.art.guide(g, g.dream_lights, m)
		return
	if m.has("dive"):
		g.upper.dives.art.guide(g, g.upper.dives, m)
		return
	if m.has("stroke"):
		g.upper.strokes.art.guide(g, g.upper.strokes, m)
		return
	if m.has("terrain_span"):
		trap(g, m)
		return
	if m.has("surge") and g.seal_locked:
		g.island_seal.reef.breaker(g, g.island_seal, m)
		return
	if m.has("sweep"):
		g.seal_pressure.sweeps.draw_path(g, m)
		return
	if m.get("lesson", false) and not m.active:

		g.seal_art.anvil(g, m)
		return
	if m.get("major", false) and not m.get("seal", false):
		patterns.attack(g, m)
		return
	var d = g.draw_target
	var active: bool = m.active
	var energy: = 1.0 if active else 1.0 - smoothstep(0, 1.35, m.warning)
	var urgency: = 0.38 + 0.62 * energy
	var color: = HOT if active else DANGER.lerp(HOT, energy * 0.42)
	var ink: = Color("361a36", urgency)
	var tip: Vector2 = m.pos
	if m.radius <= 0:
		var band: Rect2 = m.rect
		var dir: = Vector2.RIGHT if band.size.x > band.size.y else Vector2.DOWN
		var normal: = dir.orthogonal()
		var half: = band.size.dot(normal.abs()) * 0.5
		var length: = band.size.dot(dir)
		var mid: = band.get_center()
		tip = mid + dir * clampf(dir.dot(g.player - mid), - length / 2, length / 2)
		d.draw_rect(band, Color("33142b", 0.24 + energy * 0.22))
		d.draw_rect(band, Color(DANGER, 0.045 + energy * (0.34 if active else 0.12)))
		for side: float in [-1.0, 1.0]:
			var edge: = mid + normal * side * (half - 2)
			d.draw_dashed_line(edge - dir * length / 2, edge + dir * length / 2, Color(color, urgency), 3, 15)
		if active: trail(d, [mid - dir * length / 2, mid + dir * length / 2], color, 0.85, 6)
		var n: = maxi(1, floori(length / 96))
		for i in range(n):
			var p: = mid + dir * length * ((i + 0.5) / n - 0.5)
			if p.distance_squared_to(g.player) > 900 * 900: continue
			for side: float in [-1.0, 1.0]:
				var q: = p + normal * side * half * (0.83 - energy * 0.63)
				var step: = normal * side * 8
				var chevron: = PackedVector2Array([q - dir * 8 + step, q, q + dir * 8 + step])
				d.draw_polyline(chevron, ink, 6)
				d.draw_polyline(chevron, Color(color, urgency), 3)
	elif m.radius > 0:
		var n: = clampi(roundi(m.radius / 13.0), 6, 14)
		var inner: float = m.inner
		var outer: float = m.radius
		var rot: = TAU / n
		for i in range(n):
			var u: = Vector2.from_angle(i * rot)
			var v: = Vector2.from_angle((i + 1) * rot)
			var poly: = PackedVector2Array([tip + u * outer, tip + v * outer, tip + v * inner])
			if inner > 0: poly.append(tip + u * inner)
			d.draw_colored_polygon(poly, Color(DANGER, 0.07 + energy * (0.32 if active else 0.12)))
			var q: = tip + u * outer
			var side: = u.orthogonal() * minf(11, outer * 0.13)
			var depth: = minf(outer - inner, 9 + energy * 9)
			var wedge: = PackedVector2Array([q - side, q - u * depth, q + side])
			d.draw_polyline(wedge, ink, 6)
			d.draw_polyline(wedge, Color(color, urgency), 3)
			if inner > 0:
				var safe_edge: = tip + u * inner
				d.draw_polyline(PackedVector2Array([safe_edge - side, safe_edge + u * depth, safe_edge + side]), Color(color, urgency), 3)
			if active:
				trail(d, [q - u * depth, q - u * depth + Vector2(0, -22 - 20 * (i % 2))], accent, 0.88, 5)
		if inner > 0: tip.x += (inner + outer) * 0.5



const ALERT_WINDOW: = 0.8

func impact_time(g) -> float:
	return impact_at(g, g.player)

func impact_at(g, point: Vector2) -> float:
	if g.room_clear or not g.options84.hints: return INF
	return hazard_time(g, point)



func hazard_time(g, point: Vector2, after: = 0.0) -> float:
	var remaining: = INF
	var end: = after + ALERT_WINDOW
	if not g.boss_pending.is_empty() and g.boss_pending.time >= after and point.distance_to(g.boss_pending.p) < g.boss_pending.radius:
		remaining = g.boss_pending.time
	if g.echo_ult_warning > 0 and g.echo_ult_warning >= after and point.distance_to(g.echo_ult_pos) < 180:
		remaining = minf(remaining, g.echo_ult_warning)
	var formation_checked: = false
	var stopped: = {}
	var cleared: = {}
	for m in g.biome_marks82:
		if m.get("lesson", false) or m.get("damage", -1) == 0: continue
		if m.has("surge"):
			if m.get("linked_surge", false): continue
			var other: Vector2 = g.double_position if point == g.player else g.player
			if not m.active and g.double_active and g.island_seal.catches_wave(g, m, point, other): continue
		if m.has("shoal"):
			remaining = minf(remaining, g.reef_net.hazard(g, m, point, after, end))
			continue
		if m.has("clockwork"):
			remaining = minf(remaining, g.clockfall.hazard(g, m, point, after, end))
			continue
		if m.has("prism"):
			remaining = minf(remaining, g.dream_lights.hazard(g, m, point, after, end))
			continue
		if m.has("dive"):
			remaining = minf(remaining, g.upper.dives.hazard(g, m, point, after, end))
			continue
		if m.has("stroke"):
			remaining = minf(remaining, g.upper.strokes.hazard(g, m, point, after, end))
			continue
		if m.has("sweep"):
			var hit: float = g.seal_pressure.sweeps.hazard_time(g, m, point, after, end)
			if hit < INF and m.has("royal") and g.double_active and point == g.player:
				if not formation_checked:
					g.royal.predict(g, g.double_position, stopped, cleared)
					formation_checked = true
				if stopped.has(m.order) or cleared.has(m.order): continue
			remaining = minf(remaining, hit)
			continue
		var eta: float = maxf(0, m.get("tick", INF)) if m.active else m.warning
		var expires: float = m.duration if m.active else eta + m.duration
		if eta < after:

			var interval: float = g.biome_tick_interval()
			eta += ceilf((after - eta) / interval) * interval
		if eta >= expires or eta > end: continue
		if g.mirror.inside(m, point): remaining = minf(remaining, eta)
	return remaining


func contact_time(offset: Vector2, v: Vector2, radius: float, span: float) -> float:
	var r2: = radius * radius
	if offset.length_squared() < r2: return 0.0
	var speed2: = v.length_squared()
	if speed2 < 0.001: return INF
	var closest: float = - offset.dot(v) / speed2
	if closest <= 0 or (offset + v * minf(closest, span)).length_squared() > r2: return INF
	var gap: = r2 - (offset + v * closest).length_squared()
	if gap <= 0: return INF
	return maxf(0.0, closest - sqrt(gap / speed2))



func shot_time(g, shot: Dictionary, point: Vector2, after: float) -> float:
	if not shot.hostile or shot.has("practice"): return INF
	var pause: float = shot.get("frost_time", 0.0)
	if pause > 0 and after < pause and point.distance_to(shot.p) < shot.r + 12: return after
	var when : = pause + flight_time(g, shot, point, maxf(after - pause, 0))
	return when if when <= after + ALERT_WINDOW else INF

func flight_time(g, shot: Dictionary, point: Vector2, after: float) -> float:
	if shot.life <= after: return INF
	var end: = minf(after + ALERT_WINDOW, shot.life)
	var radius: float = shot.r + 12.0
	var offset: Vector2 = shot.p - point
	if not shot.has("flight"):
		var hit: = after + contact_time(offset + shot.v * after, shot.v, radius, end - after)
		return hit if hit < shot.life else INF
	var upper = g.upper

	var speed: float = shot.initial.length() * upper.MAX_SPEED_SCALE
	var bound: = radius + speed * end
	if offset.length_squared() > bound * bound: return INF
	var track: PackedVector2Array = upper.flight_track(shot)
	var age: float = upper.FLIGHT_LIFE - shot.life
	var shift: Vector2 = offset - upper.on_track(track, age)
	var start: Vector2 = shift + upper.on_track(track, age + after)
	var prev: = after
	var hz: float = upper.FLIGHT_HZ
	var step_bound: = radius + speed / hz
	if start.length_squared() < radius * radius: return after
	for i in range(floori((age + after) * hz) + 1, mini(track.size(), ceili((age + end) * hz) + 1)):
		var stop: = minf(end, i / hz - age)
		if stop <= prev: continue
		var next: Vector2 = shift + track[i]
		if stop == end: next = shift + upper.on_track(track, age + end)
		if start.length_squared() <= step_bound * step_bound:
			var dt: = stop - prev
			var hit: = prev + contact_time(start, (next - start) / dt, radius, dt)
			if hit < shot.life: return hit
		start = next
		prev = stop
	return INF

func projectile_time(g, point: Vector2, after: float) -> float:
	var earliest: = INF
	for shot in g.shots:
		earliest = minf(earliest, shot_time(g, shot, point, after))
		if earliest <= after: break
	return earliest

func landing_warning(g):
	if not g.double_active or not g.swap_path.danger: return
	var point: Vector2 = g.swap_path.target
	var eta: float = g.swap_path.impact
	var d = g.draw_target
	var p: = point + Vector2(0, 30)
	if g.seal_locked:

		p = point + Vector2(51 if point.x >= g.player.x else -51, 32)
	var dark: = Color("311229")
	var red: = Color("ff7863")
	var tri: = PackedVector2Array([p + Vector2(0, -19), p + Vector2(19, 14), p + Vector2(-19, 14), p + Vector2(0, -19)])
	d.draw_colored_polygon(tri.slice(0, 3), dark)
	d.draw_polyline(tri, dark, 8)
	d.draw_polyline(tri, red, 3)
	d.draw_rect(Rect2(p - Vector2(2, 6), Vector2(4, 10)), HOT)
	d.draw_rect(Rect2(p + Vector2(-2, 6), Vector2(4, 4)), HOT)
	if eta == INF: return
	for i in 4:
		d.draw_rect(Rect2(p + Vector2(-20 + 11 * i, 20), Vector2(8, 5)), red if eta > i * ALERT_WINDOW / 4 else dark)

func imminent(g) -> bool:
	return impact_time(g) <= ALERT_WINDOW

func danger_hint(g):
	var remaining: = impact_time(g)
	if remaining > ALERT_WINDOW: return
	var urgency: = 1.0 - clampf(remaining / ALERT_WINDOW, 0, 1)
	var d = g.draw_target
	var color: = Color("ffdb80").lerp(Color("ff635c"), urgency)
	stamp(g, -1, g.player - Vector2(0, 81 + 4 * sin(g.anim_time * 12)), 39 + urgency * 8, 1.0)
	for side in [-1, 1]:
		var p: Vector2 = g.player + Vector2(side * (45 - urgency * 21), 1)
		var arrow: = PackedVector2Array([p + Vector2(side * 7, -8), p, p + Vector2(side * 7, 8)])
		d.draw_polyline(arrow, Color("31162e"), 8)
		d.draw_polyline(arrow, color, 4)



func incoming_flight(g) -> Dictionary:
	if not g.options84.hints or g.room_clear or g.state != "play": return {}
	var path = g.swap_path
	var landing: bool = path.enabled and path.danger and path.impact < INF
	if not landing and g.crown != g.upper: return {}
	var at: Vector2 = path.target if landing else g.player
	var after: float = path.arrival_delay(g) if landing else 0.0
	var best: = INF
	var selected: Dictionary = {}
	for shot in g.shots:
		if not landing and not shot.has("flight"): continue
		var eta: = shot_time(g, shot, at, after)
		if eta < best:
			best = eta
			selected = shot
	if selected.is_empty() or (landing and best - after > path.impact + 0.01): return {}
	return {"shot": selected, "time": best}

func draw_flight_hint(g):
	var pending: = incoming_flight(g)
	if pending.is_empty(): return
	var d = g.draw_target
	var shot: Dictionary = pending.shot
	var last: Vector2 = shot.p
	var dots: = 0
	for i in range(1, ceili((pending.time - shot.get("frost_time", 0.0)) * 30.0)):
		var p: Vector2 = g.upper.future_point(shot, i / 30.0) if shot.has("flight") else shot.p + shot.v * (i / 30.0)
		if p.distance_squared_to(last) < 15 * 15: continue
		if p.distance_squared_to(shot.p) < 20 * 20: continue
		var dir: = last.direction_to(p)
		last = p
		p = p.round()
		if dots == 1:
			var side: = dir.orthogonal() * 5
			var shape: = PackedVector2Array([p - dir * 4 + side, p + dir * 3, p - dir * 4 - side])
			d.draw_polyline(shape, Color("2a1025"), 7)
			d.draw_polyline(shape, HOT, 3)
		else:
			d.draw_rect(Rect2(p - Vector2.ONE * 3, Vector2.ONE * 6), Color("36142c"))
			d.draw_rect(Rect2(p - Vector2.ONE * 2, Vector2.ONE * 4), DANGER)
		dots += 1
		if dots >= 6: break

func turning(g, shot: Dictionary) -> bool:
	if shot.get("flight", "") not in ["return", "rewind"]: return false
	var age: float = g.upper.FLIGHT_LIFE - shot.life
	return age >= 1.08 and age < (1.375 if shot.flight == "return" else 1.65)

const WARNING_LEAD: = 0.55

func on_course(g, shot: Dictionary) -> bool:
	if not g.options84.hints or shot.v.is_zero_approx(): return false
	return shot_time(g, shot, g.player, 0.0) <= WARNING_LEAD

func draw_volley(g, bounds: Rect2):

	var urgent: Array[Dictionary] = []
	for shot in g.shots:
		if not shot.hostile or not bounds.has_point(shot.p): continue
		if on_course(g, shot): urgent.append(shot)
		else: enemy_shot(g, shot, false)
	for shot in urgent: enemy_shot(g, shot, true)

func enemy_shot(g, shot: Dictionary, urgent: bool):
	var p: Vector2 = shot.p
	var dir: Vector2 = shot.v.normalized()
	if shot.has("practice"):

		g.twin.star_sprite(g, p)
		return
	if shot.has("frost_time"):
		g.draw_target.draw_arc(p, shot.r + 9, 0, TAU, 6, Color("90eeff"), 3)
	if turning(g, shot):
		var turn: = 1.375 if shot.flight == "return" else 1.65
		var remaining: float = turn - (g.upper.FLIGHT_LIFE - shot.life)
		stamp(g, -3 if remaining < 0.15 else -2, p, 30, 1.0)
		var back: Vector2 = - shot.initial.normalized()
		var wing: = back.orthogonal() * 7
		var tip: = PackedVector2Array([p + back * 17 + wing, p + back * 25, p + back * 17 - wing])
		g.draw_target.draw_polyline(tip, Color("2a1025"), 8)
		g.draw_target.draw_polyline(tip, HOT, 3)
		return
	if dir.is_zero_approx():
		g.draw_target.draw_rect(Rect2(p - Vector2(8, 8), Vector2(16, 16)), DANGER)
		g.draw_target.draw_rect(Rect2(p - Vector2(4, 4), Vector2(8, 8)), HOT)
		return
	var r: = clampf(shot.r, 6, 14)
	var d = g.draw_target
	if shot.has("island"):
		g.archipelago.draw_volley(g, shot)
	else:
		var tail: = p - dir * (r + 11)
		d.draw_line(tail, p, Color("38152e"), 6)
		d.draw_line(tail, p, Color("ff4763"), 3)
		var boss: bool = shot.get("boss_shot", false) or shot.get("guardian_volley", false)
		var size: = Vector2.ONE * roundf((r + 1) * 16 / 6)
		d.draw_texture_rect(sprite(-5 if boss else -4), Rect2((p - size * 0.5).round(), size), false)
	if not urgent: return

	var wing: = dir.orthogonal() * (r + 3)
	var back: = p - dir * (r + 6)
	var warning: = PackedVector2Array([back - dir * 7 + wing, back, back - dir * 7 - wing])
	d.draw_polyline(warning, Color("2c0c29"), 9)
	d.draw_polyline(warning, Color("ff365b"), 6)
	d.draw_polyline(warning, Color("fff4cc"), 3)
