extends RefCounted

const DELAY: = 0.55
const INK: = Color("1e173b")
const ICE: = Color("9cf6ff")
const GOLD: = Color("ffdc90")
var start: = Vector2.ZERO
var end: = Vector2.ZERO
var left: = 0.0
var fired: = false
var step_index: = -1
var force: = 0.0
var sealed: = false

func clear():
	left = 0
	fired = false

func record_swap(g, origin: Vector2):
	if not g.endless_mode or not g.boss_spawned or g.phase_guard > 0: return
	var floor_id: = posmod(int(g.tower_floor()) - 1, 180) + 1
	if floor_id < 61 or floor_id > 90 or origin.distance_to(g.player) < 60: return
	start = origin
	end = g.player
	left = DELAY
	fired = false
	sealed = g.seal_locked
	step_index = g.sovereign.count if g.crown == g.sovereign else -1
	force = g.spell_damage(g.swap_spell())
	if not sealed: g.clockfall.swap(g, origin)

func tick(g, dt: float):
	fired = false
	if left <= 0: return
	if sealed != g.seal_locked or (step_index >= 0 and step_index != g.sovereign.count):
		clear()
		return
	left = maxf(0, left - dt)
	if left > 0: return
	var boss: Dictionary = g.mirror.boss(g)
	if boss.is_empty(): return
	fired = true
	g.add_spell_visual(start, 1, "reflection", 1, 0.3, end - start)
	if not sealed and near(boss.p, boss.r + 20):
		g.damage_with_leech(boss, force, 0.0)
		hit(g, boss.p)

func near(p: Vector2, r: float) -> bool:
	return fired and Geometry2D.get_closest_point_to_segment(p, start, end).distance_to(p) <= r

func hit(g, p: Vector2):
	g.add_spell_visual(p, 4, "impact", 46, 0.32)
	g.sfx("snap")

func draw(g):
	if left <= 0: return
	var d = g.draw_target
	var t: = 1 - left / DELAY
	var center: = start.lerp(end, 0.5) + Vector2(0, 54)
	var ghost: = start.lerp(end, t) - Vector2(0, 14 + sin(t * PI) * 28)
	d.draw_texture_rect_region(g.MOON_MAGE, Rect2(ghost - Vector2(27, 44), Vector2(54, 45)), g.MAGE_REGIONS[1], Color(0.8, 2.2, 2.6, 0.74))
	d.draw_line(center - Vector2(0, 18), center - Vector2(0, 49), Color(ICE, 0.48), 2)
	d.draw_dashed_line(start, end, INK, 7, 10)
	d.draw_dashed_line(start, end, ICE, 3, 10)
	for i in 4:
		var dot: = start.lerp(end, fposmod(t + i * 0.25, 1))
		d.draw_rect(Rect2(dot - Vector2(3, 3), Vector2(6, 6)), GOLD)
	d.draw_circle(center, 18, INK)
	d.draw_arc(center, 16, - PI / 2, TAU * t - PI / 2, 32, GOLD, 3)
	for j in 4:
		d.draw_rect(Rect2(center + Vector2.from_angle(j * PI / 2) * 12 - Vector2(1.5, 1.5), Vector2(3, 3)), ICE)
	d.draw_line(center, center + Vector2.UP.rotated(TAU * t) * 10, Color.WHITE, 3)
	d.draw_circle(center, 3, GOLD)

func forecast(d, p: Vector2):
	var tint: = GOLD if left <= 0 else ICE
	for i in 4:
		var axis: = Vector2.from_angle(i * PI / 2)
		var tip: = p + axis * 20
		var corner: = PackedVector2Array([tip - axis.orthogonal() * 7, tip + axis * 6, tip + axis.orthogonal() * 7])
		d.draw_polyline(corner, INK, 6)
		d.draw_polyline(corner, tint, 3)
