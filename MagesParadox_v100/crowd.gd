extends RefCounted



const DESKTOP: = 144
const MOBILE: = 88
const MAGNETS: = 3
const ROLLS: = 5
const XP_BATCH: = 180
var next_merge: = 0.0

func budget(g) -> int:
	return MOBILE if g.touch.enabled else DESKTOP



func prepare(g, foe: Dictionary):
	if not g.endless_mode or foe.boss: return
	var ramp: = clampf((g.endless_round - 3) / 15.0, 0, 1)
	var levels: = clampf((g.level - 1) / 100.0, 0, 1.5)
	var invested: = 0
	for spell in g.spells: invested += maxi(0, int(spell.power) - 1)
	var build: = levels * 1.25 + minf(invested * 0.022, 0.86) + clampf((g.damage_mult - 1) * 0.3, 0, 0.85)
	var growth: = 1.0 + ramp * (build + 0.004 * maxi(0, g.endless_round - 16))
	foe.max *= growth
	foe.hp = foe.max
	foe["force"] = 1.0 + minf(0.26, 0.085 * ramp * build)
	if foe.elite: promote(g, foe)

func promote(g, foe: Dictionary):
	if not g.endless_mode: return
	var ramp: = clampf((g.endless_round - 1) / 14.0, 0, 1)
	foe.max *= lerpf(1.4, 2.15, ramp)
	foe.hp = foe.max
	foe.speed *= 1.1
	foe["force"] = foe.get("force", 1.0) * (1.1 + 0.15 * ramp)

func reserve(g, requested: int) -> int:
	if not g.endless_mode or requested <= 0: return requested
	var limit: = budget(g)
	var seats: = clampi(limit - g.enemies.size(), 0, requested)
	if seats == requested: return seats


	var pressure: = minf(0.35, float(requested - seats) / limit)
	for foe in g.enemies:
		if foe.boss or foe.hp <= 0 or foe.get("map_event", false) or foe.get("trial83", false): continue
		var old: float = foe.get("pressure", 0.0)
		var add: = minf(1.0 - old, pressure)
		if add <= 0: continue
		foe.pressure = old + add
		foe.force = foe.get("force", 1.0) + 0.24 * add
		foe.speed *= (1.0 + 0.13 * foe.pressure) / (1.0 + 0.13 * old)
		if foe.hp == foe.max:
			foe.max *= (1.0 + foe.pressure) / (1.0 + old)
			foe.hp = foe.max
	return seats

func magnet(g, point: Vector2):
	var count: = 0
	for item in g.gems:
		if item.kind != "magnet": continue
		count += 1
		if count >= MAGNETS or point.distance_squared_to(item.p) < 52 * 52: return
	g.gems.append({"p": point, "tier": 3, "kind": "magnet", "speed": 0.0})

func restore(g):
	next_merge = 0
	var count: = 0
	for i in range(g.gems.size() - 1, -1, -1):
		if g.gems[i].kind != "magnet": continue
		count += 1
		if count > MAGNETS: g.gems.remove_at(i)



func merge_xp(g):
	if g.gems.size() < XP_BATCH or g.elapsed < next_merge: return
	next_merge = g.elapsed + 0.75
	var patches: = {}
	var write: = 0
	for item in g.gems:
		if item.kind == "xp" and item.speed == 0 and not item.get("boss_drop", false) and not item.get("magnetized", false):
			var cell: = Vector3i(floori(item.p.x / 60), floori(item.p.y / 60), item.tier)
			if patches.has(cell):
				patches[cell].value += item.value
				continue
			patches[cell] = item
		g.gems[write] = item
		write += 1
	g.gems.resize(write)
