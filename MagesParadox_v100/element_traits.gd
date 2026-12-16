extends RefCounted



const TRACE_LIMIT: = 64
const FINISHER_THRESHOLD: = 0.4
const NOTES: = [
	"처치하면 주변에 불이 번져요",
	"두 번 맞히면 잠깐 얼어요",
	"번개가 적을 타고 이어져요",
	"세 번 맞히거나 처치하면 독이 옮아요",
	"체력 40% 미만인 적에게 추가 피해",
	"붙은 적은 밀고, 먼 적은 분신 쪽으로 모아요"
]
const NOTES_EN: = [
	"Burning foes explode on defeat",
	"Two hits briefly freeze foes",
	"Lightning jumps from foe to foe",
	"Spread poison at 3 stacks or on kill",
	"Extra damage below 40% health",
	"Repel close foes, gather others by your clone"
]
const TAGS: = ["불꽃 폭발", "빙결", "연쇄 번개", "독 전염", "마무리", "끌어당김"]
const TAGS_EN: = ["Fireburst", "Freeze", "Chain", "Spread", "Finisher", "Pull"]

func trace(g, p: Vector2, el: int, kind: String, radius: float, duration: float, direction: = Vector2.RIGHT, hop: = 0):
	if g.spell_visuals.size() < TRACE_LIMIT:
		g.add_player_visual(p, el, kind, radius, duration, direction, hop)

func note(el: int, shape: String, en: bool) -> String:
	if el == 5 and shape == "Field":
		return "Blast the farthest foes away" if en else "가장 먼 적을 골라 밀어내요"
	return NOTES_EN[el] if en else NOTES[el]

func tag(el: int, shape: String, en: bool) -> String:
	if el == 5 and shape == "Field": return "Repel" if en else "밀어내기"
	return TAGS_EN[el] if en else TAGS[el]


func target(g, origin: Vector2, spell: Dictionary, reach: = INF) -> Dictionary:
	if spell.shape == "Field" and spell.element == 5: return g.farthest_shadow_target(origin, reach)
	var closest: Dictionary = g.nearest(origin)
	if spell.element != 4 or spell.shape == "Orbit" or closest.is_empty(): return closest
	var distance: = origin.distance_to(closest.p)
	if distance <= 78 or closest.boss or distance >= reach: return closest
	var radius: = minf(reach, distance + 120)
	var fraction: = FINISHER_THRESHOLD
	var chosen: = closest
	for foe in g.enemies:
		if foe.hp <= 0 or foe.boss or origin.distance_squared_to(foe.p) > radius * radius: continue
		var remaining: float = foe.hp / float(foe.max)
		if remaining < fraction:
			fraction = remaining
			chosen = foe
	return chosen



func on_defeat(g, foe: Dictionary):
	if foe.poison > 0 and foe.get("contagious", false): spread(g, foe)
	if foe.burn <= 0: return
	var origin: Vector2 = foe.p
	var erupted: bool = not foe.boss and foe.get("ignited", false)
	for other in g.enemies:
		if other.hp <= 0: continue
		var d: = origin.distance_squared_to(other.p)
		if d < 75 * 75 and other.burn < 2.0 and not other.has("flare_damage"):
			var blast: bool = erupted and not other.boss and other.burn <= 0
			other.burn = 1.0 if blast else 2.0
			other.burn_leech = foe.get("burn_leech", 0.0)
			if blast:

				other["flare_damage"] = 5.0
				other.flash = maxf(other.get("flash", 0.0), 0.08)
	if erupted: trace(g, origin, 0, "flare", 75, 0.42)


func spread(g, foe: Dictionary):
	if foe.boss: return
	var origin: Vector2 = foe.p
	var carrier: Dictionary = {}
	var best: = 118.0 * 118.0
	for other in g.enemies:
		if other.hp <= 0 or other.boss or other.poison > 0: continue
		var d: = origin.distance_squared_to(other.p)
		if d < best:
			carrier = other
			best = d
	if not carrier.is_empty():
		foe.contagious = false
		carrier.poison = minf(foe.poison, 1.25)
		carrier.venom = 1
		carrier.poison_power = 0.0
		carrier.poison_leech = foe.get("poison_leech", 0.0)
		trace(g, origin, 3, "spore", 1, 0.43, carrier.p - origin)



func arc(g, source: Dictionary, damage: float, leech: float, spell: Dictionary):
	var lightning: bool = spell.element == 2
	var limit: = 3 if lightning and int(spell.power) >= 5 else 2
	var seen: Array[int] = []
	var start: Vector2 = source.p
	for i in limit:
		var chosen: Dictionary = {}
		var best: = 100.0 * 100.0
		var next_index: = -1
		for index in g.enemies.size():
			var other: Dictionary = g.enemies[index]
			if other.hp <= 0 or (other.boss and g.seal_locked): continue
			var dist: = start.distance_squared_to(other.p)
			if dist >= best or is_same(other, source): continue
			if index in seen: continue
			next_index = index
			chosen = other
			best = dist
			if not lightning: break
		if chosen.is_empty(): break
		seen.append(next_index)
		g.damage_with_leech(chosen, damage * 0.24, leech)
		trace(g, start - Vector2(0, 18), 2, "arc" if lightning else "link", 1.0, 0.32, chosen.p - start, i)
		g.burst(chosen.p, 17, g.COLORS[spell.element], true)
		if lightning:
			chosen.flash = maxf(chosen.get("flash", 0.0), 0.1)
			start = chosen.p

const CLEARANCE: = 108.0
const WELL_DISTANCE: = 160.0



func displace(g, foe: Dictionary, motion: Vector2):
	if foe.boss or foe.hp <= 0: return
	var start: Vector2 = foe.p
	var outward: Vector2 = g.player.direction_to(start)
	motion -= outward * minf(0.0, motion.dot(outward))
	if motion.length_squared() < 0.0001: return

	var steps: = ceili(motion.length() / 8.0)
	for i in range(1, steps + 1):
		var next: = start + motion * (float(i) / steps)
		if not g.on_floor(next, foe.r): break
		foe.p = next
	if foe.p != start: foe.push_dir = start.direction_to(foe.p)

func outward_dir(g, point: Vector2) -> Vector2:
	var dir: Vector2 = g.player.direction_to(point)
	if dir.is_zero_approx(): return Vector2.LEFT if g.facing_left else Vector2.RIGHT
	return dir

func gather(g, foe: Dictionary, focus: Vector2, travel: float, stop: = 0.0):
	if foe.boss or foe.hp <= 0: return
	var start: Vector2 = foe.p
	var gap: float = start.distance_to(g.player)
	var distance: = start.distance_to(focus)
	var motion: = start.direction_to(focus) * clampf(distance - stop, 0.0, travel)
	if gap < CLEARANCE:
		var outward: = outward_dir(g, start)
		var space: = minf(travel, CLEARANCE - gap)
		if motion.dot(outward) < space: motion = outward * space
	elif focus.is_equal_approx(g.player): return
	displace(g, foe, motion)

func shadow_well(g, point: Vector2) -> Vector2:
	if point.distance_squared_to(g.player) >= WELL_DISTANCE * WELL_DISTANCE: return point

	var axis: = outward_dir(g, point)
	for turn in [0, 1, -1, 2, -2, 3, -3, 4]:
		var candidate: Vector2 = g.player + axis.rotated(turn * PI / 4) * WELL_DISTANCE
		if g.on_floor(candidate, 16): return candidate
	return point

func shadow(g, foe: Dictionary, spell: Dictionary):
	foe.slow = maxf(foe.slow, 1.2)
	if foe.boss or foe.hp <= 0: return
	var start: Vector2 = foe.p
	var travel: = 24.0 + 12 * int(spell.get("attunement", 0))
	if spell.shape == "Field":
		displace(g, foe, outward_dir(g, start) * travel)
	elif g.double_active:
		gather(g, foe, g.double_position, travel * 0.5, 24.0)
	else:
		gather(g, foe, g.player, travel)
	if start.distance_squared_to(foe.p) > 4:
		trace(g, start - Vector2(0, 12), 5, "drag", 1, 0.32, foe.p - start)
