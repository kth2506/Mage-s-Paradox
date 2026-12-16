extends RefCounted


const INK: = Color("19152f")
const GOLD: = Color("ffcf70")
const MINT: = Color("83ffca")
const SKY: = Color("99eaff")
const PULL: = 182.0
const TEAR_TIME: = 0.34
const SWING: = 0.23
const GATE_HALF: = 160.0
const GATE_MARGIN: = 12.0

const BITE: = 120.0
const PREP: = 0.32
const CHEESE: = [
	".......wwgg..",
	".....wwggggg.",
	"...wwgggaogg.",
	".wwggagggggwg",
	"wgggggggwwwga",
	"gggwwwwwggaaa",
	"wwwaaggggaaog",
	"gggaogggagggg",
	"gggggaaaggg..",
	"gaaggaag.....",
	"aggaag.......",
	"aga.........."]
const JAW: = [
	"..wl....wl.....wl....wl..",
	".wllv..wllv...wllv..wllv.",
	"wlvvp.wlvvp..wlvvp..wlvvp",
	"lllllllllllllllllllllllll",
	"vppvvpvvppvvvvvppvvpvvppv",
	".ppppppppppppppppppppppp."]
const RUNE: = [
	"....w....",
	"...wmg...",
	"..wmbtg..",
	".wmbbtpg.",
	"wmbwwbtpg",
	".gbwbptg.",
	"..gbptg..",
	"...gtg...",
	"....g...."]

var upper_jaw: = JAW.duplicate()
var broken_at: = - INF
var missed_at: = - INF
var origin: = Vector2.INF

func _init():
	upper_jaw.reverse()

func reset():
	broken_at = - INF
	missed_at = - INF
	origin = Vector2.INF

func caught(g, c) -> bool:
	return c.lit(g, c.anchor, true) and g.player.distance_to(c.anchor) > BITE

func swap_baits(g, c) -> bool:
	return g.double_active and c.lit(g, c.anchor, false) and g.double_position.distance_to(c.anchor) > BITE

func flight(c) -> float:
	return clampf((c.timer - PREP) / (c.LEAP_TIME - PREP), 0, 1)


func pose(g, c, body: Rect2) -> Rect2:
	if c.key == 1:
		var pull: = clampf(c.timer / TEAR_TIME, 0, 1)
		var stretch: = axis(c) * pull * 16
		body.position -= stretch * 0.5
		body.size += stretch
		return body
	var t: = flight(c)
	var squat: = smoothstep(0.03, PREP, c.timer) * (1 - smoothstep(0, 0.24, t))
	var bounce: = clampf((g.anim_time - missed_at) / 0.26, 0, 1)
	var lift: = sin(PI * t)
	var size: = Vector2(26, -36) * squat + Vector2(-12, 12) * lift
	body.position -= size * Vector2(0.5, 1)
	body.size += size
	body.position.y -= 83 * lift
	if bounce < 1:
		body.position += (c.anchor - c.leap_start) * (1 - smoothstep(0, 1, bounce))
		body.position.y -= 39 * sin(bounce * PI)
	return body


func frame(g, c, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var high: float = minf(c.leap_start.y, c.anchor.y)
	var crest: float = (c.leap_start.y + c.anchor.y) * 0.5 - 83
	var top: = minf(high, crest) - 211
	var target: = minf(focus.y, top + (anchor.y - 138) / zoom)
	var weight: = 1 - smoothstep(280, 455, g.player.distance_to(c.anchor))
	focus.y = lerpf(focus.y, maxf(target, g.player.y - (548 - anchor.y) / zoom), weight)
	return focus

func bait_color(g, c) -> Color:
	if caught(g, c): return MINT
	if c.timer > 0 and g.player.distance_to(c.anchor) <= BITE: return Color("ff8766")
	return GOLD

func throw_cheese(g, a: Vector2, b: Vector2, t: float):
	var tip: = a.lerp(b, t) + Vector2.UP * 74 * sin(t * PI)
	g.seal_art.glow(g, tip, GOLD, 40)
	for i in range(1, 4):
		var u: = maxf(0, t - i * 0.065)
		var crumb: = a.lerp(b, u) + Vector2.UP * 74 * sin(u * PI)
		g.twin.star(g.draw_target, crumb, 7 - i, GOLD)
	g.seal_art.tile(g.draw_target, "bait", CHEESE, tip, 3.2)

func trap(g, c):
	var d = g.draw_target
	var p: Vector2 = c.anchor
	var color: = bait_color(g, c)
	var edge: = PackedVector2Array([p + Vector2(-66, -22), p + Vector2(-50, -38), p + Vector2(50, -38), p + Vector2(66, -22),
		p + Vector2(66, 22), p + Vector2(50, 38), p + Vector2(-50, 38), p + Vector2(-66, 22), p + Vector2(-66, -22)])
	g.seal_art.glow(g, p, color, 90)
	d.draw_colored_polygon(edge, Color("422535"))
	d.draw_polyline(edge, INK, 11)
	d.draw_polyline(edge, color, 4)
	for i in range(-2, 3):
		var q: = p + Vector2(i * 24, 0)
		d.draw_rect(Rect2(q - Vector2(11, 29), Vector2(22, 58)), Color("89513d"))
		d.draw_line(q + Vector2(-8, -27), q + Vector2(-8, 26), Color("b87b52"), 3)
	for side: float in [-1, 1]:
		var pin: = p + Vector2(side * 61, 0)
		d.draw_rect(Rect2(pin - Vector2(10, 14), Vector2(20, 28)), INK)
		d.draw_rect(Rect2(pin - Vector2(7, 10), Vector2(14, 20)), color)
		g.MoonUI.glint(g, pin, 5, Color.WHITE)
	var reach: float = 43 - 19 * smoothstep(0.74, 1, flight(c))
	g.seal_art.tile(d, "trap_teeth", JAW, p + Vector2.DOWN * reach, 4)
	g.seal_art.tile(d, "trap_top", upper_jaw, p + Vector2.UP * reach, 4, Color("b7a6d9"))

func bait(g, c, e):
	var d = g.draw_target
	var p: Vector2 = c.anchor
	var color: = bait_color(g, c)
	var motion: bool = g.options84.skill_fx
	var age: float = g.anim_time - broken_at
	var socket: = p + Vector2(0, 25)
	if motion and age < 0.31:
		throw_cheese(g, origin, socket, age / 0.31)
	else:
		var bob: = 3 * sin(g.anim_time * 4) if motion and c.timer <= 0 else 0.0
		g.seal_art.tile(d, "bait", CHEESE, socket + Vector2.UP * bob, 2.9)


	var nose: Vector2 = e.p - Vector2(0, 42)
	var dir: = nose.direction_to(p)
	if flight(c) < 0.12 and nose.distance_to(p) > 175:
		var end: = p - dir * 84
		var start: = nose + dir * 85
		for i in 5:
			var u: = fposmod(i * 0.2 + (g.anim_time * 0.75 if motion else 0.0), 1)
			var q: = start.lerp(end, u)
			if g.near_mages(q, 52): continue
			g.twin.star(d, q, 4 + 2 * sin(PI * u), GOLD)
	if g.options84.hints and swap_baits(g, c):
		g.seal_art.swap_signal(g, p + Vector2(57, 0))
	if c.timer <= 0: return
	var ratio: float = c.timer / c.LEAP_TIME
	var outside: bool = g.player.distance_to(p) > BITE
	for i in 4:
		var v: = Vector2.from_angle(PI / 4 + i * PI / 2)
		var tip: = p + v * BITE
		var edge: = v.orthogonal() * 14
		var band: = PackedVector2Array([tip + edge + v * 12, tip, tip - edge + v * 12])
		d.draw_polyline(band, INK, 10)
		d.draw_polyline(band, color, 4)
	if not outside:
		var escape: = p.direction_to(g.player)
		if escape.is_zero_approx(): escape = p.direction_to(g.double_position)
		if escape.is_zero_approx(): escape = Vector2.RIGHT
		c.trial.arrow(d, p + escape * 97, escape, color)
	elif caught(g, c): g.seal_art.check(d, p + Vector2(56, 0), MINT)
	g.seal_art.progress(d, p + Vector2(0, 66), 1 - ratio, color)


func axis(c) -> Vector2:
	return Vector2.RIGHT if c.count == 0 else Vector2.DOWN

func tension(c, a: Vector2, b: Vector2) -> float:
	var gap: = b - a
	var along: = absf(gap.dot(axis(c)))

	return minf(1.0, minf(along / PULL, along / maxf(1, gap.length() * 0.76)))

func gate_active(g) -> bool:
	return g.seal_locked and g.crown == g.sovereign and g.sovereign.key == 4 and not g.sovereign.swap_seen



func swing_delay(g, delay: float) -> float:
	return maxf(0, delay - g.phase_guard)

func gate_span(a: Vector2, b: Vector2) -> Array[Vector2]:
	var wing: = a.direction_to(b).orthogonal() * GATE_HALF
	var start: = a.lerp(b, 0.5 - SWING)
	var end: = a.lerp(b, 0.5 + SWING)
	return [start - wing, start + wing, end - wing, end + wing]

func clear_span(g, a: Vector2, b: Vector2) -> bool:
	if not g.on_floor(b, 105) or not g.on_floor(a, 18): return false
	var ends: = gate_span(a, b)

	for i in 3:
		var left: = ends[0].lerp(ends[2], i * 0.5)
		var right: = ends[1].lerp(ends[3], i * 0.5)
		for j in 9:
			if not g.on_floor(left.lerp(right, j / 8.0), 20): return false
	return true



func fit_gate(g, c):
	if clear_span(g, c.anchor, c.target): return
	var start: Vector2 = c.anchor
	var preferred: = start.direction_to(c.target)
	for inset: float in [0, 76, 150, 215]:
		var reach: = minf(g.swap_path.RANGE - 4, 228 + inset)
		for j in 24:
			var dir: = preferred.rotated(ceilf(j * 0.5) * (1 if j % 2 else -1) * TAU / 24)
			var a: = start + dir * inset
			var b: = start + dir * reach
			if not clear_span(g, a, b): continue
			c.anchor = a
			c.target = b
			return

func frame_gate(g, c, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var area: Rect2
	if c.swap_seen:
		area = Rect2(c.escape_site, Vector2.ZERO).grow(c.ESCAPE_RADIUS + 34)
	else:
		area = g.seal_view.zone(gate_span(c.anchor, c.target), 20).expand(c.anchor).expand(c.target)
	return g.seal_view.keep_visible(g, focus, anchor, zoom, area)

func gate(c, delay: = 0.0) -> Vector2:
	var swing: float = SWING * sin((c.pulse + delay) * (1.6 if c.turn > 0 else 2.0)) * c.turn
	return c.anchor.lerp(c.target, 0.5 + swing)

func gate_ends(c) -> Array[Vector2]:
	var center: = gate(c)
	var wing: Vector2 = c.anchor.direction_to(c.target).orthogonal() * GATE_HALF
	return [center - wing, center + wing]

func crossing(c, a: Vector2, b: Vector2, delay: = 0.0) -> Vector2:
	var center: = gate(c, delay)
	var normal: Vector2 = c.anchor.direction_to(c.target)
	var x: float = (a - center).dot(normal)
	var y: float = (b - center).dot(normal)
	if x * y >= 0 or minf(absf(x), absf(y)) < GATE_MARGIN or absf(x - y) < 86: return Vector2.INF
	var hit: = a.lerp(b, x / (x - y))
	return hit if hit.distance_squared_to(center) <= GATE_HALF * GATE_HALF else Vector2.INF

func crosses(c, a: Vector2, b: Vector2, delay: = 0.0) -> bool:
	return crossing(c, a, b, delay).is_finite()


func far_side(g, c) -> Vector2:
	var side: Vector2 = c.anchor.direction_to(c.target)
	var dest: Vector2 = c.target if (g.player - gate(c)).dot(side) < 0 else c.anchor
	if g.player.distance_to(dest) > g.swap_path.RANGE or not crosses(c, g.player, dest, swing_delay(g, g.mirror.placement_delay(g))): return Vector2.INF
	return dest

func thread(d, a: Vector2, b: Vector2, tint: Color):
	if a.is_equal_approx(b): return
	d.draw_line(a, b, INK, 8)
	d.draw_line(a, b, tint, 3)



func assist(g, c, p: Vector2) -> Vector2:
	var dir: = axis(c)
	var delta: Vector2 = p - g.player
	var along: = delta.dot(dir)
	if absf(along) < PULL - 18 or absf(along) >= PULL: return p
	var snapped: = p + dir * (signf(along) * (PULL + 1) - along)
	if tension(c, g.player, snapped) < 1 or not g.on_floor(snapped, 14): return p
	return snapped



func center(g, clone: Vector2) -> Vector2:
	var p: Vector2 = g.player
	if not g.double_active: return p + Vector2.UP * 106
	var delta: = clone - p
	var mid: = p + delta.limit_length(440) * 0.5


	var narrow: = 1 - smoothstep(86, 182, absf(delta.x))
	var vertical: = smoothstep(4, 84, absf(delta.y))
	mid.x += narrow * vertical * (97 + absf(delta.x) * 0.5)
	mid.y -= narrow * (1 - vertical) * (125 + absf(delta.y) * 0.5)
	var screen: Vector2 = g.cues.screen(g, mid)
	return mid + (screen.clamp(Vector2(80, 183), Vector2(1200, 539)) - screen) / g.dungeon_view.scale

func leaf(d, at: Vector2, out: Vector2, color: Color):
	var side: = out.orthogonal()
	var half: = PackedVector2Array()
	for pair in [Vector2(0, -28), Vector2(17, -28), Vector2(24, -21), Vector2(24, 21), Vector2(17, 28), Vector2(0, 28), Vector2(4, 9), Vector2(-3, 0), Vector2(5, -12), Vector2(0, -28)]:
		half.append((at + out * pair.x + side * pair.y).round())
	d.draw_colored_polygon(half.slice(0, -1), Color("53427b"))
	d.draw_polyline(half, INK, 10)
	d.draw_polyline(half, color, 3)
	d.draw_line(at + out * 16 - side * 18, at + out * 16 + side * 18, SKY, 3)
	for sign_y: float in [-1, 1]:
		var end: = at + out * 16 + side * 17 * sign_y
		d.draw_rect(Rect2(end - Vector2(4, 4), Vector2(8, 8)), color)

func tablet(g, c):
	var d = g.draw_target
	var p: Vector2 = g.player
	var clone: Vector2 = g.swap_path.seal_target(g)
	var dir: = axis(c)
	var strength: = tension(c, p, clone) if g.double_active else 0.0
	var color: Color = g.swap_path.seal_color(strength >= 1, GOLD)
	var mid: = center(g, clone)
	var ratio: = clampf(c.timer / TEAR_TIME, 0, 1)
	var gap: = 3.0 + strength * 9 + ratio * 16
	var age: float = g.anim_time - broken_at
	var motion: bool = g.options84.skill_fx
	if motion and age < 0.28:
		var t: = age / 0.28
		for side: float in [-1, 1]:
			var edge: = origin + Vector2(side * (38 + 72 * t), 32 * t * t - 30 * sin(PI * t))
			g.twin.star(d, edge, 14 * (1 - t), MINT)
			d.draw_line(edge, edge - Vector2.RIGHT * side * (27 - 24 * t), SKY, 3)
	var nudge: = 4 * sin(g.anim_time * 6) if motion else 0.0
	var centerline: = p.lerp(clone, 0.5)
	if g.double_active and mid.distance_to(centerline) > 20 and centerline.distance_to(p) < 213 and p.distance_to(clone) > 138:
		d.draw_dashed_line(mid, centerline, Color(SKY, 0.62), 2, 7)
	for sign_x: float in [-1, 1]:
		var away: = dir * sign_x
		var pt: = mid + away * gap
		leaf(d, pt, away, color)
		if strength < 1:
			for i in 2: c.trial.arrow(d, mid + away * (gap + 39 + i * 14 + nudge), away, color)
		else:
			var end: = mid + away * (gap + 33)
			g.MoonUI.glint(g, end, 7 + ratio * 7, color)
	g.seal_art.glow(g, mid, color, 31 + ratio * 20)
	g.seal_art.tile(d, "tablet_rune", RUNE, mid, 2.4 + ratio * 1.3)
	if ratio > 0: g.seal_art.progress(d, mid + Vector2(0, 44 if c.count == 0 else 66), ratio, color)

func return_rune(g, p: Vector2, dest: Vector2, t: float):
	for side: float in [-1, 1]:
		var arc: = Vector2(side * 74, -28)
		var start: = p + Vector2(0, side * 41)
		var points: = PackedVector2Array()
		for j in 6:
			var u: = clampf(t - (5 - j) * 0.063, 0, 1)
			points.append(start.lerp(dest, u) + arc * sin(PI * u))
		g.draw_target.draw_polyline(points, INK, 9)
		g.draw_target.draw_polyline(points, SKY, 5)
		g.draw_target.draw_polyline(points, Color.WHITE, 2)
		g.seal_art.tile(g.draw_target, "tablet_rune", RUNE, points[-1], 3.4)

const LOCK: = [
	"....lll....",
	"...wv.vl...",
	"..wv...lp..",
	"..lp...vp..",
	".wwgggggga.",
	"wggggagggga",
	"ggggdddggga",
	"gaagdddgaao",
	".ogaadagoo.",
	"..ogagago..",
	"...oogoo..."]
const KEY: = [
	"..........ggg..",
	".........gwwwg.",
	"........gwbptgg",
	".........ggmbga",
	"........gggaaa.",
	".......wgaggg..",
	"......wga......",
	".....wga.......",
	"....wgagg......",
	"...wga.aa......",
	"..wgag.........",
	".wga.gg........",
	".ga..aa........"]
const FINIAL: = [
	"....w....",
	"...wgg...",
	"g..gag..g",
	"ggaagaggg",
	".awgggga.",
	"..pvlvp..",
	".pvvwvlp.",
	".pvllvlp.",
	"..ppvpp..",
	"...aga..."]
const FANG: = [
	".....w.....",
	"....wwg....",
	"...wwgga...",
	"..wggggaa..",
	".wgaaooaga.",
	"agaoorrrooa",
	"oooorproooo",
	".ppvvvpppp.",
	"..pvvvppp.."]
const RETURN_SPAN: = 0.3



func bars(g, c):
	var d = g.draw_target
	var center: = gate(c)
	var dir: Vector2 = c.anchor.direction_to(c.target)
	var side: = dir.orthogonal()
	var q: Vector2 = g.swap_path.seal_target(g)
	var delay: = swing_delay(g, g.double_recharge if q == g.double_position else g.swap_path.arrival_delay(g))
	var hit: = crossing(c, g.player, q, delay) if g.double_active else Vector2.INF
	var aligned: = hit.is_finite()
	var preview: bool = g.swap_path.aiming or g.double_recharge > 0
	var unsafe: bool = aligned and g.swap_path.danger
	var color: = GOLD
	var at: = center
	if aligned:
		color = g.swap_path.DANGER if unsafe else (SKY if preview else MINT)

		at += side * clampf((hit - center).dot(side), - GATE_HALF + 36, GATE_HALF - 36)
	if g.double_active: thread(d, g.player, q, color if aligned else Color("9585be"))
	for i in range(-5, 6):
		var pt: = center + side * (i * 28)
		var span: = 9 if i % 2 == 0 else 5
		var link: = PackedVector2Array([pt - side * 18, pt - side * 10 + dir * span, pt + side * 10 + dir * span,
			pt + side * 18, pt + side * 10 - dir * span, pt - side * 10 - dir * span, pt - side * 18])
		d.draw_polyline(link, INK, 10)
		d.draw_polyline(link, color if i % 2 == 0 else Color("b9a6de"), 5)
		d.draw_line(link[1], link[1] + side * 10, Color.WHITE, 2)
	for sign_x: float in [-1, 1]:
		var cap: = center + side * sign_x * GATE_HALF
		g.seal_art.tile(d, "royal_post", FINIAL, cap, 3.3)
		if not aligned:
			var outward: = dir * sign_x
			c.trial.arrow(d, center + outward * (53 + sin(g.anim_time * 6) * 5), outward, color)
	g.seal_art.glow(g, at, color, 50)
	if not aligned:
		g.seal_art.tile(d, "royal_lock", LOCK, at, 4.1)
		return
	d.draw_circle(at, 24, INK)
	d.draw_arc(at, 21, 0, TAU, 28, color, 3)
	if unsafe:
		for sign_x: float in [-1, 1]:
			var v: = Vector2(8, 8 * sign_x)
			d.draw_line(at - v, at + v, color, 4)
	elif g.boss_link.queued:
		g.seal_art.check(d, at, SKY)
	elif preview:
		d.draw_arc(at, 10, 0, TAU, 16, color, 3)
		d.draw_circle(at, 3, color)
	else:
		g.seal_art.exchange(d, at, color)

func cage(g, c):
	var d = g.draw_target
	var p: Vector2 = c.escape_site
	var left: float = clampf(1 - c.pulse / c.ESCAPE_TIME, 0, 1)
	var tint: = Color("ff6556").lerp(Color("ffcd71"), left)
	var radius: float = c.ESCAPE_RADIUS
	var beat: = sin(g.anim_time * 9) if g.options84.skill_fx else 0.0
	var inside: = PackedVector2Array()
	for j in 16: inside.append(p + Vector2.from_angle((j + 0.5) * TAU / 16) * radius)
	d.draw_colored_polygon(inside, Color(tint, 0.12 + 0.15 * (1 - left)))
	inside.append(inside[0])
	d.draw_polyline(inside, INK, 8)
	d.draw_polyline(inside, tint, 3)
	for j in 8:
		var v: = Vector2.from_angle(j * PI / 4)
		if j % 2 == 0:
			if g.on_floor(p + v * (radius + 27), 15):
				c.trial.arrow(d, p + v * (radius + 23 + beat * 5), v, MINT)
		else:

			var tip: = p + v * (39 + left * (radius - 39))
			d.draw_line(p + v * radius, tip, INK, 8)
			d.draw_line(p + v * radius, tip, tint, 4)
			g.transform83(tip, ( - v).angle() + PI / 2)
			g.seal_art.tile(d, "royal_fang", FANG, Vector2.ZERO, 3.6, tint.lightened(0.4))
			g.transform83(Vector2.ZERO)
	g.seal_art.progress(d, p + Vector2(0, 43), left, tint)

func key_flight(g, c, e):
	if c.swap_seen:
		g.seal_art.tile(g.draw_target, "royal_key", KEY, c.gate_at_swap, 3.4)
		return
	var age: float = g.anim_time - broken_at
	if age < RETURN_SPAN and g.options84.skill_fx:
		return_key(g, origin, e.p - Vector2(0, 73), age / RETURN_SPAN)

func return_key(g, a: Vector2, b: Vector2, t: float):
	var at: = a.lerp(b, t) - Vector2(0, 58 * sin(PI * t))
	g.seal_art.glow(g, at, GOLD, 49)
	for i in 4:
		var prev: = maxf(0, t - 0.065 * (i + 1))
		var pos: = a.lerp(b, prev) - Vector2(0, 58 * sin(PI * prev))
		g.MoonUI.glint(g, pos, 8 - i * 1.5, MINT if i % 2 == 0 else GOLD)
	g.seal_art.tile(g.draw_target, "royal_key", KEY, at, 3.4 + sin(PI * t))
