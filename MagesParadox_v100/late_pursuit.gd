extends RefCounted



static func prime(g):
	if posmod(g.tower_floor() - 1, 180) < 90: return
	var last: = 0.0
	for mark in g.boss_counter_regions:
		last = maxf(last, mark.warning + mark.duration)
	g.crown.cast_origin = g.player
	g.crown.echo_delay = maxf(0.35, last - 0.6)

static func fire(g):
	var f: = 1 + posmod(g.tower_floor() - 1, 180)
	var p: Vector2 = g.player
	var axis: Vector2 = g.crown.cast_origin.direction_to(p)
	if axis.is_zero_approx():
		axis = g.mirror.boss(g).get("p", p).direction_to(p)
		if axis.is_zero_approx(): axis = Vector2.RIGHT
	var turn: = 1 if (g.mirror.pattern_cursor + g.boss_phase) % 2 else -1
	var flank: = axis.orthogonal() * turn
	var first: int = g.biome_marks82.size()
	var delay: = 1.28 if f <= 120 else 1.15
	if g.boss_phase > 0: delay -= 0.12
	var sweep = g.seal_pressure.sweeps


	if f <= 120:
		match f:
			93: sweep.launch(g, [p - axis * 270, p, p + axis * 165, p + axis * 210 + flank * 130], delay, 1.12, 32)
			96:
				for side in [-1, 1]:
					var spiral: = PackedVector2Array()
					for j in 15: spiral.append(p + flank.rotated(j * 0.26 * turn) * side * (14 - j) * 16)
					sweep.launch(g, spiral, delay, 1.36)
			99:
				for side in [-1, 1]:
					sweep.launch(g, [p - axis * 165 + flank * side * 140, p, p + axis * 92, p + axis * 168 + flank * side * 108], delay, 1.12)
			102:
				sweep.launch(g, [p - flank * 241, p + flank * 223], delay, 0.97, 28)
				sweep.launch(g, [p + axis * 211, p - axis * 223], delay + 0.4, 0.97, 28)
			105:
				for side in [-1, 1]:
					sweep.launch(g, [p + flank * 213 * side, p + axis * 112 * side + flank * 98 * side, p, p - axis * 129 * side + flank * 76 * side, p - flank * 202 * side], delay, 1.41)
			108: sweep.launch(g, [p + flank * 218, p - axis * 97, p, p + axis * 122, p + flank * 218], delay, 1.36, 31)
			111:
				for side in [-1, 1]:
					sweep.launch(g, [p + axis * 192 * side, p + flank * 104 * side + axis * 96 * side, p, p + flank * 167 * side], delay + 0.21 * side, 1.13)
			114:
				for side in [-1, 1]:
					sweep.launch(g, [p + flank * side * 197 - axis * 123, p + axis * 89 + flank * side * 95, p, p + axis * 167 - flank * side * 121], delay, 1.3)
			117: sweep.launch(g, [p + axis * 227, p - axis * 92, p - axis * 152 + flank * 52, p - axis * 92 + flank * 105, p + axis * 189 + flank * 105], delay, 1.46, 36)
			120:
				for side in [-1, 1]:
					sweep.launch(g, [p + flank * side * 235, p + axis * 158 + flank * side * 138, p, p - axis * 158 - flank * side * 138, p - flank * side * 235], delay + 0.27 * (side + 1), 1.42, 28)

	elif f <= 150:
		match f:
			123: sweep.launch(g, [p - axis * 233 + flank * 75, p - axis * 91 - flank * 68, p, p + axis * 97 + flank * 68, p + axis * 233 - flank * 75], delay, 1.14, 31)
			126:
				for side in [-1, 1]:
					var blade: = PackedVector2Array()
					for j in range(-8, 9): blade.append(p + axis.rotated(j * 0.153 * turn) * j * side * 26)
					sweep.launch(g, blade, delay, 1.26)
			129: sweep.launch(g, [p + flank * 207 - axis * 163, p, p - flank * 207 - axis * 163, p + axis * 125, p + flank * 207 - axis * 163], delay, 1.64)
			132:
				for j in range(-1, 2):
					var offset: = Vector2(98 * j * turn, 0)
					sweep.launch(g, [p + offset + Vector2(64 * turn, -206), p + offset, p + offset + Vector2(-64 * turn, 206)], delay + 0.24 * (1 + j), 0.98)
			135:
				for side in [-1, 1]:
					sweep.launch(g, [p + axis * 216 * side, p, p + flank * 186 * side], delay, 0.98, 34)
			138:
				var vine: = PackedVector2Array()
				for j in range(-10, 11): vine.append(p + axis * j * 21 + flank * sin(0.53 * j) * 95)
				sweep.launch(g, vine, delay, 1.39, 28)
			141:
				for j in 3:
					var ray: = axis.rotated(turn * j * PI / 3) * 208
					sweep.launch(g, [p - ray, p + ray], delay + j * 0.26, 0.96, 21)
			144: sweep.launch(g, [p - axis * 248, p - axis * 54 + flank * 95, p - axis * 71, p, p + axis * 71, p + axis * 54 - flank * 95, p + axis * 248], delay, 1.32, 33)
			147:
				for side in [-1, 1]:
					sweep.launch(g, [p + flank * side * 186, p, p + axis * 132 + flank * side * 93, p + axis * 222], delay + (0.33 if side > 0 else 0.0), 1.12)
			150:
				for side in [-1, 1]:
					sweep.launch(g, [p + axis * 242 + flank * side * 117, p, p - axis * 92 - flank * side * 186, p - axis * 168, p + axis * 205], delay, 1.6, 29)


	else:
		var trace: Vector2 = g.crown.cast_origin - p
		if trace.length() < 80 and g.double_active: trace = g.double_position - p
		if trace.length() < 80: trace = - axis * 165
		trace = trace.limit_length(252)
		var echo: = p + trace
		var across: = trace.normalized().orthogonal() * turn
		match f:
			153:
				for side in [-1, 1]:
					sweep.launch(g, [echo + across * side * 143, echo, p + across * side * 90 + trace * 0.46, p, p - trace * 0.68], delay, 1.27, 29)
			156:
				for side in [-1, 1]:
					sweep.launch(g, [echo + across * side * 172, p, echo - across * side * 172], delay, 1.03)
			159:
				for j in 3:
					var wick: = p.lerp(echo, j * 0.5)
					sweep.launch(g, [wick - across * 168, wick + across * 168], delay + 0.3 * (2 - j), 0.91, 27)
			162:
				sweep.launch(g, [echo + trace * 0.4, p - trace * 0.88], delay, 0.96, 29)
				sweep.launch(g, [p - across * 248, p + across * 248], delay + 0.44, 1.08)
			165:
				for side in [-1, 1]:
					sweep.launch(g, [echo, p + trace * 0.5 + across * side * 122, p, p - trace * 0.53 + across * side * 122, p - trace], delay, 1.43)
			168:
				for j in 3:
					var leg: = across.rotated(turn * j * TAU / 3) * 197
					sweep.launch(g, [p + leg, p, echo + leg * 0.35], delay + j * 0.22, 1.14)
			171: sweep.launch(g, [echo + across * 182, echo, p, p - across * 137, p - trace - across * 137, p - trace + across * 168], delay, 1.41, 34)
			174:
				for side in [-1, 1]:
					sweep.launch(g, [echo + across * side * 191, p + across * side * 104, p, p - trace + across * side * 109], delay + 0.2 * side + 0.2, 1.15, 30)
			177: sweep.launch(g, [p - trace * 0.82, p, echo, p, p - trace * 0.82], delay, 1.61, 33)
			180:
				for side in [-1, 1]:
					sweep.launch(g, [echo + across * side * 142, echo, p + across * side * 153, p - trace, p, p + across * side * 224], delay + 0.18 * (side + 1), 1.75, 30)


	for i in range(first, g.biome_marks82.size()):
		var mark: Dictionary = g.biome_marks82[i]
		mark.element = g.boss_counter_regions.front().element
		mark.major = true
		mark.signature = true
		g.boss_counter_regions.append(mark)
	g.sfx("warning")
