extends RefCounted

var copies: = 0
const WARD_CAP: = 5
const SHIELD_PER_SHOT: = 3
var ward: = 0
var haste_left: = 0.0
var chain: = false

func reset():
	copies = 0
	ward = 0
	haste_left = 0.0
	chain = false

func weakest(g, preferred: = -1) -> int:
	var slot: = -1
	for i in range(g.spells.size()):
		var spell: Dictionary = g.spells[i]
		if spell.power >= g.SPELL_POWER_CAP: continue
		if slot < 0:
			slot = i
			continue
		var best: Dictionary = g.spells[slot]
		if (spell.element == preferred) != (best.element == preferred):
			if spell.element == preferred: slot = i
		elif spell.power < best.power:
			slot = i
	return slot

func upgrade(g, slot: int) -> String:
	if slot < 0: return g.altar.grant(g)
	var spell: Dictionary = g.spells[slot]
	var before: int = g.evolution.tier(spell.power)
	spell.power += 1
	if g.evolution.tier(spell.power) > before:
		spell.clock = 0.0
		g.evolution_reward.award(g, slot, spell)
	return "슬롯 %d · Lv.%d" % [slot + 1, spell.power]

func victory(g, foe: Dictionary):
	chain = false
	var preferred: = -1
	var prefix: = "도전 성공"
	if g.stage == 4:
		var past: Array = g.echo_record.get("spells", [])
		if not past.is_empty(): preferred = past[0].element
		if not g.double_active:
			g.double_position = g.nearest_player_floor(foe.p)
			g.double_active = true
			g.past_mage.summon(g, false)
		haste_left = 12.0
		g.double_shot_clock = 0.0
		g.double_recharge = 0.0
		prefix = "분신 가속"
	g.announce83(prefix + " · " + upgrade(g, weakest(g, preferred)))

func break_chain(g, point: Vector2):
	if not chain: return
	chain = false
	g.shield_hp += 15.0
	g.double_recharge = 0.0
	for e in g.enemies:
		if e.get("escort83", false) and e.hp > 0:
			e.freeze = maxf(e.get("freeze", 0.0), 3.0)
			g.add_spell_visual(point, 1, "link", 1, 0.5, e.p - point)
	g.announce83("호위 빙결 · 보호막 +15")

func swap(g, start: Vector2, finish: Vector2):
	if copies > 0:
		var fired: = false
		for spell in g.spells:
			var origin: Vector2 = g.double_position
			var target: Dictionary = g.farthest_shadow_target(origin, g.DOUBLE_REACH) if spell.element == 5 and spell.shape == "Field" else g.nearest(origin)
			var reach: float = g.spell_radius(spell) if spell.shape == "Orbit" else g.DOUBLE_REACH
			if target.is_empty() or origin.distance_to(target.p) > reach: continue
			var copy: Dictionary = spell.duplicate()
			copy["double"] = true
			g.cast_companion(origin, target, copy, 0.55)
			fired = true
		if fired:
			copies -= 1
			g.echo_pose = 0.3
			g.announce83("금서 복제")
	var indices: = absorbable(g, start, finish)
	for i in indices:
		g.add_spell_visual(g.shots[i].p, 4, "impact", 30, 0.32)
		g.shots.remove_at(i)
	if not indices.is_empty():
		ward -= indices.size()
		var gain: = indices.size() * SHIELD_PER_SHOT
		g.shield_hp += gain
		g.announce83("탄환 흡수 · 보호막 +%d" % gain)


func absorbable(g, start: Vector2, finish: Vector2) -> Array[int]:
	var result: Array[int] = []
	if ward <= 0 or g.seal_locked or start.is_equal_approx(finish): return result
	for i in range(g.shots.size() - 1, -1, -1):
		var shot: Dictionary = g.shots[i]
		if not shot.hostile or shot.has("practice") or shot.get("guardian_volley", false) or shot.get("boss_shot", false): continue
		var near: = Geometry2D.get_closest_point_to_segment(shot.p, start, finish)
		if near.distance_squared_to(shot.p) > 72 * 72: continue
		result.append(i)
		if result.size() == ward: break
	return result

func generator(g):
	if not g.double_active:
		g.double_position = g.double_landing()
		g.double_active = true
		g.double_faces_left = g.double_position.x > g.player.x
		g.double_shot_clock = 0.22
		g.past_mage.summon(g, false)
		g.add_spell_visual(g.double_position, 2, "cast", 44, 0.32)
	g.double_recharge = 0.0
	g.device_pulses = 3
	g.device_clock = 0.0

func hud(g):
	var title: = ""
	if chain: title = "R · 정령을 지나면 호위 빙결"
	elif copies: title = "R · 금서 복제 ×%d" % copies
	elif ward: title = "R · 적탄 흡수  %d발 남음" % ward
	elif haste_left > 0: title = "분신 연사 ×2   %.1f초" % haste_left
	elif g.stage == 3 and g.device_pulses: title = "동시 방전 ×%d" % g.device_pulses
	if title.is_empty(): return
	var box: = Rect2(16, 260 if g.active_encounter_index >= 0 else 186, 204, 31)
	var tint: = Color("91e5ff")
	g.cute_panel(box, Color("191b35", 0.95), tint, 13, 1)
	g.text_center_fit(box.get_center() + Vector2(0, 5), title, 188, 14, tint)
