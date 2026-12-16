extends RefCounted


func keep_visible(g, focus: Vector2, anchor: Vector2, zoom: float, area: Rect2) -> Vector2:
	var weight: = 1.0 - smoothstep(100, 235, g.player.distance_to(g.player.clamp(area.position, area.end)))
	if weight <= 0: return focus
	area = area.expand(g.player)
	var margin: = area.size * 0.5 * zoom
	var lo: = Vector2(296 if g.touch.enabled else 42, 135) + margin
	var hi: = Vector2(865 if g.touch.enabled else 1054, 590) - margin
	var pos: = anchor + (area.get_center() - focus) * zoom
	var middle: = (lo + hi) * 0.5
	return focus + (pos - pos.clamp(lo.min(middle), hi.max(middle))) * (weight / zoom)



func silhouette(g, feet: Vector2) -> Rect2:
	var size: = Vector2(218, 166)
	if g.crown == g.upper:
		var side: float = (186 if g.upper.final else 147) + 7 * g.boss_phase
		size = Vector2(side, side + 20)
	elif g.crown == g.sovereign:
		var side: float = 23 * (9 * (1 + 0.05 * g.boss_phase) if g.sovereign.final else 8)
		size = Vector2(side, side + 13)
	elif g.crown.id >= 0:
		size = Vector2(180, 188)
	elif g.island_region >= 0:
		size = Vector2(236, g.archipelago.height(g.island_region) + 24)
	return Rect2(feet - Vector2(size.x * 0.5, size.y), size + Vector2(0, 28))

func gap(body: Rect2, p: Vector2) -> float:
	return p.distance_to(p.clamp(body.position, body.end))



func zone(points: Array, padding: float) -> Rect2:
	var box: = Rect2(points[0], Vector2.ZERO)
	for p in points: box = box.expand(p)
	return box.grow(padding)



func reserve(g, boss: Dictionary, area: Rect2):
	if boss.is_empty() or not area.intersects(silhouette(g, boss.p), true): return
	var body: = silhouette(g, Vector2.ZERO)
	var center: = area.get_center()
	var best: = Vector2.INF
	var cost: = INF

	var blocked: = Rect2(area.position - body.end, area.size + body.size).grow(12)
	var near: Vector2 = boss.p.clamp(blocked.position, blocked.end)
	var props: = [g.ULT_SHRINE_POSITION]
	for i in g.services.size():
		if not g.services[i].is_empty(): props.append(g.SERVICE_POINTS[i])
	for i in 19:
		var shift: = ceilf(i * 0.5) * 40 * (1 if i % 2 else -1)
		for seat: Vector2 in [Vector2(blocked.position.x, near.y + shift), Vector2(blocked.end.x, near.y + shift),
				Vector2(near.x + shift, blocked.position.y), Vector2(near.x + shift, blocked.end.y)]:
			var score: = seat.distance_to(boss.p) + 0.2 * seat.distance_to(center)

			if seat.distance_to(g.player) > g.swap_path.RANGE - 45: score += 250
			if score >= cost or seat.distance_to(g.player) < 92: continue
			if g.double_active and seat.distance_to(g.double_position) < 76: continue
			if not g.on_floor(seat, 28): continue
			var sprite: = Rect2(seat + body.position, body.size).grow(40)
			for prop in props:
				if sprite.has_point(prop - Vector2(0, 30)): score += 180
			if score >= cost: continue
			cost = score
			best = seat
		if best.is_finite() and absf(shift) > cost: break
	if best.is_finite():
		boss.p = best
		return

	var grid: Rect2i = g.room_grid()
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			var seat: Vector2 = g.ARENA.position + Vector2(x + 0.5, y + 0.5) * 40
			if blocked.has_point(seat) or seat.distance_to(g.player) < 92: continue
			if not g.on_floor(seat, 20): continue
			if seat.distance_to(center) < cost:
				cost = seat.distance_to(center)
				best = seat
	assert (best.is_finite(), "No open stance on the arena floor")
	if best.is_finite(): boss.p = best



func pair(g, boss: Dictionary, axis: Vector2) -> Array[Vector2]:
	var body: = silhouette(g, boss.p)
	var center: Vector2 = g.player
	var fallback: Array[Vector2] = []
	for i in 33:
		var hub: = center
		if i > 0:
			hub += Vector2.from_angle((i - 1) * TAU / 8) * (ceilf(i / 8.0) * 56)
		if not g.on_floor(hub, 25): continue
		for j in 12:
			var offset: = axis.rotated(ceilf(j * 0.5) * PI / 12 * (1 if j % 2 else -1)) * 104
			var a: = hub - offset
			var b: = hub + offset
			if not g.on_floor(a, 25) or not g.on_floor(b, 25): continue
			if not g.on_floor(hub - offset * 0.5, 16) or not g.on_floor(hub + offset * 0.5, 16): continue
			if fallback.is_empty(): fallback = [a, b]
			if not zone([a, b], 72).intersects(body, true): return [a, b]
	if fallback.is_empty():
		var mid: = Vector2(640, 390)
		fallback = [mid - axis * 104, mid + axis * 104]
	reserve(g, boss, zone(fallback, 72))
	return fallback

var feet: = Vector2.ZERO
var points: Array[Vector2] = []



func track(g, boss: Dictionary):
	feet = boss.p
	g.compass.collect(g, boss)
	points.assign(g.compass.goals)
	if g.crown == g.upper:
		points.append(g.upper.center)
	elif g.crown == g.sovereign and g.sovereign.key == 4 and not g.sovereign.swap_seen:
		points.append_array(g.sovereign.keep.gate_ends(g.sovereign))
	elif g.crown.id < 0 and g.island_region < 0 and g.stage == 2 and g.boss_link.ember > 0:
		points.append(g.double_position + Vector2.UP * g.boss_link.EMBER_HEIGHT)
	elif g.crown.id < 0 and g.island_region < 0 and g.stage == 3 and g.seal_relay == 0:
		points.append(g.seal_right)
	elif g.crown.id < 0 and g.island_region == 6:
		points.append_array(g.island_seal.anchors)
		points.append(g.island_seal.aim)
	elif g.crown.id < 0 and g.island_region == 1 and not g.boss_counter_regions.is_empty():
		var center: Vector2 = g.boss_counter_regions[0].pos
		for i in 8: points.append(center + Vector2.from_angle(i * PI / 4) * 139)

func lock_position(g, p: Vector2, head: float) -> Vector2:
	var above: = p - Vector2(0, head)
	var sign_x: float = -1 if g.player.x >= p.x else 1
	var best: = above
	var best_score: = - INF
	for offset: Vector2 in [Vector2(0, - head), Vector2(127 * sign_x, -64), Vector2(-127 * sign_x, -64),
			Vector2(0, 38), Vector2(125 * sign_x, 20), Vector2(-125 * sign_x, 20)]:
		var at: = p + offset
		var screen: Vector2 = g.cues.screen(g, at)
		var clear: bool = not g.compass.covered(screen) and not g.compass.under_control(g.touch, screen)
		var dist: = at.distance_to(g.player - Vector2(0, 32))
		if g.double_active: dist = minf(dist, at.distance_to(g.double_position - Vector2(0, 32)))
		for q in points: dist = minf(dist, at.distance_to(q))
		if clear and dist >= 82: return at
		var score: = minf(dist, 100) + (140 if clear else 0)
		if score > best_score:
			best = at
			best_score = score
	return best

func draw_floor(g):
	var jumping: bool = g.crown.id < 0 and g.island_region < 0 and g.stage == 3 and g.boss_phase == 2
	g.boss_release.emblem(g, g.duels.pose(feet) if jumping else feet)
	g.seal_pressure.draw_link(g)
	if g.summit.live(g): g.summit.floor_art(g)
	elif g.crown == g.upper: g.upper.draw_floor(g)
	elif g.crown == g.sovereign: g.sovereign.draw_floor(g)
	elif g.crown.id < 0 and g.island_region == 8:
		g.island_seal.sky.draw_eclipse_floor(g, g.island_seal)
	elif g.crown.id < 0 and g.island_region == 0:
		g.island_seal.reef.frog_floor(g, g.island_seal, feet)
	elif g.crown.id < 0 and g.island_region < 0 and g.stage == 3:
		if g.boss_phase == 1: g.seal_art.electrodes(g, false)
		else: g.duels.slam_floor(g)
	elif g.crown.id < 0 and g.island_region < 0 and g.stage == 4 and g.boss_phase == 2 and g.duels.covers_mirror(g):
		g.seal_art.shard(g, g.seal_spirit, 0, g.duels.matched(g))
