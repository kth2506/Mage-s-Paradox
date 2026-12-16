extends RefCounted



const TAUT: = 238.0
var center: = Vector2.ZERO
var wing: = Vector2.ZERO
var phase: = 0.0

func begin(g, s):
	var origin: Vector2 = s.anchors[0]
	center = s.anchors[1]
	wing = Vector2.ZERO
	phase = 0


	var props: = [g.gimmick_position83(), g.ULT_SHRINE_POSITION]
	for i in g.services.size():
		if not g.services[i].is_empty(): props.append(g.SERVICE_POINTS[i])
	for width: float in ([66, 48, 0] if g.boss_phase > 1 else [0]):
		var best: = - INF
		for j in 16:
			var dir: = Vector2.from_angle(TAU * j / 16)
			var end: = origin + dir * 206
			if not g.on_floor(end, 22): continue
			var pivot: = origin + dir * 108
			var side: = dir.orthogonal() * width
			var clear: bool = g.on_floor(pivot, 22)
			if width > 0:
				for t: float in [-1, -0.5, 0.5, 1]:
					if not g.on_floor(pivot + side * t, 22): clear = false
			if not clear: continue
			var clearance: = 95.0
			for prop: Vector2 in props:
				var at: = prop - Vector2(0, 42)
				var foot: = Geometry2D.get_closest_point_to_segment(at, pivot - side, pivot + side) if width > 0 else pivot
				clearance = minf(clearance, at.distance_to(foot))
			if clearance <= best: continue
			best = clearance
			center = pivot
			wing = side
			if best >= 95: break
		if best >= 0:
			s.anchors[1] = center + wing
			return

func needs_pull(g, s) -> bool:
	return g.boss_phase > 1 and s.linked and g.player.distance_to(g.double_position) < TAUT

func tick(g, s, dt: float) -> bool:
	s.linked = g.double_active and s.threads(g.player, g.double_position)
	if not s.linked and not wing.is_zero_approx():
		phase += dt * (2.45 if g.tower_floor() > 180 else 2.1)
		s.anchors[1] = center + wing * cos(phase)
		s.linked = g.double_active and s.threads(g.player, g.double_position)
	if s.linked and not wing.is_zero_approx():


		var along: Vector2 = g.player.direction_to(g.double_position)
		var denom: = wing.cross(along)
		if absf(denom) > 0.01:
			var t: float = clampf((g.player - center).cross(along) / denom, -1, 1)
			var follow: Vector2 = s.anchors[1].move_toward(center + wing * t, 240 * dt)
			if Geometry2D.get_closest_point_to_segment(follow, g.player, g.double_position).distance_to(follow) <= s.STAR_REACH:
				s.anchors[1] = follow
				phase = acos(clampf((follow - center).dot(wing) / wing.length_squared(), -1, 1)) * (1 if sin(phase) >= 0 else -1)
	var tight: bool = s.linked and not needs_pull(g, s)
	if tight and s.charge == 0: g.sfx("snap")
	s.charge = s.charge + dt if tight else maxf(0, s.charge - dt * 0.6)
	return s.charge >= s.STAR_HOLD



func far_end(g, s) -> Vector2:
	var p: Vector2 = g.player
	var axis: = p.direction_to(center)
	if axis.is_zero_approx(): axis = s.anchors[0].direction_to(center)
	var distance: = p.distance_to(center)
	if distance > g.swap_path.RANGE: return Vector2.INF
	var boss: Dictionary = g.mirror.boss(g)
	var body: Rect2 = g.seal_view.silhouette(g, boss.p) if not boss.is_empty() else Rect2()
	for reach: float in [86, 68, 42, 0]:
		var span: = clampf(distance + reach, 100, g.swap_path.RANGE)
		for side: float in [0, 0.16, -0.16, 0.32, -0.32, 0.56, -0.56, 1, -1, PI]:
			var q: = p + axis.rotated(side) * span
			if Geometry2D.get_closest_point_to_segment(center, p, q).distance_to(center) > s.STAR_REACH: continue
			if g.seal_view.gap(body, q - Vector2(0, 30)) < 36 or not g.on_floor(q, 16): continue
			return q
	return Vector2.INF

func frame(g, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var area: = Rect2(center - wing, Vector2.ZERO).expand(center + wing).grow(61)
	var partner: Vector2 = g.swap_path.view_point(g)
	if partner.distance_to(center) < 205: area = area.expand(partner - Vector2(0, 65)).expand(partner)
	return g.seal_view.keep_visible(g, focus, anchor, zoom, area)

const STAR: = [
	".......a.......",
	"......awg......",
	"......gwg......",
	".....gwwgg.....",
	"....agwwwga....",
	".ggggwwwwggggg.",
	"agwwwwwwwwwwgga",
	".agggdgggdggga.",
	"..aggdgggdgga..",
	"...arrrgrrra...",
	"...aggggggga...",
	"...agggagaga...",
	"..agaa...aaga..",
	"..aa.......aa.."]
const KNOT: = [
	".......t.......",
	"......twt......",
	"......mwm......",
	".....mwwmm.....",
	"....tmwwwmt....",
	".mmmmwwwwmmmmm.",
	"tmwwwwwwwwwwmmt",
	".tmmmdmmmdmmmt.",
	"..tmdmdmdmdmt..",
	"...trrrmrrrt...",
	"...tmmmmmmmt...",
	"...tmmmtmtmt...",
	"..tmtt...ttmt..",
	"..tt.......tt.."]

func gem(g, at: Vector2, caught: bool, scale: float):
	g.seal_art.tile(g.draw_target, "loom_mint" if caught else "loom_gold", KNOT if caught else STAR, at, scale)

func draw(g, s):
	var d = g.draw_target
	var star: Vector2 = s.anchors[1]
	var q: Vector2 = g.swap_path.seal_target(g)
	var p: Vector2 = g.player
	var preview: bool = g.swap_path.aiming and g.options84.hints
	var aligned: bool = g.double_active and s.threads(p, q)
	var mint: Color = g.seal_art.MINT
	var idle: Color = g.seal_art.GOLD
	var tint: Color = mint if aligned else idle
	var live: bool = s.linked and not preview
	if not wing.is_zero_approx():

		var a: = center - wing
		var b: = center + wing
		d.draw_line(a, b, g.seal_art.INK, 6)
		d.draw_dashed_line(a, b, Color("cea4ff"), 2, 7)
		for pt: Vector2 in [a, b]:
			g.MoonUI.glint(g, pt, 11, Color("dbbcff"))
	if g.double_active:
		var line: Color = mint if aligned else g.seal_art.SKY
		if preview and g.swap_path.danger: line = g.swap_path.DANGER
		g.seal_art.thread(g, p, q, line)
		if aligned:
			for end: Vector2 in [p, q]:
				var pull: bool = g.boss_phase > 1 and p.distance_to(q) < TAUT
				var dir: = star.direction_to(end)
				var span: = star.distance_to(end)
				if span < 47: continue
				var tip: = star + dir * minf(34, span - 10)
				if pull:
					var shift: float = 12 * fposmod(g.anim_time * 2.5, 1) if g.options84.skill_fx else 5
					tip = end + dir * (29 + shift)
				var side: = dir.orthogonal() * 8
				var back: = tip + dir * (-10 if pull else 9)
				var points: = PackedVector2Array([back + side, tip, back - side])
				d.draw_polyline(points, g.seal_art.INK, 9)
				d.draw_polyline(points, line, 4)
	g.seal_art.glow(g, star, tint, 64 if live else 46)
	var size: = 3.2 + 0.35 * sin(PI * s.charge / s.STAR_HOLD) if g.options84.skill_fx else 3.2
	gem(g, star, aligned, size)
	if live and needs_pull(g, s) and g.options84.hints and g.seal_prompt.highlight_swap(g):
		var badge: = star - Vector2(0, 47)
		d.draw_circle(badge, 19, g.seal_art.INK)
		g.seal_art.exchange(d, badge, mint)

	if s.charge > 0:
		var span: float = PI * clampf(s.charge / s.STAR_HOLD, 0, 1)
		d.draw_arc(star, 34, 0, TAU, 36, g.seal_art.INK, 8)
		d.draw_arc(star, 34, PI / 2 - span, PI / 2 + span, 36, mint, 4)
	elif g.options84.hints and not aligned:
		var pulse: float = 3 * sin(s.elapsed * 5) if g.options84.skill_fx else 0
		for i in 4:
			var axis: = Vector2.from_angle(PI / 4 + PI * 0.5 * i)
			g.MoonUI.glint(g, star + axis * (34 + pulse), 6, Color("ffe8af"))
