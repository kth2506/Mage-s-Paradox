extends RefCounted



const INK: = Color("211939")
const GOLD: = Color("ffd27d")
const MINT: = Color("7bffdb")
const SKY: = Color("9be2ff")
const DUSK: = Color("bb95ff")
const WING: = [
	".........wwb.",
	".......wwwwb.",
	".....wwmwwbt.",
	"....wmmwwbbb.",
	"...wmmwbbbt..",
	"..wmmwbb.....",
	"..mmwbbbbt...",
	".bwwbbbt.....",
	".wwbt........",
	"gw...........",
	"g............"]
const BELL: = [
	"......ggg......",
	".....gowog.....",
	"....ggggggg....",
	"...agwwwggga...",
	"...gwgggggaa...",
	"..agwgggggaao..",
	"..agwgggggaao..",
	"..aggggggaaao..",
	".aggggggaaaaao.",
	"ggwwgggggggggga",
	"oaaaaaaaaaaaaao",
	".....oaaao.....",
	"......ogo......"]
var hub: = Vector2.ZERO
var pace: = 1.0
var passage: = 0.0
var flash: = 0.0

func begin(g, s):
	hub = g.player
	pace = 1.0 + 0.08 * (g.boss_phase - 1) + 0.06 * int(g.tower_floor() > 180)
	passage = 0
	flash = 0
	if g.island_region != 7:
		var trial = g.sovereign.trial
		for i in 140:
			if trial.clear_ground(g, hub): break
			hub = hub.move_toward(Vector2(640, 390), 24)
		hub = trial.clear_center(g, hub)
	var area: Rect2 = g.seal_view.zone([hub], 255)
	var boss: Dictionary = g.mirror.boss(g)
	if not boss.is_empty():
		g.sovereign.trial.flank(g, boss, hub)
		g.seal_view.reserve(g, boss, area.merge(g.seal_view.zone(s.anchors, 72)))

func period(id: int) -> float:
	return 2.35 if id == 7 else 3.15 if id == 8 else 3.0

func phase(s, id: int) -> float:
	return clampf(s.elapsed * pace / period(id), 0, 1)

func lift(distance: float) -> float:
	return smoothstep(68, 208, distance)

func high(s) -> bool:
	return s.progress == 0

func fits(s, distance: float) -> bool:
	return lift(distance) >= 0.67 if high(s) else lift(distance) <= 0.33

func shadow_dir(s) -> Vector2:

	var sweep: = smoothstep(0, 0.56, phase(s, 8))
	var end_angle: = 0.37 if s.progress == 0 else PI - 0.37
	return Vector2.from_angle(end_angle + (-1 if s.progress == 0 else 1) * 1.32 * (1 - sweep))

func sheltered(s, p: Vector2) -> bool:
	var dir: = shadow_dir(s)
	var depth: float = (p - hub).dot(dir)
	return depth >= 33 and depth <= 182 and absf((p - hub).cross(dir)) <= 31 + depth * 0.53

func bell_radius(s) -> float:
	var t: = clampf((phase(s, 9) - 0.12) / 0.88, 0, 1)
	return lerpf(28, 228, t if s.progress == 0 else 1 - t)

func spans_wave(s, p: Vector2, q: Vector2) -> bool:
	if phase(s, 9) < 0.12 or p.distance_to(q) < 60: return false
	var a: = hub.distance_to(p)
	var b: = hub.distance_to(q)
	var r: = bell_radius(s)
	return minf(a, b) + 7 <= r and maxf(a, b) - 7 >= r

func strike(g, s, origin: Vector2):
	if spans_wave(s, origin, g.player):


		passage = bell_radius(s)
		s.committed = true
		g.sfx("snap")

func tick(g, s, dt: float) -> bool:
	flash = maxf(0, flash - dt)
	var id: int = g.island_region
	var t: = phase(s, id)
	var success: = false
	match id:
		7:
			success = g.double_active and fits(s, g.player.distance_to(g.double_position))
		8:
			success = g.double_active and sheltered(s, g.player) and sheltered(s, g.double_position)
		9:
			if s.committed:
				if g.clock_echo.left > 0: return false
				success = g.clock_echo.fired
				s.committed = false
			if not success and t < 1: return false
	if id != 9 and t < 1: return false
	s.elapsed = 0
	if not success:
		g.seal_pressure.miss(g)
		g.double_recharge = minf(g.double_recharge, 0.35)
		return false
	var at: Vector2 = feather(g.player, g.double_position) if id == 7 else hub
	g.burst(at, 52, MINT)
	g.sfx("chain")
	flash = 0.32
	s.progress += 1
	return s.progress == 2

func feather(p: Vector2, q: Vector2) -> Vector2:
	return p.lerp(q, 0.5) - Vector2(0, 81 + 101 * lift(p.distance_to(q)))

func draw_kite(g, s):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var mid: = p.lerp(q, 0.5)
	var tip: = feather(p, q)
	var dir: = 1 if high(s) else -1
	var t: = phase(s, 7)
	var ring: = mid + Vector2(218 * (1 - t) * dir, -182 if high(s) else -81)
	var good: = fits(s, p.distance_to(q))
	var hue: = MINT if good else GOLD
	for end: Vector2 in [p, q]:
		d.draw_line(end, tip, INK, 6)
		d.draw_line(end, tip, hue, 2)
	for i in 2:
		var vector: = p.direction_to(q)
		if vector.is_zero_approx(): vector = Vector2.RIGHT
		vector *= 1 if i == 0 else -1
		g.sovereign.trial.arrow(d, mid + vector * maxf(39, p.distance_to(q) * 0.31), vector * dir, hue)
	d.draw_dashed_line(Vector2(tip.x, ring.y), ring, Color(hue, 0.6), 3, 8)
	var hoop: = PackedVector2Array()
	for j in 33:
		var v: = Vector2.from_angle(j * TAU / 32)
		hoop.append(ring + v * Vector2(19, 38))
	d.draw_polyline(hoop, INK, 13)
	d.draw_polyline(hoop, hue, 7)
	for side in [-1, 1]:
		for i in 3:
			var at: = ring + Vector2(dir * (13 + i * 8), side * (19 - i * 9))
			d.draw_line(at, at + Vector2(dir * (21 + 6 * i), 0), SKY, 3)
	g.seal_art.glow(g, tip, hue, 47)
	g.seal_art.tile(d, "wind_wing", WING, tip, 4)
	if good: g.MoonUI.glint(g, tip + Vector2(10, -20), 9, MINT)
	g.seal_art.progress(d, mid + Vector2(0, 35), t, hue)

func draw_eclipse_floor(g, s):
	var d = g.draw_target
	var dir: = shadow_dir(s)
	var side: = dir.orthogonal()
	var both: = sheltered(s, g.player) and sheltered(s, g.swap_path.seal_target(g))
	var hue: = MINT if both else DUSK
	var polygon: = PackedVector2Array()
	for i in [33, 182, 182, 33, 33]:
		var sign_y: float = 1 if polygon.size() in [2, 3] else -1
		polygon.append(hub + dir * i + side * sign_y * (31 + i * 0.53))
	d.draw_colored_polygon(polygon.slice(0, 4), Color("2c164fdd"))
	d.draw_polyline(polygon, INK, 9)
	d.draw_polyline(polygon, hue, 4)
	for i in 13:
		var k: = float(i % 4) * 30 + 65
		var dot: = hub + dir * k + side * sin(i * 4.3) * (k * 0.5)
		d.draw_rect(Rect2(dot, Vector2(4, 4)), Color(hue, 0.65))
	for i in [-1, 1]:
		d.draw_line(hub - dir * 125, polygon[1 if i < 0 else 2], Color(GOLD, 0.52), 2)
		for j in 3:
			var ray: Vector2 = (dir + side * i * (0.6 + j * 0.16)).normalized()
			d.draw_line(hub - dir * 125 + ray * 55, hub - dir * 125 + ray * (300 + sin(g.anim_time * 4) * 15), Color(GOLD, 0.28), 5)
	if flash > 0: d.draw_circle(hub, 230, Color(MINT, flash * 0.42))

func draw_eclipse(g, s):
	var d = g.draw_target
	var sun: = hub - shadow_dir(s) * 125
	var t: = phase(s, 8)
	g.seal_art.glow(g, sun, GOLD, 84)
	for i in 12:
		var v: = Vector2.from_angle(i * PI / 6 + g.anim_time * 0.4)
		d.draw_line(sun + v * 29, sun + v * (36 + 8 * t), GOLD, 5)
	d.draw_circle(sun, 25, INK)
	d.draw_circle(sun, 22, GOLD)
	d.draw_circle(sun, 16, Color("fff4bb"))
	d.draw_circle(hub, 32, INK)
	d.draw_circle(hub, 27, DUSK)
	d.draw_circle(hub + shadow_dir(s) * 7, 23, INK)
	d.draw_arc(hub, 37, - PI / 2, t * TAU - PI / 2, 50, GOLD, 5)
	for pos: Vector2 in [g.player, g.swap_path.seal_target(g)]:
		if sheltered(s, pos): g.seal_art.check(d, pos - Vector2(0, 73), MINT)

func draw_bell(g, s):
	var d = g.draw_target
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var ready: bool = spans_wave(s, p, q) and g.double_recharge <= 0
	var color: = MINT if ready or s.committed else GOLD
	var r: = passage if s.committed else bell_radius(s)
	var sign_x: = 1 if s.progress == 0 else -1
	for i in 8:
		var a: = i * PI / 4
		d.draw_arc(hub, r, a - 0.33, a + 0.33, 14, INK, 10)
		d.draw_arc(hub, r, a - 0.33, a + 0.33, 14, color, 5)
		d.draw_arc(hub, r - 10 * sign_x, a - 0.24, a + 0.24, 12, Color(color, 0.46), 3)
		if i % 2 == 0 and r > 50:
			var v: = Vector2.from_angle(a)
			g.sovereign.trial.arrow(d, hub + v * (r + 16 * sign_x), v * sign_x, color)
	g.seal_art.thread(g, p, q, color if ready else SKY)
	g.seal_art.glow(g, hub, color, 57)
	g.seal_art.tile(d, "sky_bell", BELL, hub, 4)
	if ready and not s.committed: g.seal_art.exchange(d, p.lerp(q, 0.5) - Vector2(0, 40), color)
