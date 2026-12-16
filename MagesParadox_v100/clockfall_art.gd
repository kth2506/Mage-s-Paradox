extends RefCounted

const HOT: = Color("ff6268")
const ICE: = Color("80f6ff")
const GOLD: = Color("ffda73")
const INK: = Color("21162f")
const WHITE: = Color("fff9db")
const STAR: = [
	".......w.......",
	"......wgw......",
	"......wgw......",
	".....wwggg.....",
	"....wwwgggg....",
	"wwwwwgggggggggg",
	".wwgggggggggga.",
	"..gggdgggdgga..",
	"...ggdgggdga...",
	"...rgggggggr...",
	"...ggggagggg...",
	"..aggg...ggga..",
	"..aga.....aga..",
	"..aa.......aa.."]
const GEAR: = [
	".....rrr.....",
	".rr..rwr..rr.",
	".rwwwwwwwwrr.",
	"..wrroooorr..",
	"..wrodddorr..",
	"rrwoddpddorrr",
	"rwwodpppdorwr",
	"rrwoddpddorrr",
	"..wrodddorr..",
	"..rroooorrr..",
	".rrrooooorrr.",
	".rr..ror..rr.",
	".....rrr....."]

func trail(g, m: Dictionary):
	var d = g.draw_target
	var s = g.seal_pressure.sweeps
	var t: float = maxf(0, s.age(m))
	var calm: bool = m.frozen > g.clockfall.THAW
	var c: Color = ICE if calm else HOT
	for lane in m.lanes:
		if lane.has("hit") or lane.has("taken"): continue
		var path: = PackedVector2Array([lane.pos])
		var span: float = 0.55 if m.active else 1.15
		for i in range(1, 7):
			path.append(s.sample(lane, minf(m.art_span, t + span * i / 6)))
		d.draw_polyline(path, Color(INK, 0.66), 5)
		d.draw_polyline(path, Color(c, 0.42 if calm else 0.84), 2)
		var dir: = path[4].direction_to(path[5])
		var tip: = path[5]
		var base: = tip - dir * 11
		var wing: = dir.orthogonal() * 7
		var arrow: = PackedVector2Array([base + wing, tip, base - wing])
		d.draw_polyline(arrow, INK, 6)
		d.draw_polyline(arrow, c, 3)
		if m.frozen > 0 and lane.pos.distance_to(lane.star) > 16:
			d.draw_dashed_line(lane.pos, lane.star, ICE, 2, 9)
		if m.active and not calm:
			var tail: Vector2 = s.sample(lane, t - 0.13)
			d.draw_line(tail, lane.pos, Color(HOT, 0.52), 14)
			d.draw_line(tail, lane.pos, WHITE, 4)

func pickup(g, s, m: Dictionary, lane: Dictionary):
	var d = g.draw_target
	var start: Vector2 = lane.star
	if lane.has("taken"):
		var u: float = (lane.taken - m.frozen) / 0.32
		if not m.has("finish") or u >= 1 or not g.options84.skill_fx: return
		var p: Vector2 = start.lerp(m.finish, u)
		p.y -= sin(u * PI) * 64
		var dir: = start.direction_to(m.finish)
		d.draw_line(p - dir * 22, p, GOLD, 4)
		g.seal_art.tile(d, "clock_star", STAR, p, 2.2 - u)
		return
	var left: float = m.frozen
	var u: = smoothstep(s.THAW, 0.06, left)
	var p: Vector2 = lane.pos.lerp(start, smoothstep(0, s.PULL, s.HOLD - left) * (1 - u))
	if left <= s.THAW:
		g.seal_art.glow(g, p, HOT, 54)
		g.seal_art.tile(d, "clock_gear", GEAR, p, 2.5 + u)
		for side in [-1, 1]:
			var v: = Vector2(side * (30 - 8 * u), 0)
			d.draw_line(p + v - Vector2(0, 8), p + v + Vector2(0, 8), HOT, 5)
	else:
		g.seal_art.glow(g, p, GOLD, 59)
		g.seal_art.tile(d, "clock_star", STAR, p, 3.2)
		for side in [-1, 1]:
			var q: = p + Vector2(side * 26, side * 13 * sin(g.anim_time * 6 + p.x))
			d.draw_rect(Rect2(q.round() - Vector2(2, 5), Vector2(4, 10)), WHITE)
			d.draw_rect(Rect2(q.round() - Vector2(5, 2), Vector2(10, 4)), GOLD)



func dial(g, s, m: Dictionary):
	if not g.options84.hints: return
	var t: float = g.seal_pressure.sweeps.age(m)
	if t > s.CLOSE and m.frozen <= 0: return
	var d = g.draw_target
	var p: Vector2 = (g.player - Vector2(0, 114)).round()
	var held: bool = m.frozen > 0
	var ready: bool = s.prompt(g)
	var c: Color = (HOT if m.frozen <= s.THAW else ICE) if held else GOLD if ready else Color("bba2e2")
	var f: float = m.frozen / s.HOLD if held else (s.CLOSE - t) / (s.CLOSE - s.OPEN) if t >= s.OPEN else (t + s.LEAD) / (s.OPEN + s.LEAD)
	var angle: = TAU * clampf(f, 0.001, 0.999) - PI / 2
	if held or ready: g.seal_art.glow(g, p, c, 67)
	d.draw_rect(Rect2(p - Vector2(6, 29), Vector2(12, 7)), INK)
	d.draw_rect(Rect2(p - Vector2(4, 27), Vector2(8, 5)), c)
	d.draw_circle(p, 23, INK)
	d.draw_arc(p, 19, - PI / 2, angle, 32, c, 4)
	if held:
		for i in [-1, 1]: d.draw_rect(Rect2(p + Vector2(i * 5 - 2, -8), Vector2(5, 16)), c)
	elif ready and not g.touch.enabled:
		g.seal_art.tile(d, "clock_r", ["gggg.", "g...g", "g...g", "gggg.", "g.g..", "g..g.", "g...g"], p, 3.3)
	else:
		d.draw_line(p, p + Vector2.RIGHT * 9, c, 4)
		d.draw_line(p, p + Vector2.from_angle(angle) * 14, WHITE, 3)
		d.draw_circle(p, 3, c)

func foreground(g, s):
	var m: Dictionary = g.boss_counter_regions[0]
	var id: int = g.battle_art.patterns.theme(g)
	for lane in m.lanes:
		if lane.has("hit"): continue
		if m.frozen > 0:
			pickup(g, s, m, lane)
		elif not lane.has("taken"):
			var p: Vector2 = lane.pos
			var scale: = 3.5 if m.active else 2.4
			if m.active: g.seal_art.glow(g, p, HOT, 43)
			g.seal_art.tile(g.draw_target, "clock_gear", GEAR, p, scale)
			g.battle_art.patterns.stamp(g, id, p, scale * 9, 1)
	dial(g, s, m)
