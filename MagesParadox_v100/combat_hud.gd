extends RefCounted


const INK: = Color("16132c")
const WELL: = Color("0c0a20")
const GOLD: = Color("ffdb94")
const IVORY: = Color("fff5de")
const ROSE: = Color("f65372")
const SKY: = Color("63ccff")
const JADE: = Color("84f1d2")
const PORTRAIT: = Rect2(81, 193, 270, 200)

static func panel(g, r: Rect2, edge: Color, base: = INK, radius: = 16):
	g.cute_panel(Rect2(r.position + Vector2(0, 3), r.size), Color("080622b0"), Color.TRANSPARENT, radius, 0)
	g.cute_panel(r, base, edge, radius, 1)
	g.cute_panel(r.grow(-3), Color.TRANSPARENT, Color(edge, 0.2), radius - 3, 1)


static func pixels(width: float, fraction: float) -> float:
	if fraction <= 0: return 0.0
	if fraction >= 1: return width
	return clampf(roundf(width * fraction), 1.0, width - 1)

static func gauge(g, r: Rect2, fraction: float, tint: Color, chip: = 0.0):
	var d = g.draw_target
	var w: = pixels(r.size.x, fraction)
	var trail: = pixels(r.size.x, chip)
	var height: = r.size.y
	var radius: = mini(5, int(height / 2))
	g.cute_panel(r.grow(2), WELL, Color("52415f"), radius + 2, 1)
	g.cute_panel(r, Color("352c4c"), Color.TRANSPARENT, radius, 0)
	if trail > w:
		g.cute_panel(Rect2(r.position, Vector2(trail, height)), Color("ffce8e"), Color.TRANSPARENT, radius, 0)
	if w <= 0: return
	g.cute_panel(Rect2(r.position, Vector2(w, height)), tint.darkened(0.29), Color.TRANSPARENT, radius, 0)
	g.cute_panel(Rect2(r.position, Vector2(w, height - 2)), tint, Color.TRANSPARENT, radius, 0)
	if w > 10 and height >= 8:
		d.draw_rect(Rect2(r.position + Vector2(4, 1), Vector2(w - 8, 2)), Color("ffffff4a"))
	if w > 6 and w < r.size.x:
		d.draw_rect(Rect2(r.position + Vector2(w - 3, 2), Vector2(2, height - 4)), tint.lightened(0.64))



static func loss_chip(g, health: float) -> float:
	if g.feedback.loss_left <= 0 or g.feedback.guarded: return health
	var hold: = smoothstep(0, 0.75, g.feedback.loss_left / g.feedback.LOSS_TIME)
	return minf(1, health + hold * g.feedback.loss_total / maxf(1, g.max_hp))

static func player(g):
	var d = g.draw_target
	var health: = clampf(float(g.hp) / maxf(1, g.max_hp), 0, 1)
	var critical: = health <= 0.25
	var pulse: float = 0.5 + 0.5 * sin(g.anim_time * 5) if critical and g.options84.glow else 0.0
	var edge: = ROSE.lerp(Color("ffb78b"), pulse) if critical else Color("c19e79")
	panel(g, Rect2(30, 11, 307, 74), edge)

	var p: = Vector2(49, 45)
	g.MoonUI.medallion(g, p, 34, edge if critical else GOLD, true)
	d.draw_circle(p, 30, Color("42335e"))
	d.draw_texture_rect_region(g.MOON_MAGE, Rect2(16, 19, 59, 45), PORTRAIT)
	g.MoonUI.glint(g, p + Vector2(-22, -24), 4, IVORY)
	var rising: bool = g.levelup_fx > 0
	g.cute_panel(Rect2(17, 64, 64, 22), GOLD if rising else Color("281932"), edge, 10, 1)
	g.text_center_fit(Vector2(49, 80), "Lv.%d" % g.level, 58, 15, INK if rising else GOLD)
	d.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(86, 14, 25, 25), g.icon_cell(g.UPGRADE_ICON_KEYS.find("leech")))
	g.label_fit(Vector2(114, 32), "HP   %d / %d" % [ceili(maxf(0, g.hp)), ceili(g.max_hp)], 150, 17, Color("ff969f") if critical else IVORY)
	if g.shield_hp > 0:
		d.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(255, 15, 22, 22), g.icon_cell(g.UPGRADE_ICON_KEYS.find("guard")))
		g.label_fit(Vector2(277, 32), "+%d" % ceili(g.shield_hp), 53, 16, JADE)
	gauge(g, Rect2(93, 37, 230, 11), health, ROSE.lerp(Color("ff895c"), pulse), loss_chip(g, health))
	experience(g, Vector2(114, 65))

static func card_experience(g):
	panel(g, Rect2(56, 32, 264, 42), Color("826d83"))
	experience(g, Vector2(96, 53))

static func experience(g, origin: Vector2):
	var stars = g.xp_stars
	var needed: float = g.needed()
	var total: float = g.xp_progress()
	var fraction := clampf(total / needed, 0.0, 1.0)
	var ready := total >= needed
	var bar := Rect2(origin - Vector2(0, 5), Vector2(124, 10))
	var caption: String = stars.progress(g)
	var number_width := 79.0
	if ready:
		# Don't use the XP fill as a second clock during the tutorial.
		bar = Rect2(origin - Vector2(0, 10), Vector2(98, 20))
		g.cute_panel(bar, GOLD, Color.TRANSPARENT, 6, 0)
		g.text_center_fit(bar.get_center() + Vector2(0, 5), stars.waiting(g), 94, 14, INK)
		number_width += 26
	else:
		gauge(g, bar, fraction, SKY)
	var size := fit_size(g, caption, number_width, 16)
	g.text_center_fit(origin + Vector2(210 - number_width / 2, 5), caption, number_width, size, GOLD if ready else IVORY)
	var pulse: = 0.0
	if stars.pulse_left > 0 and total > stars.start_xp and g.options84.skill_fx:
		var t: float = 1.0 - stars.pulse_left / stars.PULSE_TIME
		pulse = sin(PI * pow(t, 0.65))
		var left: = pixels(bar.size.x, stars.start_xp / needed)
		var right: = pixels(bar.size.x, fraction)
		if not ready and right > left:
			var streak: = Rect2(bar.position + Vector2(left, 1), Vector2(right - left, bar.size.y - 2))
			g.cute_panel(streak, Color("befff7", 0.86 * pulse), Color.TRANSPARENT, 3, 0)
			if g.options84.glow:
				var tip: = streak.position + Vector2(streak.size.x * ease(t, 0.42), 3)
				g.MoonUI.glint(g, tip, roundi(6 * pulse), Color(IVORY, pulse))
	var icon := origin - Vector2(16, 0)
	if ready or g.levelup_fx > 0:
		g.draw_target.draw_texture_rect(stars.sprites[4 + int(pulse > 0.5)], Rect2(icon - Vector2(14, 11), Vector2(27, 22)), false)
	else:
		g.draw_target.draw_texture_rect_region(stars.sprites[0], Rect2(icon - Vector2(9, 10), Vector2(19, 19)).grow(roundi(2 * pulse)), Rect2(5, 6, 13, 13))


static func fit_size(g, value: String, width: float, size: int) -> int:
	var length: float = g.font.get_string_size(g.ui_text(value), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if length <= width: return size
	return maxi(12, floori(size * width / length))

static func boss(g, title: String, element: int, thresholds: Array, health: float, percent: int, accent: Color):
	var d = g.draw_target
	var locked: bool = g.seal_locked
	var fill: = SKY if locked else (Color("ffad4e") if g.boss_exposure > 0 else Color("f26b55"))
	var rim: = accent.lerp(GOLD, 0.16)
	panel(g, Rect2(394, 11, 492, 65), rim, INK.lerp(fill, 0.08), 19)
	for side in [-1, 1]:
		var cap: = Vector2(640 + side * 246, 43)
		d.draw_line(cap, cap + Vector2(side * 18, 0), rim, 2)
		g.MoonUI.glint(g, cap, 7, rim)
		g.MoonUI.glint(g, cap + Vector2(side * 18, 0), 3, GOLD)
	var symbol: = Vector2(426, 32)
	if g.crown.id >= 0: g.crown.stamp(g, g.crown.id, symbol, 29, 1)
	elif g.endless_mode: g.tower_echo.stamp(g, g.tower_echo.region(g.tower_floor()), symbol, 25)
	var phase: int = g.boss_phase + (0 if locked else 1)
	var phase_label: = ("Phase %d/%d" if g.options84.english else "%d단계 / %d") % [phase, thresholds.size() + 1]
	g.text_center_fit(Vector2(485, 38), phase_label, 89, 15, rim)
	var size: = fit_size(g, title, 221, 21)
	g.text_center_fit(Vector2(640, 32 + roundi(size * 0.35)), title, 221, size, IVORY)
	if locked:
		d.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(760, 19, 26, 26), g.icon_cell(g.UPGRADE_ICON_KEYS.find("guard")))
	g.text_center_fit(Vector2(812, 39), "%d%%" % percent, 53, 19, IVORY)
	g.draw_skill_icon(Vector2(855, 32), element, "", 32)
	var bar: = Rect2(414, 50, 452, 14)
	gauge(g, bar, health, fill, g.boss_health_trail)
	for i in thresholds.size():
		var p: = Vector2(bar.position.x + roundf(bar.size.x * thresholds[i]), bar.get_center().y)
		var active: bool = locked and i == g.boss_phase - 1
		if i < g.boss_phase and not active: continue
		d.draw_rect(Rect2(p - Vector2(2, 8), Vector2(4, 16)), WELL)
		var jewel: = SKY if active else GOLD
		var shape: = PackedVector2Array([p + Vector2(0, -9), p + Vector2(6, 0), p + Vector2(0, 9), p - Vector2(6, 0), p + Vector2(0, -9)])
		d.draw_colored_polygon(shape, WELL)
		d.draw_polyline(shape, jewel, 1.5, true)
		g.MoonUI.glint(g, p, 4 if active else 2, IVORY)

const HOURGLASS: = [
	"ggggggggg",
	".v.....v.",
	".vgwwwgv.",
	"..vgggv..",
	"...vgv...",
	"....g....",
	"...vgv...",
	"..v.g.v..",
	".v.ggg.v.",
	".vggwggv.",
	"aaaaaaaaa"]



static func strike(g):
	var link = g.boss_link
	var d = g.draw_target
	var hit: float = link.strike_weight() if g.options84.skill_fx else 0.0
	var show_damage: bool = g.options84.numbers and link.strike_damage > 0
	var title: = "Twin strike" if g.options84.english else "협공"
	var extra: String = ("+%.1fs" if g.options84.english else "+%.1f초") % link.BONUS_TIME
	panel(g, Rect2(462, 83, 356, 41), JADE.lerp(IVORY, hit), INK.lerp(JADE, 0.1 + 0.14 * hit), 17)
	var shift: = roundf(5 * hit)
	d.draw_texture_rect_region(g.MOON_MAGE, Rect2(463 + shift, 84, 44, 37), g.MAGE_REGIONS[0])
	g.echo_art.draw(d, Rect2(773 - shift, 84, -44, 37))
	var middle: = Vector2(640, 106)
	if show_damage:
		var amount: = str(maxi(1, roundi(link.strike_damage)))
		g.text_center_fit(middle - Vector2(80, 0), title, 98, 18, IVORY)
		g.text_center_fit(middle + Vector2(6, 1), amount, 70, fit_size(g, amount, 70, 22 + roundi(hit * 5)), GOLD)
	else:
		g.text_center_fit(middle - Vector2(52, 0), title, 105, 20, IVORY)
	var clock: = middle + Vector2(58 if show_damage else 23, -7)
	g.seal_art.tile(d, "strike_time", HOURGLASS, clock, 1.5)
	g.text_center_fit(clock + Vector2(40, 7), extra, 60, 18, JADE)
	var peak: = maxf(g.boss_release.exposure_peak, g.boss_exposure)
	var meter: = Rect2(526, 113, 228, 5)
	g.draw_hud_resource(meter, g.boss_exposure / peak, GOLD)
	var end: = pixels(meter.size.x, g.boss_exposure / peak)
	var start: = pixels(meter.size.x, (g.boss_exposure - link.BONUS_TIME) / peak)
	if end > start:
		d.draw_rect(Rect2(meter.position + Vector2(start, 0), Vector2(end - start, 5)), JADE)
		d.draw_rect(Rect2(meter.position + Vector2(start, -1), Vector2(2, 7)), IVORY)

static func general_center(index: int, count: int) -> Vector2:
	return Vector2(801.5 + (index - (count - 1) * 0.5) * 23, 630)

static func slot(index: int, count: int) -> Rect2:
	return Rect2(744 - (count - index) * 73, 651, 62, 59)

static func dock(g):
	var first: = slot(0, g.spells.size()).position.x
	var end: float = g.HUD_MAGIC.end.x if g.touch.enabled or g.room_clear else g.HUD_SWAP.end.x
	panel(g, Rect2(first - 8, 645, end - first + 14, 71), Color("a68672"), Color("151129ef"), 19)
	for i in range(1, g.spells.size()):
		var p: = slot(i, g.spells.size()).position + Vector2(-5, 30)
		g.draw_target.draw_line(p - Vector2(0, 18), p + Vector2(0, 18), Color("5c4764"), 1)
		g.MoonUI.glint(g, p, 3, Color("cba779"))

static func spell_slot(g, box: Rect2, index: int, sp: Dictionary):
	var d = g.draw_target
	var p: = box.position + Vector2(31, 22)
	var tone: Color = g.COLORS[sp.element]
	var full: bool = sp.power >= g.SPELL_POWER_CAP
	var edge: = GOLD if full else tone
	var progress: = clampf(1.0 - float(sp.clock) / g.cast_period85(sp.power), 0, 1)
	d.draw_circle(p, 23, INK.lerp(tone, 0.13), true, -1, true)
	d.draw_arc(p, 22, - PI / 2, TAU - PI / 2, 40, Color("514160"), 3, true)
	if progress > 0:
		d.draw_arc(p, 22, - PI / 2, TAU * progress - PI / 2, 40, edge, 2.5, true)
	g.draw_skill_icon(p, sp.element, sp.shape, 41)
	var num: = box.position + Vector2(6, 8)
	g.text_center_fit(num + Vector2(0, 5), str(index + 1), 16, 13, edge.lightened(0.4))
	g.cute_panel(Rect2(p + Vector2(-22, 22), Vector2(44, 17)), INK.lerp(edge, 0.17), Color.TRANSPARENT, 8, 0)
	g.text_center_fit(p + Vector2(0, 35), "Lv.%d" % sp.power, 42, 14, GOLD if full else IVORY)
	if full:
		for pip in g.bloom.INTERVAL:
			var lit: bool = pip < int(sp.get("petals", 0)) or g.elapsed < sp.get("bloom_flash_until", 0.0)
			var dot: = box.position + Vector2(58, 8 + pip * 9)
			d.draw_circle(dot, 3.5, Color("483650"))
			d.draw_circle(dot, 2.5, GOLD if lit else Color("83708c"))

static func action(g, box: Rect2, active: bool, tint: Color, key: String, status: String, bar: bool):
	var hot: bool = g.state == "play" and not g.touch.enabled and box.has_point(g.ui_cursor.position)
	var color: = tint if active else Color("776b98")
	var fill: = INK.lerp(tint, 0.24 if hot else (0.14 if active else 0.05))
	g.cute_panel(box, fill, color, 13, 2 if active else 1)
	var x: = box.position.x + 48 + (box.size.x - 48) * 0.5
	var width: = box.size.x - 52
	var pos: = Vector2(roundf(x), box.position.y + (16 if bar else 19))
	if g.touch.enabled:
		g.text_center_fit(pos + Vector2(0, 5), key, width, 14, IVORY)
	else:
		var w: = clampf(g.font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 15, 26, width)
		g.cute_panel(Rect2(pos - Vector2(w * 0.5, 10), Vector2(w, 19)), tint if active else Color("4e4569"), Color.TRANSPARENT, 6, 0)
		g.text_center_fit(pos + Vector2(0, 4), key, w - 6, 13, INK if active else IVORY)
	var size: = fit_size(g, status, width, 16)
	g.text_center_fit(pos + Vector2(0, 20 + roundi(size * 0.35)), status, width, size, tint)
	if hot: g.draw_hover_rim(box, 13, active)

static func echo(g, spell: Dictionary, key: String, status: String, tint: Color, show_aim: = false):
	var ready: bool = g.double_recharge <= 0
	var box: Rect2 = g.HUD_SWAP
	if show_aim:
		g.cute_panel(box, INK.lerp(tint, 0.12), tint, 13, 2)
		for i in 2:
			var at: = box.position + Vector2(59, 14 + i * 21)
			var color: = JADE if i == 0 else tint
			g.cute_panel(Rect2(at - Vector2(11, 9), Vector2(22, 18)), color, Color.TRANSPARENT, 5, 0)
			g.text_center_fit(at + Vector2(0, 5), "Q" if i == 0 else "R", 20, 14, INK)
			var label: = ("Aim" if g.options84.english else "조준") if i == 0 else status
			g.text_center_fit(at + Vector2(43, 5), label, 58, fit_size(g, label, 58, 15), color)
		if box.has_point(g.ui_cursor.position): g.draw_hover_rim(box, 13, true)
	else: action(g, box, ready, tint, key, status, true)
	g.echo_art.draw(g.draw_target, Rect2(box.position + Vector2(5, 7), Vector2(46, 39)), 0, Color.WHITE if ready else Color("9a98b7"))
	var bar: = Rect2(box.position + Vector2(12, 47), Vector2(118, 5))
	if g.twin.ready(g):
		gauge(g, bar, g.twin.left / g.twin.WINDOW, g.twin.GOLD)
	elif g.star_lane.ready(g):
		gauge(g, bar, g.star_lane.left / g.star_lane.WINDOW, g.star_lane.SKY)
	else:
		gauge(g, bar, 1.0 - g.double_recharge / (g.SWAP_COOLDOWN * g.tower_echo.cooldown_factor), g.rhythm.SKY if g.rhythm.return_left > 0 else tint)
	var preview: int = g.swap_path.projected_charge(g)
	var point: = box.position + Vector2(20, -6)
	g.cute_panel(Rect2(point - Vector2(11, 7), Vector2(22 + (g.ECHO_CAPACITY - 1) * 14, 14)), INK, Color("846c89"), 7, 1)
	for i in g.ECHO_CAPACITY:
		var pip: = point + Vector2(14 * i, 0)
		g.draw_target.draw_circle(pip, 4, g.COLORS[spell.element] if i < g.echo_charge else Color("5e5272"))
		if i >= g.echo_charge and i < g.echo_charge + preview:
			g.draw_target.draw_circle(pip, 4, g.swap_path.tint(g), false, 1.6)
