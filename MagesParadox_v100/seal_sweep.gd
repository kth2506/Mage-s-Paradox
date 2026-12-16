extends RefCounted



const REFUND: = 0.65
const INK: = Color("29142c")
const HOT: = Color("ff5968")
const GOLD: = Color("ffda86")
const MINT: = Color("76ffda")

func launch(g, path: PackedVector2Array, delay: float, span: float, radius: = 24.0):
	g.add_biome_mark82(path[0], radius, delay, span, Rect2(), 16)
	g.biome_marks82.back().sweep = path

func opening(g, origin: Vector2, delay: float, turn: float):
	var p: Vector2 = g.player
	var axis: = origin.direction_to(p)
	if axis.is_zero_approx(): axis = Vector2.RIGHT
	match g.stage:
		1:
			if g.seal_locked: axis = g.paper_direction
			for side: float in [-1, 1]:
				var wing: = axis.orthogonal() * side
				launch(g, [p + wing * 205 - axis * 88, p + wing * 86 - axis * 48, p, p - wing * 85 + axis * 98], delay, 1.08)
		2:
			for side: float in [-1, 1]:
				var wing: = axis.orthogonal() * side
				launch(g, [p - axis * 186 + wing * 36, p - axis * 100 + wing * 89, p + wing * 54, p + axis * 72, p + axis * 156 - wing * 43], delay, 1.26)
		3:
			if g.seal_locked: axis = Vector2.DOWN if g.boss_phase == 2 else Vector2.RIGHT
			var core: Vector2 = g.relay_position() if g.seal_locked else p + axis.orthogonal() * 109 * turn
			for side: float in [-1, 1]:
				var edge: = core + axis.orthogonal() * side * 109
				launch(g, [edge - axis * side * 192, edge + axis * side * 192], delay, 1.18, 29)
		4:
			var mid: = origin if g.seal_locked else p.move_toward(origin, 113)
			for side: float in [-1, 1]:
				var offset: Vector2 = (p - mid).limit_length(198) * side
				var across: = axis.orthogonal() * side * turn
				launch(g, [mid + offset - across * 177, mid + offset, mid + offset + across * 177], delay + (0.31 if side < 0 else 0.0), 1.02)

func cast(g, beat: int, delay: float) -> bool:
	var floor_id: = 1 + posmod(g.tower_floor() - 1, 180)
	var p: Vector2 = g.player
	var late: bool = g.boss_phase > 1
	var turn: = 1.0 if (beat + int(late)) % 2 == 0 else -1.0
	var c = g.crown
	match floor_id:
		6, 9, 12, 15:

			if beat % 2 == 0: return false
			opening(g, g.seal_spirit, delay, turn)
		18:
			var path: = PackedVector2Array([p + Vector2(-195 * turn, -52), p + Vector2(-98 * turn, 54), p,
				p + Vector2(98 * turn, -54), p + Vector2(195 * turn, 52)])
			launch(g, path, delay, 1.17)
			var second: = path.duplicate()
			second[0].y += 98
			launch(g, second, delay + 0.42, 1.17)
		21:
			var axis: Vector2 = c.keep.axis(c).orthogonal() * 193 * turn
			var q: Vector2 = g.double_position if g.double_active else p + c.keep.axis(c) * 180
			launch(g, [p - axis, p + axis], delay, 1.12, 30)
			launch(g, [q + axis, q - axis], delay + 0.31, 1.12, 30)
		24:
			var nose: Vector2 = c.trial.hub + c.trial.lava.jet() * 162
			var aim: = nose.direction_to(p)
			if aim.is_zero_approx(): aim = Vector2.RIGHT
			for i in range(-1, 2):
				var ray: = aim.rotated(i * 0.51)
				launch(g, [nose + aim.orthogonal() * i * 51, nose + ray * 193, nose + ray * 392], delay + 0.12 * abs(i), 1.24)
		27:
			for side: float in [-1, 1]:
				var bias: = Vector2(159 * turn, 138 * side)
				launch(g, [p - bias, p + bias], delay + (0.37 if side > 0 else 0.0), 1.1, 22)
		30:
			var axis: Vector2 = c.anchor.direction_to(c.target)
			var edge: = axis.orthogonal() * turn
			var mid: Vector2 = c.anchor.lerp(c.target, 0.5)
			for side: float in [-1, 1]:
				var lock: Vector2 = c.anchor if side < 0 else c.target
				var path: = PackedVector2Array([lock + edge * side * 206, lock + edge * side * 103, lock, mid])
				if late: path.append(mid - edge * side * 122)
				launch(g, path, delay, 1.31, 28)
		33:
			var axis: Vector2 = g.mirror.boss(g).p.direction_to(p)
			if axis.is_zero_approx(): axis = Vector2.RIGHT
			for side: float in [-1, 1]:
				var wing: = axis.orthogonal() * side
				launch(g, [p - axis * 220 + wing * 40, p - axis * 94 + wing * 125, p + wing * 140, p + axis * 202 + wing * 69], delay, 1.2, 22)
		36:

			delay += g.island_seal.SURGE_DELAY - 1.45
			var crest: Dictionary = g.boss_counter_regions[0] if not g.boss_counter_regions.is_empty() else {}
			var center: Vector2 = crest.get("pos", p)

			var outward: = center.direction_to(crest.get("berth", center))
			if outward.is_zero_approx(): outward = Vector2.from_angle(PI * 0.5 * (beat % 2))
			var axis: = outward.orthogonal().rotated(turn * 0.21) * turn
			for j in 2:
				var path: = PackedVector2Array()
				for k in 13:
					var swing: float = (k / 12.0 - 0.5) * (1 if j == 0 else -1) * turn
					var rise: = 72.0 * (1.0 - cos(swing * PI))
					var bend: float = - rise if j == 0 else 112.0 + rise
					path.append(center + axis * (swing * 452) + axis.orthogonal() * bend * turn)
				launch(g, path, delay + 0.22 * j, 1.12, 23)
				g.biome_marks82.back().clapper = true
		39:
			var loom = g.island_seal.loom
			var axis: Vector2 = g.island_seal.anchors[0].direction_to(loom.center)
			var side: = axis.orthogonal() * turn
			for sign_y: float in [-1, 1]:
				var path: = PackedVector2Array()
				for i in 17:
					var t: = i / 16.0
					var reach: = lerpf(228, -206, t)
					var wing: = cos(PI * t) * (152 if late else 132) + sin(TAU * t) * 74
					path.append(loom.center + axis * reach + side * (wing * sign_y + turn * (33 if late else 0)))
				launch(g, path, delay + (0.22 if sign_y > 0 else 0.0), 1.28, 22)
		42:
			var center: Vector2 = p.lerp(g.double_position, 0.5)
			for sign_y: float in [-1, 1]:
				var curl: = PackedVector2Array()
				for i in 13:
					var u: = i / 12.0
					curl.append(center + Vector2.from_angle(u * PI * turn) * (215 - u * 113) * sign_y)
				launch(g, curl, delay, 1.32, 22)
		48:
			var row: Vector2 = c.trial.shells.row
			for side: float in [-1, 1]:
				var path: = PackedVector2Array()
				for i in 7:
					var height: = 145 if i % 2 == 0 else 92
					path.append(row + Vector2((i - 3) * 83 * turn, height) * side)
				launch(g, path, delay + (0.26 if side > 0 else 0.0), 1.16, 25)
		60:
			var axis: Vector2 = c.tide.axis(c)
			var across: = axis.orthogonal() * turn
			for side: float in [-1, 1]:
				var path: = PackedVector2Array()
				for i in 13:
					var t: = i / 12.0
					path.append(p + axis * lerpf(-205, 205, t) + across * side * (148 - 47 * sin(PI * t)))
				launch(g, path, delay + (0.28 if side > 0 else 0.0), 1.22, 28)
		63, 66, 69, 72, 75, 78, 81, 84, 87:
			clockwork(g, floor_id, delay, turn)
		90:
			var hub: Vector2 = c.trial.hub
			for j in 2:
				var path: = PackedVector2Array()
				for i in 21:
					var t: = i / 20.0
					if late: t += sin(TAU * t * 3) * 0.045
					var a: float = c.trial.hunt.angle + PI * j + turn * (5.6 if j == 0 else -3.1) * t
					path.append(hub + Vector2.from_angle(a) * (58 if j == 0 else 198))
				launch(g, path, delay + 0.15 * j, 1.41)
		93, 96, 99, 102, 105, 108, 111, 114, 117:
			forest(g, floor_id, delay, turn)
		120:
			var landing: Vector2 = c.trial.moon.landing
			var axis: Vector2 = c.trial.hub.direction_to(landing) * turn
			if late: axis = axis.orthogonal()
			for side: float in [-1, 1]:
				var path: = PackedVector2Array()
				for i in 17:
					var a: float = lerpf(0.34, PI - 0.34, i / 16.0)
					path.append(landing + axis * 224 * cos(a) + axis.orthogonal() * side * (182 if late else 201) * sin(a))
				launch(g, path, delay, 1.43, 24)
		123, 126, 129, 132, 135, 138, 141, 144, 147, 150:
			skyway(g, floor_id, delay, turn)
		153, 156, 159, 162, 165, 168, 171, 174, 177, 180:
			archive(g, floor_id, delay, turn)
		_:


			if floor_id <= 30 or (beat + int(late)) % 2 == 0: return false
			var side: = 1.0 if (beat / 2 + floor_id / 3 + int(late)) % 2 == 0 else -1.0
			crossfire(g, (floor_id - 1) / 30, delay, side)
	return true



func clockwork(g, floor_id: int, delay: float, turn: float):
	var s = g.island_seal
	var t = g.sovereign.trial
	var p: Vector2 = g.player
	var axis: Vector2 = p.direction_to(g.double_position)
	if axis.is_zero_approx(): axis = Vector2.RIGHT
	var side: = axis.orthogonal()
	for sign_x: float in [-1, 1]:
		var off: = side * sign_x
		var path: = PackedVector2Array()
		var lag: = 0.19 if sign_x > 0 else 0.0
		match floor_id:
			63:
				var center: Vector2 = g.mirror.boss(g).p
				for i in 9:
					var a: = turn * (i - 4) * 0.36
					path.append(center + axis.rotated(a) * sign_x * (110 if i % 2 else 179))
			66:
				var high: Vector2 = s.anchors[3].direction_to(s.anchors[2])
				var rim: = high.orthogonal() * sign_x
				for j in 9:
					var u: = j / 8.0
					path.append(s.anchors[3] + high * lerpf(-106, 249, u) + rim * (184 - 119 * u * u))
			69:
				for i in 13:
					var u: = i / 12.0
					path.append(p + off * (108 + 40 * sin(TAU * u)) + axis * turn * lerpf(-205, 205, u))
			72:
				var center: Vector2 = s.sky.hub
				var ray: Vector2 = s.sky.shadow_dir(s)
				var rim: = ray.orthogonal() * sign_x
				path = PackedVector2Array([center - ray * 158 + rim * 38, center + rim * 93, center + ray * 219 + rim * 216])
			75:
				for i in 13:
					var u: = i / 12.0
					path.append(s.sky.hub + Vector2(lerpf(-221, 221, u) * turn, sign_x * (143 - 64 * sin(PI * u))))
			78:
				path = PackedVector2Array([p - axis * 192 + off * 82, p + axis * 140 + off * 82, p + axis * 184 + off * 127, p - axis * 85 + off * 176])
			81:
				var vent: Vector2 = t.hub.direction_to(t.b)
				var rim: = vent.orthogonal() * sign_x
				path = PackedVector2Array([t.b + rim * 68, t.hub + vent * 82 + rim * 154, t.hub + rim * 96, t.hub - vent * 182 + rim * 133])
			84:
				for i in 15:
					var a: float = turn * 1.18 * cos(i * PI / 14)
					path.append(t.hub + Vector2.from_angle(a) * sign_x * 181)
			87:
				var blade: Vector2 = t.hub.direction_to(t.moving(g.sovereign))
				path = PackedVector2Array([t.hub + blade.rotated(1.25 * sign_x) * 198, t.hub + blade * 115, t.hub + blade.rotated(-0.69 * sign_x) * 188])
		launch(g, path, delay + lag, 1.29, 22)



func forest(g, floor_id: int, delay: float, turn: float):
	var p: Vector2 = g.player
	var c = g.crown
	var trial = g.sovereign.trial
	var boss: Vector2 = g.mirror.boss(g).p
	var axis: = boss.direction_to(p)
	if axis.is_zero_approx(): axis = Vector2.RIGHT
	for side: float in [-1, 1]:
		var wing: = axis.orthogonal() * side
		var path: = PackedVector2Array()
		match floor_id:
			93:
				var rush: Vector2 = c.start.direction_to(c.target)
				if rush.is_zero_approx(): rush = axis
				var horn: = rush.orthogonal() * side
				path = PackedVector2Array([c.target - rush * 230 + horn * 77, c.target + horn * 122, c.target + rush * 85 + horn * 79, c.target + rush * 107 + horn * 34])
			96:
				for j in 15:
					var angle: = turn * j * 0.24 + side * PI / 2
					path.append(c.games.hub + Vector2.from_angle(angle) * (221 - j * 10))
			99:
				path = PackedVector2Array([boss + wing * 43, boss + axis * 80 + wing * 103, boss + axis * 148 + wing * 61, boss + axis * 267 + wing * 166])
			102:
				for j in 6:
					path.append(p + axis * (j * 90 - 225) + wing * (63 if j % 2 else 153))
			105:
				for j in 15:
					var f: = j / 14.0
					path.append(p + axis * lerpf(-230, 230, f) + wing * (88 + 70 * sin(PI * f)))
			108:
				for j in 17:
					var f: = j / 16.0
					path.append(trial.hub + Vector2(side * (124 + 74 * cos(f * 3 * PI)), lerpf(-224, 224, f)))
			111:
				for j in 17:
					var a: = j * 0.195 + PI * 0.5 * side
					path.append(trial.b + Vector2.from_angle(a) * (179 + 21 * cos(3 * a)))
			114:
				for j in 13:
					var a: = j * 0.32
					path.append(trial.b + Vector2.from_angle(a * side) * lerpf(197, 76, j / 12.0))
			117:
				path = PackedVector2Array([trial.hub + wing * 45, trial.hub + axis * 106 + wing * 122, trial.hub + axis * 211 + wing * 61, trial.hub + axis * 275 + wing * 91])
		if turn < 0 and floor_id != 96: path.reverse()
		launch(g, path, delay + (0.16 if side > 0 else 0.0), 1.23, 22)



func skyway(g, floor_id: int, delay: float, turn: float):
	var c = g.upper
	var hub: Vector2 = c.center
	var axis: Vector2 = c.direction
	var wing: = axis.orthogonal()
	for side: float in [-1, 1]:
		var off: = wing * side
		var path: = PackedVector2Array()
		match floor_id:
			123:
				for j in 13:
					var t: = j / 12.0
					path.append(hub + axis * lerpf(-224, 205, t) + off * (131 + 47 * sin(2 * PI * t)))
			126:
				for j in 15:
					var v: = axis.rotated(turn * j * 0.17) * side
					path.append(hub + v * (71 + 9 * j))
			129:
				path = PackedVector2Array([hub - axis * 192 + off * 129, hub + off * 43, hub + axis * 192 + off * 129, hub + axis * 192 - off * 117])
			132:
				var bird: Vector2 = c.sky.chick(c)
				for j in 10:
					var t: = j / 9.0
					path.append(bird + Vector2(side * (187 + 32 * sin(PI * t)), lerpf(-272, 106, t)))
			135:
				var p: Vector2 = g.player
				path = PackedVector2Array([p + off * 210 - axis * 86, p + off * 100 - axis * 86, p + off * 100 + axis * 78, p + off * 223 + axis * 78])
			138:
				for j in 18:
					var angle: = j * 0.29
					path.append(hub + off * 108 + axis.rotated(angle * side + 0.45) * (126 - 4 * j))
			141:
				for j in 17:
					var a: = lerpf(-1.21, 1.21, j / 16.0)
					path.append(hub + axis * 163 * sin(a) + off * (62 + 44 * cos(a)))
			144:
				var rod: Vector2 = c.start
				path = PackedVector2Array([rod + off * 195, rod + off * 72 + axis * 107, rod + off * 138 + axis * 105, rod + off * 51 + axis * 206, rod + off * 87 + axis * 293])
			147:
				var ray: = axis.rotated(side * TAU / 3)
				path = PackedVector2Array([hub + off * 184 + axis * 146, hub + ray * 134, hub + ray * 208 - axis * 106])
			150:
				var bank: = Vector2.from_angle(c.timer * 0.39 * c.turn)
				var up: = bank.orthogonal() * side
				for j in 15:
					var t: = j / 14.0
					path.append(hub + bank * lerpf(-254, 254, t) + up * (197 - 63 * sin(2 * PI * t)))
		if turn < 0 and floor_id != 126: path.reverse()
		launch(g, path, delay + (0.16 if side > 0 else 0.0), 1.26, 22)


func archive(g, floor_id: int, delay: float, turn: float):
	var c = g.upper
	var hub: Vector2 = c.center
	var u: Vector2 = c.direction
	var v: = u.orthogonal()
	for side: float in [-1, 1]:
		var path: = PackedVector2Array()
		for i in 17:
			var t: = i / 16.0
			var along: = lerpf(-224, 224, t)
			var a: = PI * t
			var at: = Vector2.ZERO
			match floor_id:
				153:
					at = Vector2(along, side * (139 + 64 * sin(2 * a + turn * 0.5)))
				156:
					at = u * along + v * side * (65 + absf(along) * 0.74)
				159:
					at = u * (211 - 76 * sin(a)) + v * (along + side * 51 * sin(a * 2))
					at *= side
				162:
					at = (u * along + v * (189 - absf(along) * 0.84)) * side
				165:
					at = Vector2((182 + 42 * cos(3 * a)) * side, along)
				168:
					at = Vector2.from_angle(a * 1.22 * turn) * (210 - t * 64) * side
				171:
					at = (u * along + v * (130 + 42 * sin(a * 4))) * side
				174:
					at = u * along + v * side * (96 + 100 * sin(a))
				177:
					at = (u * (207 - 129 * sin(a)) + v * sin(a * 2) * 172) * side
				180:
					var n: = 3 if c.turn > 0 else 5
					var edge: = t * n * 0.5
					var angle: float = - PI / 2 + TAU * floorf(edge) / n
					at = Vector2.from_angle(angle).lerp(Vector2.from_angle(angle + TAU / n), fposmod(edge, 1.0)) * side * (262 if n == 3 else 222)
			path.append(hub + at)
		if turn * side < 0: path.reverse()
		launch(g, path, delay + (0.22 if turn * side > 0 else 0.0), 1.37, 21)



func crossfire(g, region: int, delay: float, side: float):
	var p: Vector2 = g.player
	var delta: Vector2 = g.double_position - p
	if not g.double_active or delta.length() < 88: delta = Vector2.RIGHT * 160
	var axis: = delta.normalized()
	var wing: = axis.orthogonal() * side
	match region:
		1:
			for sign_x: float in [-1, 1]:
				var offset: = axis * sign_x
				launch(g, [p + offset * 159 - wing * 93, p + offset * 94 - wing * 62, p + offset * 45, p + offset * 100 + wing * 110], delay, 1.18)

func age(m: Dictionary) -> float:
	return m.art_span - m.duration if m.active else - m.warning

func sample(m: Dictionary, t: float) -> Vector2:
	var path: PackedVector2Array = m.sweep
	var at: = clampf(t / m.art_span, 0, 1) * (path.size() - 1)
	var i: = mini(floori(at), path.size() - 2)
	return path[i].lerp(path[i + 1], at - i)



func contact(g, m: Dictionary, point: Vector2, start: float, end: float) -> float:
	var path: PackedVector2Array = m.sweep
	var step: float = m.art_span / (path.size() - 1)
	var lo: = maxf(0, start)
	var hi: = minf(m.art_span, end)
	if hi <= lo: return INF
	for i in range(floori(lo / step), mini(ceili(hi / step), path.size() - 1)):
		var t: = maxf(lo, step * i)
		var duration: = minf(hi, step * (i + 1)) - t
		var velocity: Vector2 = (path[i + 1] - path[i]) / step
		var offset: Vector2 = path[i] + velocity * (t - step * i) - point
		var hit: float = g.battle_art.contact_time(offset, velocity, m.radius, duration)
		if hit < duration: return t + hit
	return INF


func bell_guard(g, m: Dictionary) -> bool:
	return m.has("clapper") and g.island_seal.bells_guard(g)

func block_time(g, m: Dictionary, start: float, end: float) -> float:
	if not g.double_active: return INF
	return contact(g, m, g.double_position, start, end)

func hazard_time(g, m: Dictionary, point: Vector2, after: float, end: float) -> float:
	if (point == g.player or point == g.double_position) and bell_guard(g, m): return INF
	var now: = age(m)
	var hit: = contact(g, m, point, now + after, now + end)

	if hit < INF and point == g.player and block_time(g, m, now, hit) < hit: return INF
	return hit - now



func risky_swap(g) -> bool:
	if not g.swap_path.danger or g.swap_path.aiming: return false
	for m in g.biome_marks82:
		if not m.has("sweep") or m.has("blocked") or bell_guard(g, m): continue
		var now: = age(m)
		if contact(g, m, g.double_position, now, now + g.battle_art.ALERT_WINDOW) < INF: return true
	return false

func advance(g, m: Dictionary, dt: float):
	if m.has("blocked"):
		m.duration -= dt
		return
	var start: = age(m)
	var end: float = minf(m.art_span, start + dt)
	m.warning = maxf(0, - end)
	if end < 0: return
	m.active = true
	m.duration = m.art_span - end
	var hit: = contact(g, m, g.player, start, end)
	var block: = block_time(g, m, start, end)
	m.pos = sample(m, minf(end, minf(hit, block)))
	if block < hit or (hit < INF and bell_guard(g, m)):
		stop(m)
		if m.has("royal"): g.royal.intercept(g, m)
		g.double_recharge = maxf(0, g.double_recharge - REFUND)
		g.spawn_motes81(m.pos, MINT, 7, false)
		g.sfx("snap")
	elif hit < INF:
		if m.get("signature", false): g.boss_pattern_hit = true
		m.duration = 0
		g.take_boss_hit(m.damage)
		g.burst(m.pos, m.radius, HOT)

func stop(m: Dictionary):
	m.blocked = true
	m.damage = 0
	m.duration = 0.26

func intercept(g, m: Dictionary, now: float) -> float:
	var cut: = block_time(g, m, now, m.art_span)
	if bell_guard(g, m): return minf(cut, contact(g, m, g.player, now, m.art_span))
	if cut < INF and contact(g, m, g.player, now, cut) < cut: return INF
	return cut

func draw_path(g, m: Dictionary):
	if m.has("blocked"): return
	if m.has("royal"):
		g.royal.art.track(g, m, age(m))
		return
	var d = g.draw_target
	var now: = age(m)
	var path: PackedVector2Array = m.sweep
	var stop: float = minf(m.art_span, intercept(g, m, now))
	if stop <= maxf(0, now) + 0.003: return
	var alpha: = 0.91 - 0.55 * smoothstep(0, 1.55, m.warning)
	var line: = PackedVector2Array([m.pos])
	var step: float = m.art_span / (path.size() - 1)
	for i in range(1, path.size() - 1):
		if i * step > now and i * step < stop: line.append(path[i])
	line.append(sample(m, stop))
	d.draw_polyline(line, Color(INK, alpha * 0.84), 10, true)
	d.draw_polyline(line, Color(HOT, alpha * 0.8), 4, true)
	d.draw_polyline(line, Color(GOLD, alpha * 0.55), 1.5, true)
	var t: = fposmod(now * 0.55, 0.26)
	while t < stop:
		if t > now + 0.1:
			var p: = sample(m, t)
			var dir: = sample(m, t - 0.02).direction_to(sample(m, t + 0.02))
			var w: = dir.orthogonal() * 7
			var arrow: = PackedVector2Array([p - dir * 7 + w, p + dir * 3, p - dir * 7 - w])
			d.draw_polyline(arrow, Color(INK, alpha), 6)
			d.draw_polyline(arrow, Color(GOLD, alpha), 3)
		t += 0.26

func shield(d, p: Vector2, alpha: float):
	var pts: = PackedVector2Array([p + Vector2(-13, -10), p + Vector2(0, -14), p + Vector2(13, -10),
		p + Vector2(11, 5), p + Vector2(0, 15), p + Vector2(-11, 5), p + Vector2(-13, -10)])
	d.draw_colored_polygon(pts, Color(INK, alpha))
	d.draw_polyline(pts, Color(MINT, alpha), 3)
	d.draw_polyline(PackedVector2Array([p + Vector2(-6, -1), p + Vector2(-1, 4), p + Vector2(7, -5)]), Color(MINT, alpha), 3)


func draw_heads(g):
	var d = g.draw_target
	var patterns = g.battle_art.patterns
	var pending: = false
	for m in g.biome_marks82:
		if not m.has("sweep"): continue
		var p: Vector2 = m.pos
		if m.has("blocked"):
			if m.has("dispersed"): g.royal.art.shatter(g, m)
			else: shield(d, p - Vector2(0, 55 - 100 * m.duration), m.duration / 0.26)
			continue
		var now: = age(m)
		if not pending and g.options84.hints and not m.has("royal"):
			pending = intercept(g, m, now) < INF
		var r: float = m.radius
		var power: = 1.0 - smoothstep(0, 1.4, m.warning)
		var size: = r * (1.4 + 0.6 * power)
		if m.active:
			var last: = p
			for j in range(1, 7):
				var past: = sample(m, now - 0.036 * j)
				if last == past: break
				d.draw_line(last, past, Color(HOT, 0.8 - j * 0.1), r * (1.32 - 0.18 * j))
				d.draw_line(last, past, Color(GOLD, 1 - j * 0.15), r * (0.54 - 0.07 * j))
				last = past
		if m.has("royal"):
			g.royal.art.head(g, m, power)
			continue
		for side: float in [-1, 1]:
			var tip: = p + Vector2(side * (r + 14 * (1 - power)), 0)
			var edge: = Vector2(side * 7, 9)
			var points: = PackedVector2Array([tip - edge, tip, tip - Vector2(edge.x, - edge.y)])
			d.draw_polyline(points, INK, 7)
			d.draw_polyline(points, HOT.lerp(GOLD, power * 0.42), 4)
		patterns.stamp(g, patterns.theme(g), p, size, 0.74 + power * 0.26)
	if pending and ( not g.swap_path.danger or g.swap_path.aiming):
		shield(d, g.double_position - Vector2(0, 81), 1)
