extends RefCounted

const LIMIT: = 3
const PERIOD: = 3.0
const NAMES: = ["도토리 강타", "책장 돌진", "노을 정령", "과부하", "거울 난무", "세 번 뛰기", "밀물", "별실", "진주 폭발", "전류 사슬", "태엽 가위", "불꽃 발자국", "얼음 날개", "일식", "자정", "불꽃 송곳니", "등불 축제", "초승 숲", "빙하 발자국", "꿈의 고리", "양떼 몰이", "회전 날개", "속달 소나기", "장대비", "증기 분출", "덩굴 채찍", "일광 굴절", "천둥 사다리", "분광 소용돌이", "천공 함대", "번지는 먹물", "접힌 모서리", "촛농 행렬", "십자 필획", "기포 기둥", "붉은 압인", "활자 낙하", "금지된 문장", "역순의 모래", "세계의 마침표"] + preload("res://sovereigns.gd").MOVES
const TIPS: = ["표적 주변 적을 밀쳐냄", "책이 적 무리를 관통", "정령이 세 번 공격", "교대하면 번개가 한 번 더 떨어짐", "양쪽에서 동시 타격", "세 지점을 연속 강타", "주변 적을 한곳에 모음", "본체와 분신 사이를 세 번 베기", "표적 주변에 진주 폭발", "가까운 적 5명에게 전류 전파", "교차하는 두 줄로 베기", "지나간 자리에 화상", "세 방향으로 빙결", "중앙으로 흡인 후 폭발", "적을 멈추고 궁극기 1초 단축", "화염 폭발과 화상", "등불 세 개가 연속 폭발", "적 양옆에 덩굴 폭발", "본체와 분신 주변 빙결", "흡인 후 얼음 폭발", "표적 주변 폭발", "분신과 표적 사이 관통", "표적 양쪽 연쇄 폭발", "분신과 본체 주변 공격", "표적을 십자로 절단", "표적 주변 폭발", "분신과 표적 사이 관통", "표적 양쪽 연쇄 폭발", "분신과 본체 주변 공격", "표적을 십자로 절단", "표적 주변 폭발", "분신과 표적 사이 관통", "표적 양쪽 연쇄 폭발", "분신과 본체 주변 공격", "표적을 십자로 절단", "표적 주변 폭발", "분신과 표적 사이 관통", "표적 양쪽 연쇄 폭발", "분신과 본체 주변 공격", "표적을 십자로 절단"] + [
	"가까운 적을 세 번 쫓아가 공격", "적을 관통한 뒤 반대쪽에서 한 번 더", "앞쪽으로 불길 세 줄 발사", "표적을 십자로 베고 불태움", "적을 모은 뒤 번개로 공격",
	"표적 주변 세 곳을 차례로 빙결", "표적 앞뒤로 불기둥 폭발", "표적 뒤로 번개가 양쪽으로 퍼짐", "적을 두 번 끌어당긴 뒤 폭발", "본체에서 표적까지 얼음 파도",
	"회전하는 번개가 세 번 관통", "분신에서 표적까지 불길이 번짐", "주변 적을 밀고 표적 쪽으로 모음", "양옆에서 표적을 향해 베기", "빛이 폭발하고 궁극기 대기 시간 2초 감소",
	"세 방향에서 불꽃이 표적을 관통", "표적 너머까지 빛이 세 번 폭발", "표적을 중심으로 꽃잎 세 번 폭발", "표적에서 여섯 갈래로 얼음 발사", "적을 끌어모은 뒤 양쪽에서 섬광"]
var slots: Array[int] = []
var ranks: = {}
var cursor: = 0
var clock: = 0.0
var active: = -1
var remaining: = 0
var delay: = 0.0
var power: = 0.0
var aim: = Vector2.ZERO
var source: = Vector2.ZERO
var trail: = 0.0
var joining: = false


enum {IMPACT, RAY, SPIRIT}
const FAMILY: = [
	IMPACT, RAY, SPIRIT, IMPACT, RAY, IMPACT, SPIRIT, RAY, IMPACT, RAY,
	RAY, RAY, RAY, SPIRIT, SPIRIT, IMPACT, SPIRIT, IMPACT, SPIRIT, SPIRIT,
	IMPACT, RAY, IMPACT, SPIRIT, RAY, IMPACT, RAY, IMPACT, SPIRIT, RAY,
	IMPACT, RAY, IMPACT, SPIRIT, RAY, IMPACT, RAY, IMPACT, SPIRIT, RAY,
	SPIRIT, RAY, RAY, RAY, SPIRIT, IMPACT, IMPACT, RAY, SPIRIT, SPIRIT,
	RAY, IMPACT, SPIRIT, RAY, SPIRIT, RAY, IMPACT, IMPACT, RAY, SPIRIT]
enum {FLARE, CROSS, FROST, PIERCE, TETHER, VORTEX}
const PAIR: = [[FLARE, CROSS, FROST], [CROSS, PIERCE, TETHER], [FROST, TETHER, VORTEX]]
const COLORS: = ["ffae84", "ffdc85", "87e6ff", "ccaeff", "ffbada", "91efcb"]
var previous: = -1
var link_time: = 0.0
var shown_links: = 0

func combo(a: int, b: int) -> int:
	if a < 0 or b < 0 or a == b: return -1
	return PAIR[FAMILY[a]][FAMILY[b]]

func link_cast(g, point: Vector2):
	var kind: = combo(previous, active)
	if kind < 0: return
	link_time = 1.15 if (shown_links & (1 << kind)) == 0 else 0.0
	shown_links |= 1 << kind
	var strength: float = (power + damage(g, previous)) * 0.5
	var dir: = source.direction_to(point)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	match kind:
		FLARE: burst(g, point, 115, strength * 0.28, 0)
		CROSS:
			for axis in [Vector2.RIGHT, Vector2.DOWN]:
				line(g, point - axis * 172, point + axis * 172, strength * 0.18, 2, kind)
		FROST: burst(g, point, 102, strength * 0.2, 1)
		PIERCE: line(g, source, point + dir * 255, strength * 0.45, 4, kind)
		TETHER:
			for origin in [g.player, source]: line(g, origin, point, strength * 0.2, 4, kind)
		VORTEX: burst(g, point, 158, strength * 0.22, 5)

func reset():
	slots.clear()
	ranks.clear()
	clear_room()

func clear_room():
	shown_links = 0
	previous = -1
	link_time = 0
	joining = false
	active = -1
	remaining = 0
	trail = 0
	clock = 0
	cursor = 0



func reward(id: int):
	ranks[id] = mini(3, ranks.get(id, 0) + 1)
	slots.erase(id)
	slots.push_front(id)
	if slots.size() > LIMIT: slots.pop_back()
	cursor = 0
	clock = 0

func damage(g, id: int) -> float:
	return g.spell_damage(g.echo_spell()) * (1.0 + 0.2 * (ranks[id] - 1))

func swap(g):
	if slots.is_empty() or g.seal_locked: return
	clock = maxf(0, clock - 1)
	if 3 in slots:
		var target: Dictionary = g.nearest(g.player)
		if not target.is_empty() and g.player.distance_to(target.p) <= 300:
			burst(g, target.p, 66, damage(g, 3) * 0.5, 2)


func join_wave(g):
	if not joining: return
	if g.double_active:
		joining = false
		return
	if g.seal_locked or g.room_clear or g.exit_open or g.swap_path.directing or g.touch.finger >= 0: return
	var target: Dictionary = g.nearest(g.player)
	if target.is_empty() or target.p.distance_to(g.player) > g.DOUBLE_REACH: return
	var dir: Vector2 = g.player.direction_to(target.p)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var reach: float = minf(335, g.player.distance_to(target.p) + 85)
	var point: Vector2 = g.swap_path.walk_back(g, dir * reach)
	if point.distance_to(g.player) < 55:
		point = g.double_landing()
	if not g.on_floor(point, 13): return
	joining = false
	g.double_position = point
	g.double_active = true
	g.double_faces_left = point.x > target.p.x
	g.double_shot_clock = 0.42
	g.past_mage.summon(g, false)
	g.add_player_visual(point, 4, "cast", 45, 0.42)

func tick(g, dt: float):
	link_time = maxf(0, link_time - dt)
	trail = maxf(0, trail - dt)
	join_wave(g)
	if slots.is_empty() or not g.double_active or g.room_clear: return
	if g.seal_locked:
		remaining = 0
		previous = -1
		active = -1
		link_time = 0
		trail = 0
		return
	clock = maxf(0, clock - dt)
	if remaining > 0:
		delay -= dt
		if delay <= 0: pulse(g)
		return
	if clock > 0: return
	var target: Dictionary = g.nearest(g.double_position)
	if target.is_empty() or g.double_position.distance_to(target.p) > g.DOUBLE_REACH:
		clock = 0.15
		return
	previous = active if active in slots else -1
	active = slots[cursor]
	cursor = (cursor + 1) % slots.size()
	clock = PERIOD
	power = damage(g, active)
	source = g.double_position
	aim = target.p
	remaining = 3 if active in [2, 5, 7, 16, 40, 45, 48, 50, 51, 55, 56, 57] else (2 if active in [13, 19, 41, 44, 59] else 1)
	trail = 1.2 if remaining > 1 else 0.56
	g.echo_pose = 0.3
	g.sfx("cast")
	var point: = aim
	pulse(g)
	link_cast(g, point)

func hit(g, e: Dictionary, amount: float):
	g.damage_with_leech(e, amount, 0)
	e.flash = 0.15

func burst(g, p: Vector2, r: float, amount: float, el: int):
	g.add_player_visual(p, el, "field", r, 0.46, Vector2.RIGHT, 5, true)
	for e in g.enemies:
		if e.hp <= 0 or e.p.distance_to(p) > r + e.r: continue
		hit(g, e, amount)
		if e.boss: continue
		match el:
			0: e.burn = maxf(e.burn, 1.8)
			1: e.freeze = maxf(e.get("freeze", 0), 0.75)
			5: g.traits.gather(g, e, p, 68)

func line(g, a: Vector2, b: Vector2, amount: float, el: int, link: = -1):
	g.add_player_visual(a, el, "inherit_line", 1, 0.42, b - a, active, true)
	if link >= 0: g.spell_visuals.back().link_kind = link
	for e in g.enemies:
		if not g.swap_path.crosses(e, a, b, g.seal_locked, 6.0 * g.training.rank("width")): continue
		hit(g, e, amount)
		if el == 1 and not e.boss: e.freeze = maxf(e.get("freeze", 0), 0.85)
		if el == 0: e.burn = maxf(e.burn, 2)

func pulse(g):
	remaining -= 1
	delay = 0.43
	var dir: = source.direction_to(aim)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	if active >= 40:
		royal(g, active - 40, dir)
		return
	match active:
		0:
			burst(g, aim, 110, power, 4)
			for e in g.enemies:
				if not e.boss and e.hp > 0 and e.p.distance_to(aim) <= 110 + e.r:
					g.traits.displace(g, e, dir * 64)
		1: line(g, source, aim + dir * 145, power * 1.3, 4)
		2:
			var target: Dictionary = g.nearest(g.double_position)
			if target.is_empty() or g.double_position.distance_to(target.p) > g.DOUBLE_REACH: return
			aim = target.p
			g.add_player_visual(g.double_position, 3, "link", 1, 0.25, aim - g.double_position)
			burst(g, aim, 48, power * 0.5, 3)
		3:
			g.add_player_visual(aim - Vector2(0, 200), 2, "link", 1, 0.35, Vector2(0, 200))
			burst(g, aim, 105, power, 2)
		4:
			for p in [g.player, source]: line(g, p, aim, power * 0.65, 5)
		5: burst(g, aim + dir * (1 - remaining) * 76, 84, power * 0.52, 3)
		6: burst(g, aim, 175, power * 0.85, 5)
		7: line(g, g.double_position, g.player, power * 0.55, 4)
		8:
			burst(g, aim, 145, power, 4)
			for i in range(8): g.add_player_visual(aim + Vector2.from_angle(i * TAU / 8) * 110, 4, "impact", 28, 0.38)
		9:
			var last: = source
			var visited: Array[int] = []
			for i in range(5):
				var best: = -1
				var dist: float = g.DOUBLE_REACH if i == 0 else 175
				for j in range(g.enemies.size()):
					var e: Dictionary = g.enemies[j]
					if e.hp <= 0 or j in visited: continue
					var gap: = last.distance_to(e.p)
					if gap <= dist:
						best = j
						dist = gap
				if best < 0: break
				visited.append(best)
				var foe: Dictionary = g.enemies[best]
				g.add_player_visual(last, 2, "link", 1, 0.38, foe.p - last)
				hit(g, foe, power * 0.8)
				last = foe.p
		10:
			for angle in [-0.78, 0.78]:
				var edge: = dir.rotated(angle) * 155
				line(g, aim - edge, aim + edge, power * 0.68, 4)
		11:
			line(g, source, aim + dir * 80, power, 0)
			for i in range(4): g.add_player_visual(source.lerp(aim, i / 3.0), 0, "impact", 36, 0.45)
		12:
			for angle in [-0.42, 0.0, 0.42]: line(g, source, source + dir.rotated(angle) * g.DOUBLE_REACH, power * 0.52, 1)
		13:
			if remaining: burst(g, aim, 165, power * 0.35, 5)
			else: burst(g, aim, 112, power, 4)
		14:
			burst(g, aim, 165, power * 0.9, 1)
			g.ult_cooldown = maxf(0, g.ult_cooldown - 1)

		15: burst(g, aim, 120, power * 1.25, 0)
		16: burst(g, aim + dir.rotated(remaining * TAU / 3) * 45, 91, power * 0.53, 4)
		17:
			for side in [-1, 1]: burst(g, aim + dir.orthogonal() * 66 * side, 108, power * 0.72, 3)
		18:
			for p in [g.player, g.double_position]: burst(g, p, 160, power * 0.85, 1)
		19: burst(g, aim, 146, power * 0.7, 5 if remaining else 1)
		_:
			var k: = active - 20
			var el: int = g.upper.BOOK.DATA[k][11]
			var axis: = Vector2.from_angle(k * 0.86)
			match k % 5:
				0: burst(g, aim, 140, power * 1.2, el)
				1: line(g, g.double_position, aim, power * 1.4, el)
				2:
					for side in [-1, 1]: burst(g, aim + axis * side * 54, 84, power * 0.73, el)
				3:
					for pt in [g.player, g.double_position]: burst(g, pt, 121, power * 0.82, el)
				4:
					for ray in [axis, axis.orthogonal()]: line(g, aim - ray * 175, aim + ray * 175, power * 0.78, el)

func stamp(g, id: int, p: Vector2, size: int, alpha: float):
	if id >= 20: g.draw_target.draw_texture_rect(portrait(g, id), Rect2(p - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(1, 1, 1, alpha))
	elif id >= 15: g.dream_boss.stamp(g, id - 15, p, size, alpha)
	else: g.battle_art.patterns.stamp(g, id, p, size, alpha)

func tint_for(g, id: int) -> Color:
	if id >= 40: return Color(g.sovereign.PALETTE[id - 40][1])
	if id >= 20: return Color(g.upper.BOOK.DATA[id - 20][10])
	return Color(g.crown.INK[id - 15]) if id >= 15 else Color(g.tower_echo.CRESTS[id][3])

func draw_line_fx(g, v: Dictionary, t: float, fade: float):
	var id: int = v.power
	var c: = tint_for(g, id)
	var d = g.draw_target
	var start: Vector2 = v.p - Vector2(0, 12)
	var end: Vector2 = start + v.direction
	var side: = start.direction_to(end).orthogonal()
	if start.is_equal_approx(end): return
	if v.has("link_kind"):
		c = Color(COLORS[v.link_kind])
		var last: = start
		for i in range(1, 17):
			var u: = i / 16.0
			var pt: = start.lerp(end, u)
			match v.link_kind:
				CROSS: pt += side * [0, 7, -3, 5, -8, 4, -5, 3][i % 8] * (1 - t)
				TETHER: pt += side * sin(u * TAU * 2 + t * TAU) * sin(u * PI) * 11
			d.draw_line(last, pt, Color(c, 0.28 * fade), 11)
			d.draw_line(last, pt, Color(c, fade), 5)
			d.draw_line(last, pt, Color(Color.WHITE, fade), 2)
			last = pt
		for sign_x in [-1, 1]:
			var spark: = start.lerp(end, 0.5 + sign_x * t * 0.5) if v.link_kind == CROSS else start.lerp(end, t)
			d.draw_rect(Rect2(spark - Vector2(2, 8), Vector2(4, 16)), Color(c, fade))
			d.draw_rect(Rect2(spark - Vector2(7, 2), Vector2(14, 4)), Color(Color.WHITE, fade))
			if v.link_kind != CROSS: break
		return
	d.draw_line(start, end, Color(c, 0.25 * fade), 12)
	d.draw_line(start, end, Color(c.lightened(0.6), fade), 3)
	if id == 7:
		for sign_y in [-1, 1]:
			var last: = start
			for j in range(1, 25):
				var u: = j / 24.0
				var next: Vector2 = start.lerp(end, u) + side * sin(TAU * 2 * u) * sign_y * (6 + 6 * t)
				d.draw_line(last, next, Color(c, fade), 2)
				last = next
	elif id == 12:
		for i in range(4):
			var ice: = start.lerp(end, (i + 0.2 + 0.8 * t) / 4)
			g.battle_art.patterns.stamp(g, id, ice, 24, fade)
	elif id == 10:
		for sign_x in [-1, 1]:
			g.battle_art.patterns.stamp(g, id, start.lerp(end, 0.5 + sign_x * (0.5 - t)), 32, fade)
	elif id == 4:
		g.draw_spell_spirit(start.lerp(end, t), 5, 36, 1, fade)
	elif id == 1:
		for j in range(3):
			g.battle_art.patterns.stamp(g, id, start.lerp(end, maxf(0, t - j * 0.14)), 34 - j * 6, fade)

func draw(g):
	if trail <= 0 or not g.double_active or g.seal_locked: return
	var p: Vector2 = g.double_position - Vector2(0, 58)
	if active == 0:
		var alpha: = minf(1, trail * 5)
		var gate: = aim - Vector2(0, 40 + 90 * pow(trail / 0.56, 5))
		var d = g.draw_target
		var bright: = Color("b4efff", alpha)
		var shadow: = Color("293356", alpha)
		for i in range(-2, 3):
			var bar: = gate + Vector2(i * 18, -24)
			d.draw_rect(Rect2(bar - Vector2(5, 0), Vector2(10, 48)), shadow)
			d.draw_rect(Rect2(bar - Vector2(3, 0), Vector2(5, 48)), bright)
			d.draw_colored_polygon(PackedVector2Array([bar + Vector2(-5, 48), bar + Vector2(5, 48), bar + Vector2(0, 56)]), bright)
		for y in [-22, 12]:
			d.draw_rect(Rect2(gate + Vector2(-46, y), Vector2(92, 9)), shadow)
			d.draw_rect(Rect2(gate + Vector2(-46, y), Vector2(92, 3)), bright)
		g.battle_art.patterns.stamp(g, 0, gate, 38, alpha)
		return
	if active == 1: return
	if active == 2: g.draw_spell_spirit(p + Vector2(30, 0), 3, 42, 0, 1)
	if active == 7:
		for i in range(5):
			var spark: Vector2 = g.player.lerp(g.double_position, fposmod(i * 0.2 + trail, 1))
			g.battle_art.patterns.stamp(g, 7, spark, 21, 0.95)
	stamp(g, active, p, 36, minf(1, trail * 6))

func hud(g):
	if slots.is_empty() or g.room_clear or g.state != "play": return
	if Rect2(870, 639, 280, 55).has_point(g.ui_cursor.position): return
	var kind: = combo(previous, active) if link_time > 0 and not g.seal_locked else -1
	for i in range(slots.size()):
		var id: = slots[i]
		var box: = Rect2(1022 + i * 43, 604, 39, 40)
		var c: = tint_for(g, id)
		g.pixel_hud_panel(box, c, i == cursor, 0.96)
		if i == 0 and g.exit_open and g.feedback.trophy > 0 and g.options84.skill_fx:
			var t: = clampf((g.feedback.TROPHY_TIME - g.feedback.trophy) / 0.75, 0, 1)
			if t < 1: g.draw_target.draw_rect(box.grow(6 * t), Color("fff2a8", 1 - t), false, 3)
		if kind >= 0 and (id == previous or id == active):
			g.draw_target.draw_rect(box, Color(COLORS[kind], minf(1, link_time * 2)), false, 2)
		stamp(g, id, box.get_center() - Vector2(0, 2), 26, 1)
		for j in range(ranks[id]):
			g.draw_target.draw_rect(Rect2(box.position + Vector2(4 + j * 6, 3), Vector2(4, 3)), Color("ffda86"))
		if i == cursor: g.draw_hud_resource(Rect2(box.position + Vector2(5, 34), Vector2(29, 3)), 1 - clock / PERIOD, c)
		if box.has_point(g.ui_cursor.position):
			g.pixel_hud_panel(Rect2(885, 532, 336, 65), c, true, 0.98)
			g.text_center_fit(Vector2(1053, 556), "분신 · %s Lv.%d" % [NAMES[id], ranks[id]], 315, 16, c)
			g.text_center_fit(Vector2(1053, 581), TIPS[id], 315, 14, g.MOON_TEXT)

func royal(g, k: int, dir: Vector2):
	var side: = dir.orthogonal()
	var step: = 2 - remaining
	match k:
		0:
			var target: Dictionary = g.nearest(g.double_position)
			if not target.is_empty() and target.p.distance_to(g.double_position) <= g.DOUBLE_REACH:
				aim = target.p
				line(g, source, aim, power * 0.5, 3)
				source = aim - dir * 35
		1:
			var end: = aim + dir * 135
			if remaining: line(g, source, end, power * 0.7, 4)
			else: line(g, end, source, power * 0.7, 4)
		2:
			for angle in [-0.33, 0, 0.33]: line(g, source, source + dir.rotated(angle) * g.DOUBLE_REACH, power * 0.56, 0)
		3:
			for axis in [Vector2.RIGHT, Vector2.DOWN]: line(g, aim - axis * 185, aim + axis * 185, power * 0.73, 0)
		4: burst(g, aim, 175 if remaining else 104, power * (0.35 if remaining else 1.1), 5 if remaining else 2)
		5: burst(g, aim + side * [0, -84, 84][step], 96, power * 0.47, 1)
		6:
			for sign_x in [-1, 1]: burst(g, aim + dir * sign_x * 88, 116, power * 0.65, 0)
		7:
			line(g, source, aim, power * 0.7, 2)
			for angle in [-0.65, 0.65]: line(g, aim, aim + dir.rotated(angle) * 210, power * 0.45, 2)
		8: burst(g, aim, 118 + remaining * 50, power * (0.25 if remaining else 1), 5 if remaining else 4)
		9:
			line(g, g.player, aim, power * 0.62, 1)
			burst(g, aim, 135, power * 0.72, 1)
		10:
			var ray: = dir.rotated(step * PI / 3) * 170
			line(g, aim - ray, aim + ray, power * 0.5, 2)
		11: burst(g, source.lerp(aim, step * 0.5), 100 + step * 24, power * 0.59, 0)
		12:
			for p in [aim, g.player]: burst(g, p, 169, power * 0.79, 5)
		13:
			for sign_x in [-1, 1]: line(g, source + side * 140 * sign_x, aim + (aim - source - side * 140 * sign_x).normalized() * 80, power * 0.75, 3)
		14:
			burst(g, aim, 148, power * 0.85, 4)
			g.ult_cooldown = maxf(0, g.ult_cooldown - 2)
		15:
			var ray: = dir.rotated(step * TAU / 3)
			line(g, aim - ray * 215, aim + ray * 55, power * 0.48, 0)
		16: burst(g, aim + dir * step * 75, 110, power * 0.64, 4)
		17: burst(g, aim + dir.rotated(step * TAU / 3) * 68, 105, power * 0.52, 3)
		18:
			for i in 6: line(g, aim, aim + dir.rotated(i * TAU / 6) * 180, power * 0.25, 1)
		19:
			if remaining: burst(g, aim, 192, power * 0.32, 5)
			else:
				for sign_x in [-1, 1]: burst(g, aim + side * sign_x * 60, 118, power * 0.57, 4)

func portrait(g, id: int) -> Texture2D:
	if id >= 40: return g.sovereign.portrait(0, id - 40)
	if id >= 20: return g.upper.art.sprite(id - 20)
	if id >= 15: return g.dream_boss.texture(id - 15)
	if id >= 5: return g.archipelago.texture(id - 5)
	return g.moon_guardians.texture(id, 2)
