extends RefCounted


var slots: = {}
var highlights: = {}


var transfer: = {}
var awaiting_cast: = {}
const TRAVEL: = 0.34

func reset():
	slots.clear()
	highlights.clear()
	transfer.clear()
	awaiting_cast.clear()

func picked(g, card: Dictionary, rect: Rect2, general: bool):
	transfer.clear()
	var key: Variant
	if general:
		key = card.kind
	else:
		key = g.spells.size() - 1 if card.kind == "unlock" else int(card.get("slot", -1))
		if key < 0: return
		awaiting_cast[key] = g.spells[key]
	highlights[key] = 0.0
	if g.options84.particles > 0 and not g.seal_locked:
		transfer = {"key": key, "start": rect.get_center() + Vector2(0, rect.size.y * 0.24), "age": 0.0}

func draw_transfer(g):
	if transfer.is_empty() or g.seal_locked or g.options84.particles == 0: return
	var key = transfer.key
	var end: Vector2
	var card: Dictionary
	var spell: Dictionary
	var tint: Color
	if key is int:
		if key >= g.spells.size() or slots.has(key): return
		end = g.CombatHUD.slot(key, g.spells.size()).get_center() - Vector2(0, 9)
		spell = g.spells[key]
		tint = Color(g.bloom.INK[spell.element])
	else:
		for i in g.general_slots.size():
			if g.general_slots[i].kind == key:
				card = g.general_slots[i]
				end = g.CombatHUD.general_center(i, g.general_slots.size()) - Vector2(0, 6)
				break
		if card.is_empty() or g.upgrade_icon(card) < 0: return
		tint = Color(card.color)
	var t: float = transfer.age / TRAVEL
	var start: Vector2 = transfer.start
	var bend: = Vector2(0, 81)
	var p: = start.lerp(end, t) - bend * sin(PI * t)
	var alpha: = 1.0 - smoothstep(0.74, 1, t)
	var d = g.draw_target
	for j in 5:
		var f: = maxf(0, t - 0.046 * (j + 1))
		var q: = start.lerp(end, f) - bend * sin(PI * f)
		g.MoonUI.glint(g, q, 6 - j, Color(tint, alpha * (0.9 - j * 0.16)))
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2.ONE * 41, Vector2.ONE * 82), false, Color(tint, 0.6 * alpha))
	var radius: = 20 - 7 * t
	d.draw_circle(p, radius, Color("171329", alpha))
	d.draw_circle(p, radius, Color(GOLD, alpha), false, 2)
	if key is int:
		g.draw_skill_icon(p, spell.element, spell.shape, 2 * radius, Color(Color.WHITE, alpha))
	else:
		d.draw_texture_rect_region(g.upgrade_atlas(card), Rect2(p - Vector2.ONE * radius, Vector2.ONE * radius * 2), g.icon_cell(g.upgrade_icon(card)), Color(Color.WHITE, alpha))


func consume_cast(g, spell: Dictionary) -> bool:
	if awaiting_cast.is_empty(): return false
	for index in awaiting_cast.keys():
		if is_same(awaiting_cast[index], spell):
			awaiting_cast.erase(index)
			return g.options84.skill_fx and g.options84.particles > 0 and not g.seal_locked
	return false

func first_cast(g, v: Dictionary, t: float, fade: float):
	var tip: = GOLD.lerp(Color(g.bloom.INK[v.element]), 0.32)
	var bolt: bool = v.kind == "cast"
	var n: = 5 if bolt else 8
	var r: float = v.radius * (0.53 + 0.47 * t if v.kind == "orbit" else 0.78 + 0.22 * smoothstep(0, 0.25, t))
	var growing: = v.has("from_radius")
	if growing: r = lerpf(v.from_radius, v.radius, smoothstep(0.05, 0.58, t))
	for i in n:
		var angle: = i * TAU / n + (0.0 if growing else 0.65 * t)
		var axis: = Vector2.from_angle(angle)
		var p: Vector2 = v.p + axis * r
		if growing and r > v.from_radius:
			g.draw_target.draw_line(v.p + axis * v.from_radius, p, Color(tip, fade), 3)
		if bolt: p = v.p + v.direction.rotated((i - 2) * 0.42) * (14 + t * 66)
		var w: = 3.0 + 4.0 * sin(PI * t)
		g.evolution.glint(g.draw_target, p, 4 if i % 2 == 0 else v.element, w, tip, fade)
		g.draw_target.draw_rect(Rect2(p.round() - Vector2.ONE * 1.5, Vector2.ONE * 3), Color(Color.WHITE, fade))


func highlight(g, box: Rect2, key: Variant):
	if not highlights.has(key): return
	var age: float = highlights[key]
	var alpha: = 1.0 - smoothstep(0.5, 1.0, age)
	g.cute_panel(box.grow(2), Color(GOLD, 0.16 * alpha), Color(GOLD, alpha), 11, 2)
	var p: = box.position + Vector2(box.size.x / 2, -6 - 5 * sin(PI * age))
	g.draw_target.draw_colored_polygon(PackedVector2Array([p + Vector2(-6, -6), p + Vector2(6, -6), p]), Color(GOLD, alpha))

const GOLD: = Color("ffda84")

func award(g, slot: int, spell: Dictionary):
	var rank: int = g.evolution.tier(spell.power)
	slots[slot] = {"age": 0.0, "rank": rank, "el": int(spell.element), "power": int(spell.power)}
	g.sfx("coronation" if rank == 4 else "evolve")

func tick(dt: float):
	if not transfer.is_empty():
		transfer.age += dt
		if transfer.age >= TRAVEL: transfer.clear()
	for key in highlights.keys():
		highlights[key] += dt
		if highlights[key] >= 1.0: highlights.erase(key)
	for index in slots.keys():
		var fx: Dictionary = slots[index]
		fx.age += dt
		if fx.age >= (1.65 if fx.rank == 4 else 0.94): slots.erase(index)


func melody(final: bool, fusion: bool = false) -> AudioStreamWAV:
	var sound: = AudioStreamWAV.new()
	sound.mix_rate = 22050
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	var notes: = [523.25, 659.25, 783.99, 1046.5] if final else [659.25, 880.0]
	if fusion: notes = [392.0, 493.88, 587.33, 783.99, 987.77, 1174.66]
	var frames: = PackedByteArray()
	frames.resize(2 * int(sound.mix_rate * (1.45 if fusion else (0.92 if final else 0.48))))
	for i in range(frames.size() / 2):
		var sample: = 0.0
		for n in notes.size():
			var t: = float(i) / sound.mix_rate - n * (0.15 if fusion else 0.079)
			if t < 0: break
			var a: float = t * TAU * notes[n]
			var envelope: = minf(1, t * 170) * exp( - t * (8 if final or fusion else 13))
			sample += (sin(a) + 0.22 * sin(2.006 * a) + 0.06 * sin(3 * a)) * envelope
		frames.encode_s16(i * 2, roundi(sample * 10800))
	sound.data = frames
	return sound

func preview(g, p: Vector2, skill: Dictionary, power: int, focused: bool):
	var el: int = skill.element
	var before: int = g.evolution.tier(skill.power)
	var after: int = g.evolution.tier(power)
	var tint: = Color(g.bloom.INK[el])
	var edge: = GOLD if after == 4 else tint
	var left: = p + Vector2(-65, 0)
	var right: = p + Vector2(56, 0)
	var phase: float = g.anim_time * 4.0 + el
	var d = g.draw_target
	g.cute_panel(Rect2(p - Vector2(121, 40), Vector2(242, 80)), Color("14152d", 0.75), Color(edge, 0.26), 24, 1)
	d.draw_circle(left, 28, Color(tint, 0.09))
	g.evolution.spirit(g, left + Vector2(0, 3), el, before, [100, 86, 72, 66][mini(3, before)], 0.93)
	for j in 2:
		var at: = p + Vector2(-16 + j * 11 + 2 * sin(phase), 0)
		d.draw_polyline(PackedVector2Array([at - Vector2(6, 7), at, at + Vector2(-6, 7)]), Color(edge, 0.55 + j * 0.44), 3)
	d.draw_circle(right, 37, Color(edge, 0.14))
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(right - Vector2.ONE * 52, Vector2.ONE * 104), false, Color(tint, 0.46))
	var scale: = 1.07 if focused else 1.0
	g.evolution.spirit(g, right + Vector2(0, (13 if after == 4 else 4) + 2 * sin(phase)), el, after, (78 if after == 4 else 90) * scale, 1)
	for j in (6 if after == 4 else 3):
		var angle: = j * PI + 0.54 * (j - 2)
		var point: = right + Vector2.from_angle(angle) * Vector2(50, 32)
		g.evolution.glint(d, point, 4, 3 + 1.5 * sin(phase + 2 * j), edge, 0.9)

func slot_fx(g, index: int, box: Rect2):
	if not slots.has(index): return
	var fx: Dictionary = slots[index]
	var t: float = fx.age
	var final: bool = fx.rank == 4
	var duration: = 1.65 if final else 0.94
	var alpha: = 1 - smoothstep(duration - 0.26, duration, t)
	var edge: = GOLD if final else Color(g.bloom.INK[fx.el])
	var x: = box.get_center().x
	var d = g.draw_target
	g.cute_panel(box.grow(3), Color.TRANSPARENT, Color(edge, alpha), 14, 2)
	var rise: = smoothstep(0, 0.25, t)
	var fall: = smoothstep(duration - 0.32, duration, t)
	var p: = Vector2(x, 598 - 29 * rise + 29 * fall + 3 * sin(7 * t))
	var width: float = ((72 if slots.size() > 1 else 80) if final else 58) * (0.6 + 0.4 * rise + 0.12 * sin(PI * rise))
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2.ONE * 51, Vector2.ONE * 102), false, Color(edge, 0.55 * alpha))
	g.evolution.spirit(g, p, fx.el, fx.rank, width, alpha)
	var count: int = [4, 8, 12][int(g.options84.particles)] if final else 4
	for i in count:
		var q: = fmod(t * 1.2 + float(i) / count, 1.0)
		var point: = Vector2(x + sin(i * 2.4 + q * 2.0) * 33, 624 - 103 * q)
		g.evolution.glint(d, point, 4 if i % 2 == 0 else fx.el, 2.8, edge, alpha * sin(PI * q))
	var label: String = g.bloom.NAMES[fx.el] if final and slots.size() == 1 else ("개화" if final else "Lv.%d" % fx.power)
	var size: = 110 if final and slots.size() == 1 else 64
	g.cute_panel(Rect2(x - size * 0.5, 595, size, 24), Color("17142d", alpha), Color(edge, alpha), 12, 1)
	g.text_center_fit(Vector2(x, 612), label, size - 6, 14, Color(edge, alpha))



func practice_target(g, point: Vector2, phase: float, hit: float, power: bool):
	var d = g.draw_target
	var lift: = hit * (10.0 if power else 4.0)
	d.draw_set_transform((point + Vector2(lift * 0.65, 12 - lift)).round(), lift * 0.03, Vector2(-1, 1))
	g.lantern_mobs.draw(d, "Rat", 0.51, phase * TAU, 0, Color.WHITE.lerp(Color(2, 1.7, 1.25), hit))
	d.draw_set_transform(Vector2.ZERO)


func first_preview(g, p: Vector2, spell: Dictionary, card: Dictionary, animate: = true):
	var power: bool = card.kind == "power"
	var el: int = spell.element
	var tint: Color = g.COLORS[el].lightened(0.25)
	var edge: = GOLD if power else tint
	var phase: = fposmod(float(g.anim_time) * 0.85, 1.0) if animate and g.options84.skill_fx else 0.36
	var progress: = smoothstep(0.05, 0.68, phase)
	var hit: = sin(PI * smoothstep(0.54, 0.94, phase))
	var d = g.draw_target
	g.cute_panel(Rect2(p - Vector2(120, 44), Vector2(240, 88)), Color("13132e"), Color(edge, 0.35), 21, 1)
	var mage: = p + Vector2(-78, 25)
	var center: = p + Vector2(23, 0)
	if spell.shape == "Orbit": mage.x = center.x
	var after: Dictionary = spell.duplicate()
	after.power = mini(g.SPELL_POWER_CAP, spell.power + (card.value if power else 1))
	if not power: after[card.value] = int(spell.get(card.value, 0)) + 1
	if spell.shape == "Bolt":
		var count: int = g.bolt_count(after)
		var spacing: = minf(34.0, 58.0 / maxi(1, count - 1))
		var size_boost: bool = not power and card.value == "size_bonus"
		var width: = minf(36.0 if size_boost else 29.0, spacing * 0.88)
		for j in count:
			var offset: float = (j - (count - 1) * 0.5) * spacing
			var start: = p + Vector2(-54, offset * 0.65)
			var end: = p + Vector2(73, offset)
			if count <= 2: practice_target(g, end + Vector2(12, 0), phase, hit, power)
			d.draw_line(start, end, Color(edge, 0.23), 2)
			var at: = start.lerp(end, 0.23 + 0.77 * progress)
			var tail: = at.lerp(start, 0.52)
			if power: d.draw_line(tail, at, Color(GOLD, 0.23), 12)
			d.draw_line(tail, at, Color(edge, 0.75), 6 if power else 3)
			var rank: int = g.evolution.tier(after.power)
			if rank == 4 and j != count / 2: rank = 2

			var span: float = width * [3.2, 2.55, 1.85, 1.35, 1.26][rank]
			g.evolution.spirit(g, at + Vector2(0, 2), el, rank, span, 1.0 - smoothstep(0.61, 0.72, phase))
			if hit > 0:
				g.twin.star(d, end, hit * (19 if power else 10), Color(edge, hit))
				if power and count <= 2:
					for sign_y in [-1, 1]:
						var dir: = Vector2(-0.7, sign_y)
						d.draw_line(end + dir * 8, end + dir * (8 + 12 * hit), Color(GOLD, hit), 3)
	else:
		var radius: float = g.spell_radius(spell)


		var extent: float = 38.0 * g.spell_radius(after) / (radius + g.spell_size_step(spell.shape))
		var inner: float = extent * radius / g.spell_radius(after)
		var reach: = lerpf(inner, extent, progress)
		d.draw_circle(center, reach, Color(edge, 0.14 + hit * 0.14))
		d.draw_arc(center, inner, 0, TAU, 40, Color(tint, 0.45), 1.5)
		d.draw_arc(center, reach, 0, TAU, 40, edge, 3 if power else 2)
		practice_target(g, center + Vector2(39, 0), phase, hit, power)
		if hit > 0: g.twin.star(d, center + Vector2(reach, 0), hit * (18 if power else 9), Color(edge, hit))
		for k in 4:
			var angle: = k * PI / 2 + phase * PI / 2
			g.twin.star(d, center + Vector2.from_angle(angle) * reach, 7 if power else 5, edge)
		if spell.shape == "Field":
			var rank: int = g.evolution.tier(after.power)
			g.evolution.spirit(g, center + Vector2(0, 3), el, rank, [101, 86, 72, 57, 48][rank], 1.0)
		else: g.draw_skill_icon(p - Vector2(66, 0), el, spell.shape, 52)
	d.draw_set_transform(mage, 0, Vector2.ONE * 0.84)
	g.draw_moon_mage(2 if phase < 0.35 else 3, 0, Color.WHITE)
	d.draw_set_transform(Vector2.ZERO)
