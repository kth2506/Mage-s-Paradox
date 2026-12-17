extends RefCounted

var memory := preload("res://boss_memory.gd").new()

# A sequence takes one major attack slot. Original attacks retain their own cursor.
enum {SPLIT, RIPPLE, FORK, RETURN, CROSS, TIDE, COIL, TWINS, HOUR, TRAIL, PINCH, ECLIPSE, FEINT, WEAVE}
const CALLS := [
	["갈라진 길 · 틈으로", "Split · Find the gap"],
	["파문 · 안으로", "Ripple · Step inside"],
	["갈림길 · 분신으로 차단", "Fork · Block with clone"],
	["회귀 · 옛 자리 주의", "Rewind · Avoid old spot"],
	["십자낙하 · 대각선 이동", "Cross · Move diagonally"],
	["밀물 · 파도 뒤로", "Tide · Follow the wave"],
	["나선 · 중심 탈출", "Spiral · Leave the eye"],
	["쌍월 · 두 자리 이탈", "Twins · Leave both marks"],
	["시곗바늘 · 분신으로 차단", "Clock · Block with clone"],
	["발자취 · 방향 전환", "Tracks · Change course"],
	["협공 · 옆으로", "Pincer · Sidestep"],
	["일식 · 안으로 복귀", "Eclipse · Return inside"],
	["엇박자 · 줄 사이로", "Offbeat · Between lines"],
	["매듭 · 분신으로 차단", "Knot · Block with clone"]
]
# Ten guardians per region. The return climb reads the original motif backwards
# and adds a pair of related attacks (the first three recall their seal lesson).
const ROUTES := [
	[[], [], [], [CROSS], [FORK], [TRAIL, PINCH], [SPLIT, CROSS], [RIPPLE, TWINS], [WEAVE, HOUR], [PINCH, RETURN]],
	[[CROSS, RETURN], [TIDE, CROSS], [TWINS, RIPPLE], [FORK, TIDE], [RIPPLE, PINCH],
	 [WEAVE, RETURN], [PINCH, SPLIT], [CROSS, TWINS], [COIL, FORK], [FEINT, TIDE, RETURN]],
	[[HOUR, TRAIL, CROSS], [FEINT, PINCH, HOUR], [TRAIL, CROSS, RETURN], [RETURN, HOUR, FORK], [ECLIPSE, SPLIT, TIDE],
	 [COIL, CROSS, HOUR], [FORK, FEINT, RIPPLE], [HOUR, RETURN, PINCH], [TWINS, TRAIL, SPLIT], [PINCH, HOUR, ECLIPSE]],
	[[TRAIL, TWINS, RETURN], [WEAVE, CROSS, RIPPLE], [ECLIPSE, FORK, TRAIL], [SPLIT, RETURN, HOUR], [TWINS, TIDE, COIL],
	 [FEINT, WEAVE, CROSS], [TRAIL, PINCH, RETURN], [HOUR, TWINS, FORK], [RIPPLE, COIL, SPLIT], [CROSS, RETURN, ECLIPSE]],
	[[FORK, TIDE, TRAIL], [COIL, FEINT, RETURN], [TRAIL, WEAVE, SPLIT], [TWINS, PINCH, HOUR], [SPLIT, ECLIPSE, CROSS],
	 [TIDE, TRAIL, WEAVE, COIL], [PINCH, RETURN, FORK, ECLIPSE], [CROSS, HOUR, FEINT, TIDE], [WEAVE, TWINS, COIL, SPLIT], [HOUR, SPLIT, TIDE, PINCH]],
	[[RIPPLE, FORK, ECLIPSE, RETURN], [FEINT, TRAIL, SPLIT, TWINS], [TWINS, COIL, PINCH, RIPPLE], [WEAVE, RETURN, HOUR, CROSS], [ECLIPSE, CROSS, FEINT, TIDE],
	 [TRAIL, TWINS, RETURN, WEAVE], [PINCH, WEAVE, TIDE, TWINS], [COIL, SPLIT, TRAIL, ECLIPSE], [FORK, ECLIPSE, TWINS, RETURN], [RETURN, HOUR, WEAVE, CROSS]]
]
const REPRISE := [
	[TRAIL, CROSS, PINCH, RETURN], [SPLIT, FORK, FEINT, WEAVE], [TWINS, TRAIL, FORK, RETURN],
	[HOUR, PINCH, FEINT], [TWINS, WEAVE, SPLIT], [SPLIT, FORK], [TIDE, FEINT], [COIL, TIDE], [CROSS, RETURN], [HOUR, CROSS],
	[RIPPLE, COIL], [TWINS, WEAVE], [ECLIPSE, COIL], [RETURN, TRAIL], [COIL, TIDE],
	[TWINS, SPLIT], [CROSS, FORK], [HOUR, COIL], [ECLIPSE, RETURN], [RIPPLE],
	[COIL], [SPLIT], [TWINS], [TIDE], [HOUR], [TRAIL], [CROSS], [ECLIPSE], [HOUR], [RETURN],
	[PINCH], [FEINT], [RETURN], [TIDE], [ECLIPSE], [TWINS], [WEAVE], [RIPPLE], [TWINS], [HOUR],
	[CROSS], [HOUR], [RETURN], [TIDE], [PINCH]
]

func plan(floor_no: int, turn: int) -> Array:
	if floor_no < 12: return []
	var index := (floor_no - 1) / 3
	var route: Array = ROUTES[(index / 10) % 6][index % 10].duplicate()
	if index >= 60:
		route.reverse()
		if route.size() < 4: route.append_array(REPRISE[index % 60])
	elif turn > 0 and route.size() == 1:
		route.append(HOUR if route.front() == CROSS else SPLIT)
	# Change the starting point, keeping the guardian's own moves recognizable.
	for i in range((turn + maxi(0, index / 60 - 1)) % route.size()):
		route.append(route.pop_front())
	return route

func due(g, boss: Dictionary) -> bool:
	if g.tower_floor() < 12 or g.replay_id >= 0 or g.seal_locked or not g.endless_mode: return false
	# Give each newly broken seal its original phase-specific response first.
	if boss.get("sequence_phase", -1) != g.boss_phase:
		boss.sequence_phase = g.boss_phase
		boss.sequence_next = g.boss_phase == 0
	var use: bool = boss.sequence_next
	boss.sequence_next = not use
	return use

func cast(g, boss: Dictionary):
	var turn: int = boss.get("sequence_turn", 0)
	var steps := plan(g.tower_floor(), turn)
	boss.sequence_turn = turn + 1
	var side := 1 if (g.tower_floor() / 3 + turn) % 2 == 0 else -1
	g.boss_pattern_hit = false
	g.mirror.armed_cast = -1
	g.crown.echo_delay = -1
	boss.major_casting = true
	boss.major_clock = 4.0
	beat(g, steps, 0, boss.p, side)

func disk(g, p: Vector2, r: float, delay: float, inner := 0.0):
	g.add_biome_mark82(p, r, delay, 0.24, Rect2(), 18, inner)

func bar(g, p: Vector2, horizontal: bool, delay: float):
	var size := Vector2(660, 66) if horizontal else Vector2(66, 660)
	g.add_biome_mark82(p, 0, delay, 0.24, Rect2(p - size / 2, size), 18)

func wave(g, path: PackedVector2Array, delay: float, span := 1.05):
	g.seal_pressure.sweeps.launch(g, path, delay, span, 27)

func beat(g, steps: Array, index: int, previous: Vector2, side: int, prints: Array = []):
	var p: Vector2 = g.player
	var axis := previous.direction_to(p)
	if axis.is_zero_approx(): axis = Vector2.RIGHT
	var flank := axis.orthogonal() * side
	var copy: Vector2 = g.double_position if g.double_active else p + flank * 155
	var first: int = g.biome_marks82.size()
	# The penultimate windup doubles as thinking time for the memory counter.
	var delay := 0.96
	if index + 2 == steps.size(): delay = 1.85 if prints.is_empty() else 2.28
	match steps[index]:
		SPLIT:
			for sign_x in [-1, 1]: bar(g, p + Vector2(sign_x * 137, 0), false, delay + 0.28)
			disk(g, p, 54, delay)
		RIPPLE:
			var center := p - axis * 105
			disk(g, center, 158, delay, 74)
			disk(g, center, 248, delay + 0.35, 156)
		FORK:
			for s in [-1, 1]:
				wave(g, [p - axis * 224, p - axis * 90, p + flank * s * 25, p + axis * 166 + flank * s * 134], delay)
		RETURN:
			disk(g, previous, 108, delay + 0.4)
			wave(g, [p + axis * 135, p, previous.move_toward(p, maxf(0, previous.distance_to(p) - 245))], delay)
		CROSS:
			bar(g, p, true, delay)
			bar(g, p, false, delay + 0.25)
		TIDE:
			for i in 4: bar(g, p + Vector2(0, (i - 1) * side * 103), true, delay + i * 0.26)
		COIL:
			var arc := PackedVector2Array()
			for i in 17: arc.append(p + axis.rotated(i * side * 0.38) * (194 - i * 11))
			wave(g, arc, delay, 1.55)
			disk(g, p, 66, delay + 0.65)
		TWINS:
			disk(g, p, 84, delay)
			disk(g, copy, 94, delay + 0.38)
		HOUR:
			for s in [-1, 1]:
				wave(g, [p + flank * 187 * s, p, p + axis * 187 * s], delay + (0.32 if s == 1 else 0.0))
		TRAIL:
			for i in 4: disk(g, p + axis * (i * 81 - 42), 62, delay + 0.23 * i)
		PINCH:
			for s in [-1, 1]: wave(g, [p + axis * 250 * s, p, p - axis * 96 * s], delay)
		ECLIPSE:
			disk(g, p, 80, delay)
			disk(g, p, 310, delay + 0.72, 124)
		FEINT:
			bar(g, p - Vector2(117 * side, 0), false, delay)
			bar(g, p + Vector2(117 * side, 0), false, delay + 0.29)
			bar(g, p, false, delay + 0.72)
		WEAVE:
			for s in [-1, 1]:
				var wing: Vector2 = flank * s
				wave(g, [p - axis * 220 + wing * 105, p - axis * 98 - wing * 76, p, p + axis * 98 + wing * 76, p + axis * 220 - wing * 105], delay, 1.4)
	var element: int = g.crown.element() if g.crown.id >= 0 else g.archipelago.ELEMENT[g.island_region] if g.island_region >= 0 else g.mirror.REGION_ELEMENT[g.stage]
	for i in range(first, g.biome_marks82.size()):
		g.biome_marks82[i].major = true
	g.register_boss_marks(first, element)
	var lead: Dictionary = g.boss_counter_regions[0]
	lead.sequence = steps
	lead.beat = index
	lead.anchor = p
	lead.side = side
	memory.record(g, lead, prints, g.mirror.boss(g))
	g.endless_variation_active = true
	var span := 0.0
	for m in g.boss_counter_regions: span = maxf(span, m.warning + m.duration)
	g.boss_clock = span * g.BOSS_CAST_RATE + 0.8
	g.biome_clock82 = maxf(g.biome_clock82, span + 0.4)
	if g.crown == g.sovereign: g.sovereign.strike_clock = maxf(g.sovereign.strike_clock, span + 0.4)

func live(g) -> bool:
	return not g.seal_locked and not g.boss_counter_regions.is_empty() and g.boss_counter_regions[0].has("sequence")

func advance(g) -> bool:
	if not live(g) or g.boss_exposure > 0 or not g.boss_spawned: return false
	var lead: Dictionary = g.boss_counter_regions[0]
	if lead.beat + 1 >= lead.sequence.size(): return false
	for m in g.boss_counter_regions:
		if m.has("blocked"): return false
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return false
	var source: Vector2 = lead.anchor
	if lead.has("recall"):
		if memory.counter(g, lead, boss): return false
		source = lead.prints[lead.solution]
	beat(g, lead.sequence, lead.beat + 1, source, -lead.side, lead.get("prints", []))
	if lead.has("recall"): g.boss_counter_regions[0].missed_print = lead.solution + 1
	return true

func caption(g) -> String:
	var lead: Dictionary = g.boss_counter_regions[0]
	var call: String = CALLS[lead.sequence[lead.beat]][int(g.options84.english)]
	if lead.has("missed_print"):
		return (("Print %d  ·  " if g.options84.english else "%d번 잔상  ·  ") % lead.missed_print) + call
	return "%d/%d  %s" % [lead.beat + 1, lead.sequence.size(), call]

func preview(g):
	var lead: Dictionary = g.boss_counter_regions[0]
	if lead.has("recall"): memory.hud(g, lead)
	if lead.beat + 1 >= lead.sequence.size(): return
	var en: bool = g.options84.english
	var name: String = CALLS[lead.sequence[lead.beat + 1]][int(en)].get_slice(" · ", 0)
	g.cute_panel(Rect2(797, 85, 147, 34), Color("201c39ed"), memory.GOLD, 10, 1)
	g.text_center_fit(Vector2(870, 107), ("Next · " if en else "다음 · ") + name, 136, 16, memory.GOLD)
