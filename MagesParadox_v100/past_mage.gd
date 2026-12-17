extends RefCounted


const DURATION: = 8.0
const GOLD: = Color("ffda92")
const REUNION: = 12.0
var room := preload("res://memory_room.gd").new()
var teamed := false
var fallen: = false
var met: = false
var reunion: = 0.0
var armed: = false
var volley: = -1
var delay: = 0.0

var build: Array[Dictionary] = []
var floor_number: = 0
var remaining: = 0.0
var point: = Vector2.ZERO
var cooldown: = 0.0
var next: = 0
var facing_left: = false
var pose: = 0.0
var joined: = false
var harmonies: = 0
var casts: = 0

func button(g) -> Rect2:
	return Rect2(883, 381, 177, 60) if g.touch.enabled else Rect2(841, 551, 171, 48)
const ROSE: = Color("ff939f")
const LIMIT: = 10.0
var duel: = -1
var inherited: = -1
var chosen := -1
var skin := 0
# The current climb and the previous climb must survive checkpoints independently.
var best_count := 0
var best_angle := 0.0
var recalled_count := 0
var recalled_axis := Vector2.RIGHT
var damage_at_start := -1.0
var flawless := false
var legacy_casts: = 0
var legacy_damage: = 0.0
var legacy_kills: = 0

func inherited_power() -> int:
	return 100 if flawless else 65

func report() -> Dictionary:
	if inherited < 0: return {}
	var sp: = build[inherited]
	return {"element": sp.element, "shape": sp.shape, "power": sp.power, "floor": floor_number, "strength": inherited_power(),
		"casts": legacy_casts, "damage": roundi(legacy_damage), "kills": legacy_kills}

func draw_report(g, box: Rect2, data: Dictionary):
	var el: = int(data.element)
	var c: Color = g.COLORS[el]
	var en: bool = g.options84.english
	g.cute_panel(box, Color("302740"), GOLD, 16, 2)
	var name_text: String = g.atelier.NAMES[el][g.ATTACK_TYPES.find(data.shape)]
	if en: name_text = str(g.ELEMENTS[el]) + " " + str(data.shape)
	var mid: = box.get_center()
	var title := ("F%d · Inherited" if en else "%d층 · 계승 주문") % data.floor
	if data.has("strength"): title += " · %d%%" % data.strength
	g.text_center_fit(mid + Vector2(0, -36), title, box.size.x - 18, 16, GOLD)
	var at: = mid - Vector2(0, 12)
	g.draw_target.draw_circle(at, 18, Color("1a162d"))
	g.draw_target.draw_circle(at, 18, c, false, 1.5)
	g.draw_skill_icon(at, el, data.shape, 30)
	g.text_center_fit(mid + Vector2(0, 24), "%s  Lv.%d" % [name_text, data.power], box.size.x - 18, 16, c)
	g.text_center_fit(mid + Vector2(0, 47), ("%d casts · %d dmg · %d kills" if en else "%d회 · 직격 %d · %d처치") % [data.casts, data.damage, data.kills], box.size.x - 14, 15, Color("fff1e2"))


func offered(g) -> bool:
	return not teamed and duel < 0 and reunion > 0 and inherited < 0 and g.state in ["play", "memory_room"] and not g.room_clear and not g.seal_locked and not g.exit_open and not g.boss_spawned

func prize() -> int:
	return chosen if chosen >= 0 and chosen < build.size() else strongest(build)

func strongest(spells: Array) -> int:
	var slot: = 0
	for i in spells.size():
		if spells[i].power > spells[slot].power: slot = i
	return slot


func draw_invitation(g):
	var en: bool = g.options84.english
	var spell: Dictionary = g.spells[strongest(g.spells)]
	var el: int = spell.element
	var title: String = ("Meet me on F%d" if en else "%d층 기억의 방에서 다시 만나자") % g.tower_floor()
	var name_text: String = g.ELEMENTS[el] + " " + spell.shape if en else g.atelier.NAMES[el][g.ATTACK_TYPES.find(spell.shape)]
	var detail: String = ("Team up or duel for %s Lv.%d" if en else "협력하거나 결투에서 이겨 %s Lv.%d 계승") % [name_text, spell.power]
	if g.spells.size() > 1:
		detail = ("Team up or duel for one of %d spells" if en else "협력하거나 결투에서 이겨 주문 %d개 중 하나를 계승하세요") % g.spells.size()
	var trace := "Time rewound. The part of me that fell stayed behind." if en else "시간은 되감겼지만, 쓰러진 나는 그 층에 남았다."
	g.text_center_fit(Vector2(640,82),trace,636,16,ROSE)
	var p: = Vector2(341, 120)
	g.draw_target.draw_texture_rect(g.SOFT81, Rect2(p - Vector2.ONE * 70, Vector2.ONE * 140), false, Color(GOLD, 0.38))
	g.draw_target.draw_texture_rect_region(g.MOON_MAGE, Rect2(p - Vector2(54, 43), Vector2(102, 86)), g.MAGE_REGIONS[0], Color(1.75, 1.35, 0.68, 0.94))
	for offset in [Vector2(-44, -17), Vector2(47, 19), Vector2(7, -39)]:
		g.MoonUI.glint(g, p + offset, 5, GOLD)
	g.text_center_fit(Vector2(640, 116), title, 454, 32, g.MoonUI.CREAM)
	g.text_center_fit(Vector2(640, 153), detail, 456, 19, GOLD)
	var reward: = Vector2(939, 120)
	g.MoonUI.medallion(g, reward, 38, g.COLORS[el], true)
	g.draw_skill_icon(reward, el, spell.shape, 56)

func challenge(g):
	if not offered(g): return
	if g.state == "memory_room": room.start(g)
	armed = false
	volley = -1
	damage_at_start = g.damage_taken
	duel = 0
	remaining = LIMIT
	reunion = LIMIT
	cooldown = 1.3
	next = prize()
	g.double_recharge = 0
	if not g.double_active:
		g.double_position = g.double_landing()
		g.double_active = true
		g.double_shot_clock = 0.35
	if g.double_position.distance_to(g.player) > 120:
		var middle: Vector2 = g.player.lerp(g.double_position, 0.5)
		if room.walkable(g, middle, 12): point = middle
	g.burst(point, 40, ROSE)
	g.sfx("snap")
	g.announce83("Cross twice · No damage for full power" if g.options84.english else "교대로 두 번 관통 · 무피해 승리 시 계승 위력 100%")

func end_duel(g):
	hazard = {}
	duel = -1
	remaining = 0
	reunion = 0
	for i in range(g.shots.size() - 1, -1, -1):
		if g.shots[i].get("rival", false): g.shots.remove_at(i)
	g.burst(point, 42, GOLD)

func aligned(a: Vector2, b: Vector2) -> bool:
	return a.distance_to(b) > 36 and Geometry2D.get_closest_point_to_segment(point, a, b).distance_to(point) <= 48

func on_swap(g, a: Vector2, b: Vector2, charged: bool):
	if g.seal_locked: return
	if duel >= 0:
		if g.player == a or not aligned(a, b): return
		duel += 1
		g.burst(point, 36, ROSE)
		if duel == 2:
			inherited = prize()
			flawless = not room.hit and damage_at_start >= 0 and g.damage_taken == damage_at_start
			end_duel(g)
			held = HOLD
			if g.state != "memory_room": release_inherited(g, b)
			g.sfx("rise")
			var sp := build[inherited]
			var en: bool = g.options84.english
			var spell_name: String = g.ELEMENTS[sp.element] + " " + sp.shape if en else g.atelier.NAMES[sp.element][g.ATTACK_TYPES.find(sp.shape)]
			var result := ("Flawless!" if en else "무피해 승리!") if flawless else ("Inherited!" if en else "계승 성공!")
			g.announce83(("%s %s · Full swap %d%%" if en else "%s %s · 완충 교대 시 %d%%") % [result, spell_name, inherited_power()])
		else:
			sidestep(g, a, b)
			# Counter the old landing after a visible wind-up. Move to line up the return.
			var spell := build[prize()]
			hazard = {"field": true, "counter": true, "age": 0.0, "center": b, "el": spell.element, "radius": 78.0}
			if g.state == "memory_room":
				hazard.shape = spell.shape
				hazard.axis = recalled_axis
				pose = 0.3
				next = prize()
			cooldown = 1.1
			g.double_recharge = minf(g.double_recharge, 0.55)
			g.sfx("snap")
		return
	if inherited >= 0 and charged:
		held = HOLD
		flare = 0
		release_inherited(g, b)
	relay(g)

const HOLD: = 2.0
var held: = 0.0
var retry: = 0.0
var flare: = 0.0

func release_inherited(g, origin: Vector2):
	var sp: = build[inherited]
	var target: Dictionary = g.nearest(origin)
	var reach: float = g.spell_radius(sp) if sp.shape == "Orbit" else g.DOUBLE_REACH
	if target.is_empty() or origin.distance_to(target.p) > reach:
		retry = 0.08
		return
	held = 0
	flare = 0.72

	var cast: = sp.duplicate()
	cast["inherited"] = true
	legacy_casts += 1
	g.cast_companion(origin, target, cast, inherited_power() / 100.0)
	casts += 1
	g.burst(origin, 32, GOLD)

func tick_inherited(g, dt: float):
	flare = maxf(0, flare - dt)
	if held <= 0: return
	if g.seal_locked or g.room_clear or inherited < 0:
		held = 0
		return
	held = maxf(0, held - dt)
	retry -= dt
	if held > 0 and retry <= 0: release_inherited(g, g.player)


func in_field(pos: Vector2, margin := 0.0) -> bool:
	if not hazard.get("field", false): return false
	var delta: Vector2 = pos - hazard.center
	match hazard.get("shape", ""):
		"Bolt":
			if recalled_count > 0:
				return absf(delta.dot(hazard.axis)) <= BEAM_LENGTH + margin and absf(delta.cross(hazard.axis)) <= BEAM_WIDTH + margin
		"Orbit":
			for center in counter_orbs():
				if pos.distance_to(center) <= ORB_RADIUS + margin: return true
			return false
	return absf(delta.x) + absf(delta.y) <= hazard.radius + margin

const BEAM_LENGTH := 88.0
const BEAM_WIDTH := 33.0
const ORB_RADIUS := 42.0

func counter_orbs() -> Array[Vector2]:
	var center: Vector2 = hazard.center
	var wing: Vector2 = hazard.axis.orthogonal() * 81
	return [center - wing, center, center + wing]

func guide_goal(g) -> Vector2:
	if duel < 0 or not g.double_active or not g.options84.hints or g.swap_path.aiming:
		return Vector2.INF
	var danger := in_field(g.player)
	if aligned(g.player, g.double_position) and not danger: return Vector2.INF
	var ray: Vector2 = point - g.double_position
	var goals: Array[Vector2] = []
	for scale in [1.0, 0.65, 0.35, 0.0]:
		goals.append(point + ray * scale)
	if danger:
		# Include short escapes when the rival backs into a wall.
		for distance in [72, 100, 146, 175]:
			for i in 24:
				goals.append(hazard.center + Vector2.from_angle(i * TAU / 24) * distance)
	var best := Vector2.INF
	for goal in goals:
		if in_field(goal, 12) or not room.walkable(g, goal, 14): continue
		if not aligned(goal, g.double_position): continue
		if goal.distance_squared_to(g.player) >= best.distance_squared_to(g.player): continue
		var clear: = true
		var steps: = ceili(goal.distance_to(g.player) / 16.0)
		for i in range(1, steps):
			if not room.walkable(g, g.player.lerp(goal, float(i) / steps), 14):
				clear = false
				break
		if clear:
			if not danger: return goal
			best = goal
	return best

func draw_guide(g):
	var goal: = guide_goal(g)
	if not goal.is_finite(): return
	var d = g.draw_target
	var tint: = Color("80ffe2")
	var dir: Vector2 = g.player.direction_to(goal)
	var wing: = dir.orthogonal() * 8
	d.draw_dashed_line(point, goal, Color(tint, 0.6), 2, 7)
	for i in 3:
		var p: Vector2 = g.player.lerp(goal, 0.23 + 0.22 * i + 0.1 * fposmod(g.anim_time * 2, 1.0))
		var arrow: = PackedVector2Array([p - dir * 9 + wing, p, p - dir * 9 - wing])
		d.draw_polyline(arrow, Color("191328"), 9)
		d.draw_polyline(arrow, tint, 4)
	var gem: = PackedVector2Array([goal + Vector2.UP * 18, goal + Vector2.RIGHT * 21, goal + Vector2.DOWN * 18, goal + Vector2.LEFT * 21, goal + Vector2.UP * 18])
	d.draw_colored_polygon(gem, Color("34214b"))
	d.draw_polyline(gem, Color("17122e"), 7)
	d.draw_polyline(gem, tint, 3)
	g.twin.star(d, goal, 9 + sin(g.anim_time * 7), tint)

func draw_inherited(g):
	if inherited < 0 or (held <= 0 and flare <= 0): return
	var sp: = build[inherited]
	var pos: Vector2 = g.player + Vector2(43 if g.facing_left else -43, -50)
	var d = g.draw_target
	d.draw_circle(pos, 17, Color("261932"))
	d.draw_circle(pos, 16, GOLD, false, 2)
	g.draw_skill_icon(pos, sp.element, sp.shape, 27)
	if held > 0:
		d.draw_arc(pos, 20, - PI / 2, TAU * held / HOLD - PI / 2, 28, GOLD, 3)
	elif g.options84.particles > 0:
		for i in 4:
			g.twin.star(d, pos + Vector2.from_angle(i * PI / 2 + 0.6) * (21 + 18 * (1 - flare / 0.72)), 6, Color(GOLD, flare / 0.72))



func sidestep(g, a: Vector2, b: Vector2):
	var edge: Vector2 = (b - a).normalized().orthogonal()
	var mid: = a.lerp(b, 0.5)
	for dist in [105, 81, 59]:
		for sign_x in [1, -1]:
			var offset: Vector2 = edge * dist * sign_x
			var dest: = mid + offset
			if not room.walkable(g, dest, 14): continue
			var open: = true
			for step in range(1, 13):
				if not room.walkable(g, g.player + offset * (step / 6.0), 14):
					open = false
					break
			if open:
				point = dest
				return

	point = g.player.lerp(g.double_position, 0.3)
	if not room.walkable(g, point, 14): point = g.player

const FIELD_TIME: = 0.85
const ORBIT_TIME: = 1.26
var hazard: = {}
func orbit_at(t: float, i: int) -> Vector2:
	var radius: float = hazard.radius * smoothstep(0.0, 0.48, t)
	return hazard.center + Vector2.from_angle(hazard.angle + i * TAU / 3 + t * 3.1) * radius

func advance_hazard(g, dt: float):
	if hazard.is_empty(): return
	var prev: float = hazard.age
	hazard.age += dt
	var hit: = false
	if hazard.field:
		if hazard.age < FIELD_TIME: return
		hit = in_field(g.player)
		g.burst(hazard.center, 44, g.COLORS[hazard.el])
	else:
		var start: = maxf(prev, 0.36)
		var stop: = minf(hazard.age, ORBIT_TIME)
		while start < stop and not hit:
			var end: = minf(start + 0.035, stop)
			for i in 3:
				var near: = Geometry2D.get_closest_point_to_segment(g.player, orbit_at(start, i), orbit_at(end, i))
				if near.distance_to(g.player) < 20:
					hit = true
					break
			start = end
		if not hit and hazard.age < ORBIT_TIME: return
	var el: int = hazard.el
	hazard = {}
	if hit:
		if g.state == "memory_room": room.struck(g)
		else: g.take_damage(8.0, el, false, "과거의 나")

func draw_hazard(g):
	if hazard.is_empty(): return
	var d = g.draw_target
	var c: Color = g.COLORS[hazard.el]
	var t: float = hazard.age
	if hazard.field:
		var p: Vector2 = hazard.center
		var shape: String = hazard.get("shape", "Field")
		var fill := Color(c, 0.15 + 0.22 * t / FIELD_TIME)
		if shape == "Orbit":
			for center in counter_orbs():
				d.draw_circle(center, ORB_RADIUS, fill)
				d.draw_circle(center, ORB_RADIUS, Color("36142c"), false, 6)
				d.draw_circle(center, ORB_RADIUS, ROSE, false, 2)
				g.twin.star(d, center + Vector2.from_angle(t * TAU / FIELD_TIME) * ORB_RADIUS, 8, c.lightened(0.5))
		else:
			var corners := PackedVector2Array()
			if shape == "Bolt" and recalled_count > 0:
				var ray: Vector2 = hazard.axis * BEAM_LENGTH
				var edge: Vector2 = hazard.axis.orthogonal() * BEAM_WIDTH
				corners = PackedVector2Array([p-ray-edge, p+ray-edge, p+ray+edge, p-ray+edge])
			else:
				for i in 4: corners.append(p + Vector2.from_angle(i * PI / 2) * float(hazard.radius))
			d.draw_colored_polygon(corners, fill)
			corners.append(corners[0])
			d.draw_polyline(corners, Color("36142c"), 6)
			d.draw_polyline(corners, ROSE, 2)
			for i in 4:
				var at := corners[i].lerp(p, t / FIELD_TIME)
				g.twin.star(d, at, 8, c.lightened(0.5))
		if hazard.get("counter", false):
			var ring := ROSE if in_field(g.player) else Color("80ffe2")
			d.draw_arc(p, 23, 0, TAU, 40, Color("191328"), 7, true)
			d.draw_arc(p, 23, -PI / 2, TAU * (1.0 - t / FIELD_TIME) - PI / 2, 40, ring, 4, true)
		g.draw_skill_icon(p, hazard.el, shape, 30)
	else:
		for i in 3:
			var at: = orbit_at(t, i)
			for j in range(1, 6):
				d.draw_circle(orbit_at(maxf(0, t - j * 0.035), i), 7 - j, Color(c, 0.8 - j * 0.12))

			at = at.round()
			d.draw_rect(Rect2(at - Vector2(12, 8), Vector2(24, 16)), Color("391831"))
			d.draw_rect(Rect2(at - Vector2(8, 12), Vector2(16, 24)), Color("391831"))
			d.draw_rect(Rect2(at - Vector2(10, 6), Vector2(20, 12)), ROSE)
			d.draw_rect(Rect2(at - Vector2(6, 10), Vector2(12, 20)), ROSE)
			d.draw_rect(Rect2(at - Vector2(8, 5), Vector2(16, 11)), c)
			d.draw_rect(Rect2(at - Vector2(5, 8), Vector2(10, 16)), c)
			for x in [-5, 2]:
				d.draw_rect(Rect2(at + Vector2(x, -2), Vector2(3, 5)), Color("281737"))
			d.draw_rect(Rect2(at + Vector2(-4, -7), Vector2(5, 3)), Color.WHITE)

func duel_tick(g, dt: float):
	if g.seal_locked or g.room_clear or remaining <= 0:
		end_duel(g)
		g.announce83("Duel ended · No inheritance" if g.options84.english else "결투 종료 · 주문 계승 실패")
		return
	advance_hazard(g, dt)
	facing_left = g.player.x < point.x
	cooldown -= dt
	if cooldown > 0: return
	var spell: = build[next]
	var el: int = spell.element
	next = (next + 1) % build.size()
	pose = 0.3
	cooldown = 1.55
	var aim: = point.direction_to(g.player)
	if spell.shape != "Bolt":
		var field: bool = spell.shape == "Field"
		hazard = {"field": field, "age": 0.0, "center": g.player if field else point, "angle": aim.angle(), "el": el,
			"radius": (68 if field else 95) + mini(3, spell.get("size_bonus", 0)) * 6}
		return
	if point.distance_to(g.player) < 62: return
	for angle in [-0.48, 0.0, 0.48]:
		g.shots.append({"p": point, "v": aim.rotated(angle) * 174, "life": 2.1, "r": 6.0, "damage": 8.0, "color": g.COLORS[el], "hostile": true, "shape": "Bolt", "element": el, "rival": true})

func hud(g):
	if g.state != "play": return
	var en: bool = g.options84.english
	if offered(g) or duel >= 0:
		var box: = button(g)
		var text: = "Duel" if en else "대결"
		if not g.touch.enabled: text = "F · " + text
		if duel >= 0: text = ("Cross %d/2" if en else "관통 %d/2") % duel
		if duel >= 0 and hazard.get("counter", false):
			var action := ("Dodge" if en else "반격 회피") if in_field(g.player) else ("Clear" if en else "범위 밖")
			text = "%s · %.1fs" % [action, ceilf((FIELD_TIME - hazard.age) * 10) / 10]
		g.pixel_hud_panel(box, ROSE, true, 0.97)
		var sp: = build[prize()]
		g.draw_skill_icon(box.position + Vector2(25, 24), sp.element, sp.shape, 32)
		g.text_center_fit(box.get_center() + Vector2(17, 0), text, 120, 17, ROSE)
		var hint := ("Inherit Lv.%d · %.1fs" if en else "Lv.%d 계승 · %.1f초") % [sp.power, reunion]
		if duel >= 0:
			var power := 100 if damage_at_start >= 0 and g.damage_taken == damage_at_start else 65
			hint = ("%.1fs · %d%%" if en else "%.1f초 · %d%%") % [remaining, power]
		g.text_center_fit(box.get_center() + Vector2(17, 16), hint, 120, 13, GOLD)
	elif inherited >= 0 and not g.room_clear and not g.HUD_SWAP.has_point(g.ui_cursor.position):
		var sp: = build[inherited]
		var box: = Rect2(870, 571 if remaining > 0 else 607, 142, 30)
		var ready: bool = g.echo_charge == g.ECHO_CAPACITY and not g.seal_locked
		var label := ("Full · %d%%" if en else "완충 · %d%%") % inherited_power()
		var meter: float = float(g.echo_charge) / g.ECHO_CAPACITY
		if g.seal_locked: label = "Sealed" if en else "계승 봉인"
		elif held > 0:
			label = ("Hold %.1fs" if en else "대기 %.1f초") % (ceilf(held * 10) / 10)
			meter = held / HOLD
		elif flare > 0:
			label = "Cast!" if en else "계승 발동!"
			meter = 1
		elif ready: label = "Swap to cast" if en else "교대 시 발동"
		g.pixel_hud_panel(box, GOLD, ready or held > 0 or flare > 0, 0.95)
		g.draw_skill_icon(box.position + Vector2(17, 15), sp.element, sp.shape, 24)
		g.text_center_fit(box.position + Vector2(82, 18), label, 104, 14, GOLD)
		g.draw_hud_resource(Rect2(box.position + Vector2(36, 24), Vector2(94, 3)), meter, GOLD)

func begin_run(game):
	chosen = -1
	skin = 0
	best_count = 0
	best_angle = 0
	recalled_count = 0
	recalled_axis = Vector2.RIGHT
	legacy_casts = 0
	legacy_damage = 0
	legacy_kills = 0
	inherited = -1
	damage_at_start = -1
	flawless = false
	build.clear()
	fallen = false
	met = false
	harmonies = 0
	casts = 0
	floor_number = 0
	reset_room()
	if not game.endless_mode or game.meta.endless_journal.is_empty(): return
	var record = game.meta.endless_journal[0]
	if not record is Dictionary or not record.get("build") is Array: return
	fallen = record.has("floor") and not record.get("retired", false) and not record.get("won", false)
	floor_number = game.journal_floor(record) if record.has("floor") else 1
	var outfit = record.get("skin", 0)
	if typeof(outfit) in [TYPE_INT, TYPE_FLOAT] and outfit >= 0 and outfit < game.skins.PRICES.size():
		skin = int(outfit)
	var count = record.get("cross_count", 0)
	var angle = record.get("cross_angle", null)
	if typeof(count) in [TYPE_INT, TYPE_FLOAT] and count > 0 and typeof(angle) in [TYPE_INT, TYPE_FLOAT] and is_finite(angle):
		recalled_count = int(count)
		recalled_axis = Vector2.from_angle(angle)
	for entry in record.build:
		if not entry is Array or entry.size() < 3: continue
		if typeof(entry[0]) not in [TYPE_INT, TYPE_FLOAT] or typeof(entry[2]) not in [TYPE_INT, TYPE_FLOAT]: continue
		if int(entry[0]) < 0 or int(entry[0]) >= game.ELEMENTS.size() or entry[1] not in game.ATTACK_TYPES: continue
		build.append({"element": int(entry[0]), "shape": entry[1], "power": clampi(int(entry[2]), 1, game.SPELL_POWER_CAP), "past": true})
		if entry.size() > 3 and entry[3] is Dictionary:
			for key in ["shot_bonus", "size_bonus", "impact_rank", "pierce_bonus"]:
				var rank = entry[3].get(key, 0)
				if typeof(rank) in [TYPE_INT, TYPE_FLOAT]:
					build.back()[key] = clampi(int(rank), 0, game.SPELL_POWER_CAP)
		if build.size() == game.MAX_SLOTS: break

func reset_room():
	room.reset()
	teamed = false
	held = 0
	retry = 0
	flare = 0
	hazard = {}
	duel = -1
	reunion = 0
	armed = false
	volley = -1
	remaining = 0
	joined = false
	next = 0
	pose = 0

func summon(game, boss: bool):
	if duel >= 0 or build.is_empty() or (joined and not boss): return
	joined = true
	if remaining <= 0:
		point = game.nearest_player_floor(game.player + Vector2(85 if game.facing_left else -85, -58))
		cooldown = 0
	remaining = maxf(remaining, DURATION)
	game.burst(point, 44, GOLD)
	game.sfx("rise")

func meet(game) -> bool:
	if met or not fallen or build.is_empty() or game.tower_floor() != floor_number: return false
	if game.state != "play" or game.room_clear or game.boss_spawned or game.exit_open or game.seal_locked: return false
	if not game.endless_mode or game.replay_id >= 0: return false
	met = true
	summon(game, true)
	reunion = REUNION
	remaining = REUNION
	armed = true
	next = 0
	game.state = "memory_room"
	return true

func relay(game):
	if not armed or game.seal_locked or reunion <= 0: return
	armed = false
	volley = 0
	reunion = maxf(reunion, 1.1)
	remaining = maxf(remaining, reunion)
	delay = 0
	game.sfx("primed")
	game.burst(point, 52, GOLD)

func fire_memory(game, dt: float):
	delay -= dt
	if delay > 0 or game.seal_locked: return
	var target: Dictionary = game.nearest(point)
	if target.is_empty() or point.distance_to(target.p) > game.DOUBLE_REACH:
		delay = 0.1
		return
	var spell: = build[volley]
	var origin: = point
	if spell.shape == "Orbit": origin = target.p
	game.add_player_visual(point, spell.element, "link", 1, 0.22, target.p - point)
	game.burst(point, 16, game.COLORS[spell.element])
	game.cast_companion(origin, target, spell, 0.85)
	facing_left = target.p.x < point.x
	pose = 0.3
	casts += 1
	volley += 1
	delay = 0.21
	cooldown = 0.45
	if volley >= build.size(): volley = -1

func duration() -> float:
	return LIMIT if duel >= 0 else (REUNION if reunion > 0 else DURATION)

func update(game, dt: float):
	tick_inherited(game, dt)
	reunion = maxf(0, reunion - dt)
	if reunion <= 0:
		armed = false
		volley = -1
	if remaining <= 0: return
	remaining = maxf(0, remaining - dt)
	pose = maxf(0, pose - dt)
	if duel >= 0:
		duel_tick(game, dt)
		return
	if remaining <= 0:
		game.burst(point, 32, GOLD)
		return
	var spell: = build[next]
	var destination: Vector2 = game.player + Vector2(85 if game.facing_left else -85, -58)
	if spell.shape == "Orbit" and cooldown <= 0.15:
		var nearby: Dictionary = game.nearest(game.player)
		if not nearby.is_empty() and game.player.distance_to(nearby.p) < 390:
			destination = Vector2(nearby.p).move_toward(point, game.spell_radius(spell) * 0.68)
	var step: = point.move_toward(destination, dt * 410)
	if game.on_floor(step, 8):
		point = step
	elif cooldown <= 0:
		point = game.safe_spawn(destination)
	if point.distance_to(game.player) > 480: point = game.nearest_player_floor(destination)
	if volley >= 0:
		fire_memory(game, dt)
		return
	cooldown -= dt
	if cooldown > 0: return
	cooldown = 0.12
	var target: Dictionary = game.farthest_shadow_target(point, game.DOUBLE_REACH) if spell.shape == "Field" and spell.element == 5 else game.nearest(point)
	if target.is_empty() or point.distance_to(target.p) > game.DOUBLE_REACH: return
	if spell.shape == "Orbit" and point.distance_to(target.p) > game.spell_radius(spell):
		if point.distance_to(target.p) > 390: next = (next + 1) % build.size()
		return
	facing_left = target.p.x < point.x
	game.cast_companion(point, target, spell, 0.5)
	next = (next + 1) % build.size()
	pose = 0.3
	cooldown = 0.86
	casts += 1

func draw(game):
	var canvas = game.draw_target
	var p: = point.round()
	var fade: = minf(1, remaining * 3)
	var bob: = sin(game.anim_time * 4.0) * 2.0
	canvas.draw_texture_rect(game.SOFT81, Rect2(p - Vector2(50, 70), Vector2(100, 100)), false, Color(GOLD, 0.42 * fade))
	game.upright98(p, 0, Vector2(-1 if facing_left else 1, 1))
	var tint: Color = Color.WHITE
	if duel >= 0:
		canvas.draw_arc(Vector2.ZERO, 30, 0, TAU, 32, ROSE, 3)
	else:
		tint = tint.lerp(Color(1.75, 1.35, 0.68), 0.36)
	var frame := 2 if pose > 0.17 else (3 if pose > 0.04 else 0)
	game.draw_moon_mage(frame,bob-4,Color(tint,fade))
	game.skins.staff.draw(game,Vector2(0,bob-4),game.MAGE_ART_SCALE,skin,frame,false,null,fade)
	for i in range(5):
		var angle: float = game.anim_time * 2.5 + i * TAU / 5
		var mote: = Vector2(cos(angle) * 27, sin(angle) * 7 - 5)
		canvas.draw_rect(Rect2(mote.round(), Vector2(3, 3)), Color(GOLD, fade))
	game.transform83(Vector2.ZERO)

func draw_badge(game):
	var label: = point.round() + Vector2(0, -78)
	var special: = reunion > 0
	var en: bool = game.options84.english
	var text: = ("F%d · Past self" if en else "%d층 · 과거의 나") % floor_number
	if special:
		text = ("Reunion" if en else "다시 만난 나")
		if armed and not game.seal_locked and game.double_recharge <= 0:
			text = ("Swap · Volley" if en else "교대 · 합동 마법") if game.touch.enabled else ("R · Volley" if en else "R · 합동 마법")
		elif volley >= 0: text = "Together!" if en else "합동 마법!"
	if duel >= 0:
		if not hazard.is_empty() and not hazard.field: label.y -= 65
		game.upright98(label + Vector2(0, -31))
		game.draw_target.draw_circle(Vector2.ZERO, 14, Color("34192d"))
		game.draw_skill_icon(Vector2.ZERO, build[next].element, build[next].shape, 24)
		game.transform83(Vector2.ZERO)
		text = ("Cross %d/2" if en else "교대 관통 %d/2") % duel
		if in_field(game.player) and hazard.get("counter", false):
			text = "Move out!" if en else "반격 범위 탈출!"
		elif game.double_active and game.double_recharge <= 0 and aligned(game.player, game.double_position):
			text = "Swap now!" if en else "지금 교대!"
	game.upright98(label)
	game.cute_panel(Rect2(-63, -16, 126, 24), Color("39253b"), ROSE if duel >= 0 else GOLD, 9, 1)
	game.cute_panel(Rect2(-49, 3, 98 * remaining / duration(), 2), GOLD, GOLD, 1, 0)
	if special and duel < 0:
		for i in build.size():
			var pos: = Vector2((i - (build.size() - 1) * 0.5) * 23, -27)
			var lit: = armed or i >= volley and volley >= 0 or (volley < 0 and i == next)
			game.draw_target.draw_circle(pos, 11, Color("231833"))
			game.draw_target.draw_circle(pos, 10, Color(game.COLORS[build[i].element], 1 if lit else 0.35), false, 1.5)
			game.draw_skill_icon(pos, build[i].element, build[i].shape, 18, Color(1, 1, 1, 1 if lit else 0.45))
	game.transform83(Vector2.ZERO)
	game.text_center_fit(label, text, 118, 14, GOLD)
