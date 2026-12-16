extends RefCounted


const PATTERNS: = [
	["고양이 돌진", "돌진 경로에 분신을 남겨 돌진을 받아내기"], ["덩굴 조이기", "양옆 덩굴가 닫힐 때 가운데를 벗어나기"], ["도토리 망치", "망치가 떨어질 자리에 분신 남기기"],
	["접힌 책장", "세로로 접히는 책장 넘기기"], ["잉크 우물", "번지는 잉크의 중심을 빠져나오기"], ["색인 사다리", "계단처럼 번지는 낙인 건너기"],
	["꽃잎 십자", "두 줄이 만나는 자리에서 교대"], ["꽃고리", "꽃고리 안팎으로 교대"], ["가시 열매", "가시 열매가 터지기 전에 교대"],
	["축전 레일", "연속 방전하는 가로 레일 건너기"], ["극성 전환", "극이 바뀌기 전에 세로 전선 벗어나기"], ["유도 코일", "코일의 안쪽과 바깥쪽을 바꾸기"],
	["뒤집힌 거울", "본체와 분신에 찍힌 낙인 피하기"], ["엇갈린 반사", "대각선으로 번지는 거울 밟기"], ["시차 절단", "늦게 닫히는 마지막 절단선 넘기기"]]
const FIELD_TIPS: = [
	"돌진 선상에 분신을 남기고 옆으로 교대", "양옆이 닫힌 뒤 중앙 덩굴에서 교대", "첫 망치 자리에 분신을 남기기",
	"첫 책장에 서서 오른쪽 연속 타격 밖으로 교대", "안쪽 잉크에 분신을 두고 바깥 고리도 피하기", "첫 낙인에서 교대 후 오른쪽 위 계단 피하기",
	"십자 중앙에서 두 줄 모두 벗어나기", "바깥 고리가 뜨면 중앙의 두 번째 타격 대비", "중앙 가시에서 교대 후 양옆 열매 피하기",
	"위쪽 레일부터 차례로 방전 · 옆 레일에 머물지 않기", "세로 전선에서 교대 후 위아래 가로선 피하기", "두 고리가 지난 뒤 중앙에 마지막 방전",
	"내 낙인에서 교대 후 분신의 옛 자리 떠나기", "첫 대각선에서 교대 후 반대 대각선 피하기", "가로선에서 교대 후 세로선과 중앙 폭발 피하기"]
const SCHOOL: = ["덩굴 끊기", "책 반납", "노을바람", "방전 과부하", "거울 복제"]
const CHARMS: = [
	["도토리 단추", "풀밭 보스 반격", "반격 골드 +3"], ["잉크 깃펜", "책숲 보스 반격", "반격 경험치 +4"], ["홍옥 잔", "꽃밭 보스 반격", "반격 체력 +4"],
	["코일 고리", "과수원 보스 반격", "반격 궁극기 대기 −2초"], ["거울 단추", "호수 보스 반격", "반격 후 분신 추가 사격"],
	["불씨 브로치", "화염으로 반격", "첫 반격 피해 +40%"], ["눈꽃 핀", "냉기로 반격", "반격 빈틈 +0.8초"], ["자석 뱃지", "번개로 반격", "근처 전리품 끌어오기"],
	["초록 향낭", "독으로 반격", "반격 시 주변에 독 전파"], ["유리 방울", "빛으로 반격", "반격 보호막 +6"], ["보랏빛 리본", "어둠으로 반격", "반격 후 교대 대기 초기화"],
	["쌍둥이 종", "보스 한 마리에 반격 2회", "반격 시 모든 주문 대기 −0.6초"], ["기사의 매듭", "보스 한 마리에 반격 3회", "반격 범위 +55"],
	["작은 나침반", "250 거리 이상 교대해 반격", "미끼 유효 시간 +0.65초"], ["모래시계", "충전 방출과 동시에 반격", "반격 시 분신 완충"]]
var bait: = 0.0
var distance: = 0.0
var element: = 0
var discharged: = false
var count: = 0
var boss_count: = 0
var best_distance: = 0.0
var stages: = {}
var pattern_cursor: = 0
var return_to: = "title"
var tab: = 0
var region: = 0
var tools_owned: = {}
var feedback: = ""
var feedback_time: = 0.0
var armed_cast: = -1
var cast_reflected: = false
const REGION_ELEMENT: = [0, 1, 3, 2, 5]
const PATTERN_ELEMENT: = [0, 1, 0, 1, 5, 4, 3, 5, 3, 2, 2, 4, 5, 4, 1]
var last_bait_time: = 0.0
var closest_timing: = 0.0
var clean_kills: = []
var close_call: = false
var loot_claimed: = false

func reset_run():
	count = 0
	best_distance = 0
	clean_kills.clear()
	closest_timing = 0
	stages.clear()
	reset_boss()

func reset_boss():
	boss_count = 0
	bait = 0
	armed_cast = -1
	pattern_cursor = 0
	feedback_time = 0
	loot_claimed = false

func arm(g, origin: Vector2, full: bool):
	if not g.boss_spawned or g.phase_guard > 0: return
	bait = 1.55 + (0.35 if tools_owned.has("mirror_thread") else 0.0)

	if g.teaching_seal():
		for mark in g.boss_counter_regions:
			if mark.get("lesson", false) and not mark.active and inside(mark, origin):
				bait = maxf(bait, mark.warning + 0.1)
	element = REGION_ELEMENT[g.stage]
	distance = origin.distance_to(g.player)
	discharged = full



func hammer_target(g, point: Vector2) -> bool:
	if not g.seal_locked or g.phase_guard > 0 or not g.double_active: return false
	for mark in g.boss_counter_regions:
		if mark.get("seal", false) and not mark.active and inside(mark, point): return true
	return false

func inside(mark: Dictionary, p: Vector2) -> bool:
	if mark.radius <= 0: return mark.rect.has_point(p)
	var d: float = p.distance_to(mark.pos)
	return d >= mark.inner and d < mark.radius

func boss(g) -> Dictionary:
	for e in g.enemies:
		if e.boss and e.hp > 0: return e
	return {}

func strike(g, e, power: float):
	g.damage_with_leech(e, power, 0.0)

func pulse(g, origin: Vector2, radius: float, power: float, el: int):
	g.add_spell_visual(origin, el, "field", radius, 0.44)
	for e in g.enemies:
		if e.hp > 0 and origin.distance_squared_to(e.p) <= radius * radius: strike(g, e, power)

func resolve(g, point: Vector2, incoming_element: int, seal_pattern: bool = false, pattern_id: int = -1) -> bool:
	if bait <= 0 or not g.double_active or g.phase_guard > 0: return false
	var enemy: = boss(g)
	if enemy.is_empty(): return false
	var broke_seal: bool = g.seal_locked and seal_pattern
	var learned: bool = broke_seal and g.teaching_seal()
	var rebound: bool = broke_seal and g.stage == 0 and g.island_region < 0 and g.crown.id < 0
	if broke_seal:
		g.seal_locked = false
		g.end_seal_grace(point if rebound else Vector2.INF)
		if not rebound and g.options84.skill_fx:
			g.spawn_motes81(enemy.p - Vector2(0, 32), Color("ffdfad"), 16, true)
		if learned:
			g.meta.seal_lesson_complete = true
	if pattern_id >= 0:
		if g.endless_mode and g.replay_id < 0:
			var key: = str(pattern_id)
			if pattern_id == armed_cast and not cast_reflected:
				cast_reflected = true
				g.meta.counter_wins[key] = int(g.meta.counter_wins.get(key, 0)) + 1
			g.meta.counter_margin[key] = minf(float(g.meta.counter_margin.get(key, bait)), bait)
			g.meta.counter_patterns[key] = int(g.meta.counter_patterns.get(key, 0)) + 1
	element = incoming_element
	last_bait_time = bait
	close_call = bait < 0.3
	closest_timing = minf(closest_timing, bait) if count > 0 else bait
	bait = 0
	count += 1
	boss_count += 1
	stages[g.stage] = true
	best_distance = maxf(distance, best_distance)
	var source: Dictionary = g.swap_spell()
	var force: float = g.spell_damage(source)
	var radius: = 155.0
	g.expose_boss(true)
	strike(g, enemy, force * 2.0)
	if not rebound:
		g.add_player_visual(point, element, "reflection", 1, 0.32, enemy.p - point)
		g.add_player_visual(enemy.p, element, "impact", 58, 0.48)
	match g.stage:
		0:
			g.warden_charge_time = 0
			enemy["attack_windup"] = 0
			enemy.erase("copy_power")
			g.boss_exposure += 0.45
		1:
			for spell in g.spells: spell.clock = 0
		2: g.heal(3)
		3: g.ult_cooldown = maxf(0, g.ult_cooldown - 3)
		4: g.add_spell_visual(point, 5, "cast", 56, 0.4)
	match element:
		0: enemy.burn = maxf(enemy.burn, 5)
		1:
			for e in g.enemies:
				if not e.boss and point.distance_to(e.p) < radius: e["freeze"] = 1.3
		2:
			var links: = 0
			for e in g.enemies:
				if e != enemy and e.hp > 0 and point.distance_to(e.p) < radius * 1.5:
					strike(g, e, force * 0.7)
					g.add_spell_visual(point, 2, "link", 1, 0.3, e.p - point)
					links += 1
					if links >= 3: break
		3:
			enemy.poison = 5
			enemy["venom"] = mini(10, int(enemy.get("venom", 0)) + 3)
			enemy["poison_power"] = maxf(enemy.get("poison_power", 0), force * 0.15)
		4: g.shield_hp += minf(5, maxf(0, 22 - g.shield_hp))
		5:
			for e in g.enemies:
				if point.distance_to(e.p) < radius: g.traits.gather(g, e, point, 65)
	feedback = g.ko(g.ELEMENTS[element]) + " 반사"
	if broke_seal: feedback = "봉인 해제 · " + g.ko(g.ELEMENTS[element]) + " 반사"
	feedback_time = 1.65
	g.spawn_motes81(point, g.COLORS[element], 12, true)
	if broke_seal: g.collection.record(g, "seal%d" % g.stage)

	g.cast(source)
	g.double_shot_clock = 0
	g.update_time_double(0)
	if g.stage == 4:
		g.double_shot_clock = 0
		g.update_time_double(0)
	if tools_owned.has("mirror_coil"): g.ult_cooldown = maxf(0, g.ult_cooldown - 1.5)
	if tools_owned.has("mirror_prism") and boss_count >= 2: pulse(g, enemy.p, 95, force * 0.65, element)
	if tools_owned.has("mirror_bell") and close_call: g.shield_hp += 9
	if learned: g.save_meta()
	return true

func cast_pattern(g, e: Dictionary, id: int):
	if g.endless_mode and g.replay_id < 0:
		var key: = str(id)
		g.meta.counter_casts[key] = int(g.meta.counter_casts.get(key, 0)) + 1
	cast_reflected = false
	var p: Vector2 = g.player
	var other: Vector2 = g.double_position if g.double_active else p + Vector2(135, 0)
	var first: int = g.biome_marks82.size()
	var damage: float = 20.0 + 2.0 * g.stage
	if id == 0:
		e["mirror_charge_id"] = 0
		e["warden_attack"] = "charge"
		e["attack_aim"] = Vector2(e.p).direction_to(p)
		e["attack_windup"] = 0.95 * g.BOSS_WINDUP_SCALE
		e["attack_duration"] = e.attack_windup
		g.sfx("threat")
		g.star_loop.imprint.opening(g)
		g.boss_clock = 3
	else:
		place_pattern_marks(g, id, p, other, damage)
		if g.seal_locked and g.crown.id < 0 and g.island_region < 0 and g.stage == 0 and id == 2:

			var points: Array = []
			for i in range(first, g.biome_marks82.size()): points.append(g.biome_marks82[i].pos)
			g.seal_view.reserve(g, e, g.seal_view.zone(points, 78))
		g.register_boss_marks(first, PATTERN_ELEMENT[id])
		for m in g.boss_counter_regions:
			m["major"] = true
			m["mirror_pattern"] = id
		e["major_casting"] = true
	g.endless_variation_active = true
	g.boss_pattern_hit = false
	e["major_clock"] = 15.0
	g.boss_clock = 3.4
	armed_cast = id

func place_pattern_marks(g, id: int, p: Vector2, other: Vector2, damage: float):
	var a: Rect2 = g.WIDE_ARENA
	match id:
		1:
			for dx in [-110, 110, 0]: lane(g, p + Vector2(dx, 0), true, 1.0 if dx else 1.85, damage)
		2:
			for i in range(3): disk(g, p + Vector2(85 * i, 0), 64, 1.0 + 0.4 * i, damage)
		3:
			for i in range(3): lane(g, p + Vector2(78 * i, 0), true, 1.1 + i * 0.38, damage)
		4:
			disk(g, p, 54, 0.95, damage)
			g.add_biome_mark82(p, 148, 1.7, 0.32, Rect2(), damage, 62)
		5:
			for i in range(4): disk(g, p + Vector2(i * 64, - i * 45), 56, 1 + i * 0.3, damage)
		6:
			lane(g, p, true, 1.15, damage)
			lane(g, p, false, 1.15, damage)
		7:
			g.add_biome_mark82(p, 146, 1.0, 0.4, Rect2(), damage, 60)
			disk(g, p, 65, 1.8, damage)
		8:
			for dx in [-100, 0, 100]: disk(g, p + Vector2(dx, 0), 50, 1.2 + absf(dx) / 230, damage)
		9:
			for dy in [-78, 0, 78]: lane(g, p + Vector2(0, dy), false, 1.5 + dy / 185, damage)
		10:
			lane(g, p, true, 1.05, damage)
			lane(g, p + Vector2(0, -75), false, 1.85, damage)
			lane(g, p + Vector2(0, 75), false, 1.85, damage)
		11:
			g.add_biome_mark82(p, 90, 1.05, 0.34, Rect2(), damage, 32)
			g.add_biome_mark82(p, 160, 1.8, 0.34, Rect2(), damage, 96)
			disk(g, p, 45, 2.3, damage)
		12:
			disk(g, p, 55, 1.0, damage)
			disk(g, other, 65, 1.85, damage)
		13:
			for i in [-1, 0, 1]:
				disk(g, p + Vector2(i * 80, i * 60), 55, 1.05, damage)
				disk(g, p + Vector2(i * 80, - i * 60), 55, 1.85, damage)
		14:
			lane(g, p, false, 1.05, damage)
			lane(g, other, true, 1.95, damage)
			disk(g, p.lerp(other, 0.5).clamp(a.position, a.end), 75, 2.65, damage)

func lane(g, p: Vector2, vertical: bool, delay: float, damage: float):
	var a: Rect2 = g.WIDE_ARENA
	var rect: = Rect2(p.x - 32, a.position.y, 64, a.size.y) if vertical else Rect2(a.position.x, p.y - 32, a.size.x, 64)
	g.add_biome_mark82(p, 0, delay, 0.34, rect, damage)

func disk(g, p: Vector2, r: float, delay: float, damage: float):
	g.add_biome_mark82(g.safe_spawn(p), r, delay, 0.32, Rect2(), damage)

func award_bounty(g, p: Vector2):
	if loot_claimed or boss_count == 0 or not g.endless_mode: return
	loot_claimed = true
	if is_equal_approx(g.damage_taken, g.boss_start_damage):
		clean_kills.append(g.stage)
		if str(g.stage) not in g.meta.mirror_medals:
			g.meta.mirror_medals.append(str(g.stage))
			g.save_meta()

	if tools_owned.has("mirror_purse"): g.gain_gold(6 * mini(5, boss_count))
	var value: = mini(3, boss_count)
	match g.stage:
		0: g.gems.append({"p": p + Vector2(-28, 0), "kind": "loot", "tier": 2, "value": 8 * value, "speed": 0.0})
		1: g.gems.append({"p": p + Vector2(0, 28), "kind": "xp", "tier": 2, "value": 6 * value, "speed": 0.0})
		2: g.shield_hp += 5 * value
		3: g.give_free_roll()
		4: g.fill_echo()

func tick(dt: float):
	bait = maxf(0, bait - dt)
	feedback_time = maxf(0, feedback_time - dt)
func placement_delay(g) -> float:
	if g.dream_lights.live(g) or g.clockfall.live(g) or g.reef_net.live(g): return g.boss_link.PLACE_DELAY
	if g.star_lane.armed(g): return g.twin.RESET
	return g.boss_link.PLACE_DELAY if g.seal_locked or g.boss_link.opportunity(g) else g.SWAP_COOLDOWN

func place(g, landing: Vector2, portal: = false) -> bool:
	var decoy: = hammer_target(g, landing)
	if not portal and landing.distance_to(g.double_position) < 3 and not (decoy and bait <= 0): return true
	g.double_position = landing
	g.duels.clone_moved(g)
	g.double_recharge = g.boss_link.PLACE_DELAY if portal else placement_delay(g)
	if not portal and g.crown == g.upper: g.upper.strokes.prepare(g)
	g.boss_link.note_placement(g, portal)
	g.tower_echo.cooldown_factor = maxf(0.01, g.double_recharge / g.SWAP_COOLDOWN)
	g.double_shot_clock = 0.22
	g.swap_path.recent_time = 0
	g.sfx("cast")
	g.double_faces_left = g.double_position.x > g.player.x
	bait = 0
	if decoy: arm(g, landing, false)
	g.add_spell_visual(g.double_position, 5, "cast", 36, 0.3)
	return true
