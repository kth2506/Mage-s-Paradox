extends RefCounted



const RADIUS: = 139.0
const REACH: = 109.0
const INK: = Color("211738")
const GOLD: = Color("ffce7d")
const MINT: = Color("90ffcf")
const FACE: = Color("7e72be")
const SAND: = [
	".agggggggggga.",
	"aooaaaagaaaooa",
	".gblwwwwllblg.",
	".gbggggggggbg.",
	".g.bgaggggb.g.",
	".g..bgaagb..g.",
	".g...bggb...g.",
	".g....bg....g.",
	".g...bwgb...g.",
	".g..bwwggb..g.",
	".g.bwwggggb.g.",
	".gbggggggggbg.",
	"aooaaaagaaaooa",
	".agggggggggga."]
var angle: = 0.0
var turn: = 1
var caught: = 0.0
var recoil: = 0.0

func reset(c):
	angle = - PI / 2 + c.turn * c.count * 2.39
	turn = c.turn * (1 if c.count % 2 == 0 else -1)
	caught = 0
	recoil = 0

func hour(center: Vector2) -> Vector2:
	return center + Vector2.from_angle(angle) * RADIUS

func flank(center: Vector2, p: Vector2) -> int:
	var offset: = p - hour(center)
	if offset.length() > REACH or absf(p.distance_to(center) - RADIUS) > 69: return 0
	var arc: = Vector2.from_angle(angle).cross(offset)
	if absf(arc) < 12: return 0
	return 1 if arc > 0 else -1

func trapped(center: Vector2, p: Vector2, q: Vector2) -> bool:
	return flank(center, p) * flank(center, q) < 0 and p.distance_to(q) >= 78

func tick(g, c, t, dt: float) -> bool:
	var p: Vector2 = g.player
	var q: Vector2 = g.double_position
	var h: Vector2 = t.hub
	recoil = maxf(0, recoil - dt)
	if t.elapsed < 0.52 or not g.double_active: return false
	if trapped(h, p, q):
		caught += dt
		t.progress = clampf(caught / 0.19, 0, 1)
		return caught >= 0.19
	caught = 0
	t.progress = 0
	var tip: = hour(h)
	var dist: = INF
	var both: = true
	for actor: Vector2 in [p, q]:
		var gap: = actor.distance_to(tip)
		if gap > 184 or absf(actor.distance_to(h) - RADIUS) > 80: both = false
		if gap < dist and flank(h, actor) == turn: dist = gap

	if dist < 60 and recoil <= 0:
		turn = - turn
		recoil = 0.38
		g.sfx("snap")
	var speed: float = (0.77 + 0.1 * c.count) * t.pace
	angle += dt * turn * speed * (0.43 if both else 1.0)
	return false

func face(g, t):
	var d = g.draw_target
	var h: Vector2 = t.hub
	d.draw_circle(h, RADIUS + 8, Color("211938a8"))
	d.draw_arc(h, RADIUS + 6, 0, TAU, 80, INK, 10)
	d.draw_arc(h, RADIUS + 6, 0, TAU, 80, FACE, 4)
	d.draw_arc(h, RADIUS - 5, 0, TAU, 80, Color("d7b7ff88"), 2)
	for i in 60:
		var v: = Vector2.from_angle(TAU * i / 60)
		var main: = i % 5 == 0
		d.draw_line(h + v * (111 if main else 129), h + v * 137, GOLD if main else FACE, 6 if main else 2)
		if i % 15 == 0: g.MoonUI.glint(g, h + v * 146, 12, GOLD)
	var arm: = Vector2.from_angle(angle)
	d.draw_line(h, h + arm * 113, INK, 12)
	d.draw_line(h, h + arm * 113, GOLD, 5)
	d.draw_line(h, h - arm * 31, GOLD, 7)
	d.draw_circle(h, 14, INK)
	d.draw_circle(h, 9, GOLD)
	d.draw_circle(h, 5, FACE)
	for side: float in [-1, 1]:
		var filled: = flank(h, g.player) == side or flank(h, g.swap_path.seal_target(g)) == side
		for j in 2:
			var v: = arm.rotated(side * (0.41 + j * 0.24))
			t.arrow(d, h + v * RADIUS, - v.orthogonal() * side, MINT if filled else GOLD)

func draw(g, t):
	var d = g.draw_target
	var at: = hour(t.hub)
	var good: = trapped(t.hub, g.player, g.swap_path.seal_target(g))
	var tint: = MINT if good else GOLD
	for i in range(1, 5):
		var pos: Vector2 = t.hub + Vector2.from_angle(angle - i * turn * 0.08) * RADIUS
		d.draw_rect(Rect2(pos - Vector2(5, 5), Vector2(10, 10)), Color(tint, 1.0 - i * 0.18))
	g.seal_art.glow(g, at, tint, 63)
	g.seal_art.tile(d, "clock_hunt_sand", SAND, at, 4.0 + 0.6 * recoil)
	if good: g.seal_art.check(d, at - Vector2(0, 51), MINT)
