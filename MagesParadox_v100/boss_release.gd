extends RefCounted



const BREAK_TIME: = 0.53
const RETURN_TIME: = 0.24
const CONTACT_LEFT: = BREAK_TIME - RETURN_TIME
const FALL_TIME: = 0.91
const GOLD: = Color("ffdc78")
const MINT: = Color("87ffdc")
const SKY: = Color("91e9ff")
const INK: = Color("241735")
const LOCK: = [
	"....lll....",
	"...lwwwl...",
	"..lw...bl..",
	"..lb...bv..",
	"..lb...bv..",
	".bbbbbbbbb.",
	"bwwwwwwwwbb",
	"bwbbbdbbbbt",
	"bbbbdddbbbt",
	"btbbbdbbbtt",
	".ttbbdbbtt.",
	"..ttttttt.."]
const LEFT: = [
	"....ll",
	"...lww",
	"..lw..",
	"..lb..",
	"..lb..",
	".bbbb.",
	"bwwwww",
	"bwbbb.",
	"bbbb..",
	"btbbb.",
	".ttb..",
	"..ttt."]
const RIGHT: = [
	".ll....",
	".wwl...",
	"...bl..",
	"...bv..",
	"...bv..",
	".bbbbb.",
	"..wwwbb",
	"..bbbbt",
	"...bbbt",
	"..bbbtt",
	"..bbtt.",
	".tttt.."]
const STAR: = [
	"....g....",
	"...gwg...",
	"...gwg...",
	"gggwwwggg",
	".aggggga.",
	"..agggg..",
	"..ggagg..",
	".ga...ag."]
const CROWN: = [
	"......w......",
	".....gwg.....",
	"w.....g.....w",
	"gg...gwg...gg",
	"gwg.ggwgg.gwg",
	".ggggggggggg.",
	".aggaavaagga.",
	".aggavwvagga.",
	"..ggggggggg..",
	"..oaaaoaaao.."]
var sprite: Texture2D
var bounds: = Rect2()
var flipped: = false
var head: = 155.0
var broken: = 0.0
var split_span: = BREAK_TIME
var lock_point: = Vector2.INF
var break_point: = Vector2.INF
var recoil_left: = 0.0
var kick: = Vector2.ZERO
var heavy: = false
const KICK_TIME: = 0.15

enum {HAMMER, PAGES, EMBER, CIRCUIT, GLASS, CHEESE, TABLET, WATER, ROYAL_KEY, TIDE}
const KEEP_RETURNS: = {0: CHEESE, 1: TABLET, 2: WATER, 4: ROYAL_KEY}
var second_origin: = Vector2.INF
var return_kind: = HAMMER
var rebound: = Vector2.INF
var falling: = 0.0
var origin: = Vector2.ZERO
var lean: = 1.0
var exposure_peak: = 0.0

func reset():
	lock_point = Vector2.INF
	break_point = Vector2.INF
	recoil_left = 0
	sprite = null
	rebound = Vector2.INF
	broken = 0
	falling = 0
	exposure_peak = 0
	head = 155.0


func recoil(axis: Vector2, critical: bool) -> bool:
	if recoil_left > 0.05 and (heavy or not critical): return false
	recoil_left = KICK_TIME
	heavy = critical
	kick = axis * (11.0 if critical else 6.0)
	return true

func in_flight() -> bool:
	return broken > split_span

func unlock(g, from: Vector2 = Vector2.INF):

	break_point = lock_point
	lock_point = Vector2.INF
	recoil_left = 0
	broken = BREAK_TIME
	rebound = from
	return_kind = g.stage if from.is_finite() else HAMMER
	if from.is_finite() and g.crown == g.sovereign:
		return_kind = KEEP_RETURNS.get(g.sovereign.key, return_kind)
	if from.is_finite() and g.crown.id < 0 and g.island_region in [0, 1, 2, 3]: return_kind = TIDE
	second_origin = Vector2.INF
	if return_kind == GLASS and g.boss_phase == 1 and g.boss_link.last_cut == 3:
		second_origin = g.seal_right
	split_span = CONTACT_LEFT if from.is_finite() and g.options84.skill_fx else BREAK_TIME
	if in_flight():

		g.audio_next.quiet_until = maxi(g.audio_next.get("quiet_until", 0), Time.get_ticks_msec() + 280)
		if g.options84.hitstop:
			g.hit_pause81 = maxf(g.hit_pause81, 0.032)
			g.hit_pause_cd81 = maxf(g.hit_pause_cd81, 0.22)
		return
	contact(g)

func contact(g):
	recoil_left = 0
	if g.options84.skill_fx: g.impact_pulse = 1.0
	if g.options84.hitstop:
		g.hit_pause81 = maxf(g.hit_pause81, 0.068 if rebound.is_finite() else 0.075)
		g.hit_pause_cd81 = maxf(g.hit_pause_cd81, 0.22)
	g.sfx("unlock", 1.12 if return_kind == PAGES else 0.91 if return_kind == EMBER else 1.0)

func defeat(g, e: Dictionary):
	origin = e.p
	lean = 1.0 if origin.x >= g.player.x else -1.0
	broken = 0
	rebound = Vector2.INF
	falling = FALL_TIME
	exposure_peak = 0

func tick(g, dt: float):
	recoil_left = maxf(0, recoil_left - dt)
	if g.seal_locked:
		recoil_left = 0
		broken = 0
		rebound = Vector2.INF
		exposure_peak = 0
	else:
		var pending: = in_flight()
		broken = maxf(0, broken - dt)
		if pending and ( not g.options84.skill_fx or not in_flight()):
			split_span = maxf(broken, CONTACT_LEFT)
			if not g.exit_open and g.boss_spawned and g.boss_exposure > 0:
				contact(g)
		if broken <= 0:
			rebound = Vector2.INF
			break_point = Vector2.INF
		exposure_peak = maxf(exposure_peak, g.boss_exposure) if g.boss_exposure > 0 else 0.0
	if falling > 0:
		falling = maxf(0, falling - dt) if g.exit_open else 0.0
		if falling <= 0: sprite = null


func paint(g, tex: Texture2D, rect: Rect2, foot: Vector2, tint: Color, top_pad: = 0.0, flip: = false):
	sprite = tex
	bounds = Rect2(rect.position - foot, rect.size)
	flipped = flip
	head = - bounds.position.y - top_pad + 27
	var motion: bool = g.options84.skill_fx
	var reaction: bool = motion and recoil_left > 0 and broken <= 0 and g.boss_link.strike_time <= 0
	if g.seal_locked or in_flight() or (g.boss_exposure <= 0 and not reaction):
		g.draw_target.draw_texture_rect(tex, rect, false, tint)
		return
	var age: = split_span - broken
	var sink: = smoothstep(0.0, 0.09, age) - smoothstep(0.09, 0.24, age)
	var hop: = sin(PI * clampf((age - 0.09) / 0.32, 0, 1))
	var lunge: float = g.boss_link.strike_weight()
	var weight: = smoothstep(0.0, 0.18, g.boss_exposure)
	var squash: = 0.065 * weight
	if motion: squash += 0.21 * sink - 0.14 * hop + 0.19 * lunge + 0.017 * sin(g.anim_time * 7) * weight
	var shift: = Vector2(0, -19 * hop - 13 * lunge) if motion else Vector2.ZERO
	var shine: = maxf(1 - smoothstep(0.015, 0.18, age), lunge * 0.81) if motion else 0.0
	if reaction:
		var u: = 1.0 - recoil_left / KICK_TIME
		var force: = 1.0 - smoothstep(0.1, 0.84, u) - 0.15 * sin(PI * smoothstep(0.58, 1, u))
		shift += Vector2( - kick.x if flip else kick.x, kick.y) * force
		squash += force * (0.1 if heavy else 0.045)
		shine = maxf(shine, (0.56 if heavy else 0.25) * (1 - smoothstep(0, 0.58, u)))
	var scale: = Vector2(1 + squash * 0.57, 1 - squash)
	var ink: = tint.lerp(Color(1.85, 1.64, 1.36), shine)
	g.draw_target.draw_texture_rect(tex, Rect2((foot + bounds.position * scale + shift).round(), (bounds.size * scale).round()), false, ink)



func clearance(g, anchor_y: float, zoom: float, margin := 153.0) -> float:
	var point: = origin
	var blend: = 1.0
	if falling > 0:
		if not g.exit_open: return 0.0
		blend = smoothstep(0, 0.46, falling)
	else:
		var enemy: Dictionary = g.mirror.boss(g)
		if enemy.is_empty(): return 0.0
		point = enemy.p
	var delta: Vector2 = point - g.player
	if delta.y >= 0: return 0.0
	var height: = 238.0 if g.crown == g.sovereign or g.crown == g.upper else 172.0
	var top: = anchor_y + (delta.y - height) * zoom
	blend *= 1.0 - smoothstep(330, 520, delta.length())
	return clampf(margin - top, 0, 133) * blend / zoom

func emblem(g, p: Vector2):
	if not g.seal_locked and g.boss_exposure <= 0: return
	var d = g.draw_target
	var motion: bool = g.options84.skill_fx
	var marker: = p - Vector2(0, head)

	if g.seal_locked:
		marker = g.seal_view.lock_position(g, p, head)
	elif g.compass.covered(g.cues.screen(g, marker)):
		var side: float = 1 if g.player.x >= p.x else -1
		marker = p + Vector2(112 * side, -21)
		if g.compass.covered(g.cues.screen(g, marker)): marker = p + Vector2(0, 17)
	if g.seal_locked:
		if motion: marker.y += roundf(3.0 * sin(g.anim_time * 5.0))
		lock_point = marker
		var pressure = g.seal_pressure
		var pop: float = pressure.flash / pressure.FLASH if motion else 0.0
		var steps: int = pressure.steps(g)
		g.seal_art.glow(g, marker, SKY.lerp(MINT, pop), 36 + 32 * pop)
		g.seal_art.tile(d, "boss_lock", LOCK, marker, 2.8)
		if steps > 1:
			var done: int = pressure.progress(g)
			for i in steps:
				var side: float = -1 if i < steps / 2 else 1
				var rank: = steps / 2 - 1 - i if side < 0 else i - steps / 2
				var h: = marker + Vector2(side * (27 + rank * 21), 3)
				var lit: = i < done
				var r: = 9.0 + pop * 7 if pressure.flash > 0 and i == done - 1 else 9.0 if lit else 8.0
				var points: = PackedVector2Array([h + Vector2.UP * r, h + Vector2.RIGHT * r * 0.78, h + Vector2.DOWN * r, h + Vector2.LEFT * r * 0.78, h + Vector2.UP * r])
				d.draw_colored_polygon(points, MINT if lit else INK)
				d.draw_polyline(points, INK, 5)
				d.draw_polyline(points, MINT if lit else SKY, 2)
				if lit:
					g.MoonUI.glint(g, h, 5, Color.WHITE)
					if i == done - 1 and pop > 0:
						for dy in [-1, 1]:
							var tip: = h + Vector2(0, dy * (12 + 19 * (1 - pop)))
							g.MoonUI.glint(g, tip, 4 + 3 * pop, Color(GOLD, pop))
			return
		for side in [-1, 1]:
			var h: = marker + Vector2(side * 25, 3)
			d.draw_rect(Rect2(h - Vector2(5, 3), Vector2(10, 6)), INK)
			d.draw_rect(Rect2(h - Vector2(4, 1), Vector2(8, 2)), SKY)
			g.MoonUI.glint(g, h + Vector2(side * 8, 0), 4, SKY)
		return
	if broken > 0 and motion:
		var t: = 1.0 - broken / BREAK_TIME
		var recovery: = marker
		if break_point.is_finite(): marker = break_point
		if rebound.is_finite():

			if in_flight():
				g.seal_art.tile(d, "boss_lock", LOCK, marker, 2.8)
				var flight: = (BREAK_TIME - broken) / RETURN_TIME
				match return_kind:
					PAGES: g.seal_art.return_pages(g, rebound, marker, flight)
					EMBER: g.seal_art.return_ember(g, rebound, marker, flight)
					CIRCUIT: g.seal_art.return_arc(g, rebound, marker, flight)
					CHEESE: g.sovereign.keep.throw_cheese(g, rebound, marker, flight)
					TABLET: g.sovereign.keep.return_rune(g, rebound, marker, flight)
					WATER: g.sovereign.trial.lava.splash(g, rebound, marker, flight)
					TIDE: g.island_seal.reef.rebound(g, rebound, marker, flight)
					ROYAL_KEY: g.sovereign.keep.return_key(g, rebound, marker, flight)
					GLASS:
						g.seal_art.return_glass(g, rebound, marker, flight)
						if second_origin.is_finite(): g.seal_art.return_glass(g, second_origin, marker, flight)
					_: g.seal_art.return_hammer(g, rebound, marker, flight)
				return
			t = 1.0 - broken / split_span
		if not rebound.is_finite():
			release_trail(g, marker, g.player + Vector2.UP * 30, GOLD, -1, t)
			if g.double_active: release_trail(g, marker, g.double_position + Vector2.UP * 30, MINT, 1, t)
		split_flash(g, marker, t)
		var jump: = 1.0 - pow(1.0 - t, 3)
		var alpha: = 1.0 - smoothstep(0.44, 0.97, t)
		for side in [-1, 1]:
			var q: = marker + Vector2(side * (7 + 76 * jump), 80 * t * t - 44 * jump)
			g.seal_art.tile(d, "lock_l" if side < 0 else "lock_r", LEFT if side < 0 else RIGHT, q, 2.8, Color(Color.WHITE, alpha))
		if t < 0.56:
			var size: = roundi(29 * (1 - t / 0.56))
			g.MoonUI.glint(g, marker, size, Color.WHITE)
			g.MoonUI.glint(g, marker + Vector2(0, 3), size / 2, GOLD)
		for i in 4 * int(g.options84.particles):
			var ray: = Vector2.from_angle(i * 2.4 + 0.2)
			var tip: = marker + ray * (12 + (44 + 7 * (i % 5)) * jump) + Vector2(0, 50 * t * t)
			g.MoonUI.glint(g, tip, 4 + i % 4, Color(MINT if i % 2 else GOLD, alpha))
		marker = marker.lerp(recovery, smoothstep(0.12, 0.95, t))

	var fade: = smoothstep(0, 0.17, g.boss_exposure)
	var clock: float = g.anim_time * 4.5 if motion else 0.44
	if motion and broken > 0:
		marker.y -= 21 * sin(PI * smoothstep(0.12, 0.87, 1.0 - broken / split_span))
	for j in 3:
		var angle: = clock + j * TAU / 3
		var pos: = marker + Vector2(cos(angle) * 39, 8 + sin(angle) * 10)
		var tint: = Color("a4edff") if j == 1 else Color.WHITE
		g.seal_art.tile(d, "dizzy_star", STAR, pos, 2.3 + 0.46 * sin(angle), Color(tint, fade))



func split_flash(g, point: Vector2, t: float):
	if t >= 0.68: return
	var d = g.draw_target
	var u: = t / 0.68
	var fade: = 1.0 - smoothstep(0.1, 1, u)
	if g.options84.glow:
		g.seal_art.glow(g, point, GOLD, 95 * fade)
	for side in [-1, 1]:
		var color: = GOLD if side < 0 else MINT
		var axis: = Vector2(side, -0.42).normalized()
		var cross: = axis.orthogonal()
		var tip: = point + axis * (39 + 76 * (1 - pow(1 - u, 3)))
		var base: = point.lerp(tip, u * u)
		var wide: = cross * (12 - 10 * u)
		var mid: = base.lerp(tip, 0.32)
		d.draw_colored_polygon(PackedVector2Array([base, mid + wide, tip, mid - wide]), Color(color, fade * 0.84))
		d.draw_line(base, tip, Color(Color.WHITE, fade), 4)
		g.twin.star(d, tip, 10 - 6 * u, Color(color, fade))



func release_trail(g, start: Vector2, end: Vector2, color: Color, side: int, t: float):
	var dist: = start.distance_to(end)
	if dist < 54 or dist > 820 or t <= 0 or t >= 0.99: return
	var axis: = start.direction_to(end).orthogonal()
	var bend: = axis * side * minf(87, dist * 0.29) + Vector2.UP * 22
	var front: = minf(1, t / 0.76)
	var tail: = maxf(0, (t - 0.3) / 0.7)
	var path: = PackedVector2Array()
	for i in 13:
		var u: = lerpf(tail, front, i / 12.0)
		path.append((start.lerp(end, u) + bend * sin(PI * u)).round())
	var d = g.draw_target
	var a: = 1.0 - smoothstep(0.7, 1, t)
	d.draw_polyline(path, Color(INK, 0.52 * a), 9)
	d.draw_polyline(path, Color(color, 0.9 * a), 5)
	d.draw_polyline(path, Color(Color.WHITE, a), 2)
	var tip: = path[-1]
	if g.options84.glow: g.seal_art.glow(g, tip, color, 33 * a)
	g.MoonUI.glint(g, tip, roundi(16 * a), Color(color, a))
	g.MoonUI.glint(g, tip, roundi(9 * a), Color(Color.WHITE, a))

func portal_scale(g) -> Vector2:
	if falling <= 0 or not g.options84.skill_fx or g.at_portal(): return Vector2.ONE
	var a: = FALL_TIME - falling
	var y: = smoothstep(0.21, 0.56, a)
	return Vector2(0.38 + 0.62 * y + 0.17 * sin(PI * y), 0.18 + 0.82 * y)



func draw_fall(g):
	if falling <= 0 or not g.exit_open: return
	var d = g.draw_target
	var a: = FALL_TIME - falling
	var motion: bool = g.options84.skill_fx
	var strength: = int(g.options84.particles)
	var fade: = 1.0 - smoothstep(0.14, 0.46, a)
	if sprite != null and a < 0.65:
		var recoil: = sin(PI * smoothstep(0, 0.26, a)) if motion else 0.0
		var weight: = smoothstep(0.11, 0.31, a) if motion else 0.0
		var offset: = Vector2(13 * lean * recoil, -14 * recoil)
		var lean_angle: = lean * (0.15 * recoil + 0.26 * weight)
		var size: = Vector2((-1 if flipped else 1) * (1 + 0.21 * weight), 1 - 0.37 * weight)
		d.draw_texture_rect(g.SOFT81, Rect2(origin - Vector2(83, 14), Vector2(166, 28)), false, Color(0, 0, 0, 0.66 * fade))
		g.upright98(origin + offset, lean_angle, size)
		var light: = Color.WHITE.lerp(Color(2.4, 2.1, 1.65), 1.0 - smoothstep(0.02, 0.17, a) if motion else 0.0)
		if not motion or strength == 0 or a <= 0.12:
			d.draw_texture_rect(sprite, bounds, false, Color(light, fade))
		else:
			var grid: = 5 if strength == 1 else 8
			var src: = sprite.get_size()
			for y in grid:
				for x in grid:
					var seed_id: = x * 17 + y * 41 + x * y * 7
					var delay: = 0.17 * (1.0 - float(y + 1) / grid) + 0.01 * (seed_id % 7)
					var u: = clampf((a - 0.12 - delay) / 0.3, 0, 1)
					if u >= 1: continue
					var lo: = (Vector2(x, y) * src / grid).round()
					var hi: = (Vector2(x + 1, y + 1) * src / grid).round()
					var region: = Rect2(lo, hi - lo)
					var center: = bounds.position + region.get_center() / src * bounds.size
					var drift: = Vector2(16 * (x + 0.5 - grid * 0.5) + (seed_id % 35) - 17, - (56 + seed_id % 56))
					var q: Vector2 = center + drift * u + Vector2(0, 56 * u * u)
					var span: = bounds.size * region.size / src * (1 - smoothstep(0.06, 1, u))
					var tint: = light.lerp(Color(2.0, 1.7, 1.35), u)
					d.draw_texture_rect_region(sprite, Rect2(q - span * 0.5, span), region, Color(tint, 1 - u * u), false, true)
		g.transform83(Vector2.ZERO)
	if not motion: return
	var b: = smoothstep(0.1, 0.84, a)
	var to: Vector2 = g.exit_position + Vector2.UP * 40
	var crest: Vector2 = (origin + Vector2.UP * (head - 20)).lerp(to, b) + Vector2(lean * 33, -54) * sin(PI * b)
	var alpha: = smoothstep(0.0, 0.07, a) * (1 - smoothstep(0.66, 0.85, a))
	if alpha > 0:
		if g.options84.glow: g.seal_art.glow(g, crest, GOLD, 48 * alpha)
		g.seal_art.tile(d, "victory_crown", CROWN, crest, 3.3 - 1.6 * b, Color(Color.WHITE, alpha))
		for side in [-1, 1]:
			g.MoonUI.glint(g, crest + Vector2(side * (37 - 12 * b), -7), 6, Color(GOLD, alpha))
	if a > 0.67:
		var flash: = sin(PI * smoothstep(0.67, FALL_TIME, a))
		g.MoonUI.glint(g, to, roundi(27 * flash), Color(GOLD, flash))



func sound() -> AudioStreamWAV:
	var wav: = AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var n: = int(wav.mix_rate * 0.52)
	var data: = PackedByteArray()
	data.resize(2 * n)
	for i in n:
		var t: = float(i) / wav.mix_rate
		var phase: = TAU * (85 * t + 2.8 * (1 - exp(-50 * t)))
		var v: = 0.82 * sin(phase) * exp( - t * 18)
		v += 0.24 * sin(12500 * t + 2 * sin(23781 * t)) * exp( - t * 94)
		for j in 3:
			var age: = t - 0.035 * j - 0.02
			if age <= 0: break
			var tone: float = TAU * [392.0, 587.33, 783.99][j] * age
			v += 0.25 * (sin(tone) + 0.12 * sin(tone * 2.02)) * minf(1, age * 230) * exp( - age * 10)
		var envelope: = minf(1, t * 820) * minf(1, (n - i) / 720.0)
		data.encode_s16(2 * i, roundi(21800 * clampf(v * envelope, -1, 1)))
	wav.data = data
	return wav
