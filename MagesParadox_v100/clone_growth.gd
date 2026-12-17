extends RefCounted

enum {TRAIL, COPY, SAVE, FEED, TWIN, MIRROR, COLLAPSE, RESONANCE, FREEZE, SHIELD, LINK}
const BLINK := LINK + 3
const SPAWN := LINK + 9
const PATHS := [[TRAIL, COLLAPSE, FREEZE], [FEED, RESONANCE, MIRROR], [LINK, BLINK, SPAWN]]
var attire := preload("res://evolution_attire.gd").new()
var fx := preload("res://evolution_fx.gd").new()
var styles := preload("res://clone_styles.gd").new()
const NAMES: = ["시간의 잔상", "쌍둥이 궁극기", "희생", "포식", "다중 분신", "주문 거울", "차원 붕괴", "마력 공명", "시간 왜곡", "유리 방패"]
const EN: = ["Afterimage", "Twin Ultimate", "Sacrifice", "Devour", "Twins", "Spell Mirror", "Rift Collapse", "Resonance", "Time Warp", "Glass Shield"]
const ICONS: = ["haste", "mastery", "leech", "magnet", "shots", "study", "blast", "critical", "orbit", "guard"]
const COLORS: = [Color("7ce3df"), Color("cfa0ff"), Color("ffaca0"), Color("9ae6a9"), Color("ffda89")]
const Preview: = preload("res://awakening_scene.gd")
var rune := preload("res://swap_rune.gd").new()
var vault: = preload("reward_vault.gd").new()
var in_vault: = false
var pending: = 0
var cleared_floor: = 0
var overflow: = 0
var explosions: = []
var ripples: = []
var ranks: = {}
var activations := {}
var first_trigger_at := {}
var pending_sound := ""
var sound_left := 0.0
var cues := {}
var offers: = []
var spent: = false
const BANK_CAP: = 3
const GLASS_BASE := 4.0
const STAR_SHIELD := 4.0
const FULL_BANK_BONUS := 8.0
const MIRROR_POWER := 0.25
var stored: = 0
var shards: = []
const FREEZE_TIME: = 1.6
const THAW_WINDOW: = 0.9
var frost_time: = 0.0
var gift: = -1
var gift_time: = 0.0
var gift_start: = Vector2.ZERO
var gift_end: = Vector2.ZERO
var frost_center: = Vector2.ZERO
var cooldown: = 0.0
var grace: = 0.0
var trail_pos: = Vector2.ZERO
var trail_left: = 0
var twin_announced := false
var trail_delay: = 0.0
var stone := Vector2.INF
var stone_age := 0.0
var twin_delay: = 0.0

func reset():
	rune.reset()
	in_vault = false
	vault.reset()
	ranks.clear()
	activations.clear()
	first_trigger_at.clear()
	pending = 0
	cleared_floor = 0
	overflow = 0
	offers.clear()
	spent = false
	clear_room()

func clear_room():
	styles.clear()
	twin_announced = false
	pending_sound = ""
	rune.flash = 0
	cues.clear()
	stone = Vector2.INF
	gift = -1
	gift_time = 0
	stored = 0
	shards.clear()
	frost_time = 0
	explosions.clear()
	ripples.clear()
	cooldown = 0
	grace = 0
	trail_left = 0
	twin_delay = 0

func drop_stone(g, origin: Vector2):
	stone_age = 0
	stone = g.nearest_player_floor(origin)
	for radius in [126, 170, 215]:
		for i in 16:
			var dest := stone + Vector2.from_angle(i * TAU / 16) * float(radius)
			if g.on_floor(dest, 18) and dest.distance_to(g.exit_position) > 120 and dest.distance_to(g.player) > 70:
				stone = dest
				break
		if stone.distance_to(g.exit_position) > 120 and stone.distance_to(g.player) > 70: break
	if g.tower_floor() == 9:
		g.announce83("Pick up the evolution stone" if g.options84.english else "보스가 떨어뜨린 진화석을 주워 보세요")
		return
	if g.tower_floor() != 3:
		g.announce83("Pick up the swap rune" if g.options84.english else "보스가 떨어뜨린 교대 룬을 주워 보세요")
		return
	g.announce83("Pick up the awakening stone" if g.options84.english else "보스가 떨어뜨린 각성석을 주워 보세요")

func collect_stone(g, dt: float) -> bool:
	if not stone.is_finite() or g.state != "play" or not g.exit_open: return false
	stone_age += dt
	if stone_age < 0.7 or stone.distance_to(g.player) > 38: return false
	stone = Vector2.INF
	cleared_floor = g.tower_floor()
	pending = 1
	rune.choosing = cleared_floor not in [3, 9]
	if cleared_floor == 9:
		deal(g)
	else:
		offers = [0, 1, 2] if rune.choosing else PATHS[0].duplicate()
	g.state = "clone_growth"
	g.sfx("reward")
	g.climb_save.capture(g)
	return true

func draw_stone(g):
	if not stone.is_finite(): return
	var d = g.draw_target
	var height := 152 * (1.0 - smoothstep(0, 0.58, stone_age))
	var gem := stone - Vector2(0, 40 + height + sin(g.anim_time * 3) * 4)
	d.draw_set_transform(g.project98(stone), 0, Vector2(1, 0.35))
	d.draw_arc(Vector2.ZERO, 38, 0, TAU, 40, Preview.AMBER, 3)
	g.upright98(gem)
	d.draw_texture_rect(g.GLOW_ART, Rect2(-75, -75, 150, 150), false, Color("ffdb88"))
	var outline := PackedVector2Array([Vector2(0, -34), Vector2(23, -10), Vector2(18, 15), Vector2(0, 33), Vector2(-18, 15), Vector2(-23, -10), Vector2(0, -34)])
	var facets := ["c4fffe", "5bcded", "4067d5", "7252cc", "9380fc", "f7eaff"]
	for i in 6:
		d.draw_colored_polygon(PackedVector2Array([outline[i], outline[i + 1], Vector2(-4, 2)]), Color(facets[i]))
	d.draw_polyline(outline, Preview.AMBER, 3)
	var label := "Awakening stone" if g.options84.english else "각성석 · 다가가서 줍기"
	if g.tower_floor() == 9:
		label = "Evolution stone" if g.options84.english else "진화석 · 다가가서 줍기"
		for i in 3:
			g.twin.star(d, Vector2.from_angle(i * TAU/3 + g.anim_time)*14, 8, Preview.MINT)
	elif g.tower_floor() != 3:
		label = "Swap rune" if g.options84.english else "교대 룬 · 다가가서 줍기"
		d.draw_circle(Vector2.ZERO, 17, Preview.INK)
		for i in 3:
			var point := Vector2.from_angle(g.anim_time + TAU * i / 3) * 12
			d.draw_line(Vector2.ZERO, point, rune.COLORS[i], 3)
			g.twin.star(d, point, 6, rune.COLORS[i])
	else: g.twin.star(d, Vector2(-4, 2), 13, Color.WHITE)
	g.cute_panel(Rect2(-82, -72, 164, 30), Color("191832"), Preview.AMBER, 10, 1)
	d.draw_string(g.font, Vector2(-80, -51), label, HORIZONTAL_ALIGNMENT_CENTER, 160, 16, Preview.AMBER)
	g.transform83(Vector2.ZERO)

func milestone(g, cleared: int, start := false):
	if cleared <= cleared_floor or g.replay_id >= 0 or not g.endless_mode: return
	if cleared % g.TOWER_SPAN != 0: return
	cleared_floor = cleared
	in_vault = true
	vault.reset()
	vault.shortcut = start
	pending = int(cleared / g.TOWER_SPAN) if start else 1
	# A prior version may already have started the shortcut boss with one reward.
	if not start and g.start_region() > 0 and g.endless_round == 0:
		pending = maxi(1, g.start_region() - ranks.size())
	spent = false
	deal(g)

# Each ability belongs to at most one evolution. The first ID owns the activation count.
const EVOLUTIONS := [
	[TRAIL, TWIN, "쌍둥이 잔상", "Twin Shades", "두 번째 분신도 잔상과 함께 0.5초마다 사격", "The twin also fires every 0.5s with the shade"],
	[COLLAPSE, FREEZE, "빙하 균열", "Glacial Rift", "빙결 파쇄 · 보스는 교대당 첫 폭발 적중 시 +120%", "Shatter ice · first boss blast +120% per swap"],
	[FEED, SHIELD, "별의 갑옷", "Star Armor", "연결선 적탄 저장 · 별당 방패 +4, 3발이면 추가 +8", "Bank shots · +4 shield/star, +8 extra for three"],
	[MIRROR, COPY, "거울 합창", "Mirror Choir", "궁극기 시전 중 교대하면 네 주문을 동시에 복제", "Swap during an ultimate to echo your entire loadout"],
	[SAVE, RESONANCE, "핏빛 공명", "Blood Pact", "140 안에서 합동 적중 시 체력 +6 · 2초마다", "Combo within 140 to heal 6 HP every 2s"],
	[LINK, LINK + 4, "공간 봉쇄", "Lockdown", "교대 경로에 2초간 감속과 피해를 주는 벽", "Swap leaves a slowing damage wall for 2s"],
	[BLINK, LINK + 7, "귀환 폭발", "Backdraft", "2.6초 안에 출발점으로 다시 교대하면 폭발", "Swap back within 2.6s to detonate your mark"],
	[SPAWN, LINK + 2, "분신 군단", "Echo Legion", "교대 3회마다 착지점에 7초간 추가 사수 소환", "Every third swap posts a gunner for 7s"]
]
# Each row joins two evolution owners. No separate unlock is stored.
const LINKS := [
	[LINK, BLINK, "균열 역류", "Rift Reflux", "벽이 사라지기 전에 귀환하면 벽 전체가 폭발", "Return before the wall fades to detonate its length"],
	[TRAIL, COLLAPSE, "서리 추격", "Frost Pursuit", "교대 후 첫 파쇄에 잔상과 쌍둥이가 추가 사격", "First shatter per swap fires a bonus twin volley"],
	[FEED, SAVE, "생명의 별", "Vital Star", "핏빛 공명 시 별 +1 · 체력이 가득 차도 충전", "Blood Pact banks a star even at full HP"],
	[MIRROR, SPAWN, "군단 합창", "Legion Choir", "궁극기 중 교대하면 고정 사수도 모든 주문 복제", "Swap during an ultimate to echo all spells from the gunner"]
]
const PAIRS: = [
	[TWIN, LINK, "삼각형으로 이어지는 광선", "Triangle of beams"],
	[TWIN, COLLAPSE, "세 변에서 폭발 12번", "12 blasts on three edges"],
	[MIRROR, RESONANCE, "같은 적을 맞히면 2배", "Double follow-up hit"],
	[TRAIL, LINK + 1, "잔상 주문도 강해져요", "Stronger shade spells"],
	[TWIN, LINK + 2, "두 분신 모두 더 빨리 시전", "Both clones cast faster"],
	[MIRROR, LINK + 1, "따라 쓴 주문도 더 강하게", "Stronger mirrored spells"],
	[LINK + 3, LINK + 9, "교대 3번으로 더 빨리 소환", "Faster helper summons"],
	[LINK + 3, SHIELD, "보호막을 더 자주 충전", "More shield refills"],
	[LINK + 3, FREEZE, "더 자주 얼려요", "More frequent freezes"],
	[LINK + 3, LINK + 7, "출발점에서 더 자주 폭발", "More departure blasts"],
	[LINK + 3, COLLAPSE, "연쇄 폭발을 더 자주", "More blast chains"],
	[LINK + 8, LINK, "광선 처치로 궁극기 단축", "Beam kills recharge ultimate"],
	[LINK + 8, LINK + 6, "복제 주문 처치도 충전", "Repeat kills recharge too"],
	[LINK + 8, LINK + 9, "꼬마 분신 처치도 충전", "Helper kills recharge too"],
	[LINK + 2, LINK + 6, "복제 기회가 더 자주 와요", "More chances to repeat"],
	[LINK + 2, LINK + 9, "꼬마 분신도 빨라져요", "Helper casts faster too"],
	[LINK + 4, LINK + 5, "넓게 맞혀 쌍성 폭발 준비", "Wider hits charge the burst"],
	[SAVE, FEED, "탄환을 막고 한 번 부활", "Block shots and revive"],
	[COPY, LINK + 8, "두 궁극기를 더 자주", "More twin ultimates"]]

func recipe(id: int) -> Array:
	for pair in EVOLUTIONS:
		if id == pair[0] or id == pair[1]: return pair
	return []

func partner_id(pair: Array, id: int) -> int:
	return pair[1] if pair[0] == id else pair[0]

func active(id: int) -> bool:
	return ranks.has(id) and not evolution(id).is_empty()

func evolution(id: int) -> Array:
	var pair := recipe(id)
	return pair if not pair.is_empty() and ranks.has(partner_id(pair, id)) else []

# Run counts survive checkpoints. The brief celebration should not replay on resume.
func count_trigger(key, now: float):
	if not activations.has(key): first_trigger_at[key] = now
	activations[key] = activations.get(key, 0) + 1

# Count successful casts or shatters, coalescing repeated hits into one short cue.
func signal_evolution(g, id: int, point: Vector2, suffix := ""):
	var pair := recipe(id)
	var key: int = pair[0]
	count_trigger(key, g.elapsed)
	if key == TRAIL:
		if twin_announced: return
		twin_announced = true
	# Swap sounds briefly reserve the mix. Give later activations in a combo priority.
	if not g.seal_locked and not g.cue_muted("echo_" + pair[3]):
		pending_sound = "echo_" + pair[3]
		sound_left = 0.34
	if not g.options84.skill_fx: return
	if cues.has(key):
		cues[key].hits += 1
		return
	cues[key] = {"point": point, "age": 0.0, "hits": 1, "suffix": suffix}

func draw_cues(g):
	if not g.options84.skill_fx: return
	var row := 0
	for key in cues:
		var cue: Dictionary = cues[key]
		var alpha := 1.0 - smoothstep(0.55, 0.86, cue.age)
		var combo: bool = cue.has("link")
		var ink := Color(Preview.AMBER if combo else Preview.palette(self, key), alpha)
		var data: Array = cue.link if combo else recipe(key)
		var label: String = data[3 if g.options84.english else 2] + cue.suffix
		if cue.hits > 1: label += " ×%d" % cue.hits
		var offset := Vector2(-g.font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x / 2, -88 - 23 * row - 22 * cue.age)
		g.upright98(cue.point)
		g.draw_target.draw_string_outline(g.font, offset, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 5, Color("151129", alpha))
		g.draw_target.draw_string(g.font, offset, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ink)
		g.transform83(Vector2.ZERO)
		row += 1

func route_hint(g, id: int) -> String:
	var pair := recipe(id)
	if pair.is_empty(): return ""
	var partner := partner_id(pair, id)
	var title: String = pair[3 if g.options84.english else 2]
	if ranks.has(partner):
		if not ranks.has(id): return title
		return ("Active · " if g.options84.english else "진화 완료 · ") + title
	return "+ " + name_for(g, partner) + "  →  " + title

func match_for(id: int) -> Array:
	if ranks.has(id): return []
	var upgrade := evolution(id)
	if not upgrade.is_empty(): return upgrade
	for pair in PAIRS:
		if id == pair[0] and ranks.has(pair[1]): return pair
		if id == pair[1] and ranks.has(pair[0]): return pair
	return []

func link_for(id: int) -> Array:
	var pair := recipe(id)
	if pair.is_empty(): return []
	for link in LINKS:
		if pair[0] == link[0] or pair[0] == link[1]: return link
	return []

func companion(id: int) -> int:
	var link := link_for(id)
	return -1 if link.is_empty() else partner_id(link, recipe(id)[0])

func advances_link(id: int) -> bool:
	var other := companion(id)
	return other >= 0 and not ranks.has(id) and active(other)

func signal_link(g, owner: int, point: Vector2):
	var link := link_for(owner)
	var key: String = link[3]
	count_trigger(key, g.elapsed)
	if not g.options84.skill_fx: return
	cues[key] = {"point": point, "age": 0.0, "hits": 1, "suffix": "", "link": link}

func deal(g):
	offers.clear()
	var pool: = []
	for id in LINK + g.training.KEYS.size():
		if not ranks.has(id): pool.append(id)

	if ranks.is_empty():
		offers = [[TRAIL, TWIN, MIRROR][g.rng.randi_range(0, 2)],
			[FREEZE, COLLAPSE][g.rng.randi_range(0, 1)], FEED]
	else:
		var matches := pool.filter(func(id): return not evolution(id).is_empty())
		var slots := 2
		if matches.is_empty():
			slots = 1
			matches = pool.filter(advances_link)
			if matches.is_empty(): matches = pool.filter(func(id): return not match_for(id).is_empty())
		for i in mini(slots, matches.size()):
			var preferred := matches.filter(advances_link)
			var choices := matches if preferred.is_empty() else preferred
			var pick: int = choices[g.rng.randi_range(0, choices.size() - 1)]
			matches.erase(pick)
			offers.append(pick)
			pool.erase(pick)
	while offers.size() < 3 and not pool.is_empty():
		offers.append(pool.pop_at(g.rng.randi_range(0, pool.size() - 1)))
	if offers.size() < 3:
		var repeatable: = [TRAIL, COPY, FEED]
		for id in repeatable:
			if not offers.has(id) and offers.size() < 3: offers.append(id)
	g.state = "clone_growth"

func extra_power() -> float:
	return 0.1 * maxi(0, ranks.get(COPY, 1) - 1)

func acquire(g, id: int):
	if ranks.has(id):
		overflow += 1
		ranks[id] += 1
	else:
		ranks[id] = 1
		if id >= LINK: g.training.ranks[g.training.KEYS[id - LINK]] = 5

func orbit_point(p: Vector2, i: int, time: float) -> Vector2:
	var angle: = (i - 1) * 0.72 + sin(time * 3) * 0.12
	return p + Vector2(52 * sin(angle), -29 - 52 * cos(angle))

func release_stars(g, b: Vector2):
	if stored == 0 or g.seal_locked: return
	var targets: = []
	for foe in g.enemies:
		if foe.hp <= 0 or b.distance_squared_to(foe.p) > 420 * 420: continue
		var j: = 0
		while j < targets.size() and b.distance_squared_to(targets[j].p) <= b.distance_squared_to(foe.p): j += 1
		if j < stored:
			targets.insert(j, foe)
			if targets.size() > stored: targets.pop_back()
	if targets.is_empty(): return
	var spell: Dictionary = g.echo_spell()
	for i in stored:
		var p: = orbit_point(b, i, g.anim_time)
		var dir: = p.direction_to(targets[i % targets.size()].p)
		g.shots.append(g.twin.star_projectile(p, Vector2.UP if dir.is_zero_approx() else dir, spell.element, g.spell_damage(spell) * 0.85))
	stored = 0



func can_shatter(g, e: Dictionary) -> bool:
	return ranks.has(FREEZE) and not e.boss and e.hp > 0 and (e.get("freeze", 0) > 0 or e.get("echo_frost_until", 0.0) > g.elapsed)

func cross_frozen(g, e: Dictionary) -> bool:
	if not can_shatter(g, e): return false
	e.erase("echo_frost_until")
	g.training.strike(g, e, g.spell_damage(g.echo_spell()) * 1.2)
	if g.options84.skill_fx and shards.size() < 12: shards.append([e.p, 0.0])
	return true

func on_swap(g, a: Vector2, b: Vector2):
	styles.boss_shatter = styles.allowed(g) and active(COLLAPSE)
	styles.frost_ready = styles.boss_shatter and active(TRAIL)
	styles.swap(g, a, b)
	if ranks.has(SHIELD) and styles.allowed(g): g.shield_hp = maxf(g.shield_hp, GLASS_BASE)
	if ranks.has(FEED):
		var bank := stored
		release_stars(g, b)
		if ranks.has(SHIELD) and stored < bank:
			var before: float = g.shield_hp
			var released := bank - stored
			var bonus := FULL_BANK_BONUS if released == BANK_CAP else 0.0
			g.shield_hp = maxf(before, minf(24, before + STAR_SHIELD * released + bonus))
			if g.shield_hp > before: signal_evolution(g, FEED, b, " +%s" % snappedf(g.shield_hp - before, 0.1))
	if ranks.has(MIRROR) and ranks.has(COPY) and g.ult_fx > 0 and not g.seal_locked:
		var casts := 0
		for spell in g.spells:
			if fire(g, g.double_position, 0.45, spell): casts += 1
		if styles.guard_left > 0 and styles.allowed(g) and active(SPAWN):
			var volley := false
			for spell in g.spells:
				if fire(g, styles.guard_pos, 0.3, spell): volley = true
			if volley: signal_link(g, MIRROR, styles.guard_pos)
		if casts > 0: signal_evolution(g, MIRROR, g.double_position, " ×%d" % casts)
	if ranks.has(FREEZE):
		for e in g.enemies:
			if e.boss or e.hp <= 0: continue
			if b.distance_squared_to(e.p) < 240 * 240:
				e.freeze = maxf(e.get("freeze", 0.0), FREEZE_TIME)
				e.echo_frost_until = g.elapsed + FREEZE_TIME + THAW_WINDOW
		frost_time = 0.42
		frost_center = b
	if ranks.has(COLLAPSE):
		var paths: Array = g.training.paths(g)
		for index in paths.size():
			var edge: Array = paths[index]
			var power := 0.6 if index == 0 else 0.32
			for i in 4:
				explosions.append([edge[1].lerp(edge[0], (i + 0.5) / 4.0), 0.09 * i, power])

func resonate(g, e: Dictionary, spell: Dictionary) -> float:
	if spell.get("past", false) or spell.get("inherited", false): return 1.0
	var clone: bool = spell.get("double", false)
	var other: = "mage_stamp" if clone else "echo_stamp"
	if g.elapsed - e.get(other, -10.0) <= 0.6:
		e.erase(other)
		if ranks.has(SAVE): styles.drain(g, e)
		g.add_player_visual(e.p, 4, "impact", 64, 0.25)
		return 2.0
	e["echo_stamp" if clone else "mage_stamp"] = g.elapsed
	return 1.0

func rect(i: int) -> Rect2:
	return Rect2(640 + (i - offers.size() * 0.5) * 372 + 10, 188, 352, 418)

func tab_box(i: int) -> Rect2:
	return Rect2(268 + i*250, 631, 240, 52)

func handle(g, event):
	if in_vault:
		vault.handle(g, event)
		return
	if cleared_floor == 3 and not rune.choosing:
		var page := -1
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
			page = posmod(PATHS.find(offers) + (-1 if event.shift_pressed else 1), PATHS.size())
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			for i in PATHS.size():
				if tab_box(i).has_point(g.make_input_local(event).position): page = i
		if page >= 0:
			offers = PATHS[page].duplicate()
			g.sfx("tap")
			return
	var index: = -1
	if event is InputEventKey and event.pressed and not event.echo:
		index = [KEY_1, KEY_2, KEY_3].find(event.keycode)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in offers.size():
			if rect(i).has_point(g.make_input_local(event).position): index = i
	claim(g, index)

func claim(g, index: int):
	if index < 0 or index >= offers.size() or vault.climbing: return
	var id: int = offers[index]
	var learned := not rune.choosing and not ranks.has(id) and not evolution(id).is_empty()
	var linked := learned and advances_link(id)
	var before := attire.current(self) if linked else ""
	if rune.choosing:
		rune.equip(id)
		g.announce83(("Equipped · " if g.options84.english else "교대 룬 장착 · ") + rune.NAMES[id][int(g.options84.english)])
	else:
		acquire(g, id)
		if not in_vault and learned:
			var pair := recipe(id)
			g.announce83(("Evolved · " if g.options84.english else "진화 완료 · ") + pair[3 if g.options84.english else 2])
	pending -= 1
	offers.clear()
	if in_vault:
		vault.open_stairs(id)
		g.apprentice.remember(g)
	else:
		g.state = "play"
	if linked:
		var link := link_for(id)
		g.sfx("ascend_" + link[3])
		if in_vault and g.options84.skill_fx: vault.ceremony.begin(link, before)
	elif learned:
		g.sfx("learn_" + recipe(id)[3])
	else:
		g.sfx("rise")
	g.climb_save.capture(g)

func finish_stairs(g):
	g.apprentice.remember(g) # Also covers stairs saved before the letters existed.
	if g.exit_open and pending==0 and g.tower_floor() in [240,360] and vault.reunion.phase==vault.Reunion.OFF:
		vault.reunion.begin(g)
		g.climb_save.capture(g)
		return
	var reward: int = vault.reward
	vault.reset()
	if pending > 0:
		vault.shortcut = not g.exit_open
		deal(g)
	else:
		in_vault = false
		g.state = "play"
		if g.exit_open: g.enter_exit(true)
		g.arrival_fx = 0.0
		if not g.double_active:
			g.inheritance.joining = true
			gift = reward
			gift_time = 0
	g.climb_save.capture(g)

func swapped(origin: Vector2):
	if not ranks.has(TRAIL): return
	trail_pos = origin
	twin_announced = false
	trail_left = 10 + 2 * (ranks[TRAIL] - 1)
	trail_delay = 0

func twin_pos(g) -> Vector2:
	var mid: Vector2 = g.player.lerp(g.double_position, 0.5)
	var normal: Vector2 = g.player.direction_to(g.double_position).orthogonal()
	if normal.is_zero_approx(): normal = Vector2.UP
	if normal.y > 0: normal = - normal
	# With only orbit spells the old fixed offset put even a centered target out of reach.
	var reach := 145.0
	for spell in g.spells:
		if spell.shape != "Orbit":
			reach = 145.0
			break
		reach = minf(reach, g.spell_radius(spell)*0.85)
	return g.swap_path.walk_back(g, mid - g.player + normal * reach)

func fire(g, p: Vector2, factor: float, source: Dictionary = {}) -> bool:
	var spell: Dictionary = (g.echo_spell() if source.is_empty() else source).duplicate()
	var target: Dictionary = g.traits.target(g, p, spell, g.DOUBLE_REACH)
	if target.is_empty() or p.distance_to(target.p) > g.DOUBLE_REACH: return false
	if spell.shape == "Orbit" and p.distance_to(target.p) > g.spell_radius(spell): return false
	spell["double"] = true
	g.cast_companion(p, target, spell, factor)
	return true


const RIPPLE_LIFE: = 0.31
func draw_rifts(g):
	styles.draw(g)
	if not g.options84.skill_fx or not g.double_active: return
	var d = g.draw_target
	if frost_time > 0:
		var t: = 1.0 - frost_time / 0.42
		var radius: = 240.0 * (1.0 - pow(1.0 - t, 3))
		for i in 24:
			var dir: = Vector2.from_angle(i * TAU / 24)
			var p: = frost_center + dir * radius
			d.draw_line(p - dir * 18, p, Color("57c6ff", 1 - t), 3)
			g.twin.star(d, p, 7 if i % 2 == 0 else 4, Color("bfeeff", 1 - t))
	for hit in shards:
		var progress: float = hit[1] / RIPPLE_LIFE
		for k in 6:
			var ray: = Vector2.from_angle(k * TAU / 6 - 0.35)
			var center: Vector2 = hit[0] + ray * (16 + 52 * progress)
			var point: = ray * (13 - 8 * progress)
			var edge: = point.orthogonal() * 0.56
			d.draw_colored_polygon(PackedVector2Array([center + point, center + edge, center - point, center - edge]), Color("72dcff", 1 - progress))
			d.draw_line(center, center + point, Color(Color.WHITE, 1 - progress), 3)
	for ripple in ripples:
		var p: Vector2 = ripple[0]
		var t: float = ripple[1] / RIPPLE_LIFE
		var fade: = 1.0 - t * t
		var r: = 12.0 + 60.0 * (1.0 - pow(1.0 - t, 3))
		var tint: = Color("ae8bff", fade)
		d.draw_circle(p, r, Color("956fff", 0.09 * fade))
		for k in 4:
			var a: = k * PI * 0.5 + t * 0.75
			d.draw_arc(p, r, a, a + 0.96, 6, Color(tint, 0.72 * fade), 2.5)
			var q: Vector2 = (p + Vector2.from_angle(a) * r).round()
			d.draw_rect(Rect2(q - Vector2.ONE * 2, Vector2.ONE * 4), Color("78eeff", fade))
		g.twin.star(d, p, 5 + 12 * (1 - t), Color("f4d6ff", fade))



func handoff(g, dt: float):
	if gift < 0: return
	if not g.options84.skill_fx or g.room_clear or g.boss_spawned:
		gift = -1
		return
	if not g.double_active or g.arrival_fx > 0.12: return
	if gift_time == 0:
		gift_start = g.player
		gift_end = g.double_position
	gift_time += dt
	if gift_time >= 0.8 or g.double_position != gift_end: gift = -1

func draw_gift(g):
	if gift < 0 or gift_time <= 0 or not g.options84.skill_fx or not g.double_active or g.double_position != gift_end: return
	var tone: = Preview.palette(self, gift)
	var t: = smoothstep(0, 0.6, gift_time)
	var p: = gift_start.lerp(gift_end, t)
	p.y -= 55 + sin(t * PI) * 77
	var fade: = 1.0 - smoothstep(0.59, 0.8, gift_time)
	var d = g.draw_target
	for i in 7:
		var u: = smoothstep(0, 0.6, gift_time - (i + 1) * 0.032)
		var at: = gift_start.lerp(gift_end, u) - Vector2(0, 55 + sin(u * PI) * 77)
		g.twin.star(d, at, 7 - i, Color(tone, fade * (1.0 - i * 0.12)))
	d.draw_circle(p, 24, Color(Preview.INK, fade))
	d.draw_arc(p, 24, 0, TAU, 28, Color(tone, fade), 2)
	d.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(p - Vector2.ONE * 19, Vector2.ONE * 38), g.icon_cell(icon(g, gift)), Color(Color.WHITE, fade))

func tick(g, dt: float):
	if not pending_sound.is_empty():
		sound_left -= dt
		if sound_left <= 0 or g.seal_locked or g.cue_muted(pending_sound) or g.sfx(pending_sound):
			pending_sound = ""
	styles.tick(g, dt)
	rune.flash = maxf(0, rune.flash - dt)
	if not cues.is_empty():
		for key in cues.keys():
			cues[key].age += dt
			if cues[key].age >= 0.86: cues.erase(key)
	handoff(g, dt)
	frost_time = maxf(0, frost_time - dt)
	grace = maxf(0, grace - dt)
	cooldown = maxf(0, cooldown - dt)
	for i in range(shards.size() - 1, -1, -1):
		shards[i][1] += dt
		if shards[i][1] >= RIPPLE_LIFE: shards.remove_at(i)
	for i in range(ripples.size() - 1, -1, -1):
		ripples[i][1] += dt
		if ripples[i][1] >= RIPPLE_LIFE: ripples.remove_at(i)
	if not g.double_active or g.room_clear:
		explosions.clear()
		return
	for i in range(explosions.size() - 1, -1, -1):
		var blast: Array = explosions[i]
		blast[1] -= dt
		if blast[1] > 0: continue
		explosions.remove_at(i)
		var point: Vector2 = blast[0]
		var power: float = blast[2] if blast.size() > 2 else 0.6 # In-flight blasts from older saves.
		if g.options84.skill_fx and - blast[1] < RIPPLE_LIFE: ripples.append([point, - blast[1]])
		for e in g.enemies:
			if e.hp > 0 and not (e.boss and g.seal_locked) and point.distance_squared_to(e.p) <= 72 * 72:
				# Only the first overlapping blast may break boss armor. Never freeze a boss.
				var shatter := cross_frozen(g, e)
				if e.boss and styles.boss_shatter and styles.allowed(g):
					styles.boss_shatter = false
					g.training.strike(g, e, g.spell_damage(g.echo_spell()) * 1.2)
					if g.options84.skill_fx and shards.size() < 12: shards.append([e.p, 0.0])
					shatter = true
				if shatter:
					signal_evolution(g, COLLAPSE, e.p)
					if not e.boss: e.freeze = 0.0
					if styles.frost_ready and trail_left > 0 and styles.allowed(g):
						styles.frost_ready = false
						var fired := fire(g, trail_pos, 0.65)
						if fire(g, twin_pos(g), 0.65) or fired: signal_link(g, TRAIL, point)
				if e.hp > 0: g.training.strike(g, e, g.spell_damage(g.echo_spell()) * power)
	if trail_left > 0:
		trail_delay -= dt
		if trail_delay <= 0:
			fire(g, trail_pos, 0.4 if ranks.has(TWIN) else 0.32)
			if ranks.has(TWIN):
				var origin := twin_pos(g)
				if fire(g, origin, 0.4): signal_evolution(g, TRAIL, origin)
				twin_delay = 1.4 / (1.0 + 0.1 * g.training.rank("speed"))
			trail_left -= 1
			trail_delay = 0.5
	if ranks.has(TWIN):
		twin_delay -= dt
		if twin_delay <= 0:
			fire(g, twin_pos(g), 0.32 + 0.07 * ranks[TWIN])
			twin_delay = 1.4 / (1.0 + 0.1 * g.training.rank("speed"))

func thread_ready(g) -> bool:
	return stored < BANK_CAP and cooldown <= 0 and active(FEED) and styles.allowed(g)

func absorb(g, shot, origin: Vector2) -> bool:
	if not ranks.has(FEED) or not g.double_active or cooldown > 0: return false
	var near: Vector2 = origin if origin.is_equal_approx(shot.p) else Geometry2D.get_closest_point_to_segment(g.double_position, origin, shot.p)
	var bankable: bool = not g.seal_locked and not shot.has("practice") and not shot.get("boss_shot", false) and not shot.get("guardian_volley", false) and not shot.get("rival", false)
	if near.distance_to(g.double_position) > 52 + shot.r:
		if not bankable or not thread_ready(g): return false
		var crossing = Geometry2D.segment_intersects_segment(origin, shot.p, g.player, g.double_position)
		if crossing == null: return false
		near = crossing
	cooldown = 0.8 / (1.0 + 0.2 * (ranks[FEED] - 1))
	if bankable: stored = mini(stored + 1, BANK_CAP)
	g.add_player_visual(near, 3, "impact", 40, 0.25)
	return true

func sacrifice(g) -> bool:
	if not ranks.has(SAVE) or spent or not g.double_active: return false
	spent = true
	grace = 1.5
	g.hp = g.max_hp * (0.1 + 0.05 * ranks[SAVE])
	g.status_burn = 0
	g.status_poison = 0
	g.cues.hits.clear()
	g.burst(g.double_position, 80, COLORS[SAVE])
	g.reset_time_double()
	g.sfx("rise")
	return true

func ghosts(g):
	for i in stored:
		var point: = orbit_point(g.double_position, i, g.anim_time)
		g.draw_target.draw_circle(point, 12, Color("22203e"))
		g.twin.star(g.draw_target, point, 10, g.twin.GOLD)
	var cloth := attire.fabric(g, attire.current(self)) if trail_left > 0 or ranks.has(TWIN) else {}
	if trail_left > 0:
		g.upright98(trail_pos + Vector2(-12, -4), 0, Vector2(0.86, 0.86))
		g.draw_moon_mage(2, 0, Color("71ffe98c"), cloth)
	if ranks.has(TWIN):
		g.upright98(twin_pos(g).round(), 0, Vector2(0.66, 0.66))
		g.draw_moon_mage(2, sin(g.anim_time * 4) * 3, Color("ffe1a4df"), cloth)
	g.transform83(Vector2.ZERO)

func name_for(g, id: int) -> String:
	if id >= LINK: return (g.training.EN if g.options84.english else g.training.NAMES)[id - LINK]
	return (EN if g.options84.english else NAMES)[id]

func lines(g, id: int, en: bool) -> Array:
	if offers.has(id) and ranks.has(id):
		if id == TRAIL: return ["Shade duration +1s"] if en else ["잔상이 1초 더 남아요"]
		if id == FEED: return ["Devour rate +20% of base"] if en else ["탄환을 삼키는 속도 +20%"]
		return ["Clone spell and ultimate", "base damage +10%"] if en else ["분신의 주문과 궁극기", "기본 피해 +10%"]
	if id == COLLAPSE and ranks.has(TWIN):
		return ["Swap for 12 blasts", "Main 60% · twin sides 32%"] if en else ["교대하면 삼각형을 따라", "각 4회 폭발 · 주 60%, 보조 32%"]
	if id >= LINK: return Array(g.training.desc(g.training.KEYS[id - LINK], g.training.ranks.get(g.training.KEYS[id - LINK], 5), en).split("""
"""))
	var ko: = [
		["교대 전 자리에 잔상이 남아", "5초 동안 주문을 쏴요"],
		["분신도 궁극기를 써요", "파동 피해 50%"],
		["지역마다 한 번 대신 쓰러져", "체력을 15% 회복해요"],
		["분신이 삼킨 탄을 모아", "교대할 때 최대 3발을 되쏴요"],
		["두 번째 분신이 나타나", "함께 주문을 쏴요"],
		["내가 주문을 쓸 때마다", "분신도 25% 위력으로 따라 해요"],
		["교대하면 분신과 나 사이에", "폭발이 4번 이어져요"],
		["분신과 같은 적을 0.6초 안에", "함께 맞히면 두 번째 피해 2배"],
		["교대하면 잡몹이 1.6초간 얼어요", "눈꽃을 가로질러 추가 피해"],
		["교대할 때마다 보호막을", "4까지 채워요"]]
	var english: = [
		["Leave a shade on swap", "It fires for 5 seconds"],
		["Clone echoes your ultimate", "50% pulse damage"],
		["Survive once per region", "Restore 15% HP"],
		["Store up to 3 enemy shots", "Swap to fire them back"],
		["A second clone joins you", "and casts alongside you"],
		["Clone echoes each spell", "25% damage"],
		["On swap, four blasts", "along each clone path"],
		["Hit together within 0.6s", "Second hit deals double"],
		["Swap to freeze mobs for 1.6s", "Cross snowflakes for bonus hits"],
		["On swap, refill shield", "Up to 4 HP"]]
	return (english if en else ko)[id]

func summary(g) -> String:
	var names: PackedStringArray = []
	for id in ranks.keys().slice(-4): names.append(name_for(g, id))
	return "   ·   ".join(names)

func icon(g, id: int) -> int:
	return g.training.icon(g, g.training.KEYS[id - LINK]) if id >= LINK else g.UPGRADE_ICON_KEYS.find(ICONS[id])

func pause_row(g):
	if ranks.is_empty(): return
	var start: = Vector2(640, 684)
	var ids: = ranks.keys()
	for i in ids.size():
		var id: int = ids[i]
		var center: Vector2 = start + Vector2(42 * (i - (ids.size() - 1) * 0.5), 0)
		var box: = Rect2(center - Vector2(18, 18), Vector2(36, 36))
		g.cute_panel(box, Color("18162f"), Preview.palette(self, id), 10, 1)
		g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, box.grow(-2), g.icon_cell(icon(g, id)))
		if box.has_point(g.ui_cursor.position):
			var hint := route_hint(g, id)
			var link := link_for(id)
			if active(id) and not link.is_empty():
				var en: bool = g.options84.english
				var title: String = link[3 if en else 2]
				var detail: String = link[5 if en else 4]
				if active(companion(id)):
					title += (" · %d triggers" if en else " · 발동 %d회") % activations.get(link[3], 0)
				else:
					title = "+ " + recipe(companion(id))[3 if en else 2] + " → " + title
				g.cute_panel(Rect2(437, 502, 406, 66), Color("16182f"), Preview.AMBER, 14, 1)
				g.text_center_fit(Vector2(640, 528), title, 382, 18, Preview.AMBER)
				g.text_center_fit(Vector2(640, 552), detail, 382, 16, Color.WHITE)
			var extra := 22 if not hint.is_empty() else 0
			g.cute_panel(Rect2(start - Vector2(157, 108 + extra), Vector2(314, 88 + extra)), Color("16182f"), COLORS[id % 5], 14, 1)
			g.text_center_fit(start - Vector2(0, 84 + extra), name_for(g, id), 300, 18, Preview.palette(self, id))
			var desc: = lines(g, id, g.options84.english)
			var evo := evolution(id)
			if not evo.is_empty():
				var count: int = activations.get(evo[0], 0)
				var report := ("%d triggers" if g.options84.english else "발동 %d회") % count
				desc = [name_for(g, partner_id(evo, id)) + "  ·  " + report, evo[5 if g.options84.english else 4]]
			for j in desc.size(): g.text_center_fit(start - Vector2(0, 61 + extra - 20 * j), desc[j], 290, 15, Color.WHITE)
			if extra: g.text_center_fit(start - Vector2(0, 39), hint, 290, 15, Preview.AMBER)

func pair_badge(g, id: int, center: Vector2):
	var pair: = match_for(id)
	if pair.is_empty(): return
	var partner: int = pair[1] if pair[0] == id else pair[0]
	var name: = name_for(g, partner)
	var width: = clampf(g.font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 64, 112, 258)
	var tag: = Rect2(center - Vector2(width / 2, 15), Vector2(width, 30))
	g.cute_panel(tag, Color("272341"), Preview.AMBER, 14, 2)
	g.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(tag.position + Vector2(7, 3), Vector2(24, 24)), g.icon_cell(icon(g, partner)))
	g.text_center_fit(center + Vector2(12, 6), "+ " + name, width - 36, 16, Preview.AMBER)

func draw(g):
	if rune.choosing:
		rune.draw(g)
		return
	if in_vault:
		vault.draw(g)
		return
	g.draw_menu_backdrop()
	var en: bool = g.options84.english
	var heading := "Clone Awakening" if en else "분신 각성"
	if cleared_floor == 9: heading = "Evolution Stone" if en else "분신 진화석"
	g.MoonUI.heading(g, 91, heading, 36)
	var subtitle := ("Floor %d cleared" if en else "%d층 돌파") % (cleared_floor - (pending - 1) * g.TOWER_SPAN)
	if cleared_floor == 3:
		subtitle = "Choose a path below · Evolve on floor 9" if en else "아래에서 계열을 바꾸고 능력 하나를 고르세요 · 9층에서 진화 가능"
		var tabs := ["Assault", "Survival & Magic", "Positioning"] if en else ["교대 공격", "생존과 마법", "공간 전술"]
		for i in PATHS.size():
			for id in PATHS[i]:
				if g.clone_stats.needed(g,id):
					tabs[i] = ("Goal · " if en else "목표 · ") + tabs[i]
					break
			g.cute_button(tab_box(i), tabs[i], offers == PATHS[i])
		if not g.touch.enabled: g.text_center_fit(Vector2(1093, 664), "Tab", 90, 18, Preview.AMBER)
	elif cleared_floor == 9:
		subtitle = "Pick a partner to evolve or start another path" if en else "짝이 맞는 능력을 골라 진화하거나 새 조합을 시작하세요"
	g.centered(137, subtitle, 19, Color("c8bfdf"))
	var focus: = 0
	for i in offers.size():
		if g.button_hot(rect(i)): focus = i
	for i in offers.size():
		var id: int = offers[i]
		var r: = rect(i)
		var x: = r.get_center().x
		var c: Color = Preview.palette(self, id)
		var hover: bool = g.button_hot(r)
		g.cute_panel(r, Color("211e3c").lerp(c, 0.14 if hover else 0.04), c, 26, 2)
		if hover: g.draw_hover_rim(r, 26)
		pair_badge(g, id, Vector2(x, 188))
		Preview.draw(g, Vector2(x, 274), id, i == focus)
		g.text_center_at(Vector2(x, 373), name_for(g, id), 26, c)
		var desc: = lines(g, id, en)
		for j in desc.size():
			var size: int = g.CombatHUD.fit_size(g, desc[j], 318, 20)
			g.text_center_fit(Vector2(x, 410 + 28 * j + (14 if desc.size() == 1 else 0)), desc[j], 318, size, Color("f7f1ff"))
		var pair := recipe(id)
		if not pair.is_empty():
			g.cute_panel(Rect2(x - 160, 454, 320, 61), Color("18162f"), Color(c, 0.4), 12, 1)
			g.text_center_fit(Vector2(x, 478), route_hint(g, id), 302, 16, Preview.AMBER)
			g.text_center_fit(Vector2(x, 501), pair[5 if en else 4], 302, 15, Color("edeaff"))
		g.cute_panel(Rect2(x - 133, 533, 266, 49), c, Color.TRANSPARENT, 18, 0)
		var action: = ("Upgrade" if en else "강화") if ranks.has(id) else ("Learn" if en else "획득")
		if not ranks.has(id) and not evolution(id).is_empty(): action = "Evolve" if en else "진화"
		if g.clone_stats.needed(g,id): action = ("Goal · " if en else "목표 · ") + action
		g.text_center_at(Vector2(x, 564), ("%d   " % (i + 1) if not g.touch.enabled else "") + action, 19, Color("231e38"))
	if cleared_floor == 9 and pending == 1:
		var first := evolution(offers[0])
		if not first.is_empty():
			attire.preview(g, offers[0], 697, 402)
			var link := link_for(first[0])
			var idx := 3 if en else 2
			var route: String = first[idx] + " + " + recipe(companion(first[0]))[idx] + "  →  " + link[idx]
			g.cute_panel(Rect2(320, 622, 640, 80), Color("18162f"), Color(Preview.AMBER, 0.6), 16, 1)
			g.text_center_fit(Vector2(640, 654), ("Next link · " if en else "다음 연계 · ") + route, 608, 20, Preview.AMBER)
			g.text_center_fit(Vector2(640, 682), link[5 if en else 4], 608, 17, Color.WHITE)
	if pending > 1: g.centered(645, ("Picks left   %d" if en else "남은 선택   %d회") % pending, 21, Color("ffe1a4"))
