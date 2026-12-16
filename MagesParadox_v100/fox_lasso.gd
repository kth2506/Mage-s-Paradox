extends RefCounted


const FLAME: = [
	"......l........",
	".....lwl....l..",
	".....lwbl...b..",
	"...b..lwbl.bl..",
	"..bl.llwwbbl...",
	"..blbbwwwwbl.b.",
	".blbwwwwwwwblb.",
	".bbwwwmmwwwbb..",
	"bbwwwmmmmmwwbb.",
	"bwwdmwmmmwdmwb.",
	"bwwdmwmmmwdmwb.",
	".bmrmmmdmmmrm..",
	"..tmmmmmmmmt...",
	"....tttttt....."]
const REACH: = 44.0
var trail: = PackedVector2Array()
var anchor: = Vector2.ZERO
var fires: Array[Vector2] = []
var lit: = 0

func begin(g, center: Vector2, axis: Vector2):
	fires.assign([center - axis * 86, center + axis * 86])
	reset(g)

func reset(g):
	anchor = g.double_position
	trail = PackedVector2Array([g.player])
	lit = 0

func walk(g, dt: float):
	if not g.double_active or not anchor.is_equal_approx(g.double_position) or trail.is_empty():
		reset(g)
		return
	var step: float = trail[-1].distance_to(g.player)
	if step > 16 + dt * maxf(530, 245 * g.speed_mult):
		reset(g)
		return
	for i in 2:
		if lit & (1 << i): continue
		var foot: Vector2 = g.player if step < 0.01 else Geometry2D.get_closest_point_to_segment(fires[i], trail[-1], g.player)
		if fires[i].distance_to(foot) > REACH: continue
		lit |= 1 << i
		g.burst(fires[i], 35, Color("96fff4"))
		g.sfx("chain")
	if step >= 9:
		trail.append(g.player)
		if trail.size() > 100: trail.remove_at(0)

func fits(p: Vector2, q: Vector2) -> bool:
	return lit == 3 and anchor.is_equal_approx(q) and p.distance_to(q) >= 60

func goal(g) -> Vector2:
	if lit == 3: return anchor
	if lit == 1: return fires[1]
	if lit == 2: return fires[0]
	return fires[0] if g.player.distance_to(fires[0]) < g.player.distance_to(fires[1]) else fires[1]

func floor_line(g, c, t):
	var d = g.draw_target
	if trail.size() > 1:
		d.draw_polyline(trail, t.INK, 8)
		d.draw_polyline(trail, t.BLUE if lit != 3 else t.GREEN, 4)
	if lit == 3:
		if not c.trace.active(c): g.seal_art.arrows(d, g.player, anchor, t.GREEN, fposmod(g.anim_time, 1))
	else:
		d.draw_dashed_line(fires[0], fires[1], Color(t.BLUE, 0.6), 3, 9)

func draw(g, c, t):
	var d = g.draw_target
	var caught: bool = c.trace.active(c)
	var ready: = fits(g.player, g.double_position)
	for i in 2:
		var collected: bool = (lit & (1 << i)) != 0
		var p: = fires[i]
		if collected:
			var point: Vector2 = c.trace.point.lerp(anchor, 1 - c.trace.remaining / c.trace.duration) if caught else g.player
			p = point + Vector2(-30 + i * 60, -67 + 4 * sin(g.anim_time * 5 + i))
		else:
			d.draw_arc(p, REACH, 0, TAU, 8, t.INK, 7)
			d.draw_arc(p, REACH, 0, TAU, 8, t.BLUE, 3)
		g.seal_art.glow(g, p, t.GREEN if collected else t.BLUE, 74)
		g.seal_art.tile(d, "lasso_fox", FLAME, p, 2.25 if collected else 3.3)
	if ready and not caught: g.seal_art.swap_signal(g, anchor + Vector2(0, -78))
