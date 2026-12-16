extends RefCounted


enum Kind{BOSS, SEAL, DOUBLE, PAD, PORTAL}
const COLORS: = [Color("ff8c91"), Color("e1adff"), Color("adbcff"), Color("d5baff"), Color("8fffdc")]
const INK: = Color("19152f")
const VIEW: = Rect2(0, 0, 1280, 720)
const SAFE: = Rect2(36, 157, 1208, 397)
const MASKS: = [Rect2(0, 0, 363, 124), Rect2(375, 0, 495, 119), Rect2(1005, 0, 275, 112),
	Rect2(1082, 112, 198, 147), Rect2(295, 602, 740, 118)]
var goals: Array[Vector2] = []
var occupied: Array[bool] = []
var roles: Array[int] = []
var pins: Array[Vector2] = []
var pin_roles: Array[int] = []
var directions: Array[Vector2] = []

func add(p: Vector2, kind: int = Kind.SEAL, lit: = false):
	occupied.append(lit)
	goals.append(p)
	roles.append(kind)


func pad(g, p: Vector2, radius: float):
	add(p, Kind.PAD, g.pads.occupied(g, p, radius))

func upper_goals(g, c):
	if c.k >= 10:
		var anchors: Array = c.archive.anchors(c)
		for p in c.goals():
			if p in anchors: pad(g, p, c.pad_radius())
			else: add(p)
		return
	match c.k:
		1:
			if c.armed:
				pad(g, c.start, c.sky.VANE)
				pad(g, c.target, c.sky.VANE)
			else: add(c.moving())
		0, 3, 8, 9:
			for p in c.goals(): add(p)
		2:
			if not c.armed: pad(g, c.start, 55)
			add(c.target)
		5:
			if not c.armed: pad(g, c.start, 55)
			add(c.moving())
		7: pad(g, c.start, 58)
		6:
			pad(g, c.center, c.SUN_RADIUS)
			pad(g, c.moving(), c.SUN_RADIUS)

func trial_goals(g, c):
	var t = c.trial
	var p: Vector2 = t.objective(c)
	match c.key:
		2:
			for side in [1, -1]: pad(g, t.lava.spring(side), t.lava.RADIUS)
		5: add(p)
		6:
			if t.locked: add(p)
			else: pad(g, p, 52)
		8:
			if t.locked: pad(g, p, 70)
			else: add(p)
		10:
			if t.armed and not t.swapped: pad(g, p, 32)
			else: add(p)
		11:
			add(t.hub)
			add(t.b)
		12: pad(g, p, 60)
		15:
			var shown: = floori(t.elapsed / 0.85)
			add(t.path[shown] if shown >= c.count and shown < 3 else t.hub)
		16:
			if not c.trace.active(c): add(t.lasso.goal(g))
		17: pad(g, p, 46 if t.armed else 47)
		18: pad(g, p, 64)
		_: add(p)

func objectives(g, boss: Dictionary):
	if g.summit.live(g):
		add(g.summit.hub)
		return
	var c = g.crown
	if c == g.upper:
		if c.k == 4: add(boss.p, Kind.BOSS)
		else: upper_goals(g, c)
	elif c == g.sovereign:
		if c.key in c.trial.GOALS: trial_goals(g, c)
		elif c.key == 4: add(c.escape_site if c.swap_seen else c.keep.gate(c))
		elif c.key in [1, 9]: add(boss.p, Kind.BOSS)
		elif c.key == 0: add(c.anchor, Kind.PAD, c.keep.caught(g, c))
		else:
			pad(g, c.anchor, c.PAD_RADIUS)
			pad(g, c.target, c.PAD_RADIUS)
	elif c.id >= 0:
		match c.id:
			0: add(c.target)
			1: add(c.games.hub)
			2, 3, 4: add(boss.p, Kind.BOSS)
	elif g.island_region >= 0:
		var s = g.island_seal
		var a = s.anchors
		if a.size() < 4: return
		match g.island_region:
			0: add(s.aim)
			1:
				if g.boss_counter_regions.size() >= 2:
					var first: Dictionary = g.boss_counter_regions[0]
					var mark: Dictionary = g.boss_counter_regions[1] if first.active else first
					if mark.active or not mark.has("surge") or (first.active and s.progress == 0): add(mark.pos)
					elif first.active: add(mark.pos, Kind.PAD, s.surge_paired(g, mark))
					elif g.double_active and s.surge_ready(g, g.player, g.double_position): add(mark.pos)
					else:
						pad(g, mark.pos, mark.inner)
						add(s.ring_point(g, mark), Kind.PAD, s.on_ring(g, mark))
			2: add(a[1])
			3: add(boss.p, Kind.BOSS)
			4:
				for i in range(3):
					pad(g, a[i + 1], 49)
			5: add(s.clock_point(boss), Kind.BOSS)
			6:
				if s.committed: add(a[2])
				else:
					for i in 2: pad(g, a[i], s.fold.RADIUS)
			7: add(boss.p, Kind.BOSS)
			8, 9: add(s.sky.hub)
	else:
		match g.stage:
			0:
				for mark in g.biome_marks82:
					if mark.get("seal", false) and not mark.active: add(mark.pos)
			1: add(g.seal_spirit)
			2:
				add(g.seal_spirit)
				add(g.seal_right, Kind.BOSS)
			3:
				if g.boss_phase == 2: add(g.relay_position())
				elif g.relay_connected(): add(g.relay_position(), Kind.PAD, true)
				else:
					pad(g, g.seal_left, 48)
					if g.seal_relay > 0: pad(g, g.seal_right, 48)
			4:
				if g.boss_phase == 2:
					var p: Vector2 = g.duels.image_at(g, g.double_position)
					if g.duels.matched(g): add(g.player, Kind.PAD, true)
					elif p.is_finite(): add(p, Kind.PAD)
					else: add(g.duels.fallback_clone(g), Kind.PAD)
				else:
					if not (g.boss_link.cut & 1): add(g.seal_left)
					if not (g.boss_link.cut & 2): add(g.seal_right, Kind.BOSS)

func covered(point: Vector2) -> bool:
	if not VIEW.has_point(point): return true
	for mask in MASKS:
		if mask.has_point(point): return true
	return false

func edge(direction: Vector2) -> Vector2:
	var half: = SAFE.size * 0.5
	var reach: = minf(half.x / maxf(absf(direction.x), 0.001), half.y / maxf(absf(direction.y), 0.001))
	var p: = SAFE.get_center() + direction * reach
	if p.x > 1044 and p.y < 286:
		p = SAFE.get_center() + direction * minf(reach, 404 / direction.x)
	return p.round()

func under_control(touch, pos: Vector2) -> bool:
	return touch != null and touch.enabled and (pos.distance_to(touch.center) < 117 or pos.distance_to(touch.CLONE) < 102 or pos.distance_to(touch.MAGIC) < 90 or pos.distance_to(touch.USE) < 88 or pos.distance_to(touch.FLANK) < 84)

func locate(point: Vector2, kind: int, touch = null):
	if not covered(point) and not under_control(touch, point): return
	var dir: = SAFE.get_center().direction_to(point)
	var origin: = edge(dir)


	if SAFE.has_point(point) and under_control(touch, point):
		for step in range(52, 261, 16):
			var candidate: Vector2 = point.move_toward(SAFE.get_center(), step).round()
			if not under_control(touch, candidate):
				origin = candidate
				break

	for i in range(25):
		var pos: = origin if i == 0 else edge(dir.rotated(ceilf(i / 2.0) * 0.21 * (1 if i % 2 else -1)))
		if under_control(touch, pos): continue
		var free: = true
		for prior in pins:
			if prior.distance_to(pos) < 50:
				free = false
				break
		if not free: continue
		pins.append(pos)
		pin_roles.append(kind)
		directions.append(pos.direction_to(point) if pos != point else dir)
		break

func collect(g, boss: Dictionary):
	goals.clear()
	roles.clear()
	occupied.clear()
	if boss.is_empty(): return
	if g.seal_locked: objectives(g, boss)
	if goals.is_empty(): add(boss.p - Vector2(0, 50), Kind.BOSS)

func refresh(g):
	pins.clear()
	directions.clear()
	pin_roles.clear()
	var boss: Dictionary = g.mirror.boss(g) if g.boss_spawned and not g.exit_open and not g.room_clear else {}
	collect(g, boss)
	if g.exit_open and not g.boss_spawned and not g.room_clear and not g.at_portal():
		locate(g.cues.screen(g, g.exit_position - Vector2(0, 46)), Kind.PORTAL, g.touch)
	if boss.is_empty(): return
	var offset: Vector2 = g.dungeon_view.position + g.dungeon_camera_offset() * g.dungeon_view.scale
	for i in range(goals.size()):
		locate(offset + goals[i] * g.dungeon_view.scale, roles[i], g.touch)
	track_double(g)

func track_double(g):
	var target: Vector2 = g.swap_path.view_point(g)
	if not target.is_finite(): return
	if Kind.PORTAL in pin_roles and target.distance_to(g.exit_position) <= g.EXIT_REACH and not g.swap_path.danger and not g.swap_path.aiming: return
	for i in range(goals.size()):
		if roles[i] == Kind.PAD and target.distance_to(goals[i]) < 45: return
	var p: Vector2 = g.dungeon_view.position + g.project_ground(target - Vector2(0, 22)) * g.dungeon_view.scale
	locate(p, Kind.DOUBLE, g.touch)

func diamond(d, p: Vector2, r: float, c: Color):
	d.draw_colored_polygon(PackedVector2Array([p + Vector2.UP * r, p + Vector2.RIGHT * r, p + Vector2.DOWN * r, p + Vector2.LEFT * r]), c)

func minimap(g, map: Rect2):
	for i in range(goals.size()):
		if roles[i] == Kind.BOSS: continue
		var p: Vector2 = g.map_point(goals[i], map).round()
		if roles[i] == Kind.PAD:
			g.draw_circle(p, 7, INK)
			g.draw_circle(p, 5, g.pads.tint(occupied[i]))
			if not occupied[i]: g.draw_circle(p, 2.5, INK)
			continue
		diamond(g, p, 7, INK)
		diamond(g, p, 5, COLORS[roles[i]])
		diamond(g, p, 2, INK)

func draw(g):
	for i in range(pins.size()):
		var p: = pins[i]
		var kind: = pin_roles[i]
		var risk: bool = kind == Kind.DOUBLE and g.swap_path.danger
		var c: Color = g.swap_path.tint(g) if kind == Kind.DOUBLE and (g.swap_path.aiming or risk) else COLORS[kind]
		var dir: = directions[i]
		var tip: = p + dir * (30 + sin(g.anim_time * 5) * 2)
		for width in [11, 7]:
			var base: Vector2 = tip - dir * width
			var side: Vector2 = dir.orthogonal() * width
			g.draw_polyline(PackedVector2Array([base + side, tip, base - side]), INK if width == 11 else c, 8 if width == 11 else 4)
		g.draw_circle(p, 20, INK)
		g.draw_arc(p, 17, 0, TAU, 28, c, 2.5)
		match kind:
			Kind.PORTAL:
				g.props.symbol(g, "Portal", Rect2(p - Vector2(16, 16), Vector2(32, 32)))
			Kind.BOSS:
				if g.crown.id >= 0: g.crown.stamp(g, g.crown.id, p, 31, 1)
				else: g.tower_echo.stamp(g, g.tower_echo.region(g.tower_floor()), p, 24)
			Kind.SEAL:
				diamond(g, p, 11, c)
				diamond(g, p, 6, INK)
				diamond(g, p, 3, Color.WHITE)
			Kind.PAD:
				g.twin.star(g, p, 11, c)
			Kind.DOUBLE:
				g.echo_art.draw(g, Rect2(p - Vector2(15, 13), Vector2(30, 26)))
				if risk:
					g.draw_circle(p + Vector2(13, -13), 10, INK)
					g.text_center_fit(p + Vector2(13, -7), "!", 13, 17, c)
				elif g.swap_path.aiming:
					diamond(g, p + Vector2(0, 16), 8, INK)
					diamond(g, p + Vector2(0, 16), 5, c)
				elif g.double_recharge > 0:
					var wait: = clampf(g.double_recharge / maxf(0.01, g.SWAP_COOLDOWN * g.tower_echo.cooldown_factor), 0, 1)
					g.draw_arc(p, 17, - PI / 2, TAU * wait - PI / 2, 28, Color("534668"), 4)
				elif not g.touch.enabled and ( not g.seal_locked or g.cues.teaching(g)):
					g.cute_panel(Rect2(p + Vector2(6, -25), Vector2(19, 18)), INK, c, 5, 1)
					g.text_center_fit(p + Vector2(15, -11), "R", 15, 13, c)
