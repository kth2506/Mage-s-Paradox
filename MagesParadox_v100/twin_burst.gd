extends RefCounted

const BUFFER: = 0.16
var queued: = false
var rush: = preload("res://swap_rush.gd").new()

func can_queue(g) -> bool:
	if g.state != "play" or g.double_recharge <= 0 or g.room_clear or g.seal_locked: return false

	# Keep the first lesson's rhythm in ordinary rooms. Boss counters retain
	# their short input buffer so an early tap cannot commit a late dodge.
	var window := RESET if g.endless_mode and not g.boss_spawned and g.replay_id < 0 else BUFFER
	if g.double_recharge > window: return false
	if g.star_lane.armed(g): return g.star_lane.left > g.double_recharge
	return left > g.double_recharge and g.double_active and g.echo_charge == g.ECHO_CAPACITY

func queue_label(g) -> String:
	if g.star_lane.armed(g): return "Queue trail" if g.options84.english else "별길 예약"
	return "Queue burst" if g.options84.english else "폭발 예약"

const RESET: = 0.45
const WINDOW: = 1.25
const RADIUS: = 124.0
const GOLD: = Color("ffda80")
const ICE: = Color("87f5ff")
var left: = 0.0
var age: = 1.0
var start: = Vector2.ZERO
var end: = Vector2.ZERO
var color: = ICE
const STAR_CAP: = 4
const THREAD_WIDTH: = 48.0
var caught: = 0
var tallying: = false
var combo_kills: = 0
var paired: = false
var full: = false
var targets: Array[Vector2] = []

func clear():
	rush.active = false
	rush.styled = false
	rush.frame_start = Vector2.INF
	tallying = false
	combo_kills = 0
	caught = 0
	queued = false
	left = 0
	age = 1
	paired = false
	full = false
	targets.clear()

func tick(g, dt: float):
	age += dt
	left = maxf(0, left - dt)
	if g.seal_locked or not g.double_active or g.echo_charge < g.ECHO_CAPACITY: left = 0

	if (left <= 0 and not g.star_lane.armed(g)) or g.room_clear or g.state != "play": queued = false

func ready(g) -> bool:
	return left > 0 and g.double_active and g.double_recharge <= 0 and not g.seal_locked and g.echo_charge == g.ECHO_CAPACITY

func action_label(g) -> String:
	if g.star_loop.ready(g):
		if g.star_loop.reward_only(): return "Gather XP" if g.options84.english else "경험치 회수"
		if not g.options84.hints or g.star_loop.preview > 0: return "Repeat" if g.options84.english else "재폭발"
	if not g.swap_path.star_points.is_empty():
		return "Reflect" if g.options84.english else "별 반사"
	if g.options84.english: return "Twin" if g.touch.enabled else "Twin burst"
	return "쌍성 폭발"


func catchable(g, a: Vector2, b: Vector2, preview: = false, limit: = STAR_CAP) -> Array[int]:
	var picks: Array[int] = []
	var practice: Array[int] = []
	if g.seal_locked or a.distance_squared_to(b) < 1: return picks
	var ward: Array = g.device.absorbable(g, a, b) if preview and g.device.ward > 0 else []
	for i in range(g.shots.size() - 1, -1, -1):
		var shot: Dictionary = g.shots[i]
		if shot.get("boss_shot", false) or shot.get("guardian_volley", false) or shot.get("rival", false): continue
		if not shot.get("weavable", false) or not shot.hostile or shot.life <= 0 or i in ward: continue
		var near: = Geometry2D.get_closest_point_to_segment(shot.p, a, b)
		if near.distance_squared_to(shot.p) > THREAD_WIDTH * THREAD_WIDTH: continue
		if shot.has("practice"):
			practice.append(i)
			continue
		picks.append(i)
		if picks.size() == limit: break
	for i in practice:
		if picks.size() == limit: break
		picks.append(i)
	return picks

func weave(g, a: Vector2, b: Vector2, el: int, power: float):
	for i in catchable(g, a, b, false, STAR_CAP if paired else 1):
		var shot: Dictionary = g.shots[i]
		var p: Vector2 = shot.p
		var target: Dictionary = g.nearest(p)
		var dir: Vector2 = - shot.v.normalized()
		if not target.is_empty() and not p.is_equal_approx(target.p): dir = p.direction_to(target.p)
		if dir.is_zero_approx(): dir = a.direction_to(b)
		g.shots[i] = star_projectile(p, dir, el, power * 0.42)
		caught += 1

func star_projectile(p: Vector2, dir: Vector2, el: int, damage: float) -> Dictionary:
	return {"p": p, "v": dir * 560, "r": 10.0, "life": 0.8, "damage": damage,
		"hostile": false, "woven": true, "element": el, "shape": "Bolt", "color": GOLD}

func draw_star_shot(g, p: Vector2, dir: Vector2):
	var d = g.draw_target
	if g.options84.skill_fx:
		var wing: = dir.orthogonal() * 7
		d.draw_colored_polygon(PackedVector2Array([p - dir * 58, p + wing, p - wing]), Color(ICE, 0.6))
		d.draw_line(p - dir * 39, p, Color("ffffde"), 3)
		star(d, p - dir * 31, 5, GOLD)
	star_sprite(g, p)


const SPARK: = [
	"......k......",
	".....kgk.....",
	".....kwk.....",
	"....kgwgk....",
	".kkkgwwwgkkk.",
	"kgwwwwwwwwwgk",
	".kgwkwwwkwgk.",
	"..kgkwwwkgk..",
	"..kgggwgggk..",
	"..kgggggggk..",
	".kgggkkkgggk.",
	".kgkk...kkgk.",
	".kk.......kk."]
var spark_texture: ImageTexture

func star_sprite(g, p: Vector2):
	if spark_texture == null:
		var pixels: = Image.create(13, 13, false, Image.FORMAT_RGBA8)
		var palette: = {"k": Color("322044"), "w": Color("ffffd6"), "g": Color("ffbd52")}
		for y in SPARK.size():
			for x in SPARK[y].length():
				var code: String = SPARK[y][x]
				if code != ".": pixels.set_pixel(x, y, palette[code])
		spark_texture = ImageTexture.create_from_image(pixels)
	g.draw_target.draw_texture_rect(spark_texture, Rect2(p.round() - Vector2(13, 13), Vector2(26, 26)), false)

func resolve(g, a: Vector2, b: Vector2, el: int, hits: int, filled: bool, bonus: bool, power: float, swapped: = true):
	queued = false
	start = a
	end = b
	color = g.COLORS[el]
	age = 0
	left = 0
	full = filled and not g.seal_locked
	caught = 0
	paired = bonus
	rush.begin(g, self, swapped)
	if full:
		g.double_recharge = minf(g.double_recharge, RESET)
		g.tower_echo.cooldown_factor = maxf(0.01, g.double_recharge / g.SWAP_COOLDOWN)
		left = g.double_recharge + WINDOW
	if swapped: weave(g, a, b, el, power)
	if paired:
		var radius: float = RADIUS * (1.0 + 0.1 * g.training.rank("burst"))

		for foe in g.enemies:
			if foe.hp <= 0 or a.distance_squared_to(foe.p) > radius * radius: continue
			g.damage_with_leech(foe, power * 0.6, 0)
			foe.flash = 0.16
			foe.last_element = el
		g.add_player_visual(a, el, "field", radius, 0.46)
	var connected: bool = swapped and hits > 0 and not g.seal_locked
	var weight := clampf((hits - 1) / 4.0, 0.0, 1.0)
	if connected:
		if g.options84.shake or g.options84.glow:
			g.impact_pulse = maxf(g.impact_pulse, 0.38 + weight * 0.46)
		if g.touch.enabled and (hits >= 3 or paired): g.touch.buzz(g)
	if (connected or full or paired) and g.hit_pause_cd81 <= 0 and g.options84.hitstop:
		var duration := 0.036 + weight * 0.032 if connected else 0.033
		g.hit_pause81 = maxf(g.hit_pause81, 0.074 if paired else duration)
		g.hit_pause_cd81 = 0.22

	if g.boss_release.broken > 0 or g.boss_link.strike_time > 0: return
	if connected and (full or paired or g.star_lane.armed(g)):
		g.sfx("crossing", 0.91 - 0.1 * weight)
	if g.star_lane.armed(g): g.sfx("star_lane")
	elif paired or full: g.sfx("twin" if paired else "primed")
	elif connected: g.sfx("crossing", 1.06 - 0.22 * weight)
	else: g.sfx("swap", 1.0 + 0.035 * mini(hits, 3))


# A short bell on the actual cooldown edge, independent of hitstop and slow motion.
func ready_sound() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var frames := PackedByteArray()
	var count := int(wav.mix_rate * 0.16)
	frames.resize(count * 2)
	for i in count:
		var t := float(i) / wav.mix_rate
		var wave := sin(TAU * 784 * t) + 0.36 * sin(TAU * 1174.66 * t)
		var envelope := smoothstep(0, 0.004, t) * exp(-25 * t) * smoothstep(0, 0.035, 0.16 - t)
		frames.encode_s16(i * 2, roundi(14000 * wave * envelope))
	wav.data = frames
	return wav

func sound(release: bool, trail: = false) -> AudioStreamWAV:
	var wav: = AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var frames: = PackedByteArray()
	var count: = int(wav.mix_rate * 0.43)
	frames.resize(count * 2)
	var notes: = [392.0, 293.66, 146.83] if release else [196.0, 293.66, 392.0]

	if trail: notes.append(493.88)
	for i in count:
		var t: = float(i) / wav.mix_rate
		var sample: = 0.0
		for j in notes.size():
			var s: = t - 0.046 * j
			if s < 0: break
			var phase: float = TAU * notes[j] * s
			var gain: = 0.58 if j == 3 else 1.0
			sample += gain * (sin(phase) + 0.16 * sin(2.005 * phase)) * minf(1, s * 220) * exp(-12 * s)
		if release or trail:
			# A bass drop followed by the short crystalline return of the second swap.
			var attack := smoothstep(0, 0.002, t)
			sample += attack * sin(TAU * (68 * t + 1.75 * (1 - exp(-66 * t)))) * exp(-18 * t)
			var tail := maxf(0, t - 0.076)
			sample += 0.42 * sin(TAU * 1174.66 * tail) * exp(-24 * tail)
		frames.encode_s16(i * 2, roundi(clampf(sample * 0.3, -0.94, 0.94) * 32000 * smoothstep(0, 0.055, 0.43 - t)))
	wav.data = frames
	return wav

func star(d, p: Vector2, r: float, c: Color):
	p = p.round()
	d.draw_rect(Rect2(p - Vector2(2, r), Vector2(4, r * 2)), c)
	d.draw_rect(Rect2(p - Vector2(r, 2), Vector2(r * 2, 4)), c)
	d.draw_rect(Rect2(p - Vector2.ONE * 3, Vector2.ONE * 6), Color(Color.WHITE, c.a))

func draw_window(g):
	if g.room_clear or g.seal_locked or g.boss_link.strike_time > 0: return
	var waiting: bool = g.double_recharge > 0
	var lane: bool = g.star_lane.armed(g)
	if waiting:
		if not can_queue(g): return
	elif not lane and not ready(g): return
	var tint: Color = g.star_lane.SKY if lane else GOLD
	var remaining: float = g.star_lane.left / g.star_lane.WINDOW if lane else left / WINDOW
	var amount := clampf(1.0 - g.double_recharge / RESET if waiting else remaining, 0, 1)
	var d = g.draw_target
	for p: Vector2 in [g.player, g.double_position]:
		var at := (p - Vector2(0, 74)).round()
		var ink := Color("241930")
		d.draw_rect(Rect2(at + Vector2(-18, 12), Vector2(36, 5)), ink)
		d.draw_rect(Rect2(at + Vector2(-17, 13), Vector2(34 * amount, 3)), tint)
		if waiting and queued:
			var check := PackedVector2Array([at + Vector2(-7, 0), at + Vector2(-2, 5), at + Vector2(8, -6)])
			d.draw_polyline(check, ink, 7)
			d.draw_polyline(check, tint, 3)
		elif waiting:
			for sign_x in [-1, 1]:
				var dist := 6.0 + (1.0 - amount) * 11 if g.options84.skill_fx else 9.0
				star(d, at + Vector2(sign_x * dist, 0), 5, tint)
		else:
			var pulse := 6.0 * smoothstep(0.83, 1.0, amount) if g.options84.skill_fx else 0.0
			star(d, at, 8 + pulse, tint)

func draw(g):
	var d = g.draw_target
	draw_window(g)
	if age >= 0.48 or not g.options84.skill_fx or g.boss_link.strike_time > 0 or g.boss_release.broken > 0: return
	var t: = age / 0.48
	var a: = start - Vector2(0, 17)
	var b: = end - Vector2(0, 17)
	var side: = a.direction_to(b).orthogonal()
	var bright: = GOLD if full or paired else ICE
	var fade: = 1 - smoothstep(0.24, 1, t)
	if not rush.active and not rush.styled and a.distance_squared_to(b) > 64:
		for sign_x in [-1, 1]:
			var strand: = PackedVector2Array()
			for k in 25:
				var f: = k / 24.0
				var arc: float = sin(f * TAU) * sign_x * (24 if paired else 14) * sin(PI * t)
				strand.append(a.lerp(b, f) + side * arc)
			var tint: = bright if sign_x > 0 else color.lightened(0.2)
			d.draw_polyline(strand, Color(tint, 0.24 * fade), 10)
			d.draw_polyline(strand, Color(tint, 0.92 * fade), 3)
			var n: = mini(24, roundi(24 * minf(1, t * 1.6)))
			star(d, strand[n if sign_x > 0 else 24 - n], 10, Color(tint, fade))
	if paired:
		if caught > 0 and a.distance_to(b) > 110:
			reflection(d, a.lerp(b, 0.5), a.direction_to(b), t, fade)
		burst_ring(g, a, ICE, t)
		burst_ring(g, b, GOLD, t)
	if not rush.active and g.options84.particles > 0:
		for p in targets:
			var q: = p - Vector2(0, 16)
			if full: q = q.lerp(b, t * t) + side * sin(PI * t) * 16
			else: q.y -= t * 36
			star(d, q, 8 - 4 * t, Color(bright, fade))


func burst_ring(g, p: Vector2, tint: Color, t: float):
	var d = g.draw_target
	var radius := 34.0 + 72.0 * (1.0 - pow(1.0 - t, 3))
	var fade := 1.0 - smoothstep(0.12, 0.88, t)
	if fade <= 0: return
	for i in 4:
		var angle := i * PI / 2.0 + 0.42 * t
		var ray := Vector2.from_angle(angle)
		var tip := p + ray * radius
		var across := ray.orthogonal() * 5.0
		var along := ray * (9 + 12 * fade)
		d.draw_arc(p, radius, angle + 0.14, angle + 1.43, 16, Color(tint, 0.72 * fade), 2)
		d.draw_colored_polygon(PackedVector2Array([tip - along, tip + across, tip + along, tip - across]), Color(tint, fade))
		d.draw_line(tip - along * 0.55, tip + along * 0.55, Color("ffffef", fade), 2)
		if g.options84.particles > 0:
			var shard := p + ray.rotated(PI / 4) * (radius + 30 * t)
			star(d, shard, 7 * fade, Color(tint, fade))

func reflection(d, center: Vector2, dir: Vector2, t: float, fade: float):
	var radius: = 12.0 + 33.0 * sin(PI * t)
	for sign_x in [-1, 1]:
		var along: Vector2 = dir * sign_x
		var side: = along.orthogonal()
		var head: = center + along * (radius * 2.2)
		var tint: = ICE if sign_x < 0 else GOLD
		var flare: = PackedVector2Array([center, head, center + along * radius + side * 8, center + along * radius * 0.42 + side * 19])
		d.draw_colored_polygon(flare, Color(tint, 0.58 * fade))
		d.draw_line(center, head, Color(tint, fade), 4)
		star(d, head, 8, Color(tint, fade))
	const LAYERS: = [1.35, 1.0, 0.67]
	const TINTS: = [Color(GOLD, 0.24), GOLD, Color("fffdeb")]
	for layer in 3:
		var size: float = radius * LAYERS[layer]
		var points: = PackedVector2Array()
		for k in 8:
			points.append(center + Vector2.from_angle(k * PI / 4) * (size if k % 2 == 0 else size * 0.27))
		var tint: Color = TINTS[layer]
		d.draw_colored_polygon(points, Color(tint, fade * tint.a))
