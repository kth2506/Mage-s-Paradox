extends RefCounted




const TRAVEL: = 0.255
const TAIL: = 0.155
const LIFE: = TRAVEL + TAIL
const GOLD: = Color("ffce72")
const BLUE: = Color("67efff")
const INK: = Color("221b43")
const SUN: = [
	".......w..",
	"......wg..",
	"...ggggg..",
	"..gwwwggg.",
	".ggwwwgwg.",
	"agwddwddgg",
	"..wwdwwdw.",
	"..gwwwwwg.",
	"...aaggga.",
	"..ga......"]
const MOON: = [
	"..w.......",
	"..bw......",
	"..bbbbm...",
	".bbbwwwb..",
	".bwbbwwwb.",
	"bbddwddwbt",
	".wdwwdww..",
	".bwwwwwb..",
	".tbbbtt...",
	"......tb.."]

const MIN_DISTANCE: = 72.0
var frame_start: = Vector2.INF
var active: = false
var origin: = Vector2.ZERO
var landing: = Vector2.ZERO
var normal: = Vector2.ZERO
var arc: = 0.0

func begin(g, twin, swapped: bool):
	frame_start = Vector2.INF
	active = swapped and g.options84.skill_fx and not g.seal_locked and not twin.targets.is_empty() and twin.start.distance_to(twin.end) >= MIN_DISTANCE
	if not active: return
	origin = twin.start + Vector2.UP * 24
	landing = twin.end + Vector2.UP * 24
	normal = origin.direction_to(landing).orthogonal()
	arc = clampf(origin.distance_to(landing) * 0.135, 19, 52)



func frame(g, center: Vector2):
	if g.boss_spawned or g.twin.targets.is_empty() or g.twin.start.distance_to(g.twin.end) < MIN_DISTANCE: return
	frame_start = center - g.player

func follow(g, normal_offset: Vector2) -> Vector2:
	if not frame_start.is_finite(): return normal_offset
	var hold: = 0.54 if g.twin.full else 0.18
	var elapsed: float = g.twin.age
	if g.boss_spawned or g.swap_path.aiming or elapsed >= hold + 0.34 or g.player.distance_to(g.twin.end) > 8.0:
		frame_start = Vector2.INF
		return normal_offset
	return frame_start.lerp(normal_offset, smoothstep(hold, hold + 0.34, elapsed))

func position_at(u: float, hero: bool) -> Vector2:
	var travel: = u if hero else 1.0 - u
	return origin.lerp(landing, travel) + normal * (arc if hero else - arc) * sin(u * PI)

func flying(g, twin) -> bool:
	return active and twin.age < LIFE and g.double_active and g.options84.skill_fx and not g.seal_locked and g.boss_release.broken <= 0 and g.boss_link.strike_time <= 0

func draw(g, twin):
	if not flying(g, twin): return
	var d = g.draw_target
	var age: float = twin.age
	var u: = clampf(age / TRAVEL, 0, 1)
	var tail: = clampf((age - TAIL) / TRAVEL, 0, 1)
	var fade: = 1.0 - smoothstep(TRAVEL, LIFE, age)
	var direction: = origin.direction_to(landing)
	# Flash along the real damage line immediately, then let the two trails separate.
	if age < 0.14:
		var strength := 1.0 - smoothstep(0, 0.14, age)
		var breadth := 6.0 + mini(5, twin.targets.size()) * 1.6
		var center := origin.lerp(landing, 0.5)
		var wing := normal * breadth * strength
		d.draw_colored_polygon(PackedVector2Array([origin, center + wing, landing, center - wing]), Color(GOLD if twin.full or twin.paired else BLUE, 0.62 * strength))
		d.draw_line(origin, landing, Color("fffde5", strength), 3.0)
	if g.options84.particles > 0:
		for hit in twin.targets:

			var progress: = clampf((hit - twin.start).dot(direction) / origin.distance_to(landing), 0, 1)
			var time: float = (age - 0.105 * progress) / 0.22
			if time < 0 or time >= 1: continue
			var at: Vector2 = hit + Vector2.UP * 18
			var axis: Vector2 = direction.rotated(-0.94 if progress < 0.5 else 0.94)
			var extent: = axis * (12 + 19 * sqrt(time))
			var tint: = GOLD if progress < 0.5 else BLUE
			var alpha: = 1.0 - time * time
			var start: = at.lerp(at - extent, 1.0 - time)
			d.draw_line(start, at + extent, Color(INK, 0.8 * alpha), 7)
			d.draw_line(start, at + extent, Color(tint, alpha), 4)
			twin.star(d, at + extent * time, 9 - 6 * time, Color(tint, alpha))
			if twin.targets.size() >= 3 or twin.paired:
				var radius := 7 + 26 * sqrt(time)
				for side in [-1, 1]:
					var ray: Vector2 = axis.rotated(side * 0.65)
					d.draw_line(at + ray * radius, at + ray * (radius + 12 * alpha), Color("fff3bc", alpha), 2)
	if u <= tail: return
	for hero in [true, false]:
		var color: = GOLD if hero else BLUE
		var path: = PackedVector2Array()
		for j in 11:
			path.append(position_at(lerpf(tail, u, j / 10.0), hero))
		var head: = path[-1]
		d.draw_polyline(path, Color(color, 0.24 * fade), 13)
		d.draw_polyline(path, Color(color, 0.87 * fade), 5)
		d.draw_polyline(path, Color(Color.WHITE, fade), 2)
		if u >= 1: continue
		if g.options84.particles > 0:
			for i in [2, 5, 8]:
				var point: = path[i] + normal * (7 if i == 5 else -6)
				d.draw_rect(Rect2(point.round() - Vector2.ONE * 2, Vector2.ONE * 4), color)
		var bright: = sin(PI * u)
		var size: = bright * (2.9 if twin.full or twin.paired else 2.45)
		g.seal_art.glow(g, head, color, 40 * bright)
		if size >= 0.8:
			if hero: g.seal_art.tile(d, "rush_sun", SUN, head, size)
			else: g.seal_art.tile(d, "rush_moon", MOON, head, size)



func sound() -> AudioStreamWAV:
	var wav: = AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var frames: = PackedByteArray()
	var n: = int(wav.mix_rate * 0.27)
	frames.resize(n * 2)
	for i in n:
		var t: = float(i) / wav.mix_rate
		var age: = maxf(0, t - 0.042)
		var v: = 0.5 * sin(TAU * (87 * t + 1.75 * (1 - exp(-48 * t)))) * exp(-22 * t)
		v += 0.26 * sin(TAU * 293.66 * t) * exp(-17 * t)
		v += 0.22 * sin(TAU * 440 * age) * exp(-21 * age)
		v += 0.12 * sin(TAU * (860 * t - 1550 * t * t) + sin(2850 * t)) * exp(-34 * t)
		# A short falling thump and two staggered metallic transients.
		v += 0.35 * sin(TAU * (54 * t + 1.3 * (1 - exp(-95 * t)))) * exp(-24 * t)
		v += 0.21 * sin(TAU * 1270 * t + 2.4 * sin(9300 * t)) * exp(-78 * t)
		v += 0.17 * sin(TAU * 745 * age) * exp(-43 * age)
		var edge: = minf(1, t * 510) * minf(1, (n - i) / 640.0)
		frames.encode_s16(2 * i, roundi(29000 * tanh(0.82 * v) * edge))
	wav.data = frames
	return wav
