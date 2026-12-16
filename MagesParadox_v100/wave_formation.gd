extends RefCounted



const FRONT: = 314.0
const SPACING: = 50.0
const LANDING_CLEAR: = 260.0
const ANGLES: = [PI, 0.0, - PI / 2, PI / 2]
const CLEAR: = 39.0
var reserved: = PackedVector2Array()

func prepare(g):
	reserved.clear()
	var boss: Dictionary = g.mirror.boss(g)
	if not boss.is_empty():
		reserved.append(boss.p)
		if g.seal_locked:
			g.seal_view.track(g, boss)
			reserved.append_array(g.seal_view.points)
	for place in g.field_places(): reserved.append(place[0])

	if g.endless_round > 1:
		for item in g.treats.items: reserved.append(item.p)
	if g.double_active: reserved.append(g.double_position)

func free_slot(g, p: Vector2, occupied: Dictionary) -> bool:
	if occupied.is_empty(): return true
	var at: Vector2i = g.enemy_cell(p)
	for y in range(at.y - 1, at.y + 2):
		for x in range(at.x - 1, at.x + 2):
			var cell: = Vector2i(x, y)
			if occupied.has(cell):
				for enemy in occupied[cell]:
					if p.distance_squared_to(enemy.p) < CLEAR * CLEAR: return false
	return true

func clear_route(g, p: Vector2, portal: Vector2) -> bool:
	if not g.WIDE_ARENA.has_point(p) or not g.on_floor(p, 18): return false

	if g.seal_locked and g.double_active and p.distance_squared_to(g.double_position) < LANDING_CLEAR * LANDING_CLEAR: return false
	for other in reserved:
		if p.distance_squared_to(other) < 76 * 76: return false
	if portal.is_finite():

		var along: = Geometry2D.get_closest_point_to_segment(p, g.player, portal)
		if p.distance_squared_to(along) < 80 * 80: return false

	for ratio in [0.25, 0.5, 0.75]:
		if not g.on_floor(g.player.lerp(p, ratio), 7): return false
	return true

func plan(g, count: int, layout: int, first_side: int) -> PackedVector2Array:
	var result: = PackedVector2Array()
	if not g.endless_mode or count <= 0: return result
	prepare(g)
	var occupied: Dictionary = g.enemy_neighborhoods()
	var portal: Vector2 = g.exit_position if g.exit_open else Vector2.INF
	var angle: float = ANGLES[first_side]
	if not g.on_floor(g.player + Vector2.from_angle(angle) * FRONT, 24):
		angle = g.player.direction_to(g.TOP_DOWN_ROOM_CENTER).angle()


	# Start with a line the player can cut through in a single swap.
	if g.tower_floor() == 1 and g.replay_id < 0 and g.wave_batch_index == 0 and g.room_spawns == 0 and count == 3 and not g.exit_open:
		for turn in [0, 1, -1, 2]:
			var dir := Vector2.from_angle(angle + turn * PI / 2)
			for i in count:
				var seat: Vector2 = g.player + dir * (270 + i * 56)
				if not clear_route(g, seat, portal) or not free_slot(g, seat, occupied): break
				result.append(seat)
			if result.size() == count: return result
			result.clear()

	var district: int = posmod((g.tower_floor() - 1) / 3, 60)
	var wings: int = [1, 2, 4][layout]
	var turn: = 1 if district % 2 == 0 else -1
	angle += turn * (district % 3) * 0.14
	var arc: float = [2.82, 1.92, 1.16][layout]
	var spare: = PackedVector2Array()


	var spacing: = SPACING * 1.8 if count <= 7 else SPACING
	for pass_index in 2:

		var spread: = arc if pass_index == 0 else TAU / wings - arc
		for rank in 18:
			var radius: = (380.0 if g.seal_locked else FRONT) + SPACING * rank
			var width: = floori(spread * radius / spacing)
			if width == 0: continue
			var step: = spread / width
			var offset: = turn * (rank % 2) * spacing / radius * 0.25
			for column in width:

				var n: = ceili(column * 0.5) * (1 if column % 2 else -1)
				var pivot: = (n - 0.5 if width % 2 == 0 else float(n)) * step
				for i in wings:
					var seed_id: = int(hash(Vector3i(district + rank * 60, i + pass_index * wings, column)))
					var ray: = angle + (2 * i + pass_index) * PI / wings + pivot + offset
					ray += (posmod(seed_id, 9) - 4) / radius
					var distance: = radius + posmod(seed_id / 11, 9) - 4
					var p: Vector2 = g.player + Vector2.from_angle(ray) * distance
					if not clear_route(g, p, portal): continue
					if free_slot(g, p, occupied):
						result.append(p)
						if result.size() == count: return result
					else: spare.append(p)
	result.append_array(spare)
	if result.is_empty(): return result


	var available: = result.size()
	while result.size() < count:
		var index: = result.size()
		var base: = result[index % available]
		var shift: = Vector2.from_angle(index * 2.399963) * 17.0
		result.append(base + shift if clear_route(g, base + shift, portal) else base)
	result.resize(count)
	return result
