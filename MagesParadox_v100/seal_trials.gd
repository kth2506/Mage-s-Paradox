extends RefCounted


const GOALS: = {2: 2, 3: 2, 5: 2, 6: 2, 7: 2, 8: 2, 10: 2, 11: 2, 12: 2, 13: 2, 14: 2, 15: 3, 16: 2, 17: 3, 18: 2, 19: 3}
const INK: = Color("17152f")
const GOLD: = Color("ffda81")
const BLUE: = Color("86e5ff")
const GREEN: = Color("8affca")
const RED: = Color("ff8876")
var hub: = Vector2.ZERO
var a: = Vector2.ZERO
var b: = Vector2.ZERO
var last: = Vector2.ZERO
var aim: = Vector2.ZERO
var path: Array[Vector2] = []
var elapsed: = 0.0
var progress: = 0.0
var armed: = false
var swapped: = false
var tracing_echo: = false
var locked: = false
var blocked: = -1
var bearing: = 0.0
var pace: = 1.0
var moon: = preload("res://moon_volley.gd").new()
var lasso: = preload("res://fox_lasso.gd").new()
var hunt: = preload("res://clock_hunt.gd").new()
var furnace: = preload("res://furnace_shot.gd").new()
var needle: = preload("res://needle_seal.gd").new()
var shells: = preload("res://pearl_shuffle.gd").new()
var lava: = preload("res://lava_seal.gd").new()

func obstacles(g) -> Array:
	var props: = [g.ULT_SHRINE_POSITION]
	for i in g.services.size():
		if not g.services[i].is_empty(): props.append(g.SERVICE_POINTS[i])
	if g.has_region_device(): props.append(g.gimmick_position83())
	return props


func clear_center(g, origin: Vector2) -> Vector2:
	var props: = obstacles(g)
	var keep_clear: = needle.CLEARANCE if g.sovereign.key == 3 else lava.REACH + lava.RADIUS + 40
	var best: = origin
	var score: = INF
	for i in 49:
		var candidate: = origin if i == 0 else origin + Vector2.from_angle((i - 1) * TAU / 16) * ceilf(i / 16.0) * 80
		var cost: float = candidate.distance_to(g.player)
		for p in props:
			cost += maxf(0.0, keep_clear - candidate.distance_to(p - Vector2(0, 25))) * 3
		if cost >= score or (i > 0 and not clear_ground(g, candidate)): continue
		best = candidate
		score = cost
		if i == 0 and cost == origin.distance_to(g.player): break
	return best

func flank(g, boss: Dictionary, center: Vector2 = hub):
	var side: = 1 if boss.p.x >= center.x else -1
	var spread: = 420 if g.crown != g.sovereign or g.sovereign.key in [3, 11, 14, 16, 19] else 370
	var props: = obstacles(g)
	for y in [80, -38, 205]:
		for sign_x in [side, - side]:
			var feet: = center + Vector2(sign_x * spread, y)
			if not g.on_floor(feet, 28) or g.pads.occupied(g, feet, 92): continue
			var body: Rect2 = g.seal_view.silhouette(g, feet).grow(36)
			if props.any( func(p): return body.has_point(p - Vector2(0, 25))): continue
			boss.p = feet
			return



func frame(focus: Vector2, player: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var margin: = (lava.REACH + lava.RADIUS + 22) * zoom
	var lo: = hub.y + (anchor.y + margin - 594) / zoom
	var hi: = hub.y + (anchor.y - margin - 135) / zoom
	var goal: = Vector2(clampf(focus.x, hub.x - 100, hub.x + 100), clampf(focus.y, lo, hi))
	return goal.lerp(focus, smoothstep(208, 345, player.distance_to(hub)))



func keep_visible(g, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var loom: bool = g.sovereign.key == 3
	var radius: = lava.REACH + lava.RADIUS + 22
	var extent: = needle.CLEARANCE if loom else radius
	var left: = 296 if g.touch.enabled else 42
	var right: = 865 if g.touch.enabled else 1054
	var lo: = Vector2(left, 135) + Vector2.ONE * extent * zoom
	var hi: = Vector2(right, 594) - Vector2.ONE * radius * zoom
	var pos: = anchor + (hub - focus) * zoom
	var weight: = 1.0 - smoothstep(208, 345, g.player.distance_to(hub))
	return focus + (pos - pos.clamp(lo, hi)) * (weight / zoom)

func begin(g, c, e):
	c.goal = GOALS[c.key]
	pace = 1.0 + 0.1 * (g.boss_phase - 1) + 0.08 * int(g.tower_floor() > 180)
	hub = g.player

	for i in 140:
		if clear_ground(g): break
		hub = hub.move_toward(Vector2(640, 390), 24)
	if c.key in [2, 3, 5, 11, 14, 16, 19]: hub = clear_center(g, hub)
	if c.key in [14, 16, 19]:
		c.goal = GOALS[c.key] + int(g.boss_phase > 1)
		c.anchor = hub
		c.target = hub
	bearing = g.player.direction_to(hub).angle() + c.turn * 0.48
	path.clear()
	blocked = -1
	if c.key == 15:
		var order: = [0, 1, 2]
		if g.rng.randi_range(0, 1): order.reverse()
		var first: int = g.rng.randi_range(0, 2)
		for j in 3: path.append(hub + Vector2.from_angle(bearing + TAU * order[(first + j) % 3] / 3) * 143)
	if c.key == 17:
		for j in 4: path.append(hub + Vector2.from_angle(bearing + c.turn * j * PI / 2) * 145)
	reset_step(g, c, e)

func clear_ground(g, origin: Vector2 = hub) -> bool:
	if g.crown == g.sovereign and g.sovereign.key == 3 and not needle.clear_track(g, origin): return false
	for i in 16:
		var ray: = Vector2.from_angle(i * TAU / 16)
		for r in [65, 130, 195]:
			if not g.on_floor(origin + ray * r, 23): return false
	return true

func reset_step(g, c, e):
	var dir: = Vector2.from_angle(bearing + c.turn * c.count * 1.91)
	a = hub - dir * 150
	b = hub + dir * 150
	elapsed = 0
	last = g.player
	aim = last
	armed = false
	locked = false
	swapped = false
	progress = 0
	match c.key:
		2: lava.start(hub, bearing, c.turn, c.count)
		3: needle.begin(g, c, hub)
		5: shells.begin(g, c, hub)
		6:

			if g.seal_view.gap(g.seal_view.silhouette(g, a), b) < 78:
				var swap_point: = a
				a = b
				b = swap_point
			e.p = a
		7: aim = g.double_position
		14: hunt.reset(c)
		16:
			b = hub + dir * 55
			lasso.begin(g, b, dir.orthogonal())
		19: moon.reset(c, self)
		17:
			a = path[c.count]
			b = path[c.count + 1]
			armed = c.count > 0
			if not armed: tracing_echo = false
		15:
			if c.count > 0: elapsed = 3.0
	if c.key != 6:

		var area: Rect2 = g.seal_view.zone([hub], needle.CLEARANCE if c.key == 3 else 252 if c.key in [2, 11] else 236)
		if c.key in [7, 8, 10]: area = area.merge(g.seal_view.zone([aim], 120))
		if (c.key in [11, 14, 16, 19] and c.count == 0) or (c.key in [2, 3, 5] and area.intersects(g.seal_view.silhouette(g, e.p))):
			flank(g, e)
		g.seal_view.reserve(g, e, area)

func moving(c) -> Vector2:
	match c.key:
		2: return lava.spring()
		13: return hub + Vector2.from_angle(elapsed * 1.6 * c.turn + bearing + c.count * PI) * 108
	return hub

func crossing(p: Vector2, q: Vector2, x: Vector2, width: float) -> bool:
	return p.distance_to(q) > 105 and minf(p.distance_to(x), q.distance_to(x)) > 29 and Geometry2D.get_closest_point_to_segment(x, p, q).distance_to(x) <= width



const WIRE: = 156.0
const HOLD_WIRE: = 119.0
const MEET: = 1.06
const DISCHARGE: = 0.87

func charged() -> bool:
	return armed and elapsed >= MEET and elapsed < MEET + DISCHARGE

func circuit(g, p: Vector2, q: Vector2) -> bool:
	aim = p.lerp(q, 0.5)
	if swapped: return true
	var span: = p.distance_to(q)
	if not g.double_active or span < HOLD_WIRE:
		armed = false
		progress = 0
		return false
	if not armed and span >= WIRE:
		armed = true
		elapsed = 0
	if armed:
		if elapsed >= MEET + DISCHARGE:
			elapsed = 0
			g.double_recharge = minf(g.double_recharge, 0.36)
		progress = 0.82 * minf(1, elapsed / MEET)
	return false

func draw_circuit(g, p: Vector2, q: Vector2):
	var d = g.draw_target
	var hot: = charged()
	var tint: = GREEN if hot else BLUE if armed else GOLD
	var center: = p.lerp(q, 0.5)
	d.draw_line(p, q, INK, 10)
	d.draw_line(p, q, tint, 4)
	if not armed:
		var axis: = p.direction_to(q)
		if axis.is_zero_approx(): axis = Vector2.RIGHT
		for side in [-1, 1]: arrow(d, center + axis * side * 86, axis * side, GOLD)
		return
	if hot:
		badge(g, center, GREEN, "exchange", 24)
		g.meter(Rect2(center + Vector2(-34, 37), Vector2(68, 6)), 1 - (elapsed - MEET) / DISCHARGE, GREEN)
	else:
		var t: = clampf(elapsed / MEET, 0, 1)
		for start: Vector2 in [p, q]:
			var at: = start.lerp(center, t)
			g.seal_art.glow(g, at, BLUE, 40)
			g.draw_spell_spirit(at, 2, 38, 1, 1)
			d.draw_circle(at, 5, Color("fff7ac"))
		d.draw_arc(center, 23, 0, TAU, 8, BLUE, 3)

func swap(c, origin: Vector2, end: Vector2):
	match c.key:
		7:
			if charged() and origin.distance_to(end) >= HOLD_WIRE: swapped = true
		8:
			if locked and origin.distance_to(aim) < 70 and end.distance_to(aim) > 105: swapped = true
		10:
			if armed and origin.distance_to(aim) <= 32: swapped = true
		11: furnace.launch(self, origin, end)
		17: armed = false
		12: last = end
		13: swapped = swapped or crossing(origin, end, moving(c), 48)

func objective(c) -> Vector2:
	match c.key:
		3: return needle.tip()
		12, 18: return hub
		5: return shells.position(shells.pearl, elapsed) if shells.revealed else shells.row
		2, 13: return moving(c)
		7: return aim
		6: return b
		16: return lasso.fires[1] if lasso.lit == 1 else lasso.fires[0]
		19: return moon.landing
		8: return aim
		10: return aim if armed else last
		11: return b if swapped else hub
		14: return hunt.hour(hub)
		17: return b if armed else a
		15: return hub
	return hub

func update(g, c, e, dt: float) -> bool:
	var p: Vector2 = g.player
	var clone: Vector2 = g.double_position
	var done: = false
	elapsed += dt * pace
	match c.key:
		2:
			progress = lava.tick(g, dt, pace)
			done = progress >= 1
		3:
			done = needle.tick(g, dt, pace)
			progress = needle.return_age / needle.RETURN if needle.caught.is_finite() else 0.0
		5: done = shells.tick(g, self, dt)
		6:
			if elapsed < 1.4:
				aim = b if g.pads.occupied(g, b, 52) else hub + (p - hub).limit_length(190)
			elif not locked:
				locked = true
				g.sfx("warning")
			if elapsed > 2.1:
				var old: Vector2 = e.p
				e.p = a.lerp(aim, clampf((elapsed - 2.1) / 0.48, 0, 1))
				if old != e.p and Geometry2D.get_closest_point_to_segment(p, old, e.p).distance_to(p) < 49 and not armed:
					armed = true
					g.take_boss_hit(14)
				done = Vector2(e.p).distance_to(b) < 62 and not armed
				if elapsed >= 2.58 and not done:
					g.seal_pressure.miss(g)
					reset_step(g, c, e)
		7: done = circuit(g, p, clone)
		8:
			if elapsed < 1.05: aim = p
			elif not locked:
				g.seal_view.reserve(g, e, g.seal_view.zone([aim], 120))
				locked = true
				g.sfx("warning")
			if elapsed >= 2.35 or swapped:
				done = g.double_active and clone.distance_to(aim) < 70 and p.distance_to(aim) > 105
				if not done:
					g.seal_pressure.miss(g, 12.0 if p.distance_to(aim) < 75 else 0.0)
					reset_step(g, c, e)
		10:
			if not armed:
				progress += minf(p.distance_to(last), dt * 380) / 185.0
				if progress >= 1:
					armed = true
					aim = p
					g.seal_view.reserve(g, e, g.seal_view.zone([aim], 120))
					elapsed = 0
					g.sfx("snap")
			elif swapped:
				done = g.clock_echo.fired and g.clock_echo.start.distance_to(aim) <= 32
				if not done and g.clock_echo.left <= 0: swapped = false
			elif not g.pads.occupied(g, aim, 32):
				armed = false
				progress = 0.5
			else: done = elapsed >= 0.52
		11: done = furnace.tick(g, self, dt)
		14: done = hunt.tick(g, c, self, dt)
		12:
			var orbit: Vector2 = g.pads.other(g, hub)
			var radius: = orbit.distance_to(hub)
			if g.double_active and g.pads.occupied(g, hub, 60) and radius >= 75 and radius <= 205 and last.distance_to(hub) >= 75 and orbit.distance_to(last) < 65:
				var arc: = (last - hub).angle_to(orbit - hub)
				progress = maxf(0, progress + arc * c.turn * (1 if c.count == 0 else -1) / PI)
			if g.clock_echo.fired:
				var before: Vector2 = g.clock_echo.start - hub
				var after: Vector2 = g.clock_echo.end - hub
				if before.length() >= 75 and before.length() <= 205 and after.length() >= 75 and after.length() <= 205:
					var sweep: float = before.angle_to(after) * c.turn * (1 if c.count == 0 else -1)
					if sweep > 0 and sweep <= PI * 0.75:
						progress += minf(0.4, sweep / PI)
						g.clock_echo.hit(g, hub)
			done = progress >= 1
		13:
			done = swapped or (g.clock_echo.fired and crossing(g.clock_echo.start, g.clock_echo.end, moving(c), 48))
		16:
			if c.trace.active(c): done = c.trace.remaining < 0.46
			else:
				lasso.walk(g, dt)
				progress = 0.37 * (int(lasso.lit & 1) + int((lasso.lit >> 1) & 1))
		19: done = moon.tick(g, c, self, dt)
		15:
			if g.pads.nearer(g, hub).distance_to(hub) > 410:
				elapsed = 0
				c.trace.clear()
			if elapsed >= 2.55:
				var hit: = -1

				for j in range(c.count, 3):
					if g.pads.occupied(g, path[j], 53):
						hit = j
						break
				if c.trace.active(c) and c.trace.leaf == c.count: hit = c.count
				if hit >= 0 and hit != blocked:
					done = hit == c.count
					if not done:
						c.trace.clear()
						c.strike(g, path[hit], 1.1)
						elapsed = 0
				blocked = hit
		17:
			if not armed and g.pads.occupied(g, a, 47):
				tracing_echo = p.distance_to(a) > 47
				armed = true
			var foot: = clone if tracing_echo else p
			if (tracing_echo and not g.double_active) or Geometry2D.get_closest_point_to_segment(foot, a, b).distance_to(foot) > 61: armed = false
			done = (c.trace.active(c) and c.trace.remaining < 0.82) or (armed and foot.distance_to(b) < 46)
		18:
			if not armed and (g.pads.occupied(g, hub, 64) or c.trace.active(c)):
				armed = true
				elapsed = 0
				g.sfx("warning")
			if armed:
				var braced: bool = g.double_active and g.pads.occupied(g, hub, 64)
				done = g.pads.other(g, hub).distance_to(hub) > 177 and (braced or (c.trace.active(c) and elapsed >= 0.28))
				if elapsed > 1.45 and not done:
					g.seal_pressure.miss(g, 12.0)
					reset_step(g, c, e)
	last = g.pads.other(g, hub) if c.key == 12 else p
	if not done: return false
	if c.key not in [2, 3]:
		var spark: Vector2 = e.p if c.key == 19 else objective(c)
		if c.key != 19: g.add_spell_visual(spark, c.element(), "link", 1, 0.32, e.p - spark)
		g.burst(spark, 55, c.tint())
	if c.key != 2: e.flash = 0.14
	if c.key in [3, 7, 8, 11, 13, 14, 16] or c.trace.active(c): g.double_recharge = minf(g.double_recharge, 0.45)
	c.count += 1
	if c.count < c.goal: g.sfx("chain")
	elif c.key not in [2, 3]: g.sfx("ward")
	if c.count >= c.goal: return true
	reset_step(g, c, e)
	return false

func badge(g, p: Vector2, tint: Color, icon: String, size: = 32.0):
	var d = g.draw_target
	var corners: = PackedVector2Array()
	for j in 5: corners.append(p + Vector2.from_angle(j * PI / 2) * size * 1.24)
	d.draw_colored_polygon(corners.slice(0, 4), INK)
	d.draw_polyline(corners, INK, 8)
	d.draw_polyline(corners, tint, 3)
	if icon == "exchange":
		g.seal_art.exchange(d, p, tint)
		return
	var idx: int = g.UPGRADE_ICON_KEYS.find(icon)
	if idx >= 0:
		d.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(p - Vector2.ONE * size * 0.64, Vector2.ONE * size * 1.28), Rect2(idx % 5 * 72, floori(idx / 5.0) * 72, 72, 72))
	else: g.text_center_fit(p + Vector2(0, 6), icon, 48, 17, tint)

func arrow(d, p: Vector2, v: Vector2, tint: Color):
	var side: = v.orthogonal() * 11
	var pts: = PackedVector2Array([p - v * 10 + side, p + v * 6, p - v * 10 - side])
	d.draw_polyline(pts, INK, 9)
	d.draw_polyline(pts, tint, 5)

func trail(d, x: Vector2, y: Vector2, tint: Color):
	d.draw_line(x, y, INK, 7)
	d.draw_dashed_line(x, y, tint, 3, 10)
	for j in 2: arrow(d, x.lerp(y, 0.3 + 0.35 * j), x.direction_to(y), tint)

func draw(g, c):
	var d = g.draw_target
	var p: Vector2 = g.player
	var clone: Vector2 = g.double_position
	var gem: = moving(c)
	var live: = GREEN if armed else GOLD
	match c.key:
		7: draw_circuit(g, p, clone)
		3: needle.draw(g, g.seal_view.feet)
		13:
			d.draw_line(p, clone, INK, 7)
			d.draw_line(p, clone, BLUE, 3)
			d.draw_arc(hub, 108, 0, TAU, 48, Color("bf9eff88"), 3)
			var delay: float = g.clock_echo.left if g.clock_echo.left > 0 else g.clock_echo.DELAY
			g.clock_echo.forecast(d, hub + Vector2.from_angle((elapsed + delay * pace) * 1.6 * c.turn + bearing + c.count * PI) * 108)
			badge(g, gem, GREEN if crossing(p, clone, gem, 48) else GOLD, "exchange")
		5: shells.draw(g, elapsed)
		6:
			var bait: bool = g.pads.occupied(g, b, 52) and aim == b
			trail(d, a, aim, GREEN if bait else RED if locked else GOLD)
			badge(g, b, GREEN if aim.distance_to(b) < 62 else GOLD, "guard")
			g.meter(Rect2(b + Vector2(-41, 48), Vector2(82, 7)), elapsed / 2.1, RED)
		8:
			var gap: = maxf(32, 102 - 59 * maxf(0, elapsed - 1.05))
			for sign in [-1, 1]:
				for j in range(-2, 3):
					var tooth: = aim + Vector2(j * 27, sign * (gap - abs(j) * 6))
					arrow(d, tooth, Vector2.UP * sign, RED if locked else GOLD)
			if locked:
				if g.double_active and clone.distance_to(aim) < 70 and p.distance_to(aim) > 105:
					badge(g, aim - Vector2(0, 78), GREEN, "guard", 20)
		10:
			var pos: Vector2 = (aim if armed else p) + Vector2(0, -78)
			badge(g, pos, RED if armed else GREEN, "Ⅱ" if armed else "haste", 27)
			g.meter(Rect2(pos + Vector2(-32, 37), Vector2(64, 6)), minf(1, elapsed / 0.52) if armed else progress, live)
		11: furnace.draw(g, self)
		14: hunt.draw(g, self)
		12:
			var direction: int = c.turn * (1 if c.count == 0 else -1)
			g.seal_art.socket(g, hub, g.pads.occupied(g, hub, 60))
			for j in 12:
				var v: = Vector2.from_angle(j * TAU / 12 + elapsed * 0.45 * direction)
				arrow(d, hub + v * 138, v.rotated(direction * PI / 2), GREEN if j < progress * 12 else GOLD)
			if progress > 0: d.draw_arc(hub, 111, - PI / 2, TAU * progress - PI / 2, 64, GREEN, 5)
		15:
			for j in 3:
				var show: bool = j == floori(elapsed / 0.85) and j >= c.count
				badge(g, path[j], GREEN if j < c.count else GOLD if show else BLUE, str(j + 1) if show else "focus", 43 if show else 30)
		16: lasso.draw(g, c, self)
		19: moon.draw(g, c, self)
		17:
			for j in range(c.count + 1, 3): d.draw_dashed_line(path[j], path[j + 1], Color("f8caff88"), 4, 9)
			trail(d, a, b, live)
			badge(g, a, live, "haste")
			badge(g, b, live, "focus")
		18:
			if not armed: badge(g, hub, GOLD, "blast")
			else: g.seal_art.socket(g, hub, c.trace.active(c) or g.pads.occupied(g, hub, 64))
			for j in 8:
				var v: = Vector2.from_angle(TAU * j / 8)
				arrow(d, hub + v * 177, v if armed else - v, BLUE if armed else GOLD)
				if armed: g.draw_skill_icon(hub + v * (40 + elapsed * 94), 1, "", 34)
