extends RefCounted

# A self-contained challenge. Never borrow the live climb's actors, shots or RNG.
const View := preload("res://memory_lord_view.gd")
const ENTRY := Rect2(179, 581, 320, 64)
const FIELD := Rect2(108, 143, 1064, 425)
const CENTER := Vector2(640, 355.5)
const START := Rect2(656, 591, 300, 64)
const EXIT := Rect2(324, 591, 300, 64)
const PAUSE := Rect2(1028, 32, 144, 54)
const PLACE := Rect2(785, 598, 182, 68)
const SWAP := Rect2(982, 598, 190, 68)
const PRIZE := 200
const LIMIT := 45.0
const PAD := 39.0
const STEPS := 6
enum {PREVIEW, CAST, OPEN, SEAL, WON, LOST}
var mode := PREVIEW
var paused := false
var hero := Vector2.ZERO
var clone := Vector2.ZERO
var boss := CENTER
var target := Vector2.INF
var clock := 0.0
var duration := 0.0
var left := LIMIT
var life := 3
var broken := 0
var turn := 0
var cooldown := 0.0
var attack := {}
var axis := Vector2.RIGHT
var flash := 0.0
var cut := 0.0
var cut_start := Vector2.ZERO
var cut_end := Vector2.ZERO
var success := false
var reward := 0
var save_error := false
var stride := preload("res://mage_stride.gd").new()

func active() -> bool:
	return mode in [CAST, OPEN, SEAL]

# Compact JSON-safe snapshot, independent of the 12-row journal.
func consider(g, entry):
	if not entry is Dictionary or not entry.get("build") is Array: return
	var spells := []
	var total := 0
	for icon in entry.build:
		if not icon is Array or icon.size() < 3 or icon[1] not in g.ATTACK_TYPES: continue
		if typeof(icon[0]) not in [TYPE_INT, TYPE_FLOAT] or typeof(icon[2]) not in [TYPE_INT, TYPE_FLOAT]: continue
		if icon[0] < 0 or icon[0] >= g.ELEMENTS.size(): continue
		var level := clampi(int(icon[2]), 1, g.SPELL_POWER_CAP)
		spells.append([int(icon[0]), icon[1], level])
		total += level
		if spells.size() == g.MAX_SLOTS: break
	if spells.is_empty(): return
	var score := int(entry.get("score", 0))
	var floor_no: int = g.journal_floor(entry) if entry.has("floor") else 1
	var old: Dictionary = g.meta.lord
	if not old.is_empty():
		if total < old.total: return
		if total == old.total and (score < old.score or (score == old.score and floor_no <= old.floor)): return
	var skin := clampi(int(entry.get("skin", 0)), 0, g.skins.PRICES.size()-1)
	var angle := float(entry.get("cross_angle", 0))
	g.meta.lord = {"build": spells, "total": total, "floor": floor_no, "score": score,
		"skin": skin, "cross_angle": angle if is_finite(angle) else 0.0, "best_ms": 0}

func restore(g):
	var snapshot = g.meta.lord
	g.meta.lord = {}
	consider(g, snapshot)
	if not g.meta.lord.is_empty():
		g.meta.lord.best_ms = maxi(0, int(snapshot.get("best_ms", 0)))
	for row in g.meta.endless_journal: consider(g, row)

func enter(g):
	if g.meta.lord.is_empty(): return
	g.state = "memory_lord"
	mode = PREVIEW
	paused = false
	save_error = false
	reward = 0
	stride.reset()

func start(g):
	hero = CENTER + Vector2(-244, 45)
	clone = CENTER + Vector2(244, 45)
	target = Vector2.INF
	life = 3
	broken = 0
	left = LIMIT
	turn = 0
	reward = 0
	save_error = false
	cooldown = 0
	flash = 0
	cut = 0
	paused = false
	stride.reset()
	g.region_music.select(g.region_music.SONGS.find("lastpage"))
	cast(g)

func cast(g):
	mode = CAST
	var book: Array = g.meta.lord.build
	var spell: Array = book[turn % book.size()]
	turn += 1
	# Lock the warning and hit test to the same coordinates for the entire cast.
	var dir := CENTER.direction_to(hero)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var side := dir.orthogonal()
	boss = CENTER + side * (48 if turn % 2 else -48)
	var width := 28.0 + float(spell[2]) * 1.4
	var areas := []
	match spell[1]:
		"Bolt":
			var aim := boss.direction_to(hero)
			if aim.is_zero_approx(): aim = dir
			for i in range(-1, 2):
				var ray := aim.rotated(i * 0.46)
				var wing := ray.orthogonal() * width
				var tip := boss + ray * 1200
				var strip := PackedVector2Array([boss-wing, tip-wing, tip+wing, boss+wing])
				areas.append(strip)
		"Field":
			for i in range(-1, 2):
				var p: Vector2 = hero + side * i * 145
				var x := Vector2.RIGHT * (width + 61)
				var y := Vector2.DOWN * (width + 45)
				areas.append(PackedVector2Array([p-x, p-y, p+x, p+y]))
		"Orbit":
			for i in 6:
				var p := hero - dir * 116 + dir.rotated(i * TAU / 6) * 116
				var ring := PackedVector2Array()
				for j in 32: ring.append(p + Vector2.from_angle(j * TAU / 32) * (width + 21))
				areas.append(ring)
	var bounds := PackedVector2Array([FIELD.position, Vector2(FIELD.end.x, FIELD.position.y), FIELD.end, Vector2(FIELD.position.x, FIELD.end.y)])
	var clipped := []
	for area in areas:
		clipped.append_array(Geometry2D.intersect_polygons(area, bounds))
	var primary := clipped.size()
	if broken >= 3:
		for i in primary:
			var echo := PackedVector2Array()
			for vertex in clipped[i]: echo.append(2 * CENTER - vertex)
			clipped.append(echo)
	attack = {"spell": spell, "areas": clipped, "primary": primary}
	duration = (1.62 if broken < 3 else 1.22) - 0.02 * float(spell[2])
	clock = duration
	g.sfx("windup")

func danger(p: Vector2) -> bool:
	for polygon in attack.areas:
		if Geometry2D.is_point_in_polygon(p, polygon): return true
	return false

func aligned() -> bool:
	if mode == SEAL:
		return hero.distance_to(CENTER + axis) <= PAD and clone.distance_to(CENTER - axis) <= PAD
	if mode != OPEN or hero.distance_to(clone) < 86: return false
	return Geometry2D.get_closest_point_to_segment(boss, hero, clone).distance_to(boss) <= 50

func finish(g, won: bool):
	mode = WON if won else LOST
	if not won:
		g.sfx("hurt")
		return
	g.sfx("coronation")
	var record: Dictionary = g.meta.lord
	var ms := maxi(1, roundi((LIMIT-left) * 1000))
	var previous := int(record.best_ms)
	if previous > 0 and ms >= previous and g.meta.lord_paid: return
	record.best_ms = ms
	if not g.meta.lord_paid:
		reward = PRIZE
		g.meta.lord_paid = true
		g.meta.shards += reward
	g.save_meta()
	if g.climb_save.failed:
		record.best_ms = previous
		if reward > 0:
			g.meta.lord_paid = false
			g.meta.shards -= reward
			reward = 0
		save_error = true

func swap(g):
	if cooldown > 0: return
	success = aligned()
	cut_start = hero
	cut_end = clone
	hero = cut_end
	clone = cut_start
	target = Vector2.INF
	cut = 0.34
	cooldown = 0.5
	if not success:
		g.sfx("swap")
		return
	broken += 1
	g.sfx("twin")
	if broken == STEPS:
		finish(g, true)
	elif broken in [2, 5]:
		mode = SEAL
		boss = CENTER
		axis = Vector2.from_angle(g.meta.lord.cross_angle + (PI / 2 if broken == 5 else 0.0)) * 146
		duration = 6.0
		clock = duration
	else:
		cast(g)

func tick(g, dt: float):
	if not active() or paused: return
	left = maxf(0, left-dt)
	if left <= 0:
		finish(g, false)
		return
	cut = maxf(0, cut-dt)
	flash = maxf(0, flash-dt)
	cooldown = maxf(0, cooldown-dt)
	var dir: Vector2 = g.move_input().limit_length(1)
	if not dir.is_zero_approx(): target = Vector2.INF
	var prev := hero
	hero = hero.move_toward(target, 330*dt) if target.is_finite() else hero + dir*330*dt
	hero = hero.clamp(FIELD.position + Vector2.ONE * 16, FIELD.end - Vector2.ONE * 16)
	stride.advance(hero-prev)
	clock = maxf(0, clock-dt)
	if clock > 0: return
	if mode == OPEN:
		cast(g)
		return
	if mode == SEAL or danger(hero):
		life -= 1
		flash = 0.3
		g.sfx("hurt")
		if life == 0:
			finish(g, false)
			return
	if mode == SEAL:
		clock = duration
	else:
		mode = OPEN
		duration = 2.3 if broken < 3 else 1.8
		clock = duration
		g.sfx("primed")

func handle(g, event):
	var key: int = event.keycode if event is InputEventKey and event.pressed and not event.echo else KEY_NONE
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not click and key == KEY_NONE: return
	var p: Vector2 = g.make_input_local(event).position if click else Vector2.INF
	if paused or not active():
		if EXIT.has_point(p) or (key == KEY_ESCAPE and not paused):
			g.state = "title"
		elif START.has_point(p) or key in [KEY_ENTER, KEY_SPACE, KEY_ESCAPE]:
			if paused: paused = false
			else: start(g)
	elif key == KEY_ESCAPE or PAUSE.has_point(p):
		paused = true
	elif key == KEY_Q or PLACE.has_point(p):
		clone = hero
		g.sfx("cast")
	elif key == KEY_R or SWAP.has_point(p):
		swap(g)
	elif FIELD.has_point(p):
		target = p.clamp(FIELD.position + Vector2.ONE * 16, FIELD.end - Vector2.ONE * 16)
