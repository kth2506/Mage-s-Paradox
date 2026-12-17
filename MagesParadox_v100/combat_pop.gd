extends RefCounted

const MAX_COINS: = 18
const MAX_FALLS: = 26
const GOLD: = Color("ffe078")
var coins: Array[Dictionary] = []
var falls: Array[Dictionary] = []
var earned: = 0
var wallet_time: = 0.0
var chime_delay: = 0.0
var beat: = 0
var strike_delay: = 0.0
var contacts: = 0
const CONTACT_LIMIT: = 12
var rush_time: = 0.0
var rush_count: = 0
var pause_lock: = 0.0
var pending: = 0
var accent: = false

func reset():
	rush_time = 0
	rush_count = 0
	pause_lock = 0
	coins.clear()
	falls.clear()
	earned = 0
	wallet_time = 0
	chime_delay = 0
	strike_delay = 0
	contacts = 0
	pending = 0
	accent = false
	beat = 0


func sound(key: String) -> AudioStreamWAV:
	var wav: = AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var frames: = PackedByteArray()
	var length: float = {"strike": 0.12, "critical": 0.18, "unison": 0.42, "sweep": 0.32, "coin": 0.28, "chain": 0.38}[key]
	var count: = int(length * wav.mix_rate)
	frames.resize(count * 2)
	for i in count:
		var t: = float(i) / wav.mix_rate
		var sample: = 0.0
		if key in ["strike", "sweep"]:
			var low: = key == "sweep"
			var phase: = TAU * ((82 if low else 157) * t + 0.36 * (1 - exp(-100 * t)))
			sample = (sin(phase) + 0.2 * sin(phase * 2.03)) * exp( - t * (16 if low else 40))
			sample += 0.15 * sin(t * TAU * 480) * exp( - t * 95)
		if key == "chain":

			sample += 0.9 * sin(TAU * (78 * t + 1.6 * (1 - exp(-70 * t)))) * exp(-17 * t)
		if key in ["critical", "unison"]:

			var together: = key == "unison"
			var phase: = TAU * ((92 if together else 124) * t + 1.65 * (1 - exp(-86 * t)))
			sample = 0.94 * (sin(phase) + 0.23 * sin(phase * 2.01)) * exp( - t * (17 if together else 32))
			sample += 0.26 * sin(TAU * 651 * t + 1.8 * sin(4300 * t)) * exp( - t * 85)
			if together:
				sample += (0.34 * sin(TAU * 293.66 * t) + 0.26 * sin(TAU * 440.0 * t)) * minf(1, t * 55) * exp( - t * 10)
		if key in ["coin", "sweep", "chain"]:
			var notes: Array = [293.66, 369.99, 440.0, 587.33] if key == "chain" else [329.63, 493.88]
			for j in notes.size():
				var age: = t - 0.047 * j
				if age < 0: break
				var phase: float = TAU * notes[j] * age
				sample += 0.41 * (sin(phase) + 0.09 * sin(phase * 2.01)) * minf(1, age * 230) * exp( - age * 23)
		var envelope: = minf(1, t * 850) * minf(1, (length - t) * 125)
		frames.encode_s16(2 * i, roundi(clampf(sample * envelope, -1.9, 1.9) * 16200))
	wav.data = frames
	return wav

func strike(g, critical: bool):
	if strike_delay > 0: return
	beat = (beat + 1) % 4

	var played: bool = g.sfx("critical" if critical else "strike", [0.94, 1.0, 1.06, 1.0][beat])
	strike_delay = 0.25 if played else 0.105


func contact(g, e: Dictionary, spell: Dictionary, heading: Vector2, critical: bool):
	strike(g, critical)
	if critical:
		if g.options84.skill_fx: g.impact_pulse = maxf(g.impact_pulse, 0.6)
		if g.options84.hitstop and g.hit_pause_cd81 <= 0:
			g.hit_pause81 = maxf(g.hit_pause81, 0.045)
			g.hit_pause_cd81 = 0.35
	if not g.options84.skill_fx: return
	var axis: = heading.normalized()
	if axis.is_zero_approx():
		var source: Vector2 = g.double_position if spell.get("double", false) else g.player
		axis = source.direction_to(e.p)
	if axis.is_zero_approx(): axis = Vector2.RIGHT
	var point: Vector2 = e.p - Vector2(0, clampf(e.r, 12, 24))
	var radius: = 34.0 if critical else 25.0
	if e.boss:
		if not g.boss_release.recoil(axis, critical): return
		e.flash = maxf(e.get("flash", 0.0), 0.08 if critical else 0.055)
		var height: float = g.boss_release.head
		point = e.p - Vector2(0, height * 0.39) - axis * clampf(height * 0.23, 25, 56)
		radius *= 1.72
	else:
		if contacts >= CONTACT_LIMIT: return
		contacts += 1
	g.add_player_visual(point, spell.element, "impact", radius, 0.32 if critical else 0.24, axis, int(spell.get("power", 1)))
	var v: Dictionary = g.spell_visuals.back()
	v.critical = critical
	v.boss_contact = e.boss
	if not spell.get("past", false) and not spell.get("inherited", false): v.echo_style = spell.get("double", false)

func draw_contact(g, v: Dictionary, t: float, fade: float):
	var d = g.draw_target
	var axis: Vector2 = v.direction
	var rank: int = g.evolution.tier(v.power)
	var c: = Color(g.evolution.PALETTE[v.element][0])
	var tip: = Color(g.evolution.PALETTE[v.element][1])
	var travel: = 1.0 - pow(1.0 - t, 3)
	var p: Vector2 = (v.p + axis * travel * 7).round()
	var r: float = v.radius * (1.0 + rank * 0.06)
	var snap: = 1.0 - smoothstep(0.12, 0.67, t)
	if snap > 0.04:

		var spark: = GOLD if v.critical else tip
		if v.boss_contact:
			var extent: = Vector2.ONE * r * 1.12
			if g.options84.glow: d.draw_texture_rect(g.GLOW_ART, Rect2(p - extent, extent * 2), false, Color(c, 0.55 * snap * fade))
			var diamond: = PackedVector2Array()
			for i in 4: diamond.append(p + Vector2.from_angle(i * PI / 2) * r * snap * (0.32 if i % 2 else 0.24))
			d.draw_colored_polygon(diamond, Color(spark, fade))
		var tail: = p - axis * r * snap * 1.25
		d.draw_line(tail, p, Color(c, fade), 7)
		d.draw_line(tail, p, Color(Color.WHITE, fade), 2)
		for side in [-1, 1]:
			var ray: = axis.rotated(side * (1.03 if v.critical else PI / 2))
			var edge: = p + ray * r * snap
			var root: = ray.orthogonal() * r * 0.18 * snap
			d.draw_colored_polygon(PackedVector2Array([p - root, edge, p + root]), Color(spark, fade))
			d.draw_line(p, p.lerp(edge, 0.75), Color(Color.WHITE, fade), 3)
		g.MoonUI.glint(g, p, roundi(r * snap * 0.46), Color(Color.WHITE, fade))
	if g.options84.particles <= 0: return
	var count: = 3 + rank + (2 if v.critical else 0)
	for j in count:
		var ray: = axis.rotated(3.8 * (float(j) / (count - 1) - 0.5))
		var q: Vector2 = (p + ray * r * (0.3 + travel * (0.85 + 0.15 * (j % 3))) + Vector2.DOWN * r * t * t * 0.6).round()
		if v.critical or rank >= 2: d.draw_line(q - ray * 13 * snap, q, Color(c, fade), 3)
		g.evolution.glint(d, q, v.element, 3 + rank * 0.65, tip if j % 2 else c, fade)

func drop(g, p: Vector2, element: int, elite: bool, heading: = Vector2.ZERO):
	pending += 1
	accent = accent or elite
	if g.seal_locked: return
	if rush_time <= 0:
		rush_count = 0
		rush_time = 0.45
	rush_count += 1
	if rush_count == 8 and pause_lock <= 0 and g.options84.hitstop and not g.boss_spawned and not g.exit_open:
		g.hit_pause81 = maxf(g.hit_pause81, 0.052)
		pause_lock = 1.3
	if falls.size() >= MAX_FALLS: return
	var dir: Vector2 = g.player.direction_to(p) if heading.is_zero_approx() else heading
	if dir.is_zero_approx(): dir = Vector2.from_angle(pending * 2.4)
	falls.append({"p": p - Vector2(0, 12), "el": clampi(element, 0, 5), "age": 0.0, "elite": elite, "dir": dir, "index": rush_count})

func credit(g, p: Vector2, value: int):
	if value <= 0: return
	earned += value
	wallet_time = 0.95
	if g.options84.particles <= 0 or g.seal_locked: return
	for j in mini(value, 5):
		if coins.size() >= MAX_COINS: break
		var angle: = coins.size() * 2.4
		coins.append({"p": p, "v": Vector2(cos(angle) * 45, -45 + sin(angle) * 20), "age": -0.035 * j})

func tick(g, dt: float):
	contacts = 0
	rush_time = maxf(0, rush_time - dt)
	pause_lock = maxf(0, pause_lock - dt)
	strike_delay = maxf(0, strike_delay - dt)
	chime_delay = maxf(0, chime_delay - dt)
	wallet_time = maxf(0, wallet_time - dt)
	if wallet_time == 0: earned = 0
	if pending > 0:
		if pending >= 4 or accent:
			g.sfx("sweep", minf(1.4, 0.87 + 0.035 * pending))
		elif strike_delay <= 0: strike(g, false)
		pending = 0
		accent = false
	if g.seal_locked:
		rush_time = 0
		rush_count = 0
		coins.clear()
		falls.clear()
	for i in range(falls.size() - 1, -1, -1):
		falls[i].age += dt
		if falls[i].age >= 0.42: falls.remove_at(i)
	for i in range(coins.size() - 1, -1, -1):
		coins[i].age += dt
		if coins[i].age < 0.54: continue
		coins.remove_at(i)
		if chime_delay <= 0:
			g.sfx("coin", 1.0 + 0.02 * mini(earned, 8))
			chime_delay = 0.28

func draw_falls(g):
	var d = g.draw_target
	var dense: = falls.size() >= 8
	for f in falls:
		var t: float = f.age / 0.42
		var fade: = 1 - smoothstep(0.42, 1, t)
		var c: = Color(g.evolution.PALETTE[f.el][0])
		var travel: = 1 - pow(1 - t, 3)
		var dir: Vector2 = f.dir
		var size: float = (54 if f.elite else (32 if dense else 43)) * (1 + 0.24 * sin(t * PI)) * fade
		var p: Vector2 = f.p + dir * travel * 21 - Vector2(0, 38 * t)
		if size > 2 and ( not dense or f.elite or f.index % 2 == 0):
			g.evolution.spirit(g, p, f.el, 3 if f.elite else 1, size, fade)
		if g.options84.particles <= 0: continue
		var n: = 3 if dense or g.options84.particles == 1 else (7 if f.elite else 5)
		for j in n:
			var ray: = dir.rotated((j - (n - 1) * 0.5) * 2.2 / n)
			var q: Vector2 = f.p + ray * (9 + (46 + 12 * (j % 2)) * travel) + Vector2(0, 53 * t * t - 39 * t)
			var tint: = GOLD if f.elite or (dense and j == 1) else c
			if t < 0.5: d.draw_line(q - ray * 18 * (1 - t * 2), q, Color(tint, 0.65 * fade), 3)
			d.draw_rect(Rect2(q.round() - Vector2(3, 3), Vector2(6, 6)), Color(tint, fade))
			d.draw_rect(Rect2(q.round() - Vector2(1, 3), Vector2(2, 2)), Color(Color.WHITE, fade))

func draw(g):
	var d = g.draw_target
	for item in coins:
		if item.age < 0: continue
		var t: float = item.age / 0.54
		var p: Vector2 = item.p.lerp(g.player - Vector2(0, 20), smoothstep(0.29, 1, t)) + item.v * sin(t * PI)
		var width: = roundf(2 + 5 * absf(cos(t * TAU * 1.5)))
		p = p.round()
		for side in [-1, 1]:
			var half: float = width + 2 if side < 0 else width
			var ink: = Color("673443") if side < 0 else GOLD
			d.draw_rect(Rect2(p - Vector2(half, 5), Vector2(2 * half, 10)), ink)
			d.draw_rect(Rect2(p - Vector2(maxf(1, half - 2), 7 - side), Vector2(maxf(1, half - 2) * 2, 14 - 2 * side)), ink)
		d.draw_rect(Rect2(p + Vector2( - width + 1, 3), Vector2(width * 2 - 2, 2)), Color("e78a33"))
		d.draw_rect(Rect2(p - Vector2(1, 4), Vector2(2, 7)), Color("c37a33"))
		d.draw_rect(Rect2(p - Vector2(width - 1, 4), Vector2(2, 3)), Color("fffbe2"))

func wallet(g):
	if wallet_time <= 0 or not g.options84.numbers: return
	var a: = smoothstep(0, 0.22, wallet_time)
	var bump: = maxf(0, wallet_time - 0.76) * 16
	g.text_center_fit(Vector2(96, 111 - bump), "+%d" % earned, 43, 14, Color(GOLD, a))
