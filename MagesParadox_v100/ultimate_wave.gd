extends RefCounted

const REACH: = 65.0
const EXTENT: = Vector2(REACH, REACH)



static func relocate(g, cells: Dictionary, foe: Dictionary, before: Vector2):
	var old: Vector2i = g.enemy_cell(before)
	var dest: Vector2i = g.enemy_cell(foe.p)
	if old == dest: return
	var bucket: Array = cells[old]
	for i in bucket.size():
		if is_same(bucket[i], foe):
			bucket.remove_at(i)
			break
	if not cells.has(dest): cells[dest] = []
	cells[dest].append(foe)

static func spread(g, cells: Dictionary, source: Dictionary, amount: float):
	var p: Vector2 = source.p
	var first: Vector2i = g.enemy_cell(p - EXTENT)
	var last: Vector2i = g.enemy_cell(p + EXTENT)
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var key: = Vector2i(x, y)
			if not cells.has(key): continue
			for other in cells[key]:
				if is_same(other, source) or other.hp <= 0: continue
				if p.distance_squared_to(other.p) < REACH * REACH:
					other.hp -= amount * g.boss_damage_scale(other)

static func pulse(g, u: int, recipe: Array, damage: float, opening: bool, mimic: = false):
	var center: Vector2 = g.double_position if mimic else g.player
	var radius: float = g.ultimate_radius(u)
	var pulse_hits: = 0
	var duration_mult: float = 1.0 + 0.04 * g.rank46(31)
	if opening and not mimic and u == 15: g.heal(g.max_hp * 0.15)
	var anchor: = center
	if 5 in recipe:
		var target: Dictionary = g.nearest(center)
		if not target.is_empty(): anchor = target.p
	var well: Vector2 = g.traits.shadow_well(g, anchor) if 5 in recipe else anchor
	if u == 16 and not mimic and g.ult_fx > 0 and g.ult_last == 16: well = g.ult_traits.well


	var splash: bool = opening and not mimic and recipe.size() > 1
	var cells: Dictionary = g.enemy_neighborhoods() if splash else {}
	for e in g.enemies:
		if e.hp <= 0 or e.p.distance_to(center) > radius: continue
		var scale_factor: float = g.boss_damage_scale(e)
		if scale_factor <= 0: continue
		pulse_hits += 1
		e.hp -= damage * (0.55 if e.boss else 1.0) * scale_factor
		e.flash = 0.2
		if 5 in recipe:
			e.slow = maxf(e.slow, 3.0 * duration_mult)

			var flash_hit: bool = u == 17 and e.p.distance_to(anchor) <= 110.0 + (0.0 if e.boss else 140.0)
			var before: Vector2 = e.p
			g.traits.gather(g, e, well, 140)
			if splash and e.p != before:
				relocate(g, cells, e, before)
			if flash_hit:
				e.hp -= damage * 0.5 * g.boss_damage_scale(e)
				g.add_player_visual(e.p, 4, "impact", 65.0, 0.5)
		if 1 in recipe and not e.boss:
			e["freeze"] = maxf(e.get("freeze", 0.0), 3.0 * duration_mult)
			e["short_frost"] = false
		if 3 in recipe:
			e.poison = 5.0 * duration_mult
			e.slow = 4.0 * duration_mult
			e["poison_leech"] = 0.0
		if 0 in recipe:
			e.burn = 4.0 * duration_mult
			e["burn_leech"] = 0.0
		if u == 1:
			if not mimic and pulse_hits <= 24 and g.ult_pulses > 0 and g.options84.skill_fx and not g.seal_locked:
				g.add_player_visual(e.p, 1, "frost_wave", 22, 0.38, Vector2.ZERO)
		elif pulse_hits <= 32:
			g.add_player_visual(e.p, recipe[(pulse_hits - 1) % recipe.size()], "impact", 42.0, 0.48)
		if 2 in recipe and pulse_hits <= 4: g.add_player_visual(center, 2, "link", 1.0, 0.32, e.p - center)
		if splash: spread(g, cells, e, damage * 0.08)
	if mimic:
		if u != 1:
			g.add_player_visual(center, g.ULT_ELEMENTS[u], "field", minf(radius, 108.0), 0.42)
			g.spell_visuals.back().ultimate_echo = true
		return
	g.ult_wave_hits = pulse_hits
	var copy_ratio: float = g.ultimate_copy_ratio(u)
	if copy_ratio > 0:
		pulse(g, u, recipe, damage * copy_ratio, opening, true)
	g.ult_peak_hits[u] = maxi(int(g.ult_peak_hits.get(u, 0)), pulse_hits)
	g.battle_art.pulse(g, u, well, copy_ratio > 0)
