extends RefCounted

# A boss winds its last blow back through an earlier footprint. Store the puzzle
# on the current attack mark, so a save, a phase break and a kill share its lifetime.
enum {ONLY, FIRST, LAST, NEAR, FAR, MIDDLE, FROM_FIRST, FROM_LAST, SKIP_NEAR, SKIP_FAR}
const RULES := [
	["발자국에 분신만 남기면 다음 공격 차단", "Leave only your clone here to stop the next hit"],
	["첫 발자국", "First print"], ["마지막 발자국", "Last print"],
	["보스와 가장 가까운 곳", "Nearest to boss"], ["보스와 가장 먼 곳", "Farthest from boss"],
	["보스와 거리 순으로 두 번째", "Second nearest to boss"],
	["첫 발자국과 가장 먼 곳", "Farthest from first print"], ["끝 발자국과 가장 먼 곳", "Farthest from last print"],
	["보스와 가장 가까운 곳 빼고 첫 번째", "Skip nearest to boss, take earlier"],
	["보스와 가장 먼 곳 빼고 마지막", "Skip farthest from boss, take later"]
]
const RADIUS := 40.0
const INK := Color("15132e")
const GOLD := Color("ffda82")
const CYAN := Color("8ce5ff")
const MINT := Color("89ffcf")

func rule_for(floor_no: int, count: int, turn: int) -> int:
	if count < 2: return ONLY
	var side := (floor_no / 3 + turn) % 2
	if floor_no <= 90: return FIRST if side == 0 else LAST
	if count == 2 or floor_no <= 150: return NEAR if side == 0 else FAR
	if floor_no <= 210: return [NEAR, MIDDLE, FAR][(floor_no / 3 + turn) % 3]
	if floor_no <= 270: return FROM_FIRST if side == 0 else FROM_LAST
	if floor_no <= 330: return SKIP_NEAR if side == 0 else SKIP_FAR
	return [FROM_LAST, SKIP_NEAR, MIDDLE, SKIP_FAR, FROM_FIRST][(floor_no / 3 + turn) % 5]

func answer(rule: int, values: Array) -> int:
	var near := values.find(values.min())
	var far := values.find(values.max())
	match rule:
		LAST: return values.size() - 1
		NEAR: return near
		FAR, FROM_FIRST, FROM_LAST: return far
		MIDDLE: return 3 - near - far
		SKIP_NEAR: return 1 if near == 0 else 0
		SKIP_FAR: return 1 if far == 2 else 2
	return 0

func record(g, lead: Dictionary, previous: Array, boss: Dictionary):
	if lead.beat + 1 == lead.sequence.size(): return
	# A repeated visit replaces the old mark. A distant or obstructed spot must
	# never become the only answer to a question asked on this beat.
	var prints: Array = []
	for pos: Vector2 in previous:
		var gap: float = pos.distance_to(g.player)
		if gap >= RADIUS * 2 + 10 and gap <= g.swap_path.RANGE - 5 and g.on_floor(pos, 13):
			prints.append(pos)
	prints.append(g.player)
	lead.prints = prints
	if lead.beat + 2 != lead.sequence.size(): return
	var rule := rule_for(g.tower_floor(), prints.size(), boss.sequence_turn - 1)
	var ref: Vector2 = prints.front() if rule == FROM_FIRST else prints.back() if rule == FROM_LAST else boss.p
	var values := []
	for pos: Vector2 in prints:
		var value := roundi(ref.distance_to(pos))
		# Never ask for a ranking with indistinguishable displayed distances.
		if values.has(value) and rule >= NEAR: rule = FIRST if lead.side > 0 else LAST
		values.append(value)
	lead.recall = rule
	lead.distances = values
	lead.solution = answer(rule, values)
	lead.read_time = 0.0
	for m in g.boss_counter_regions:
		lead.read_time = maxf(lead.read_time, m.warning + m.duration)
	lead.read_left = lead.read_time
	g.double_recharge = minf(g.double_recharge, 0.35)

func active(g) -> bool:
	return g.sequences.live(g) and g.boss_exposure <= 0 and g.boss_counter_regions[0].has("recall")

func frame(g, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	var box := Rect2(g.player, Vector2.ZERO)
	for point in g.boss_counter_regions[0].prints: box = box.expand(point)
	return g.seal_view.keep_visible(g, focus, anchor, zoom, box.grow_individual(55, 90, 55, 66))

func nearest(g, p: Vector2, reach: float) -> Vector2:
	if not active(g): return Vector2.INF
	var result := Vector2.INF
	for pos: Vector2 in g.boss_counter_regions[0].prints:
		if p.distance_to(pos) <= reach and g.player.distance_to(pos) <= g.swap_path.RANGE:
			result = pos
			reach = p.distance_to(pos)
	return result

func counter(g, lead: Dictionary, boss: Dictionary) -> bool:
	var at: Vector2 = lead.prints[lead.solution]
	if not g.double_active or g.double_position.distance_to(at) > RADIUS or g.player.distance_to(at) <= RADIUS: return false
	g.expose_boss(true)
	g.boss_exposure += 0.65
	g.boss_clock = g.boss_exposure + 1.2
	g.double_recharge = 0
	g.mirror.feedback = "Memory counter!" if g.options84.english else "잔상 반격!  연계 차단"
	g.mirror.close_call = false
	g.mirror.feedback_time = 1.25
	g.add_player_visual(at, lead.element, "reflection", 1, 0.38, boss.p - at)
	g.burst(at, 62, MINT)
	return true

func hud(g, lead: Dictionary):
	var rule: int = lead.recall
	var en: bool = g.options84.english
	var label: String = RULES[rule][int(en)]
	if rule != ONLY: label = ("Clone only · " if en else "분신만 남겨  ·  ") + label
	var key := ("Place" if en else "배치") if g.touch.enabled else "Q"
	var box := Rect2(378, 124, 524, 38)
	for i in lead.prints.size():
		var p: Vector2 = g.cues.screen(g, lead.prints[i]).round()
		var held: bool = g.double_active and g.double_position.distance_to(lead.prints[i]) <= RADIUS
		var tint := MINT if held else CYAN
		var r: float = RADIUS * g.dungeon_view.scale.x
		for j in 4:
			var angle := PI * j / 2.0
			g.draw_arc(p, r, angle - 0.58, angle + 0.58, 9, INK, 6)
			g.draw_arc(p, r, angle - 0.58, angle + 0.58, 9, tint, 3)
		var tag := "#%d" % (i + 1)
		if rule >= NEAR: tag += " · %d" % lead.distances[i]
		var width := 84 if rule >= NEAR else 36
		var center := p + Vector2(0, r + 10 if p.y < 550 else -r - 10)
		if box.grow(12).has_point(center): center.y = 178
		g.cute_panel(Rect2(center - Vector2(width / 2, 12), Vector2(width, 24)), INK, tint, 7, 2)
		g.text_center_fit(center + Vector2(0, 5), tag, width - 5, 15, tint)
	g.cute_panel(box, Color("19182ff5"), CYAN, 10, 2)
	g.cute_panel(Rect2(386, 129, 59, 25), CYAN, CYAN, 6, 1)
	g.text_center_fit(Vector2(416, 147), key, 54, 16, INK)
	var size: int = g.CombatHUD.fit_size(g, label, 434, 17)
	g.text_center_fit(Vector2(671, 148), label, 434, size, Color("fff4db"))
	g.draw_rect(Rect2(393, 157, 494 * clampf(lead.read_left / lead.read_time, 0, 1), 3), GOLD)
