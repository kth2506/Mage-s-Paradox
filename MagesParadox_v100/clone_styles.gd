extends RefCounted

# Persistent positions are snapshots of the swap, independent of subsequent Q placements.
const LINE_TIME := 2.0
const WIDTH := 36.0
const RETURN_TIME := 2.6
const RETURN_RADIUS := 68.0
const BLAST := 155.0
const DRAIN_RANGE := 140.0
const VIOLET := Color("ca99ff")
const FLAME := Color("ff986b")
const JADE := Color("6afcd9")
var frost_ready := false
var boss_shatter := false
var line_left := 0.0
var pulse := 0.0
var line_a := Vector2.ZERO
var line_b := Vector2.ZERO
var anchor := Vector2.ZERO
var return_left := 0.0
var drain_cd := 0.0
var swaps := 0
var guard_left := 0.0
var guard_clock := 0.0
var guard_pos := Vector2.ZERO

func clear():
	boss_shatter = false
	frost_ready = false
	line_left = 0
	return_left = 0
	drain_cd = 0
	swaps = 0
	guard_left = 0

func allowed(g) -> bool:
	return g.double_active and not g.room_clear and not g.exit_open and not g.seal_locked and g.phase_guard <= 0

func drain(g, enemy: Dictionary):
	if drain_cd > 0 or not allowed(g) or g.no_heal or g.hp <= 0: return
	if enemy.hp <= 0 or g.player.distance_to(enemy.p) > DRAIN_RANGE: return
	var c = g.clone_growth
	var bank: bool = c.active(c.FEED) and c.stored < c.BANK_CAP
	if g.hp >= g.max_hp and not bank: return
	var before: float = g.hp
	if g.hp < g.max_hp: g.heal(6.0 * g.sustain_factor())
	drain_cd = 2.0
	if bank:
		c.stored += 1
		c.signal_link(g, c.FEED, g.double_position)
	c.signal_evolution(g, c.SAVE, g.player, " +%s" % snappedf(g.hp-before, 0.1) if g.hp > before else "")
	g.add_player_visual(g.player, 3, "impact", 55, 0.3)

func swap(g, a: Vector2, b: Vector2):
	if not allowed(g) or a.is_equal_approx(b): return
	var c = g.clone_growth
	# Resolve against the previous wall before replacing it with the return path.
	if line_left > 0 and return_left > 0 and b.distance_to(anchor) <= RETURN_RADIUS:
		var damage: float = g.spell_damage(g.echo_spell()) * 1.2
		for e in g.enemies:
			if e.hp <= 0: continue
			var near := Geometry2D.get_closest_point_to_segment(e.p, line_a, line_b)
			if near.distance_to(e.p) <= WIDTH + e.r: g.training.strike(g, e, damage)
		for i in 6: g.add_player_visual(line_a.lerp(line_b, i / 5.0), 0, "field", WIDTH, 0.34)
		c.signal_link(g, c.LINK, line_a.lerp(line_b, 0.5))
	if c.active(c.LINK):
		line_a = a
		line_b = b
		line_left = LINE_TIME
		pulse = 0
		c.signal_evolution(g, c.LINK, a.lerp(b, 0.5))
	if c.active(c.BLINK):
		if return_left > 0 and b.distance_to(anchor) <= RETURN_RADIUS:
			return_left = 0
			var power: float = g.spell_damage(g.echo_spell()) * 2.3
			for e in g.enemies:
				if e.hp > 0 and anchor.distance_to(e.p) <= BLAST: g.training.strike(g, e, power)
			g.add_player_visual(anchor, 0, "field", BLAST, 0.44)
			c.signal_evolution(g, c.BLINK, anchor)
			g.sfx("chain")
		else:
			anchor = a
			return_left = RETURN_TIME
	if c.active(c.SPAWN):
		swaps += 1
		if swaps >= 3:
			swaps = 0
			guard_left = 7.0
			guard_clock = 0
			guard_pos = b
			c.signal_evolution(g, c.SPAWN, b)

func tick(g, dt: float):
	drain_cd = maxf(0, drain_cd-dt)
	if not allowed(g):
		boss_shatter = false
		frost_ready = false
		line_left = 0
		return_left = 0
		guard_left = 0
		return
	return_left = maxf(0, return_left-dt)
	if line_left > 0:
		pulse -= dt
		line_left = maxf(0, line_left-dt)
		if pulse <= 0 and line_left > 0.0001:
			pulse += 0.4
			for e in g.enemies:
				if e.hp <= 0: continue
				var p := Geometry2D.get_closest_point_to_segment(e.p, line_a, line_b)
				if p.distance_to(e.p) > WIDTH + e.r: continue
				if not e.boss: e.slow = maxf(e.slow, 0.6)
				g.training.strike(g, e, g.spell_damage(g.echo_spell()) * 0.32)
	if guard_left > 0:
		guard_left = maxf(0, guard_left-dt)
		guard_clock -= dt
		if guard_clock <= 0 and guard_left > 0.0001:
			guard_clock += 0.7
			g.clone_growth.fire(g, guard_pos, 0.48)

func draw(g):
	if not allowed(g): return
	var c = g.clone_growth
	var d = g.draw_target
	var fx: bool = g.options84.skill_fx
	if c.thread_ready(g):
		d.draw_line(g.player, g.double_position, Color(JADE, 0.22), 9)
		d.draw_line(g.player, g.double_position, JADE, 2)
		if fx: g.twin.star(d, g.player.lerp(g.double_position, fposmod(g.anim_time, 1.0)), 7, JADE)
	if line_left > 0:
		var side := line_a.direction_to(line_b).orthogonal()*WIDTH
		d.draw_line(line_a, line_b, Color(VIOLET, 0.11), WIDTH*2)
		for s in [-1,1]:
			d.draw_dashed_line(line_a + side*s, line_b + side*s, VIOLET, 2, 9)
			if fx:
				var t := fposmod(line_left * 1.5, 1.0)
				g.twin.star(d, line_a.lerp(line_b, t if s > 0 else 1-t)+side*s, 8, VIOLET)
	if return_left > 0:
		var ready: bool = g.double_position.distance_to(anchor) <= RETURN_RADIUS
		var tint := JADE if ready else FLAME
		if line_left > 0:
			d.draw_arc(anchor, RETURN_RADIUS + 6, -PI/2, -PI/2 + TAU*line_left/LINE_TIME, 48, VIOLET, 4)
		d.draw_circle(anchor, RETURN_RADIUS, Color(FLAME, 0.12))
		d.draw_arc(anchor, RETURN_RADIUS, -PI/2, -PI/2+TAU*return_left/RETURN_TIME, 48, tint, 4)
		for j in 8:
			var v := Vector2.from_angle(j*TAU/8)
			d.draw_line(anchor+v*BLAST, anchor+v*(BLAST-10), FLAME, 3)
	if c.active(c.SAVE) and not g.no_heal and (g.hp < g.max_hp or (c.active(c.FEED) and c.stored < c.BANK_CAP)):
		for j in 6:
			var a := j*TAU/6
			d.draw_arc(g.player, DRAIN_RANGE, a, a+0.32, 8, Color("ff8298", 0.72 if drain_cd <= 0 else 0.25), 2)
	if c.active(c.SPAWN):
		for i in 3:
			var at: Vector2 = g.double_position + Vector2((i-1)*13, 14)
			d.draw_circle(at, 5, Color("211939"))
			d.draw_circle(at, 3, JADE if i < swaps else Color("78648e"))
	if guard_left > 0:
		d.draw_arc(guard_pos, 26, -PI/2, -PI/2+TAU*guard_left/7, 32, JADE, 3)
		g.upright98(guard_pos, 0, Vector2.ONE*0.7)
		g.draw_moon_mage(2 if guard_clock > 0.5 else 0, 0, Color("87ffbce0"), g.clone_growth.attire.fabric(g, g.clone_growth.attire.current(g.clone_growth)))
		g.transform83(Vector2.ZERO)
