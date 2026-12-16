extends RefCounted



const DESKTOP: = 144
const MOBILE: = 88
const MAGNETS: = 3
const ROLLS: = 5
const XP_BATCH: = 180
var next_merge: = 0.0

func budget(g) -> int:
	return MOBILE if g.touch.enabled else DESKTOP



const ELITE_HP := 2.5

func mob_health(floor_number: int, variant: String, elite: bool) -> float:
	var base := 28.0 + 12.0 * sqrt(float(maxi(0, floor_number - 1)))
	if variant in ["Golem", "Knight"]: base *= 1.4
	return base * (ELITE_HP if elite else 1.0)

func prepare(g, foe: Dictionary):
	if not g.endless_mode or foe.boss: return
	var ramp := clampf((g.difficulty_round() - 3) / 15.0, 0, 1)
	foe["force"] = 1.0 + 0.22 * ramp
	if foe.elite: promote(g, foe)

func promote(g, foe: Dictionary):
	if not g.endless_mode: return
	var ramp := clampf((g.difficulty_round() - 1) / 14.0, 0, 1)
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
