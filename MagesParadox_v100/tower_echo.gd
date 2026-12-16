extends RefCounted


const CRESTS: = [
	["새싹", "착지 주변 적 밀치기", "밀쳐낸 적", "97e8a8", "5855,5513,1321,2142,4255,5572,7282,8284,8455"],
	["잉크", "출발 지점에 잉크 폭발", "폭발 적중", "b59efa", "1591,9159,5915,2552,5283,8365,6536,3625"],
	["꽃잎", "교대 경로의 적마다 보호막 +1 · 최대 4", "보호막 획득", "ff8668", "5116,1618,1839,3979,7998,9896,9651,3748"],
	["해독초", "화상·중독·둔화 해제", "상태 해제", "84efbc", "1982,8232,3214,1417,1777,7795,9591,9141,4547"],
	["물결", "긴 교대 시 양끝 추가 타격", "양끝 타격", "ffd281", "1533,3355,5573,7395,1836,3658,5876,7698"],
	["연꽃", "주변 경험치 결정 끌어오기", "결정 유인", "99efc5", "5158,5825,2512,1244,4464,6492,9285,8558,5843,4351,5163,6358,1828,2888"],
	["파도", "교대 경로 양옆으로 적 밀기", "파도 적중", "68dcfe", "1845,4552,5282,8294,9464,6466,6688,8818,3656"],
	["유성", "착지 근처 정예와 보스 추가 타격", "강적 적중", "b4bcff", "5195,9559,5915,1551,5357,3575,1212,9898"],
	["진주", "착지 주변 적탄 최대 5개 제거", "적탄 정화", "ffdcab", "3141,4161,6194,9496,9669,6949,4916,1614,1431,3443,4646"],
	["왕관", "착지 주변 일반 적 묶기", "구속 성공", "edb3ff", "1327,2787,8793,9365,6551,5145,4513,2989"],
	["태엽", "교대 재사용 시간 40% 단축", "빠른 교대", "ffbb66", "2787,8794,9461,6131,3114,1427,3474,7466,6646,4644,5919"],
	["불씨", "경로의 적 점화 · 불붙은 적 추가 피해", "불길 재점화", "ff975d", "1979,7996,9683,8365,6551,5135,3523,2316,1619,3855,5578"],
	["극광", "교대 경로의 일반 적 빙결", "빙결 적중", "7eeedd", "5159,1595,2288,2882,3351,5173,3759,5977"],
	["그믐", "출발 지점으로 주변 적 유인", "그림자 유인", "caa1ff", "6151,5115,1559,5979,7997,9757,5735,3561,8274,6494"],
	["시계", "궁극기 대기 시간 2초 단축", "궁극기 가속", "ffe79c", "2181,8129,2989,8921,3272,3878,5557"]
]
var icons: Dictionary = {}
var start: = Vector2.ZERO
var finish: = Vector2.ZERO
var flash: = 0.0
var casts: Dictionary = {}
var cooldown_factor: = 1.0
var last_gain: = 0

func region(floor_num: int) -> int:
	var n: = posmod(floor_num - 1, 180)
	if n >= 90: n %= 30
	return floori(n / 30.0) * 5 + floori(n % 15 / 3.0)

func reset():
	flash = 0
	casts.clear()
	cooldown_factor = 1.0

func icon(id: int) -> Texture2D:
	if icons.has(id): return icons[id]
	var img: = Image.create_empty(11, 11, false, Image.FORMAT_RGBA8)
	for segment in CRESTS[id][4].split(","):
		var a: = Vector2(int(segment[0]), int(segment[1]))
		var b: = Vector2(int(segment[2]), int(segment[3]))
		var steps: = maxi(1, ceili(a.distance_to(b)))
		for j in range(steps + 1):
			var p: = a.lerp(b, float(j) / steps).round()
			img.set_pixelv(p, Color.WHITE)
	icons[id] = ImageTexture.create_from_image(img)
	return icons[id]

func release(g, a: Vector2, b: Vector2, power: float):
	var id: = region(g.tower_floor())
	start = a
	finish = b
	flash = 0.72
	casts[id] = casts.get(id, 0) + 1
	var gain: = 0
	match id:
		3:
			for key in ["status_slow", "status_burn", "status_poison"]:
				if g[key] > 0:
					g[key] = 0.0
					gain += 1
		5:
			for gem in g.gems:
				if gem.kind == "xp" and b.distance_to(gem.p) <= 310 and gem.speed <= 0:
					gem.speed = 320.0
					gain += 1
		8:
			for i in range(g.shots.size() - 1, -1, -1):
				var shot: Dictionary = g.shots[i]
				if shot.hostile and b.distance_to(shot.p) <= 155:
					g.shots.remove_at(i)
					gain += 1
					if gain == 5: break
		10:
			cooldown_factor = 0.6
			g.double_recharge *= cooldown_factor
			gain = 1
		14:
			if g.ult_cooldown > 0:
				g.ult_cooldown = maxf(0, g.ult_cooldown - 2)
				gain = 1
		_:
			for e in g.enemies:
				if e.hp <= 0 or (e.boss and g.seal_locked): continue
				var p: Vector2 = e.p
				var near_a: = p.distance_to(a)
				var near_b: = p.distance_to(b)
				var line: = a if a.is_equal_approx(b) else Geometry2D.get_closest_point_to_segment(p, a, b)
				var in_path: bool = p.distance_to(line) < 60 + e.r
				match id:
					0:
						if near_b > 155 or e.boss: continue
						g.traits.displace(g, e, b.direction_to(p) * 80)
					1:
						if near_a > 135: continue
						g.damage_with_leech(e, power * 0.55, 0)
					2:
						if not in_path or g.shield_hp >= 18: continue
						g.shield_hp = minf(18, g.shield_hp + 1)
					4:
						if a.distance_to(b) < 150 or minf(near_a, near_b) > 105: continue
						g.damage_with_leech(e, power * 0.42, 0)
					6:
						if not in_path or e.boss: continue
						var side: = a.direction_to(b).orthogonal()
						g.traits.displace(g, e, side * (85 if side.dot(p - line) >= 0 else -85))
					7:
						if near_b > 225 or not (e.elite or e.boss): continue
						g.damage_with_leech(e, power * 0.7, 0)
					9:
						if near_b > 162 or e.boss: continue
						e["freeze"] = maxf(e.get("freeze", 0), 0.95)
					11:
						if not in_path: continue
						if e.burn > 0: g.damage_with_leech(e, power * 0.38, 0)
						else:
							e.burn = 2.5
							continue
					12:
						if not in_path or e.boss: continue
						e["freeze"] = maxf(e.get("freeze", 0), 0.72)
					13:
						if near_a > 205 or near_a < 12 or e.boss: continue
						g.traits.gather(g, e, a, 110)
				gain += 1
				if id == 2 and gain >= 4: break
	last_gain = gain
	g.collection.record(g, "crest%d" % id, gain)

func draw_floor(g):
	var id: = region(g.tower_floor())
	var d = g.draw_target
	var col: = Color(CRESTS[id][3])
	var center: Vector2 = g.player.snapped(Vector2(440, 320))
	for x in range(-2, 3):
		for y in range(-2, 3):
			var p: = center + Vector2(x * 440, y * 320)
			if g.on_floor(p, 46):
				d.draw_texture_rect(icon(id), Rect2(p - Vector2(33, 33), Vector2(66, 66)), false, Color(col, 0.16))

func draw_flash(g):
	if flash <= 0: return
	var id: = region(g.tower_floor())
	var d = g.draw_target
	var col: = Color(CRESTS[id][3])
	var t: = 1.0 - flash / 0.72
	var origin: = start if id in [1, 13] else finish
	for i in range(18):
		var f: = i / 18.0
		var unit: = Vector2.from_angle(TAU * f)
		var p: = origin
		var edge: = start.lerp(finish, f)
		match id:
			0: p += unit * 155 * sqrt(t)
			1: p += unit * (60 + 25 * (i % 4)) * sqrt(t)
			2: p = edge.lerp(finish, t) - Vector2(0, sin(t * PI) * 62)
			3: p += Vector2(unit.x * 54, unit.y * 20 - 96 * t)
			4: p = (start if i % 2 else finish) + Vector2((f - 0.5) * 145, (f - 0.5) * (-145 if i % 2 else 145) * t)
			5: p += unit * (1 - t) * 188 + unit.orthogonal() * sin(t * PI) * 57
			6: p = edge + start.direction_to(finish).orthogonal() * (1 if i % 2 else -1) * t * 100
			7: p += unit * 85 + Vector2(92, -145) * (1 - t)
			8: p += unit.rotated(t) * 155 * t
			9: p += unit * 116 + Vector2(0, - t * (i % 3) * 32)
			10: p += unit.rotated(t * 3) * (64 if i % 2 else 88)
			11: p = edge + Vector2(0, - t * (25 + i % 5 * 16))
			12: p = edge + Vector2(0, 48 * sin(f * TAU * 2 + t * 4))
			13: p += unit.rotated(t * 2) * 200 * (1 - t)
			14: p += Vector2(unit.x * 78, unit.y * 66 * (1 - t))
		var r: = Rect2(p.round() - Vector2(3, 3), Vector2(7, 7))
		d.draw_rect(r.grow(4), Color(col, 0.18 * (1 - t)))
		d.draw_rect(r, Color(col, 1 - t))
		d.draw_rect(r.grow(-2), Color(Color.WHITE, 1 - t))
	d.draw_texture_rect(icon(id), Rect2(origin - Vector2(22, 110 + 45 * t), Vector2(44, 44)), false, Color(col, 1 - t))

func stamp(g, id: int, center: Vector2, size: int):
	var tint: = Color(CRESTS[id][3])
	g.draw_circle(center, size * 0.62, Color("131831"))
	g.draw_circle(center, size * 0.58, Color(tint, 0.18))
	g.draw_texture_rect(icon(id), Rect2(center - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, tint)

func hud(g):
	var id: = region(g.tower_floor())
	var tint: = Color(CRESTS[id][3])
	var r: = Rect2(1026, 657, 122, 47)
	var ready: bool = g.echo_charge == g.ECHO_CAPACITY
	var hover: bool = r.has_point(g.ui_cursor.position)
	g.cute_panel(r, Color("223353") if ready else Color("171a32"), tint if ready or hover or flash > 0 else Color("56577d"), 14, 2 if ready else 1)
	stamp(g, id, Vector2(1050, 680), 27)
	g.text_center_fit(Vector2(1104, 686), CRESTS[id][0] + (" ×%d" % last_gain if flash > 0 and last_gain > 0 else ""), 76, 15, tint)
	if hover:
		g.draw_hover_rim(r, 14)
		g.pixel_hud_panel(Rect2(910, 551, 331, 85), tint, false, 0.98)
		g.text_center_fit(Vector2(1076, 575), "R 완충 · " + CRESTS[id][1], 310, 15, tint)
		g.text_center_fit(Vector2(1076, 599), "교대 거리 150 이상" if id == 4 else "교대 관통 누적 4회 → 다음 R에 발동", 308, 13, g.MOON_TEXT)
		var key: = "crest%d" % id
		var progress: = "달성" if g.meta.climb_stamps.has(key) else "%d/%d" % [g.collection.counts.get(key, 0), g.collection.goals[key].target]
		g.text_center_fit(Vector2(1076, 622), "발동 %d회   ·   %s %s" % [casts.get(id, 0), CRESTS[id][2], progress], 310, 13, g.MOON_GOLD)

func results(g):
	var r: = Rect2(183, 556, 235, 113)
	g.cute_panel(r, Color("19213c"), Color("688fc1"), 18, 1)
	g.text_center_fit(Vector2(300, 582), "지역 문장  ·  %d종" % casts.size(), 212, 16, g.MOON_GOLD)
	var ids: = casts.keys()
	ids.sort_custom( func(a, b): return casts[a] > casts[b])
	if ids.is_empty():
		g.text_center_fit(Vector2(300, 613), "교대로 적을 관통해 충전", 212, 14, g.MOON_BLUE)
	else:
		var count: = mini(5, ids.size())
		for i in range(count):
			var p: = Vector2(300 + (i - (count - 1) * 0.5) * 40, 611)
			stamp(g, ids[i], p, 29)
			if p.distance_to(g.ui_cursor.position) < 19:
				g.text_center_fit(Vector2(300, 651), "%s  ·  %d회" % [CRESTS[ids[i]][0], casts[ids[i]]], 210, 14, g.MOON_BLUE)
				return
	g.text_center_fit(Vector2(300, 651), "방출 %d회   ·   최대 관통 %d명" % [g.echo_bursts, g.echo_best_line], 216, 14, g.MOON_TEXT)
