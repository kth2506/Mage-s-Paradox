extends RefCounted



const RIM: = 56.0
const CUT: = 50.0
const INK: = Color("26162e")
const GOLD: = Color("ffd278")
const MINT: = Color("86ffcc")
const COAL: = [
	"...oooo...",
	"..oaggao..",
	".oaggwgao.",
	"oaggwwggao",
	"ogwwgwggao",
	"oagggggaoo",
	".oagggaoo.",
	".soaaaaos.",
	"..soooos..",
	"...dssd..."]
const STOVE: = [
	"....ppllppl....",
	"...ddppppddp...",
	"..paaaooaaapp..",
	".poddppppddopp.",
	"pooppddddppoopp",
	"popddssssddpopp",
	"poddssrrssddopp",
	"poddssarssddopp",
	"poodsagarssdoop",
	"poodagwggasdoop",
	"ppoddppppddoopp",
	"ddaaaaggggaaadd",
	".ppdddddddddpp."]
var landing: = Vector2.ZERO
var travel: = 0.0

func clip(t, p: Vector2, q: Vector2) -> bool:
	if p.distance_to(q) < 95: return false
	return Geometry2D.get_closest_point_to_segment(t.hub, p, q).distance_to(t.hub) <= CUT

func shot(t, p: Vector2, q: Vector2) -> Vector2:
	var dir: = p.direction_to(q)
	if dir.dot(t.hub.direction_to(t.b)) < 0: dir = - dir
	return t.hub + dir * t.hub.distance_to(t.b)

func scores(t, p: Vector2, q: Vector2) -> bool:
	return clip(t, p, q) and shot(t, p, q).distance_to(t.b) <= RIM

func launch(t, p: Vector2, q: Vector2):
	if t.swapped or not clip(t, p, q): return
	t.swapped = true
	t.armed = scores(t, p, q)
	landing = t.b if t.armed else shot(t, p, q)
	travel = 0

func tick(g, t, dt: float) -> bool:
	if not t.swapped: return false
	travel = minf(1, travel + dt / g.clock_echo.DELAY)
	if g.clock_echo.left > 0: return false
	if t.armed and g.clock_echo.fired: return true
	g.burst(landing, 25, GOLD)
	g.double_recharge = minf(g.double_recharge, 0.4)
	t.swapped = false
	t.armed = false
	return false

func draw(g, t):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var good: = scores(t, p, q)
	var at: Vector2 = t.hub
	var color: = MINT if (t.armed if t.swapped else good) else GOLD
	g.seal_art.glow(g, t.b, color, 72)
	g.seal_art.tile(d, "coal_furnace", STOVE, t.b, 5)
	var bearing: float = t.hub.angle_to_point(t.b)
	d.draw_arc(t.b, RIM, bearing - PI * 0.7, bearing + PI * 0.7, 32, color, 4)
	if t.swapped:
		at = at.lerp(landing, travel) - Vector2(0, 42 * sin(travel * PI))
		d.draw_line(t.hub, at, color, 5)
	else:
		g.seal_art.thread(g, p, q, MINT if good else g.seal_art.SKY)
		var v: Vector2 = t.hub.direction_to(t.b)
		for j in 3: t.arrow(d, at + v * (42 + 24 * j), v, color)
		if clip(t, p, q):
			if not good: d.draw_dashed_line(at, shot(t, p, q), Color("f38a8d"), 4, 9)
			else: g.seal_art.exchange(d, at + Vector2(0, -49), MINT)
	g.seal_art.glow(g, at, GOLD, 59)
	g.seal_art.tile(d, "furnace_coal", COAL, at, 4.6)
	for j in 5:
		var off: = Vector2(sin(j * 3.2 + g.anim_time * 2) * 15, -16 - fposmod(g.anim_time * 35 + 9 * j, 24))
		d.draw_rect(Rect2(at + off, Vector2(4, 4)), GOLD)
