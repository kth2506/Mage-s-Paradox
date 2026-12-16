extends RefCounted



const RADIUS: = 53.0
const FIRE: = Color("ffab60")
const THREAD: = Color("83f4ff")
const INK: = Color("241931")
const GOT: = Color("81ffca")

func begin(g, s, boss: Dictionary):
	var a: Vector2 = g.player
	var props: Array = g.SERVICE_POINTS.duplicate()
	props.append(g.ULT_SHRINE_POSITION)
	if g.has_region_device(): props.append(g.gimmick_position83())
	for scale: float in [1.0, 0.85, 0.72]:
		for i in 16:
			var across: = Vector2.from_angle((i / 2) * PI / 4 + PI * int(g.tower_floor() > 180)) * 224 * scale
			var high: = across.orthogonal() * 0.82 * (1 if i % 2 == 0 else -1)
			var mid: = a + across / 2
			var tip: = mid + high
			if not g.on_floor(a + across, 22) or not g.on_floor(tip, 24) or not g.on_floor(mid, 18): continue
			if not g.on_floor(tip.lerp(a, 0.5), 22) or not g.on_floor(tip.lerp(a + across, 0.5), 22): continue
			var coal: = mid + high * (0.37 if g.tower_floor() <= 180 else 0.48)
			var obscure: = false
			for prop: Vector2 in props:
				var body: = prop - Vector2(0, 25)
				if body.distance_to(a + across) < 90 or body.distance_to(tip) < 80 or body.distance_to(coal) < 80:
					obscure = true
					break
			if obscure and scale > 0.72: continue
			s.anchors.assign([a, a + across, tip, mid])
			s.aim = coal
			s.clock = 0
			g.seal_view.reserve(g, boss, g.seal_view.zone(s.anchors, 72))
			return

	var hub: Vector2 = g.safe_spawn(a.move_toward(Vector2(640, 390), 175))
	var side: = hub.direction_to(a).orthogonal() * 86
	s.anchors.assign([hub - side, hub + side, a, hub])
	s.aim = hub.lerp(a, 0.38)
	g.seal_view.reserve(g, boss, g.seal_view.zone(s.anchors, 72))

func near(s, p: Vector2, i: int) -> bool:
	return p.distance_squared_to(s.anchors[i]) <= RADIUS * RADIUS

func ready(s, p: Vector2, q: Vector2) -> bool:
	return (near(s, p, 0) and near(s, q, 1)) or (near(s, p, 1) and near(s, q, 0))

func guide(g, s, cue) -> int:
	if s.committed:
		cue.point = s.anchors[2]
		return cue.STEP
	if ready(s, g.player, g.double_position):
		cue.point = s.anchors[3]
		return cue.SWAP
	for i in 2:
		if near(s, g.double_position, i) and not near(s, g.player, i):
			cue.point = s.anchors[1 - i]
			return cue.STEP
	cue.point = s.anchors[0] if near(s, g.player, 1) else s.anchors[1]
	return cue.PLACE if g.player.distance_to(cue.point) <= g.swap_path.RANGE else cue.CLOSER

func caption(g, s) -> String:
	var en: bool = g.options84.english
	if not g.options84.hints: return "Ember triangle" if en else "불씨 삼각형"
	if s.committed: return "Walk past the ember" if en else "불씨 너머로 걸어가"
	if ready(s, g.player, g.double_position):
		if not g.touch.enabled: return "R  ·  Pin the thread" if en else "R  ·  실 고정"
		return "Swap to pin the thread" if en else "교대로 실 고정"
	if not g.touch.enabled and (near(s, g.player, 0) or near(s, g.player, 1)): return "Q  ·  Place at far end" if en else "Q  ·  반대쪽 끝"
	return "One at each pin" if en else "양쪽 끝에 한 명씩"

func pin(g, s, origin: Vector2):
	if s.committed or not ready(s, origin, g.player): return
	s.committed = true
	s.clock = g.clock_echo.DELAY
	s.progress = 1

func inside(s, p: Vector2) -> bool:
	var a: Vector2 = s.anchors[0]
	var b: Vector2 = s.anchors[1]

	if absf((p - a).cross(b - a)) < 200: return false
	return Geometry2D.point_is_inside_triangle(s.aim, a, b, p)

func tick(g, s, dt: float) -> bool:
	if not s.committed: return false
	s.clock = maxf(0, s.clock - dt)
	if not s.linked and s.clock <= 0:
		s.linked = true
		g.clock_echo.hit(g, s.anchors[3])
	var high: Vector2 = s.anchors[3].direction_to(s.anchors[2])
	s.charge = clampf((g.player - s.anchors[3]).dot(high) / s.anchors[3].distance_to(s.aim), 0, 0.94)
	if not s.linked or not inside(s, g.player): return false
	g.burst(s.aim, 74, GOT)
	return true

func draw(g, s):
	var d = g.draw_target
	var a: Vector2 = s.anchors[0]
	var b: Vector2 = s.anchors[1]
	var tip: Vector2 = s.anchors[2]
	var p: Vector2 = g.player
	var tint: = GOT if s.committed and inside(s, p) else THREAD
	if s.committed:
		if absf((b - a).cross(p - a)) > 200:
			d.draw_colored_polygon(PackedVector2Array([a, b, p]), Color(tint, 0.16))
		for pin_at: Vector2 in [a, b]:
			d.draw_line(pin_at, p, INK, 7)
			d.draw_line(pin_at, p, tint, 3)
			d.draw_dashed_line(pin_at, tip, Color(tint, 0.5), 2, 9)
		var dir: Vector2 = s.anchors[3].direction_to(tip)
		for i in 3:
			var v: = tip - dir * (i * 17 + fposmod( - s.elapsed * 38, 17))
			for sign_x in [-1, 1]:
				d.draw_line(v, v - dir * 10 + dir.orthogonal() * 11 * sign_x, INK, 8)
				d.draw_line(v, v - dir * 10 + dir.orthogonal() * 11 * sign_x, tint, 4)
	d.draw_line(a, b, INK, 9)
	if s.committed or ready(s, p, g.double_position): d.draw_line(a, b, tint, 4)
	else: d.draw_dashed_line(a, b, tint, 3, 10)
	for i in 2:
		var pos: Vector2 = s.anchors[i]
		var active: bool = s.committed or near(s, p, i) or near(s, g.double_position, i)
		var c: = GOT if active else THREAD
		g.seal_art.glow(g, pos, c, 50)
		d.draw_arc(pos, 31, 0, TAU, 6, INK, 8)
		d.draw_arc(pos, 31, 0, TAU, 6, c, 3)
		if s.committed or not active:
			d.draw_circle(pos, 12, INK)
			d.draw_circle(pos, 8, c)
			d.draw_rect(Rect2(pos - Vector2(3, 4), Vector2(5, 5)), Color.WHITE)
	g.seal_art.glow(g, s.aim, FIRE, 58)
	g.draw_spell_spirit(s.aim, 0, 53, 1, 1)
