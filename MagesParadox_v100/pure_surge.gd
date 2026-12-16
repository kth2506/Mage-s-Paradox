extends RefCounted



const FLIGHT: = 0.42
const RADIUS: = 112.0
const REACH: = 425.0
const RECIPES: = [0, 1, 3, 7, 15, 16]
var element: = -1
var power: = 0.0
var center: = Vector2.ZERO
var flight: = 0.0
var wait_left: = 0.0

func clear():
	element = -1
	wait_left = 0
	flight = 0

func upgrade(g, el: int, before: int, spell: Dictionary):
	if el < 0 or not g.endless_mode or g.guardian_reward_pending: return
	var after: int = g.mastery(g.spells)[el]
	if after >= g.mastery_need(4) or not (before < 5 and after >= 5 or before < 8 and after >= 8): return
	element = el
	power = g.spell_damage(spell) * 0.78
	wait_left = 2.0
	flight = 0



func reclaim(g, target: Vector2, radius: float):
	var best: = INF
	var found: Dictionary = {}
	for gem in g.gems:
		if gem.kind != "xp" or gem.tier != 0 or gem.speed > 0: continue
		var at: = Geometry2D.get_closest_point_to_segment(gem.p, g.player, target)
		if at.distance_squared_to(gem.p) > radius * radius: continue
		var d: = target.distance_squared_to(gem.p)
		if d < best:
			found = gem
			best = d
	if not found.is_empty(): found.speed = 120.0

func tick(g, dt: float):
	if element < 0: return
	if g.seal_locked or g.room_clear or g.exit_open or g.mono_element(g.spells) != element:
		clear()
		return
	if flight > 0:
		flight = maxf(0, flight - dt)
		if flight == 0:
			impact(g)
			clear()
		return


	var middle: Vector2 = g.player.lerp(g.double_position, 0.5) if g.double_active else g.player
	var best: = INF
	for foe in g.enemies:
		if foe.hp <= 0 or foe.boss or g.player.distance_squared_to(foe.p) > REACH * REACH: continue
		var distance: = middle.distance_squared_to(foe.p)
		if distance < best:
			best = distance
			center = foe.p
	if best == INF:
		wait_left -= dt
		if wait_left <= 0: clear()
		return
	flight = FLIGHT
	if g.options84.skill_fx:
		g.add_player_visual(center, element, "surge_flight", 0, FLIGHT, g.player - center)
		if g.double_active:
			g.add_player_visual(center, element, "surge_flight", 0, FLIGHT, g.double_position - center, 0, true)

func impact(g):
	var healed: = false
	for foe in g.enemies:
		if foe.hp <= 0 or foe.boss or center.distance_squared_to(foe.p) > RADIUS * RADIUS: continue
		var amount: = power
		match element:
			0:
				foe.burn = maxf(foe.burn, 2.0)
				foe.ignited = true
			1:
				foe.freeze = maxf(foe.get("freeze", 0.0), 1.15)
				foe.short_frost = false
			2:
				amount *= 1.45
				if g.options84.skill_fx: g.traits.trace(g, center - Vector2(0, 72), 2, "arc", 1, 0.4, foe.p - center + Vector2(0, 55))
			3:
				foe.poison = maxf(foe.poison, 2.5)
				foe.contagious = true
			4:
				if not healed:
					g.heal(3 * g.sustain_factor())
					healed = true
			5:
				g.traits.displace(g, foe, g.traits.outward_dir(g, foe.p) * 85)
				foe.slow = maxf(foe.slow, 1.5)
		g.damage_with_leech(foe, amount, 0.0)
		foe.flash = maxf(foe.flash, 0.12)
		foe.last_element = element
	if g.options84.skill_fx:
		g.add_player_visual(center, element, "surge_bloom", RADIUS, 0.68)

func draw(g, v: Dictionary, t: float, fade: float):
	var el: int = v.element
	var tint: = Color(g.evolution.marks.LIGHT[el])
	var pos: Vector2 = v.p - Vector2(0, 14)
	if v.kind == "surge_flight":
		var side: = 1 if v.companion else -1
		var path: = PackedVector2Array()
		for i in 7:
			var u: = clampf(t - 0.032 * i, 0, 1)
			var arch: = Vector2(side * 29, -66) * sin(PI * u)
			path.append(pos + v.direction * (1 - u) + arch)
		var opacity: float = g.boss_link.ally_opacity(g)
		if g.options84.particles > 0:
			g.battle_art.trail(g.draw_target, path, tint, opacity * 0.78, 4)
		g.evolution.spirit(g, path[0], el, 3, 55, opacity, side)
		return
	var span: float = v.radius * ease(minf(1, t * 2.8), 0.38)
	g.evolution.marks.imprint(g, pos, span, el, t, fade)
	g.battle_art.stamp(g, RECIPES[el], pos - Vector2(0, 74 + 26 * t), 56 + 12 * sin(t * PI), fade)
