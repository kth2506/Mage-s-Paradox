extends RefCounted

var fold: = preload("res://ember_fold.gd").new()
var loom: = preload("res://star_loom.gd").new()
var sky: = preload("res://sky_seals.gd").new()
var reef: = preload("res://reef_duels.gd").new()

const SEAL_NAMES: = ["혀 가로막기", "뒤집힌 조류", "별의 실", "금빛 진주에 교대", "해파리에 빛 전하기",
	"태엽의 심장", "불씨 삼각형", "멀어져서 깃털 띄우기", "달 그림자에 둘 다 숨기", "종소리 너머로 교대"]
var anchors: Array[Vector2] = []
var elapsed: = 0.0
var clock: = 0.0
var charge: = 0.0
var progress: = 0
var lamps: = [false, false, false]
var charging: = -1
var aim: = Vector2.ZERO
var committed: = false
const STAR_HOLD: = 0.28
const STAR_REACH: = 38.0
const THREAD_LENGTH: = 80.0
var linked: = false

func seal_caption(id: int) -> String:
	var suffix: = ""
	match id:
		0:
			if linked: return "교대로 혀 당기기"
		4: suffix = "  %d/2" % (lamps.count(true) - 1)
		1, 3, 5, 7, 8, 9: suffix = "  %d/2" % progress
	if id == 7 and progress > 0: return "다가가서 깃털 내리기" + suffix
	return SEAL_NAMES[id] + suffix

func meter(g) -> float:
	match g.island_region:
		0: return clampf(1 - clock / (reef.WINDUP + reef.LASH), 0, 1) if committed else 0.0
		2: return charge / STAR_HOLD
		3: return progress / 2.0
		4: return (lamps.count(true) - 1 + charge) / 2.0
		1, 5: return progress / 2.0
		6: return 0.5 + charge * 0.5 if committed else 0.0
		7, 8, 9: return (progress + 0.85 * sky.phase(self, g.island_region)) / 2.0
	return 0.0

func begin(g):
	elapsed = 0
	linked = false
	clock = 1.2
	charge = 0
	progress = 0
	committed = false
	lamps.fill(false)
	lamps[0] = true
	charging = -1
	aim = g.player
	anchors.clear()

	var origin: Vector2 = g.player
	var boss: Dictionary = g.mirror.boss(g)
	if g.island_region == 6:
		fold.begin(g, self, boss)
		return


	if g.island_region not in [1, 5, 7, 8, 9]:
		var area: Rect2 = g.seal_view.zone([origin], 176)
		if g.island_region in [2, 3]: area = area.grow(46)
		if g.island_region in [0, 3, 4]: area = area.grow_side(SIDE_TOP, 130)
		g.seal_view.reserve(g, boss, area)
	anchors.append(origin)
	for i in range(3):
		var point: = origin
		var best: = -1.0
		for j in range(16):
			var offset: = Vector2.from_angle((j + 8 * (g.boss_phase - 1)) * TAU / 16) * 108
			if not g.on_floor(origin + offset, 16) or not g.on_floor(origin + offset * 0.5, 16): continue
			if g.island_region == 2 and not g.on_floor(origin + offset * 1.4, 16): continue
			var gap: = INF
			for other in anchors: gap = minf(gap, other.distance_to(origin + offset))
			if gap > best:
				best = gap
				point = origin + offset
		anchors.append(point)
	if g.island_region == 2: loom.begin(g, self)
	if g.island_region == 3: reef.begin_rally()
	if g.island_region >= 7: sky.begin(g, self)


const SURGE_DELAY: = 2.8
const ECHO_DELAY: = 1.45

const TURN_WINDOW: = SURGE_DELAY - 0.6
const EYE_RADIUS: = 83.0

func tide_caption(g) -> String:
	var en: bool = g.options84.english
	var wave: = current_wave(g)
	if progress == 2: return "Both bells rang" if en else "두 종이 울렸어!"
	if wave.is_empty(): return "One mage at each bell" if en else "종마다 한 명씩"
	if wave.surge == 2 and progress == 0: return "Missed · Try again" if en else "첫 종을 놓쳤어 · 다시!"
	if surge_paired(g, wave):
		if progress == 1: return "Hold for the second bell" if en else "한 번 더! 그대로 서 있어"
		return "Hold for two chimes" if en else "종이 두 번 울릴 때까지 그대로!"
	if not g.options84.hints: return "Twin bells" if en else "쌍둥이 종"
	if wave_target(g, wave).is_finite():
		if g.seal_prompt.release_ready(g):
			if en: return "Release" if g.touch.enabled else "Release Q"
			return "손을 떼세요" if g.touch.enabled else "Q를 놓아 분신 배치"
		if g.swap_path.aiming: return "Aim at the empty bell" if en else "빈 종에 분신을 맞춰"
		if g.touch.enabled: return "Place clone at empty bell" if en else "빈 종에 분신 배치"
		return "Q  ·  Fill the empty bell" if en else "Q  ·  빈 종에 분신 배치"
	if g.mirror.inside(g.boss_counter_regions[0], g.double_position):
		return "Move to the center" if en else "가운데 종으로 이동"
	return "Stand inside the wave" if en else "물결 안으로 들어가"

func on_ring(g, mark: Dictionary) -> bool:
	return g.mirror.inside(mark, g.player) or (g.double_active and g.mirror.inside(mark, g.double_position))

func ring_point(g, mark: Dictionary) -> Vector2:
	if mark.has("berth"): return mark.berth
	var other: Vector2 = g.pads.other(g, mark.pos)
	var axis: Vector2 = mark.pos.direction_to(other)
	if axis.is_zero_approx(): axis = mark.pos.direction_to(Vector2(640, 390))
	if axis.is_zero_approx(): axis = Vector2.RIGHT
	for j in 16:
		var ray: = axis.rotated(ceilf(j * 0.5) * (1 if j % 2 else -1) * TAU / 16)
		var p: Vector2 = mark.pos + ray * (mark.inner + mark.radius) * 0.5
		if g.on_floor(p, 20) and g.on_floor(mark.pos.lerp(p, 0.5), 16): return p
	return mark.pos



func catches_wave(g, mark: Dictionary, a: Vector2, b: Vector2) -> bool:
	var first: bool = g.mirror.inside(mark, a)
	var second: bool = g.mirror.inside(mark, b)
	if mark.surge == 1:
		return (first and b.distance_to(mark.pos) < mark.inner) or (second and a.distance_to(mark.pos) < mark.inner)

	if progress != 1 or g.boss_counter_regions.is_empty(): return false
	var ring: Dictionary = g.boss_counter_regions[0]
	return (first and g.mirror.inside(ring, b)) or (second and g.mirror.inside(ring, a))

func surge_paired(g, mark: Dictionary) -> bool:
	return g.double_active and catches_wave(g, mark, g.player, g.double_position)

func bells_guard(g) -> bool:
	if not g.seal_locked or g.crown.id >= 0 or g.island_region != 1 or g.boss_counter_regions.is_empty(): return false
	var crest: Dictionary = g.boss_counter_regions[0]
	return crest.get("surge", 0) == 1 and ( not crest.active or progress > 0) and surge_paired(g, crest)

func current_wave(g) -> Dictionary:
	if not g.seal_locked or g.island_region != 1: return {}
	for mark in g.boss_counter_regions:
		if mark.has("surge") and not mark.active: return mark
	return {}

func wave_target(g, wave: Dictionary) -> Vector2:
	if wave.surge == 2 and progress == 0: return Vector2.INF
	var p: Vector2 = wave.pos
	var d: float = p.distance_to(g.player)
	if wave.surge == 1 and d < wave.inner: p = ring_point(g, wave)
	if wave.surge == 2 and d < wave.radius:
		p = ring_point(g, g.boss_counter_regions[0])
	if g.player.distance_to(p) > g.swap_path.RANGE or not catches_wave(g, wave, g.player, p): return Vector2.INF
	return p

func surge_impact(g, mark: Dictionary):
	if not surge_paired(g, mark):
		progress = 0
		return
	progress = mark.surge
	mark["linked_surge"] = true
	g.burst(g.player if g.mirror.inside(mark, g.player) else g.double_position, 44, Color("81ffe0"))
	if progress == 1:
		g.double_recharge = 0
		g.sfx("snap")



func surge_ready(g, from: Vector2, to: Vector2) -> bool:
	if g.boss_counter_regions.is_empty(): return false
	var crest: Dictionary = g.boss_counter_regions[0]
	if crest.get("surge", 0) != 1 or crest.active or crest.warning > TURN_WINDOW: return false
	return catches_wave(g, crest, from, to)


func lamp_at(p: Vector2) -> int:
	var closest: = -1
	var radius: = 49.0
	for i in 3:
		var dist: = p.distance_to(anchors[i + 1])
		if dist < radius:
			closest = i
			radius = dist
	return closest

func receiver(p: Vector2, q: Vector2) -> int:
	var a: = lamp_at(p)
	var b: = lamp_at(q)
	if a < 0 or b < 0 or lamps[a] == lamps[b]: return -1
	return b if lamps[a] else a

func relay(g, dt: float) -> bool:
	var next: = receiver(g.player, g.double_position) if g.double_active else -1
	if next != charging:
		charge = 0
		charging = next
	if next < 0: return false
	charge += dt / 0.34
	if charge < 1: return false
	charge = 0
	lamps[next] = true
	g.sfx("chain")
	g.burst(anchors[next + 1], 43, Color("9effec"))
	return not lamps.has(false)

func draw_lamps(g):
	var d = g.draw_target
	var q: Vector2 = g.swap_path.seal_target(g)
	var next: = receiver(g.player, q) if g.double_active else -1
	var gold: = Color("ffda7d")
	var mint: = Color("87fff2")
	if g.double_active: g.seal_art.thread(g, g.player, q, mint if next >= 0 else Color("9475b0"))
	if next >= 0:
		var source: Vector2 = q if lamp_at(g.player) == next else g.player
		g.seal_art.arrows(d, source, anchors[next + 1], gold, fposmod(g.anim_time * 1.6, 1))
	for i in 3:
		var p: = anchors[i + 1]
		var hue: = gold if lamps[i] else mint if next == i else Color("ac8bce")
		g.seal_art.glow(g, p, hue, 89 if lamps[i] else 57)
		d.draw_arc(p, 37, 0, TAU, 8, Color("181633"), 8)
		d.draw_arc(p, 37, 0, TAU, 8, hue, 4)
		var head: = p + Vector2(0, -59 + 4 * sin(g.anim_time * 3 + i))
		d.draw_dashed_line(p, head, hue, 2, 6)
		for j in [-1, 0, 1]:
			d.draw_line(head + Vector2(j * 11, 0), head + Vector2(j * 12 + 4 * sin(g.anim_time * 5), 17), hue, 4)
		d.draw_circle(head, 22, Color("1b152d"))
		d.draw_circle(head, 19, hue)
		for side in [-1, 1]: d.draw_rect(Rect2(head + Vector2(side * 7 - 2, -3), Vector2(4, 7)), Color("1b152d"))
		if lamps[i]: g.MoonUI.glint(g, head + Vector2(0, -20), 11, Color.WHITE)
		if next == i: g.seal_art.progress(d, p + Vector2(0, 45), charge, mint)

func swapped(g, origin: Vector2):
	match g.island_region:
		1:
			if surge_ready(g, origin, g.player):
				g.complete_clone_seal(origin.lerp(g.player, 0.5))
		2:
			if threads(origin, g.player) and g.boss_link.spans(origin, g.player, anchors[1], STAR_REACH):
				g.burst(anchors[1], 45, Color("9cffe9"))
				g.complete_clone_seal(anchors[1])
		3: reef.return_pearl(g, self, origin)
		0:
			if linked and committed and clock <= 0 and clock > - reef.TUG:
				g.burst(reef.hit, 60, reef.MINT)
				g.complete_clone_seal(reef.hit)
		6: fold.pin(g, self, origin)
		9: sky.strike(g, self, origin)

func gear_open() -> bool:
	return fmod(elapsed, 3.0) >= 1.15

func clock_point(boss: Dictionary) -> Vector2:

	return boss.p + Vector2(0, 79)

func update(g, boss: Dictionary, dt: float) -> bool:
	var id: int = g.island_region
	if id != 3: elapsed += dt
	var p: Vector2 = g.player
	match id:
		0: return reef.frog(g, self, boss, dt)
		2:
			return loom.tick(g, self, dt)
		3: reef.pearl(g, self, dt)
		6: return fold.tick(g, self, dt)
		4: return relay(g, dt)
		5:
			if gear_open() and progress < 2 and g.clock_echo.near(boss.p, boss.r + 20):
				progress += 1
				g.clock_echo.hit(g, boss.p)
			return progress >= 2
		7, 8, 9: return sky.tick(g, self, dt)
	return false

func draw(g, boss: Dictionary):
	if anchors.is_empty(): return
	var id: int = g.island_region
	var tint: = Color(g.archipelago.ACCENT[id])
	if g.phase_guard > 0: tint = tint.lightened(0.25)
	match id:
		0: reef.draw_frog(g, self)
		1: reef.bell_cue(g, self)
		2:
			loom.draw(g, self)
		3: reef.draw_pearl(g, self)
		6:
			fold.draw(g, self)
		4: draw_lamps(g)
		5:
			token(g, clock_point(boss), "열림" if gear_open() else "감는 중", Color("ffe69b") if gear_open() else tint.darkened(0.4))
		7: sky.draw_kite(g, self)
		8: sky.draw_eclipse(g, self)
		9: sky.draw_bell(g, self)

func token(g, p: Vector2, title: String, color: Color):
	var target = g.draw_target
	target.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(42, 42), Vector2(84, 84)), false, Color(color, 0.5))
	if title in ["빛", "그림자", "연결"]:
		g.draw_skill_icon(p, 5 if title == "그림자" else 4, "", 42)
	else:
		g.archipelago.sigil(g, g.island_region, p, 4)
	if title in ["빛", "그림자", "연결", "종"]: return
	var label_pos: = p + Vector2(0, 32)
	target.draw_rect(Rect2(label_pos - Vector2(31, 14), Vector2(62, 19)), Color("201934eb"))
	g.text_center_fit(label_pos, title, 59, 14, color.lightened(0.4))

func threads(a: Vector2, b: Vector2) -> bool:
	if a.distance_to(b) < THREAD_LENGTH: return false
	return Geometry2D.get_closest_point_to_segment(anchors[1], a, b).distance_to(anchors[1]) <= STAR_REACH
