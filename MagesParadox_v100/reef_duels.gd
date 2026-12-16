extends RefCounted

const INK: = Color("191432")
const ROSE: = Color("ff7793")
const GOLD: = Color("ffcd66")
const SKY: = Color("8ce5ff")
const MINT: = Color("83ffd1")
const WINDUP: = 0.85
const LASH: = 0.3
const HOLD: = 0.23
const TUG: = 2.2
const BLOCK: = 66.0
const HURT: = 40.0
const MIN_LINK: = 96.0
const BAND: = 0.23
const PEARL: = [
	"....lll....",
	"..llwwwll..",
	".lwwwwwwbl.",
	".lwwwwbbbl.",
	"lwwwwbbbbbl",
	"lwwbbbbbttl",
	"lbbbbbttttl",
	".lbbttttvl.",
	".ltttttvvl.",
	"..lvvvvvl..",
	"....lll...."]
const SUN_PEARL: = [
	"....aaa....",
	"..aawwwaa..",
	".agwwwwgga.",
	".gwwwggggg.",
	"agwwgggggga",
	"agwggggggaa",
	"agggggggaao",
	".aggggaaao.",
	".aagaaaaoo.",
	"..oaaaaoo..",
	"....ooo...."]
var origin: = Vector2.ZERO
var hit: = Vector2.INF

func frame(g, s, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var area: Rect2
	if g.island_region == 0:
		if not s.committed: return focus
		area = Rect2(s.aim, Vector2.ZERO).expand(s.aim.move_toward(origin, 205)).grow(74)
	elif g.island_region == 3:
		var q: Vector2 = g.swap_path.view_point(g)
		if g.player.distance_to(q) > g.swap_path.RANGE + 55: return focus
		area = Rect2(g.player, Vector2.ZERO).expand(q).grow(42).grow_side(SIDE_TOP, 46)
	else:
		if g.boss_counter_regions.is_empty(): return focus
		var wave: Dictionary = g.boss_counter_regions[0]
		area = Rect2(wave.pos, Vector2.ZERO).grow(wave.radius + 12)
	return g.seal_view.keep_visible(g, focus, anchor, zoom, area)



func entry(end: Vector2, p: Vector2, radius: float) -> float:
	var dir: = origin.direction_to(end)
	var depth: float = (p - origin).dot(dir)
	var width: float = (p - origin).cross(dir)
	if absf(width) > radius: return INF
	var reach: = sqrt(maxf(0, radius * radius - width * width))
	if depth + reach < 0 or depth - reach > origin.distance_to(end): return INF
	return maxf(0, depth - reach)

func blocks(end: Vector2, player: Vector2, clone: Vector2) -> bool:
	return player.distance_to(clone) >= 80 and entry(end, clone, BLOCK) < entry(end, player, HURT)



func intercept(g, s) -> Vector2:
	if not s.committed or s.clock <= 0: return Vector2.INF
	var dir: Vector2 = s.aim.direction_to(origin)
	var body: Rect2 = g.seal_view.silhouette(g, origin)
	for run: float in [132, 101, 167, 68, 33, 0, 205]:
		for side: float in [0, 42, -42]:
			var at: Vector2 = s.aim + dir * run + dir.orthogonal() * side
			if g.player.distance_to(at) > g.swap_path.RANGE or not g.on_floor(at, 16): continue
			if g.seal_view.gap(body, at - Vector2(0, 30)) < 39: continue
			if blocks(s.aim, g.player, at): return at
	return Vector2.INF

func frog(g, s, boss: Dictionary, dt: float) -> bool:
	if not s.committed:
		s.aim = g.player
		s.clock -= dt
		if s.clock > 0: return false
		g.seal_view.reserve(g, boss, g.seal_view.zone([s.aim], 218))
		origin = boss.p
		hit = Vector2.INF
		s.committed = true
		s.clock = WINDUP + LASH
		g.sfx("warning")
		return false
	s.clock -= dt
	if s.clock > 0: return false
	if not hit.is_finite():
		s.linked = g.double_active and blocks(s.aim, g.player, g.double_position)
		var at: Vector2 = g.double_position if s.linked else g.player
		var depth: = entry(s.aim, at, BLOCK if s.linked else HURT)
		hit = at if is_finite(depth) else s.aim
		if s.linked:
			g.double_recharge = 0
			g.burst(hit, 55, MINT)
			g.sfx("snap")
		else:
			if is_finite(depth): g.take_boss_hit(13)
			g.seal_pressure.miss(g)
	if s.clock > - HOLD: return false
	if s.linked:
		if s.clock > - TUG: return false
		s.linked = false
		g.seal_pressure.miss(g)
	s.committed = false
	s.aim = g.player
	s.clock = 1.1
	return false

const LOTUS: = [
	".......w.......",
	"...w..wlw..w...",
	"...lw.wlw.wl...",
	".w.lvlwrwlvl.w.",
	".llvrwgggwrvll.",
	"..llwgwgwgwll..",
	"m..vrrgggrrv..m",
	"bmm.rrrrrrr.mmb",
	".tbbmmmmmmmbbt.",
	"...ttttttttt..."]
const BELL: = [
	"......g......",
	".....gwg.....",
	"....ggagg....",
	"...gwwggga...",
	"..gwwggggga..",
	"..gwgggggaa..",
	"..ggggggaaa..",
	".gwwggggggaa.",
	"gwggggggggaaa",
	".ooooooooooo.",
	".....aga.....",
	"......a......"]



func contact(s, p: Vector2, q: Vector2, active: bool) -> Vector2:
	if hit.is_finite(): return hit
	if active and blocks(s.aim, p, q): return q
	return p if is_finite(entry(s.aim, p, HURT)) else s.aim

func frog_floor(g, s, boss: Vector2):
	var d = g.draw_target
	var from: Vector2 = origin if s.committed else boss
	var q: Vector2 = g.swap_path.seal_target(g)
	var predicted: bool = g.swap_path.aiming and q != g.double_position
	var guarded: bool = s.committed and (s.linked if hit.is_finite() else g.double_active and blocks(s.aim, g.player, q))
	var to: Vector2 = contact(s, g.player, q, g.double_active) if s.committed else s.aim
	var hue: Color = (SKY if predicted else MINT) if guarded else (ROSE if s.committed else GOLD)
	if not from.is_equal_approx(to):
		var dir: = from.direction_to(to)
		var a: = from + dir * minf(65, from.distance_to(to) * 0.35)
		var side: = dir.orthogonal()
		d.draw_line(a, to, Color(hue, 0.14), HURT * 2)
		for k: float in [-1, 1]:
			d.draw_dashed_line(a + side * HURT * k, to + side * HURT * k, Color(hue, 0.6), 3, 12)
		d.draw_line(a, to, INK, 7)
		d.draw_line(a, to, hue, 3)
		if s.committed and s.clock > LASH:
			g.seal_art.arrows(d, a, to, hue, fposmod(g.anim_time * 2.5, 1) if g.options84.skill_fx else 0.5)
	if guarded:
		g.seal_art.glow(g, to, hue, 64)
		d.draw_arc(to, 35, 0, TAU, 24, INK, 8)
		d.draw_arc(to, 35, 0, TAU, 24, hue, 4)
		if not hit.is_finite():
			var lift: = smoothstep(0.0, LASH, LASH - s.clock)
			g.seal_art.tile(d, "reef_lotus", LOTUS, to + Vector2(0, 19 - 43 * lift), 3.5 + 0.3 * lift)
	elif s.committed and s.clock > LASH and g.options84.hints:
		var socket: = intercept(g, s)
		if socket.is_finite():
			g.seal_art.tile(d, "reef_lotus", LOTUS, socket, 3.0, Color(1, 1, 1, 0.76))

func draw_frog(g, s):
	if not s.committed: return
	var d = g.draw_target
	var guarded: bool = s.linked if hit.is_finite() else g.double_active and blocks(s.aim, g.player, g.double_position)
	var to: = contact(s, g.player, g.double_position, g.double_active)
	if s.clock > LASH:
		var time: float = clampf((s.clock - LASH) / WINDUP, 0, 1)
		var hue: = MINT if guarded else ROSE
		for i in 4:
			var axis: = Vector2.from_angle(PI / 4 + i * PI / 2)
			var corner: Vector2 = to + axis * (HURT + time * 21)
			var pts: = PackedVector2Array([corner - axis.rotated( - PI / 4) * 17, corner, corner - axis.rotated(PI / 4) * 17])
			d.draw_polyline(pts, INK, 9)
			d.draw_polyline(pts, hue, 4)
		g.seal_art.progress(d, to + Vector2(0, 54), 1 - time, hue)
		return
	var mouth: = origin - Vector2(0, 65)
	var end: = to - Vector2(0, 24)
	var t: = clampf(1 - s.clock / LASH, 0, 1)
	var tip: = mouth.lerp(end, 1.0 - pow(1.0 - t, 2))
	var path: = PackedVector2Array()
	for j in 13:
		var f: = j / 12.0
		path.append(mouth.lerp(tip, f) - Vector2(0, (15 + 9 * sin(t * PI)) * sin(PI * f)))
	d.draw_polyline(path, INK, 22)
	d.draw_polyline(path, Color("ce446f"), 15)
	d.draw_polyline(path, ROSE, 9)
	if s.linked:
		g.seal_art.glow(g, tip, MINT, 76)
		g.seal_art.tile(d, "reef_lotus", LOTUS, tip, 3.8)
		g.seal_art.arrows(d, tip, mouth, MINT, fposmod(g.anim_time * 2, 1))
		g.seal_art.progress(d, tip + Vector2(0, 53), clampf(1 + s.clock / TUG, 0, 1), GOLD)
		g.seal_art.swap_signal(g, tip - Vector2(0, 66))
		return
	d.draw_circle(tip, 16, INK)
	d.draw_circle(tip, 12, ROSE)
	d.draw_rect(Rect2(tip - Vector2(7, 8), Vector2(9, 5)), Color.WHITE)

func rebound(g, a: Vector2, b: Vector2, t: float):
	var d = g.draw_target
	var tone: = MINT if g.island_region in [0, 2] else GOLD
	var at: = a.lerp(b, t) - Vector2(0, 62 * sin(PI * t))
	for i in 4:
		var u: = maxf(t - 0.06 * (i + 1), 0)
		var trail: = a.lerp(b, u) - Vector2(0, 62 * sin(PI * u))
		g.MoonUI.glint(g, trail, 8 - i * 1.6, tone)
	g.seal_art.glow(g, at, tone, 58)
	match g.island_region:
		0: g.seal_art.tile(d, "reef_lotus", LOTUS, at, 3.8)
		1: g.seal_art.tile(d, "reef_bell", BELL, at, 3.7)
		2: g.island_seal.loom.gem(g, at, true, 3.3)
		3: g.seal_art.tile(d, "reef_sun_ball", SUN_PEARL, at, 4.2)



func breaker(g, s, m: Dictionary):
	var d = g.draw_target
	var p: Vector2 = m.pos
	var outer: float = m.radius
	var inner: float = m.inner
	var second: bool = m.surge == 2
	var motion: bool = g.options84.skill_fx
	if m.active:
		var fade: float = clampf(m.duration / m.art_span, 0, 1)
		var hue: = MINT if m.get("linked_surge", false) else ROSE
		if motion:
			for i in 12:
				var dir: = Vector2.from_angle(TAU * i / 12)
				var pt: = p + dir * (outer + 32 * (1 - fade))
				g.MoonUI.glint(g, pt, 11 * fade, Color(hue, fade))
		return
	if second and not g.boss_counter_regions[0].active: return
	var t: = clampf(1.0 - m.warning / (s.ECHO_DELAY if second else s.SURGE_DELAY), 0, 1)
	var q: Vector2 = g.swap_path.seal_target(g)
	var paired: bool = g.double_active and s.catches_wave(g, m, g.player, q)
	var hue: = MINT if paired else ROSE.lerp(GOLD, t * 0.52)
	var radius: float = (outer + inner) * 0.5
	d.draw_arc(p, radius, 0, TAU, 64, Color("192e52", 0.52), outer - inner)
	d.draw_arc(p, radius, 0, TAU, 64, Color(hue, 0.09 + t * 0.12), outer - inner)
	for r: float in [outer, inner]:
		if r <= 0: continue
		d.draw_arc(p, r, 0, TAU, 64, INK, 6)
		d.draw_arc(p, r, 0, TAU, 64, Color(hue, 0.9), 2)
	var crest: = lerpf(outer - 10, inner + 13, t)
	var direction: float = -1 if second else 1
	var sectors: = 6 if second else 10
	var angle: float = direction * (t * 0.64 if motion else 0)
	for i in sectors:
		var arc: = PackedVector2Array()
		for j in 9:
			var u: = j / 8.0
			var ray: = Vector2.from_angle(angle + direction * TAU * (i + u * 0.94) / sectors)
			arc.append((p + ray * (crest - 9 * sin(PI * u) + 5 * sin(TAU * u))).round())
		d.draw_polyline(arc, Color("266781"), 11)
		d.draw_polyline(arc, Color("55c3df"), 6)
		d.draw_polyline(arc.slice(5), Color("c9faff"), 3)
		d.draw_rect(Rect2(arc[8] - Vector2(3, 3), Vector2(6, 6)), Color.WHITE)
	if second and s.progress == 0: return


	var ring: Dictionary = g.boss_counter_regions[0]
	var eye: Vector2 = ring.pos
	var rim: Vector2 = ring.berth
	var eye_lit: = false
	var rim_lit: = false
	for pos: Vector2 in [g.player, q]:
		if pos.distance_to(eye) < ring.inner: eye_lit = true
		elif g.mirror.inside(ring, pos):
			if not rim_lit: rim = pos
			rim_lit = true
	if second:

		d.draw_arc(eye, ring.radius, 0, TAU, 64, Color(MINT if paired else GOLD, 0.7), 3)
	if paired:
		g.seal_art.thread(g, g.player, q, SKY if g.swap_path.aiming else MINT)

	var a: = eye + Vector2(0, 32)
	var b: = rim + Vector2(0, 32)
	var color: = MINT if paired else GOLD
	d.draw_line(a, b, INK, 6)
	d.draw_line(a, b, Color(color, 0.68), 2)
	for i in 3:
		var u: = fposmod(t * 1.8 + i / 3.0, 1.0) if motion else float(i + 1) * 0.25
		var bead: = b.lerp(a, u) if second else a.lerp(b, u)
		g.compass.diamond(d, bead, 4, color)
	bell_socket(g, a, eye_lit, second, t)
	bell_socket(g, b, rim_lit, not second, t)

func bell_socket(g, p: Vector2, lit: bool, ringing: bool, t: float):
	var d = g.draw_target
	var hue: = MINT if lit else GOLD
	var r: = 23.0 if lit else 26.0
	d.draw_circle(p, r + 3, INK)
	d.draw_arc(p, r, 0, TAU, 28, hue, 3)
	if ringing:
		d.draw_arc(p, r + 7, - PI / 2, TAU * t - PI / 2, 36, INK, 6)
		d.draw_arc(p, r + 7, - PI / 2, TAU * t - PI / 2, 36, hue, 3)
	var sway: = sin(PI * 8 * t) * 4 if g.options84.skill_fx and ringing else 0.0
	g.seal_art.tile(d, "reef_bell", BELL, p + Vector2(sway, 0), 2.8, Color.WHITE if lit else Color("f3c59e"))



func bell_cue(g, s):
	if not g.options84.hints or not g.double_active: return
	var wave: Dictionary = s.current_wave(g)
	if wave.is_empty() or s.surge_paired(g, wave): return
	var target: Vector2 = s.wave_target(g, wave)
	if not target.is_finite() or g.double_recharge > 0: return
	var d = g.draw_target
	var lift: = 4 * sin(g.anim_time * 5) if g.options84.skill_fx else 0.0
	var p: = target + Vector2(0, -48 + lift)
	var tint: = MINT if g.seal_prompt.release_ready(g) else GOLD
	var tip: = PackedVector2Array([p + Vector2(-9, 23), p + Vector2(0, 32), p + Vector2(9, 23)])
	d.draw_polyline(tip, INK, 9)
	d.draw_polyline(tip, tint, 4)
	g.seal_art.glow(g, target, tint, 39)
	d.draw_circle(p, 22, INK)
	d.draw_arc(p, 20, 0, TAU, 24, tint, 3)
	if g.touch.enabled:
		g.echo_art.draw(d, Rect2(p - Vector2(20, 18), Vector2(40, 36)))
	else:
		g.text_center_fit(p + Vector2(0, 8), "Q", 36, 24, tint)

const RETURN_DELAY: = 0.68
const FLIGHT: = 0.32
var reverse: = false
var sent_from: = Vector2.ZERO
var sent_to: = Vector2.ZERO

func begin_rally():
	reverse = false
	sent_from = Vector2.ZERO
	sent_to = Vector2.ZERO


func spread(g) -> Vector2:
	var p: Vector2 = g.player
	var axis: = p.direction_to(g.double_position)
	if axis.is_zero_approx(): axis = p.direction_to(Vector2(640, 390))
	if axis.is_zero_approx(): axis = Vector2.LEFT
	var boss: Dictionary = g.mirror.boss(g)
	var body: Rect2 = g.seal_view.silhouette(g, boss.p) if not boss.is_empty() else Rect2()
	for span: float in [224, 166, 112]:
		for i in 16:
			var ray: = axis.rotated(ceilf(i * 0.5) * (1 if i % 2 else -1) * TAU / 16)
			var q: = p + ray * span
			if g.seal_view.gap(body, q) < 48 or g.seal_view.gap(body, q - Vector2(0, 35)) < 48: continue
			if not g.on_floor(q, 20) or not clear_rail(g, p, q): continue
			return q
	return Vector2.INF


func clear_rail(g, p: Vector2, q: Vector2) -> bool:
	var steps: = ceili(p.distance_to(q) / 16)
	for j in range(1, steps):
		if not g.on_floor(p.lerp(q, float(j) / steps), 18): return false
	return true



func period(g, s) -> float:
	return 1.85 - 0.14 * s.progress - 0.12 * (g.boss_phase - 1) - 0.08 * int(g.tower_floor() > 180)

func fraction(g, s) -> float:
	var t: float = s.elapsed / period(g, s)
	return absf(1.0 - t) if reverse else 1.0 - absf(1.0 - t)

func ready(g, s) -> bool:
	return g.double_active and g.player.distance_to(g.double_position) >= MIN_LINK and absf(fraction(g, s) - 0.5) <= BAND and s.charge <= 0

func pearl(g, s, dt: float):
	if s.charge > 0:
		s.charge = maxf(0, s.charge - dt)
		if s.charge > 0: return
		var boss: Dictionary = g.mirror.boss(g)
		if not boss.is_empty(): boss.flash = 0.15
		if g.options84.skill_fx: g.burst(sent_to, 42, GOLD)
	if not g.double_active or g.player.distance_to(g.double_position) < MIN_LINK: return
	var was: = ready(g, s)
	s.elapsed += dt
	if s.elapsed >= period(g, s) * 2:
		g.seal_pressure.miss(g)
		s.elapsed = 0
	elif not was and ready(g, s):
		g.sfx("snap")

func return_pearl(g, s, prev: Vector2):
	if not ready(g, s):

		reverse = not reverse
		return
	sent_from = prev.lerp(g.player, fraction(g, s))
	reverse = false
	s.progress += 1
	s.elapsed = 0
	s.charge = FLIGHT
	var boss: Dictionary = g.mirror.boss(g)
	sent_to = boss.p - Vector2(0, 72) if not boss.is_empty() else g.player
	if g.options84.skill_fx: g.burst(sent_from, 52, GOLD)
	if s.progress >= 2: g.complete_clone_seal(sent_from)
	else: g.sfx("chain")



func draw_pearl(g, s):
	var p: Vector2 = g.player
	var q: Vector2 = g.swap_path.seal_target(g)
	var d = g.draw_target
	var preview: bool = g.swap_path.aiming and g.options84.hints
	var real: Vector2 = g.double_position
	if s.charge > 0 and g.options84.skill_fx:
		rebound(g, sent_from, sent_to, 1 - s.charge / FLIGHT)
	if p.distance_to(q) < MIN_LINK:
		if g.options84.hints:
			var mid: = p.lerp(q, 0.5)
			var reach: float = 70 + 6 * sin(g.anim_time * 6) if g.options84.skill_fx else 70
			for dir in [Vector2.LEFT, Vector2.RIGHT]:
				g.sovereign.trial.arrow(d, mid + dir * reach, dir, GOLD)
		return
	var accessible: bool = g.double_recharge <= 0 and s.charge <= 0 and g.phase_guard <= 0
	var bright: bool = not preview and accessible and ready(g, s)
	var tone: = GOLD if bright else SKY
	var a: = p.lerp(q, 0.5 - BAND)
	var b: = p.lerp(q, 0.5 + BAND)
	var axis: = p.direction_to(q)
	var side: = axis.orthogonal()
	var danger: bool = preview and g.swap_path.danger
	var line: Color = g.swap_path.DANGER if danger else (MINT if preview else SKY)
	d.draw_line(p, q, INK, 10)
	d.draw_line(p, q, line, 4)
	d.draw_line(a, b, Color(GOLD, 0.31 if bright else 0.13), 37)
	for sign_y: float in [-1, 1]:
		d.draw_line(a + side * 16 * sign_y, b + side * 16 * sign_y, Color(GOLD, 0.8 if accessible else 0.4), 2)
		var end: = a if sign_y < 0 else b
		for height: float in [-1, 1]:
			var tip: = end + side * 16 * height
			var fork: = PackedVector2Array([tip + axis * 8 * sign_y, tip, tip - side * 9 * height])
			d.draw_polyline(fork, INK, 9)
			d.draw_polyline(fork, GOLD, 4)
	if s.charge > 0: return
	if preview and q.distance_to(real) > 4:

		if real.distance_to(p) >= MIN_LINK:
			g.seal_art.tile(d, "reef_ball", PEARL, p.lerp(real, fraction(g, s)), 3.0)
		g.seal_art.tile(d, "reef_ball", PEARL, p.lerp(q, fraction(g, s)), 2.9, Color(1, 1, 1, 0.52))
		return
	var point: = p.lerp(q, fraction(g, s))
	if g.options84.skill_fx:
		var forward: bool = (s.elapsed < period(g, s)) != reverse
		var tail: = axis * (-1 if forward else 1)
		for i in range(1, 5):
			var trail: = point + tail * (14 + 8 * i)
			if (trail - p).dot(trail - q) > 0: continue
			var r: = 6 - i
			d.draw_rect(Rect2(trail - Vector2.ONE * r, Vector2.ONE * 2 * r), Color(tone, 1 - 0.18 * i))
	g.seal_art.glow(g, point, tone, 66 if bright else 35)
	if bright:
		g.seal_art.tile(d, "reef_sun_ball", SUN_PEARL, point, 4.3)
		g.MoonUI.glint(g, point + Vector2(13, -13), 9, Color.WHITE)
		if g.options84.hints and not g.swap_path.danger:
			var badge: = point + (side if side.y < 0 else - side) * 52
			var forward: bool = (s.elapsed < period(g, s)) != reverse
			var left: float = 0.5 + (0.5 - fraction(g, s)) * (1 if forward else -1) / (2 * BAND)
			d.draw_circle(badge, 22, INK)
			d.draw_arc(badge, 20, - PI / 2, TAU * left - PI / 2, 24, GOLD, 4)
			g.seal_art.exchange(d, badge, GOLD)
	else:
		g.seal_art.tile(d, "reef_ball", PEARL, point, 3.1)
