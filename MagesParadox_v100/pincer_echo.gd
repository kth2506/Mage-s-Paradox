extends RefCounted



enum {FIRE, ICE, STORM, VENOM, LIGHT, SHADOW}
const FIRE_REACH: = 164.0
const FROST_REACH: = 104.0
const ARC_REACH: = 198.0
const POISON_WIDTH: = 66.0
const WARD_REACH: = 78.0
const PUSH_REACH: = 158.0
const FADE: = 0.72
const WARD_TIME: = 1.0
const INK: = Color("231834")
var age: = INF
var element: = -1
var center: = Vector2.ZERO
var start: = Vector2.ZERO
var end: = Vector2.ZERO
var arcs: = PackedVector2Array()
var interceptions: = PackedVector2Array()
var hit_times: = PackedFloat32Array()
var closing: = false
var victory: = false

func reset():
	age = INF
	element = -1
	arcs.clear()
	interceptions.clear()
	hit_times.clear()
	closing = false
	victory = false

func launch(g, boss: Dictionary, power: float, minimum: float):
	var link = g.boss_link
	reset()
	age = 0
	element = link.strike_element
	center = boss.p
	start = link.strike_origin + Vector2.DOWN * 24
	end = link.strike_end + Vector2.DOWN * 24
	closing = boss.hp <= minimum
	victory = closing and minimum == 0
	if element == LIGHT: return
	if element == STORM:
		chain(g, power)
		return
	for foe in g.enemies:
		if foe.boss or foe.hp <= 0: continue
		var p: Vector2 = foe.p
		match element:
			FIRE:
				if p.distance_squared_to(center) > FIRE_REACH * FIRE_REACH: continue
				foe.burn = maxf(foe.burn, 2.0)
				impact(g, foe, power * 0.8)
			ICE:
				if minf(p.distance_squared_to(start), p.distance_squared_to(end)) > FROST_REACH * FROST_REACH: continue
				foe.freeze = maxf(foe.get("freeze", 0.0), 1.15)
			VENOM:
				var near: = Geometry2D.get_closest_point_to_segment(p, start, end)
				if p.distance_squared_to(near) > POISON_WIDTH * POISON_WIDTH: continue
				foe.poison = maxf(foe.poison, 3.0)
				foe.venom = mini(10, foe.get("venom", 0) + 2)
				foe.poison_power = maxf(foe.get("poison_power", 0.0), power * 0.065)
				foe.last_element = VENOM
			SHADOW:
				if p.distance_squared_to(end) > PUSH_REACH * PUSH_REACH: continue
				g.traits.displace(g, foe, g.traits.outward_dir(g, p) * 84)
				foe.slow = maxf(foe.slow, 0.85)

func impact(g, foe: Dictionary, amount: float):
	foe.last_element = element
	foe.flash = maxf(foe.get("flash", 0.0), 0.12)
	g.damage_with_leech(foe, amount, 0)

func chain(g, power: float):
	var source: = center
	var seen: = {}
	for i in 4:
		var best: = ARC_REACH * ARC_REACH
		var pick: = -1
		for j in g.enemies.size():
			var foe: Dictionary = g.enemies[j]
			if foe.boss or foe.hp <= 0 or seen.has(j): continue
			var dist: = source.distance_squared_to(foe.p)
			if dist >= best: continue
			best = dist
			pick = j
		if pick < 0: break
		seen[pick] = true
		source = g.enemies[pick].p
		arcs.append(source)
		impact(g, g.enemies[pick], power * 0.62)



func block(g, shot: Dictionary, from: Vector2) -> bool:
	if element != LIGHT or age >= WARD_TIME or interceptions.size() >= 4: return false
	if g.exit_open or g.seal_locked or not g.boss_spawned or g.boss_exposure <= 0: return false
	if not shot.hostile or shot.has("practice") or shot.get("boss_shot", false) or shot.get("guardian_volley", false): return false
	var dest: Vector2 = shot.p
	var radius: float = WARD_REACH + shot.r
	var first: = INF
	for anchor: Vector2 in [start, end]:
		if from.distance_squared_to(anchor) <= radius * radius:
			first = 0
			break
		if from == dest: continue
		var t: = Geometry2D.segment_intersects_circle(from, dest, anchor, radius)
		if t >= 0: first = minf(first, t)
	if first == INF: return false
	interceptions.append(from.lerp(dest, first))
	hit_times.append(age)
	return true

func finishing() -> bool:
	return closing and age < 0.43

func tick(dt: float):
	if age < WARD_TIME: age += dt



const PETAL: = [
	["....a....", "...aga...", "..agwa...", "..agwgaa.", ".agwwgga.", "agwwwwaga", "agaawagga", ".aaaagaa.", "..aaaaa.."],
	["....w....", "...bwb...", "...bwb...", "..bwblb..", "..bwblb..", ".bwbbvlb.", ".bwbvvlb.", "..bbvlb..", "...bvb..."],
	["....gggw.", "...ggww..", "..ggww...", "..gwwwgg.", ".ggwwwg..", "....wg...", "...wg....", "..wg.....", ".g......."],
	["....w....", "...mwm...", "..mwmmt..", ".tmmwmmt.", "tmwmmwmm.", "tmmmmwmt.", ".ttmmmt..", "..ttmt...", "...tt...."],
	["....g....", "...gwg...", "..gwwwg..", ".ggwwwgg.", "gwwwwwwwg", ".ggwwwgg.", "..gwwwg..", "...gwg...", "....g...."],
	["...vlww..", "..vlw....", ".vlw.....", ".vl......", "pvl......", "pvlw.....", ".pvlw..l.", ".ppvlll..", "...ppp..."]]

func motif(g, p: Vector2, size: float, fade: float):
	g.seal_art.tile(g.draw_target, "duet%d" % element, PETAL[element], p, size, Color(Color.WHITE, fade))

func burst(g, p: Vector2, r: float, u: float, fade: float):
	var d = g.draw_target
	var n: = 6 if element == ICE else 8
	var tint: Color = g.COLORS[element]
	var dist: = r * ease(u, 0.39)
	for i in n:
		var dir: = Vector2.from_angle(TAU * i / n + PI * 0.125)
		var tip: = p + dir * dist
		var stem: = p + dir * dist * (0.3 + 0.6 * u)
		if element == SHADOW:
			var angle: = dir.angle()
			d.draw_arc(p, dist, angle - 0.46, angle + 0.05, 8, Color(INK, fade), 12)
			d.draw_arc(p, dist, angle - 0.46, angle + 0.05, 8, Color(tint, fade), 4)
		else:
			d.draw_line(stem, tip, Color(INK, fade), 8)
			d.draw_line(stem, tip, Color(tint, fade), 5)
			d.draw_line(stem, tip, Color(Color.WHITE, fade), 2)
		if g.options84.particles > 0: g.evolution.glint(d, tip + dir * 13, element, 5, tint, fade)
		motif(g, tip + Vector2.UP * 12 * sin(u * PI), 1.2 + 1.3 * sin(u * PI), fade)

func bolt(g, src: Vector2, dest: Vector2, fade: float):
	if src.distance_squared_to(dest) < 1: return
	var path: = PackedVector2Array([src])
	var perp: = src.direction_to(dest).orthogonal() * minf(14, src.distance_to(dest) * 0.13)
	for i in range(1, 6):
		path.append((src.lerp(dest, i / 6.0) + perp * (1 if i % 2 else -1)).round())
	path.append(dest)
	var d = g.draw_target
	d.draw_polyline(path, Color(INK, fade), 11)
	d.draw_polyline(path, Color("aa89ff", fade), 7)
	d.draw_polyline(path, Color("fff9a7", fade), 3)
	motif(g, dest, 2.2, fade)

func draw(g):
	if age >= WARD_TIME or not g.options84.skill_fx: return
	if g.seal_locked and g.phase_guard <= 0: return
	var d = g.draw_target
	if element == LIGHT and not g.exit_open and not g.seal_locked and g.boss_exposure > 0:
		if interceptions.size() < 4:
			var alpha: = 1.0 - smoothstep(0.79, WARD_TIME, age)
			for p in [start, end]:
				for i in 4:
					var angle: = i * PI / 2 + age
					var edge: = Color("ffe98c" if i >= interceptions.size() else "96847c", alpha)
					d.draw_arc(p, WARD_REACH, angle - 0.58, angle + 0.58, 13, Color(INK, alpha), 8)
					d.draw_arc(p, WARD_REACH, angle - 0.58, angle + 0.58, 13, edge, 4)
					if i >= interceptions.size(): motif(g, p + Vector2.from_angle(angle) * WARD_REACH, 1.5, alpha)
		for i in interceptions.size():
			var flash: = 1.0 - smoothstep(0.02, 0.24, age - hit_times[i])
			if flash > 0:
				g.MoonUI.glint(g, interceptions[i], roundi(5 + flash * 11), Color("fff5af", flash))
		return
	if age >= FADE: return
	var u: = clampf((age - 0.13) / (FADE - 0.13), 0, 1)
	if u <= 0: return
	var fade: = 1 - smoothstep(0.38, 1.0, u)
	if g.seal_locked: fade *= 1 - smoothstep(0.2, 0.5, age)
	match element:
		FIRE: burst(g, center, FIRE_REACH, u, fade)
		ICE:
			for p in [start, end]: burst(g, p, FROST_REACH, u, fade)
		STORM:
			var pt: = center
			if arcs.is_empty():
				for s: int in [-1, 1]:
					var side: = start.direction_to(end).orthogonal() * s
					bolt(g, pt, center + side * 91, fade)
			for i in arcs.size():
				if u < i * 0.075: break
				bolt(g, pt, arcs[i], fade)
				pt = arcs[i]
		VENOM:
			var side: = start.direction_to(end).orthogonal()
			for s: int in [-1, 1]:
				var last: = start
				for j in range(1, 13):
					var a: = j / 12.0
					var p: = start.lerp(end, a) + side * s * sin(a * PI * 3) * POISON_WIDTH * ease(u, 0.35)
					d.draw_line(last, p, Color(INK, fade), 8)
					d.draw_line(last, p, Color("aff47d", fade), 4)
					if j % 4 == 2: motif(g, p + Vector2.UP * u * 17, 2.3, fade)
					last = p
		SHADOW: burst(g, end, PUSH_REACH, u, fade)



func finale(g):
	if not closing or age >= 0.55 or not (g.seal_locked or g.exit_open): return
	var opacity: float = g.spell_alpha()
	if opacity <= 0: return
	var d = g.draw_target
	var aim: = center - Vector2(0, 57)
	var u: = smoothstep(0, 0.18, age)
	var split: = smoothstep(0.15, 0.55, age)
	var fade: = opacity * (1 - smoothstep(0.32, 0.55, age))
	for i in 2:
		var dir: = 1 if i == 0 else -1
		var source: Vector2 = (start if i == 0 else end) - Vector2(0, 30)
		var tint: Color = g.seal_art.MINT if i == 0 else g.seal_art.GOLD
		var curve: = PackedVector2Array()
		for j in 10:
			var f: = lerpf(maxf(0, u - 0.72 + split * 0.67), u, j / 9.0)
			var p: = source.lerp(aim, f) + Vector2.UP * dir * 46 * sin(PI * f)
			p += Vector2(dir * 99, -65) * split * f
			curve.append(p)
		if u > 0:
			d.draw_polyline(curve, Color(INK, fade), 9)
			d.draw_polyline(curve, Color(tint, fade), 5)
			d.draw_polyline(curve, Color(Color.WHITE, fade), 2)
		g.evolution.spirit(g, curve[-1], element, 2, 62, fade, i)
	if age >= 0.16:
		g.MoonUI.glint(g, aim, roundi(23 * (1 - split)), Color(Color.WHITE, fade))
