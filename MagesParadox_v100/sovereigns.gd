extends "res://crown_boss.gd"

var reef: = preload("res://reef_sprites.gd").new()
var clocks: = preload("res://clock_sprites.gd").new()
var trial: = preload("res://seal_trials.gd").new()
var strike_clock: = 0.0

const FIRST_CORES: = [3, 4, 5, 6, 7, 8]
const TITLES: = [
	"밀밭쥐 대장", "이끼 서판지기", "온천 아기악어", "달실 재봉사", "수문장 모루",
	"진주 해달", "산호 기사", "파도 문어", "심해 아귀", "해일의 고래 여왕",
	"황동 사막여우", "용광로 두더지", "황혼 수리왕", "초침 사마귀", "시간의 공작",
	"단풍 너구리", "여우불 무녀", "꽃잎 기린", "수정 설인", "거울달의 토끼신"]
const LOCKS: = [
	"치즈 덫", "양쪽으로 서판 찢기", "물방울에 한 명씩", "실로 금바늘 받기", "교대로 사슬 끊기",
	"진주 조개 찾기", "산호 울타리", "전류의 고리", "빛의 미끼", "파도 방향으로 나란히",
	"엇박자", "교대로 불씨 쏘기", "자정의 추", "톱니 절단", "모래시계 몰아잡기",
	"낙엽 속 그림자", "여우불 두 개 모으기", "꽃잎의 길", "빙정 균열", "달 받아치기"]
const MOVES: = [
	"꼬리 추격", "책장 뒤집기", "온천 숨결", "십자 시침질", "수문 낙하",
	"진주 소나기", "산호 쇄도", "전류 확산", "깊은 소용돌이", "만조",
	"나선 태엽", "풀무질", "황혼의 눈", "가위날", "자정의 종",
	"단풍 회오리", "불꽃 행렬", "꽃잎 비", "얼음 파편", "쌍월식"]
const PALETTE: = [
	["b27b83", "ffcb65"], ["8175d1", "90ffef"], ["ef6552", "ffdf75"], ["72c5c8", "ffc6e9"], ["6559a8", "ffc34d"],
	["b88562", "9ff5ed"], ["e27884", "ffe5a2"], ["a677ef", "69ffee"], ["4179ba", "f9ff88"], ["4389d7", "9afff6"],
	["ecbb73", "cbfff1"], ["985767", "ff9c54"], ["7160aa", "ffe171"], ["38aa99", "d3ff6d"], ["3f79ae", "ffce60"],
	["e07852", "ffda84"], ["e65f89", "7ef6ff"], ["da85bc", "fff5a0"], ["77c0ee", "d9fcff"], ["9865df", "ffe193"]]

const ART: = [
	"..aaaa....w .ahhhha.y.y ahpppph.owy ahprrphayyy ahprppaayzg aapaaaahhhh .aaaahhhhha ..aaahhaaaa ..aakwkaaaw ..aakkkawww .bappawwwrk .bawwwwwkkw ..bwwwwwwww .rrbayyyyzy .rrawawwwww rrrbpawwwww .oobaaawwww ..oobbbbbaa ..pppaaoooo",
	"....ggggwgg ...glvvvvvl ..glvaazaaa ..gvazttbta ..gvazbtmwb ..gvpaztbta ..ggvvaazaa ....vvvvvvl .y..gkkkkkk .gl.gkkwwkk bgv.gkkmmkk tgp.gkkmmkk .gp.gkkkkkk .b..ggvvvvl ..ygvvazzza .glvvaazbza .gpbaavztza ..tpbbaztza ....ttggggg ......ttt",
	"..........g .....g...ga ....gg..ggy ...ghggargw ..rahhaaaaa ..ahhhahaag .bahwwwaaaa .bawkkwwhhh .bawkkwhaaa .rpaawhaaka .bpphahaaah .brwwwwwwww ..rrwzzrzzr ..brgwwwwww .raaabrgggg .wwrbaawwww ..brbaawggg .bbaaaowwww .aahhaobbbb .wwwhaao...",
	".....l..... .....lv..ll ....llvlvgw ...llvllggg ..llvvvhlll ..lvvhhbbba ..vhhbaaaaa ..vhbawwaaa .lvhaawwaaa .avhappaaaa ..atthhhaaa ...ttpprggg ..mlvrrpgwg .mwlvvormmm .tllvvblwmt ..tlvvmwwtm ..tvblmlmml ..tlvhblvlm .ltlllvvblv ..ttltlt.tl ....t.....t",
	"..........w ...g.....wg ..wg....wgg ..ggg..wggy ..gagggggym ...agwaaggy ...zzzzzzzg ..lvvvaaaaa ..vaakkkkkk ..abkkkwwkk ..abkkkyykk ..bakppkkkk .wwwwvkkkkk wlwlwwwwggg lllwlllgwgg ..gabblgwkk ..vhhabgagk ..vvaabzgak .vaagaybbgg .aggzzgggga ..bbbbb...b",
	"..ooo ..oaaooo ...oaaaaa ..oaaawwa .oaaawkkw .oappwwww .oawwwwkk ..obwwwww ..oaaayyy .oaawyyww ..obayyyy ...obbbba ...ooo..o",
	".y...y ..yy.y ..yyyy..y ...oyyyyy .oooaaaaa oaaayyyyb oayabbkkw obyabkkky .oooaaaab oyyaoyyyy oaaaoabyy obbboaaay ..oobbbbb .oaaaoooo",
	".....y ....yyoo ...oaaaa ..oawyaaa .oawaaaaa oaawaaaww oaaaawkkw oayppawww .oyyyyyyy ..obaaaba ..oa.aa.o .oa..ob.a .ob..oa.b ..o...o",
	".......yy ......yww ......yyy .......ob ..oooaabb .oaaaayaa oaaaywwaa obaaawkkw .obbbbaaa .owkwkwkw .okkkkkkk ..owkwkwk ...obbbbb",
	"........y ...y...yyy ...yy.yyyy ...oyyyyyy ....oooooo ..ooawwwaa .oaawaaaaa oaaaaaaaaa oaaaywwaaa oaaaakkwaa obappaaaaa .obaaawwww yaobwwwwyy ayybwwyyyy baayyyyyww .oobwwwwww ...obbbbbb .....ooooo",
	"o oy owy owwyo owyyaoooo .oaaaaaay .oaawwwaa .oawkkaaw .oappawww ..oaawwwk ...oyyyyy .oaobawyw .obobayyy ..ooobbbb ...oaaaoo",
	"...yyy ...oyao ..oaaaaoo .oaaaaaaa oyyaayyyy oyyoywwww .oobyykky ...obbbba ..obbbwwp .oaaawwwp owwoaaaya owwoabbby .oobbbbbb",
	"oo..y oao.yy oaaoyyooo obaayyyya .oaywwwwy .oywwkkwy .oywwkkwy .oaywwwwy ..oaabbby .oaabwwww .obabwywy ..obbawww ...oyyooo",
	".y......o .oy....oa ..oy..oaa ...oyaaaa y...oayya yy..oawww oyy..oakk .oyyoaaab ..oyyoaay ...oyoaby ..oyoaaab .oy.oaoba ..o.o..ob",
	"..y.....yy .ywy...yww yykyy..yyy .yyy..oyay oaaaoyyaay oayaoaayyy obyboabooo .oaoaoyaaa yayooaywwa yyboaaykkw byaoaaawwy .obaobbbby yyaooyyyyy .oyaoyawwy ..oooayway ...oaaywyy ..obbbbybb ....oyyooo",
	"...y .y.yy...y .yyyyy.y .oaaayyy .oaaaaaaa .oabbbaaa .obwwkkba .oabbbbww .oaaawwwk .ooobyyyy oaaobbaaa obaobwwww .ooobbooo",
	".o .oy....y .owa..yy .owayayyy ..oaaaayy ..oawwwww .oawkkwww .owppwwwk ..owwwwww yooayyyyy ayoawwaay .oyawwaay .oabbbbbb ..oyyoooo",
	"..y...y .yyy.oyy ..y..oy ..oaaayyy yyoaaaaay .oywaawww ..oaawkkw ..oappwww ...oawwwk ....oyyyy ...oaawww ..oyyaawy .oaaabbbb .oobboooo",
	"...y..y ..yy..yy ..ywy.yw ..oyyyyyy .oawwwwww .owwwaaaw owwaakkwa owwappaaa .oawwwwww owwwwyyww owawwwyww obboaayyy .ooobbbaa ..owwwooo",
	"..oo ..owo....y .owyao..yy .owyao.ywy .oayaaoyyy ..oawwwwww ...owwwyww y.owwwyyyw yoawwwwwww yowwakkaww .owwppywww .yaawwwwwk yyaayyyyyy yayybaawwy .oyoaaawyy ..oaawwwyw .oayyyyyyy .oabbbbbbb ...oo..ooo"]


const CAST_ROWS: = {
	2: {7: ".bawkkkwhhh", 8: ".bawwwwhhaa", 11: ".brwzrwzzrz", 12: ".rrzzzzzzzz", 13: ".rrzrrrrrrr", 14: ".rarwwwwwww", 15: ".wwrrgggggg", 16: "..brbawwwww"},
	3: {7: "..vhbaawaaa", 8: ".lvhaawwwaa", 11: "..mwtpprggg", 12: ".mwlvrrpgwg", 13: ".tllvvormmm", 14: "..lvvablwmt"},
	4: {9: "..abkkwwkkk", 10: "..abkkkyykk", 11: "..bakppkkkk", 12: ".wggwvkkkkk", 13: "wgygwwwwggg", 14: "llaglllgwgg", 15: ".vvaablgwkk", 16: "..vaabbgagk"}}

var key: = -1
var region: = -1
var final: = false
var reward: = 0
var anchor: = Vector2.ZERO
var pulse: = 0.0
var swap_seen: = false
var escape_site: = Vector2.ZERO
var gate_at_swap: = Vector2.ZERO
var volley_no: = 0
var leap_start: = Vector2.ZERO
var keep: = preload("res://keep_seals.gd").new()
var tide: = preload("res://whale_tide.gd").new()

const LEAP_TIME: = 0.76
const ESCAPE_TIME: = 1.45
const ESCAPE_RADIUS: = 96.0

func configure(floor_number: int):
	region = (floor_number - 1) / 30
	id = ((floor_number - 1) / 3) % 5
	key = region * 5 + id
	final = id == 4
	hard = final
	reward = 0
	volley_no = 0
	echo_delay = -1

func title() -> String: return TITLES[key]
func element() -> int: return [3, 4, 0, 5, 2, 1, 0, 2, 5, 1, 2, 0, 5, 3, 4, 0, 4, 3, 1, 5][key]
func tint() -> Color: return Color(PALETTE[key][1])

func portrait(phase: int, index: int = key, cast: = false) -> Texture2D:
	if index in [5, 6, 7, 8]: return reef.texture(index, reef.WINDUP if cast else reef.IDLE)
	if index in [10, 11, 12, 13]: return clocks.texture(index, clocks.WINDUP if cast else clocks.IDLE)
	var code: = index * 3 + phase + (3 * TITLES.size() if cast else 0)
	if textures.has(code): return textures[code]
	var img: = Image.create_empty(23, 23, false, Image.FORMAT_RGBA8)
	var body: = Color(PALETTE[index][0])
	var jewel: = Color(PALETTE[index][1])
	if phase == 1: body = body.lightened(0.18)
	if phase == 2:
		body = body.darkened(0.25)
		jewel = Color("ff839b")
	var palette: = {"a": body, "b": body.darkened(0.4), "o": Color("251934"), "y": jewel,
		"w": Color("fff2d7"), "k": Color("291930"), "p": Color("ff96a0")}
	if index <= 1:
		palette.merge({"h": body.lightened(0.34), "r": Color("a73d5e"), "l": Color("ddd9ff"),
			"v": Color("9994ee"), "z": Color("966332"), "g": Color("ffd276"),
			"t": Color("38578a"), "m": jewel})
	elif index == 2:
		palette.merge({"h": Color("ffad58"), "g": Color("ffcd5f"), "r": Color("b83c48"), "z": Color("552139")})
	elif index == 3:
		palette.merge({"v": Color("927de4"), "l": Color("e5e1ff"), "h": Color("67dedd"),
			"g": Color("ffca79"), "t": Color("348192"), "m": Color("a5fff1"), "r": Color("e95786")})
		palette.a = Color("302955")
		palette.b = Color("514387")
		palette.o = Color("902d6d")
	elif index == 4:
		palette.merge({"h": Color("e4b8ff"), "l": Color("d5c4f5"), "v": Color("b088ea"),
			"g": Color("ffd06c"), "z": Color("a2553e"), "m": Color("ec5276")})
		palette.a = Color("9d4875") if phase == 2 else Color("7453bd")
		palette.b = Color("512855") if phase == 2 else Color("453375")
		palette.k = Color("211833")
	var rows: PackedStringArray = ART[index].split(" ")
	if cast and CAST_ROWS.has(index):
		for line in CAST_ROWS[index]: rows[line] = CAST_ROWS[index][line]
	var half: = 0
	for row in rows: half = maxi(half, row.length())
	for outline in [true, false]:
		for y in range(rows.size()):
			var row: String = rows[y]
			for x in range(row.length()):
				if row[x] == ".": continue
				for side in [-1, 1]:
					var px: int = 11 + side * (half - 1 - x)
					var py: int = y + 21 - rows.size()
					if outline: img.fill_rect(Rect2i(px - 1, py - 1, 3, 3), Color("221931"))
					else: img.set_pixel(px, py, palette[row[x]])
	textures[code] = ImageTexture.create_from_image(img)
	return textures[code]

func stamp(g, _i: int, p: Vector2, size: float, alpha: float):
	g.draw_target.draw_texture_rect(portrait(0), Rect2(p - Vector2.ONE * size / 2, Vector2.ONE * size), false, Color(1, 1, 1, alpha))

func draw_boss(g, e):
	var d = g.draw_target
	var age: float = g.elapsed - g.boss_start_time
	var phase: int = g.boss_phase if final else 0
	var entry: = smoothstep(0, 0.85, age) if final else 1.0
	var unit: float = (9.0 if final else 8.0) * (1.0 + 0.05 * phase)
	var bob: = absf(sin(g.anim_time * (3 + id * 0.4))) * 7
	var foot: Vector2 = e.p - Vector2(0, bob + 65 * (1 - entry) + (10 if e.get("major_casting", false) else 0))
	foot += attack_offset(g, e, attack_pose(g, e))
	var mid: = foot - Vector2(0, unit * 9)
	if final and key != 4:
		for i in range(8 + phase * 4):
			var radial: = Vector2.from_angle(TAU * i / (8 + phase * 4) + g.anim_time * 0.6)
			var pos: = mid + radial * (105 + phase * 10 + (1 - entry) * 130)
			d.draw_rect(Rect2(pos.round() - Vector2(4, 4), Vector2(8, 8)), tint())
			if phase > 0: d.draw_line(pos, pos + radial * 13, tint(), 3)
	d.draw_texture_rect(g.SOFT81, Rect2(e.p - Vector2(72, 14), Vector2(144, 28)), false, Color(0, 0, 0, 0.65))
	var body: = Rect2((foot - Vector2(11.5, 22) * unit).round(), Vector2.ONE * 23 * unit)
	var cast: = false
	if g.seal_locked:
		match key:
			0, 1: body = keep.pose(g, self, body)
			4:
				cast = swap_seen or g.anim_time - keep.broken_at < 0.28
				var crush: = smoothstep(ESCAPE_TIME - 0.55, ESCAPE_TIME, pulse) if swap_seen else 0.0
				var recoil: float = 1 - smoothstep(0, 0.27, g.anim_time - keep.broken_at)
				body = pose(body, 16 * (recoil - crush), 18 * (crush - recoil))
			2:
				var lava = trial.lava
				cast = lava.age >= lava.WARNING and not lava.linked(g)
				var breath: float = sin(PI * minf(1, lava.age / lava.WARNING))
				body = pose(body, breath * 15, - breath * 9 if not cast else 7)
			3:
				var n = trial.needle
				cast = n.age >= n.LEAD and not n.caught.is_finite()
				var tug: float = smoothstep(n.LEAD - 0.34, n.LEAD, n.age) - smoothstep(n.LEAD, n.LEAD + 0.24, n.age)
				body = pose(body, 16 * tug, -17 * tug)
				body.position.y -= 11 * sin(PI * smoothstep(n.LEAD, n.LEAD + 0.5, n.age))
	var sheet = reef if key in [5, 6, 7, 8] else clocks if key in [10, 11, 12, 13] else null
	var tex: Texture2D = sheet.texture(key, sheet.pose(g)) if sheet else portrait(phase, key, cast)
	if sheet: body = Rect2((foot - Vector2(100, 164)).round(), Vector2(200, 176))
	g.boss_release.paint(g, tex, body, e.p, Color("ffb9b9") if e.get("flash", 0) > 0 else Color.WHITE, 12)

func pose(body: Rect2, x: float, y: float) -> Rect2:
	return Rect2(body.position - Vector2(x * 0.5, y), body.size + Vector2(x, y))

func arrive(g, e):
	e.major_clock = 1.6 if final else 0.9
	if not final: return
	g.region_music.select(25 + region)
	g.phase_guard = 1.25
	g.boss_hit_grace = 1.25
	g.sfx("boss")
	g.burst(e.p, 155, tint())

func award(g):
	if not final or g.replay_id >= 0: return
	var token: = str(region)
	if g.meta.royal_claims.has(token): return
	reward = FIRST_CORES[region]
	g.meta.royal_claims[token] = true
	g.meta.cores += reward
	g.save_meta()

func volley(g, e):
	volley_no += 1
	var dir: Vector2 = e.p.direction_to(g.player)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var n: = 4 + region + int(g.boss_phase)
	var speed: float = 165 + region * 13 + g.boss_phase * 14
	var flip: = 1 if volley_no % 2 else -1
	for i in range(n):
		var off: = i - (n - 1) * 0.5
		var ray: = dir.rotated(TAU * i / n + flip * 0.23)
		var from: Vector2 = e.p
		var v: Vector2 = dir * speed

		match key:
			0: v = dir.rotated(off * 0.17) * (speed + 15 * i)
			1:
				from += dir.orthogonal() * off * 46
				v = dir * (speed + 20 * (i % 2))
			2:
				v = ray * speed
				g.archipelago.launch(g, from, ray.rotated(0.26) * speed * 0.73, key % 10)
			3:
				from = g.player + ray * (290 + 12 * i)
				v = - ray.rotated(0.12 * flip) * speed
			5:
				from += dir.orthogonal() * flip * 70
				v = dir.rotated(off * 0.23 - flip * 0.26) * speed
			6:
				from += dir.orthogonal() * (off * 57 + signf(off - flip * 0.6) * 41)
				v = dir * (speed + 12 * i)
			7:
				from += dir.orthogonal() * (92 if i % 2 else -92)
				v = from.direction_to(g.player + dir.orthogonal() * off * 48) * speed
			8:
				from = g.player + ray * 307
				v = - ray.rotated(flip * 0.44) * speed
			10: v = dir.rotated(i * TAU / n + volley_no * 0.54) * (speed + 16 * (i % 3))
			11:
				from += dir.orthogonal() * off * 39
				v = dir.rotated(off * 0.09) * (speed + 12 * absf(off))
			12:
				from += dir.orthogonal() * (103 if i % 2 else -103)
				v = dir.rotated(off * 0.16) * speed
			13:
				var wing: = 1 if i % 2 else -1
				from = g.player + dir.orthogonal() * wing * 318 + dir * off * 50
				v = (dir.orthogonal() * - wing + dir * 0.34 * flip).normalized() * speed
			15:
				from += ray * 64
				v = ray.rotated(flip * 0.87) * speed
			16:
				from = g.player + dir * flip * 315 + dir.orthogonal() * off * 64
				v = - dir.rotated(flip * 0.23) * flip * speed
			17:
				from = g.player + Vector2(off * 77, -320)
				v = Vector2(0.18 * flip * (1 if i % 2 else -1), 1) * speed
			18:
				from = g.player + Vector2( - flip * 340, off * 68)
				v = Vector2(flip, signf(off) * -0.34) * speed
			4, 9, 14, 19:
				match region:
					0:
						from += dir.orthogonal() * off * 62
						v = dir.rotated(off * 0.07) * speed
					1:
						from = g.player + Vector2(340 * flip, off * 75)
						v = Vector2( - speed * flip, off * -20)
					2:
						v = ray.rotated(volley_no * 0.4) * speed
						g.archipelago.launch(g, from, ray.rotated(0.29) * speed * 0.64, 9)
					3:
						from += dir.orthogonal() * flip * 110
						v = dir.rotated(off * 0.19) * speed
						g.archipelago.launch(g, e.p - dir.orthogonal() * flip * 110, v, 8)
		g.archipelago.launch(g, from, v, key % 10)
	g.boss_clock = 2.7 - 0.18 * region - 0.2 * g.boss_phase
	g.sfx("cast")

func band(g, p: Vector2, horizontal: bool, delay: float):
	var size: = Vector2(1120, 74) if horizontal else Vector2(74, 1120)
	g.add_biome_mark82(p, 0, delay, 0.29, Rect2(p - size / 2, size), 21)

func signature(g, e):
	var first: int = g.biome_marks82.size()
	var p: Vector2 = g.player
	var dir: Vector2 = e.p.direction_to(p)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	var n: = 4 + region + int(g.boss_phase)
	var lag: float = 1.15 - 0.08 * g.boss_phase
	var sign_x: = 1 if volley_no % 2 else -1
	var flank: = dir.orthogonal() * sign_x
	match key:
		0:
			for i in n: g.add_biome_mark82(p + dir.rotated(i * 0.5) * i * 46, 75, lag + i * 0.19, 0.24, Rect2(), 19)
		1:
			for i in n: band(g, p + Vector2.RIGHT * sign_x * (i - 1) * 96, false, lag + i * 0.29)
		2:
			for i in 3:
				var r: = 90 + i * 78
				g.add_biome_mark82(p, r, lag + i * 0.55, 0.27, Rect2(), 20, r - 78)
		3:
			for i in 3:
				band(g, p + Vector2(100, 100) * sign_x * (i / 2), i % 2 == 0, lag + i * 0.38)
		5:
			for i in n:
				var spot: = p + flank * (i % 2) * 123 + dir * (i / 2 - 1) * 101
				g.add_biome_mark82(spot, 58, lag + i * 0.24, 0.27, Rect2(), 20)
		6:
			var across: = absf(dir.x) > absf(dir.y)
			band(g, p, across, lag)
			for sign_y in [-1, 1]:
				band(g, p + (Vector2.DOWN if across else Vector2.RIGHT) * sign_y * 135, across, lag + 0.77)
		7:
			for i in 3:
				var spot: = p + flank * (i - 1) * 143
				g.add_biome_mark82(spot, 129, lag + i * 0.52, 0.29, Rect2(), 20, 59)
			band(g, p, true, lag + 1.82)
		8:
			for i in 3:
				for wing in [-1, 1]:
					g.add_biome_mark82(p + flank * wing * (222 - i * 86) + dir * (i - 1) * 62, 73, lag + i * 0.45, 0.26, Rect2(), 20)
		10:
			for i in n:
				g.add_biome_mark82(p + dir.rotated(i * 1.12 * sign_x) * (228 - i * 28), 65, lag + i * 0.27, 0.25, Rect2(), 19)
		11:
			for i in 3:
				var size: = Vector2(88, 142 + i * 112)
				g.add_biome_mark82(p, 0, lag + i * 0.4, 0.29, Rect2(p + Vector2(i * 95 * sign_x, 0) - size / 2, size), 21)
			g.add_biome_mark82(p, 108, lag + 1.63, 0.29, Rect2(), 21)
		12:
			g.add_biome_mark82(p, 272, lag, 0.33, Rect2(), 20, 112)
			for i in 4:
				g.add_biome_mark82(p + flank * (i - 1) * 89, 78, lag + 0.91 + i * 0.22, 0.25, Rect2(), 20)
		13:
			for i in 3:
				for wing in [-1, 1]:
					band(g, p + Vector2.RIGHT * wing * (202 - 82 * i), false, lag + i * 0.47)
			band(g, p, true, lag + 1.59)
		15:
			for i in n:
				var leaf: = p + flank * sin(i * 1.3) * 121 + dir * (i - 3) * 67
				g.add_biome_mark82(leaf, 69, lag + i * 0.24, 0.3, Rect2(), 20)
		16:
			for i in n:
				var flame: = p + flank * (i - 3) * 74 + dir * absf(i - 3) * 47
				g.add_biome_mark82(flame, 62, lag + absf(i - 3) * 0.42, 0.48, Rect2(), 20)
		17:
			for j in 3:
				for wing in [-1, 1]:
					g.add_biome_mark82(p + flank.rotated(j * PI / 3) * wing * 146, 82, lag + j * 0.45, 0.28, Rect2(), 20)
			g.add_biome_mark82(p, 98, lag + 1.54, 0.27, Rect2(), 20)
		18:
			for i in n:
				var shard: = p + dir * (i - 3) * 64 + flank * (84 if i % 2 else -84)
				g.add_biome_mark82(shard, 66, lag + i * 0.19, 0.49, Rect2(), 21)
		4, 9, 14, 19:
			match region:
				0:
					for i in range(-2, 3): band(g, p + Vector2(i * 165, 0), false, lag + abs(i) * 0.35)
					band(g, p, true, lag + 1.6)
				1:
					for i in range(6): band(g, p + Vector2(0, (i - 2) * 98 * sign_x), true, lag + i * 0.31)
					g.add_biome_mark82(p, 145, lag + 2.3, 0.3, Rect2(), 22)
				2:
					for i in range(12):
						g.add_biome_mark82(p + Vector2.from_angle(i * TAU / 12) * 176, 68, lag + i * 0.13, 0.3, Rect2(), 20)
					g.add_biome_mark82(p, 110, lag + 1.7, 0.3, Rect2(), 22)
				3:
					for side in [-1, 1]:
						for i in range(3):
							g.add_biome_mark82(p + Vector2(side * 148, 0), 105 + i * 90, lag + i * 0.57, 0.25, Rect2(), 22, 30 + i * 90)
					band(g, p, false, lag + 1.8)
	for i in range(first, g.biome_marks82.size()): g.biome_marks82[i].major = true
	g.register_boss_marks(first, element())
	g.boss_pattern_hit = false
	g.endless_variation_active = true
	g.mirror.armed_cast = -1
	e.major_clock = 7.6 - 0.55 * g.boss_phase
	e.major_casting = true
	g.boss_clock = 2.4


func seal_point(g, origin: Vector2, direction: float, span: float, previous: Array = [], for_boss: = false) -> Vector2:
	var avoid: = previous.duplicate()
	avoid.append_array(g.SERVICE_POINTS)
	avoid.append(g.ULT_SHRINE_POSITION)
	if g.has_region_device(): avoid.append(g.gimmick_position83())
	if not for_boss:
		var boss: Dictionary = g.mirror.boss(g)
		if not boss.is_empty(): return pad_site(g, boss, origin, direction, span, avoid)
	return waypoint(g, origin, direction, span, avoid)

func place_route(g, e):
	if key == 4: keep.fit_gate(g, self)


	var last_bite: = key == 0 and count + 1 == goal
	var area: Rect2 = g.seal_view.zone([anchor] if last_bite else [anchor, target], 82)
	if key in [1, 9]:
		area = area.merge(g.seal_view.zone([anchor], 224))
	if key == 4:

		area = area.merge(g.seal_view.zone(keep.gate_span(anchor, target), 38)).merge(g.seal_view.zone([g.player], 82))
	g.seal_view.reserve(g, e, area)
	leap_start = e.p

func begin(g, e):
	trace.clear()
	count = 0
	tide.reset()
	keep.reset()
	goal = (2 + g.boss_phase) if final else (2 + int(region >= 2))
	timer = 0
	pulse = 0
	turn = 1 if g.boss_phase == 1 else -1
	anchor = g.player
	target = anchor if key == 9 else seal_point(g, anchor, anchor.direction_to(Vector2(640, 390)).angle() + 0.65, 206)
	swap_seen = false
	if key in trial.GOALS:
		trial.begin(g, self, e)
		return
	if key == 0 and e.p.distance_to(anchor) < 150:
		e.p = seal_point(g, anchor, 2.55, 210, [target], true)
	if final: e.p = seal_point(g, anchor, 2.55, 258, [target], true)
	place_route(g, e)
	if final: g.burst(e.p, 170, tint())

func swapped(g, origin: Vector2):
	if not g.seal_locked or swap_seen: return
	if key in trial.GOALS:
		trial.swap(self, origin, g.player)
		return
	if is_swap():
		gate_at_swap = keep.crossing(self, origin, g.player)
		swap_seen = gate_at_swap.is_finite()
		if not swap_seen: return
		escape_site = g.player
		if turn < 0:
			g.seal_view.reserve(g, g.mirror.boss(g), g.seal_view.zone([escape_site], ESCAPE_RADIUS + 18))
			pulse = 0
			g.sfx("warning")

func pounce(g, e, dt: float) -> bool:
	if timer == 0 and not lit(g, anchor, true): return false
	timer += dt
	var t: = keep.flight(self)
	e.p = leap_start.lerp(anchor, t)
	if timer < LEAP_TIME: return false
	timer = 0
	e.p = anchor
	if keep.caught(g, self): return true
	if g.player.distance_to(anchor) <= keep.BITE: g.take_boss_hit(12)
	keep.missed_at = g.anim_time
	e.p = leap_start
	g.double_recharge = minf(g.double_recharge, 0.35)
	return false

func update(g, e, dt: float) -> bool:
	trace.tick(self, dt)
	if key in trial.GOALS: return trial.update(g, self, e, dt)
	if not g.double_active: return false
	pulse += dt
	var held: = false
	var passed: = false
	match key:
		0:
			passed = pounce(g, e, dt)
		1:
			held = keep.tension(self, g.player, g.double_position) >= 1.0
		4:
			if swap_seen and turn < 0:
				if g.player.distance_to(escape_site) >= ESCAPE_RADIUS:
					passed = true
				elif pulse >= ESCAPE_TIME:
					g.take_boss_hit(14)
					g.burst(escape_site, 90, Color("ff9278"))
					swap_seen = false
					g.double_recharge = 0
			else: passed = swap_seen
		9: passed = tide.tick(g, self, dt)
	if key != 0: timer = timer + dt if held else 0.0
	if not passed and (key == 0 or timer < (keep.TEAR_TIME if key == 1 else HOLD)): return false
	var spark: = anchor if id == 0 else target
	if key == 1: spark = keep.center(g, g.double_position)
	if key == 4: spark = gate_at_swap
	if key == 9: spark = tide.split
	if key in [0, 1, 4]:
		keep.broken_at = g.anim_time
		keep.origin = spark
	else:
		g.add_spell_visual(spark, element(), "link", 1, 0.28, e.p - spark)
		g.burst(spark, 56, tint())
	e.flash = 0.14
	if key in [1, 4]: g.double_recharge = minf(g.double_recharge, 0.35)
	count += 1
	if count < goal: g.sfx("chain")
	elif key not in [0, 1, 4]: g.sfx("ward")
	timer = 0
	pulse = 0
	swap_seen = false
	if count >= goal: return true
	var previous: = anchor
	if key == 1:

		return false
	if key == 4:
		anchor = g.player
		target = seal_point(g, anchor, (target - previous).angle() + turn * 1.48, 228, [e.p])
	elif key == 9:
		anchor = g.player
		target = anchor
	else:
		anchor = target
		if key == 0 and count + 1 == goal:
			target = previous
		else:
			target = seal_point(g, anchor, (previous - anchor).angle() + turn * (0.65 + region * 0.27), 200, [previous, e.p])
	place_route(g, e)
	if region == 0 and key != 4: strike(g, previous, 1.6)
	return false

func return_origin() -> Vector2:
	match key:
		0, 1, 4: return keep.origin
		2: return trial.lava.center

		_: return Vector2.INF

func seal_caption() -> String:
	var name: String = LOCKS[key]
	if key == 1: name = "좌우로 서판 찢기" if count == 0 else "위아래로 서판 찢기"
	if key == 16 and trial.lasso.lit == 3: name = "교대로 여우불 회수"
	if key == 7:
		name = "전류가 만나면 교대" if trial.armed else "양쪽으로 전선 펼치기"
	if key == 4 and turn < 0 and swap_seen: name = "덫 밖으로!"
	return "%s  %d/%d" % [name, count, goal]

func meter() -> float:
	var partial: float = trial.progress if key in trial.GOALS else timer / HOLD
	if key == 9 and tide.braced >= tide.BRACE: partial = 0.8 * pulse / tide.period(self)
	if key == 0: partial = timer / LEAP_TIME
	if key == 1: partial = timer / keep.TEAR_TIME
	if key == 4 and swap_seen: partial = 0.5
	return clampf((count + partial) / goal, 0, 1)


const PAD_RADIUS: = 64.0
const HOLD: = 0.53

func is_swap() -> bool:
	return key == 4

func lit(g, p: Vector2, clone: bool) -> bool:
	if clone and not g.double_active: return false
	var actor: Vector2 = g.double_position if clone else g.player
	return actor.distance_squared_to(p) <= PAD_RADIUS * PAD_RADIUS

func draw_pad(g, p: Vector2, active: bool):
	var d = g.draw_target
	var c: Color = g.pads.tint(active)
	var ink: = Color("17152f")
	g.seal_art.inset(g, p, PAD_RADIUS, active)
	d.draw_circle(p, PAD_RADIUS, Color(c, 0.22 if active else 0.07))
	d.draw_arc(p, PAD_RADIUS, 0, TAU, 48, ink, 6)
	d.draw_arc(p, PAD_RADIUS, 0, TAU, 48, c, 3 if active else 2)
	for i in range(8):
		var v: = Vector2.from_angle(i * PI / 4 + g.anim_time * 0.32)
		var dot: Vector2 = (p + v * PAD_RADIUS).round()
		d.draw_rect(Rect2(dot - Vector2(5, 5), Vector2(10, 10)), ink)
		d.draw_rect(Rect2(dot - Vector2(3, 3), Vector2(6, 6)), c)
		if active: d.draw_line(p + v * 52, p + v * 59, c, 4)


func draw_floor(g):
	if key in trial.GOALS:
		if key == 2: trial.lava.draw_floor(g)
		if key == 14: trial.hunt.face(g, trial)
		if key == 16: trial.lasso.floor_line(g, self, trial)
		if key == 19: trial.moon.floor_line(g, self, trial)
		if key == 3: trial.needle.draw_floor(g, trial)
		if key == 8 and trial.locked:
			draw_pad(g, trial.aim, g.double_active and g.double_position.distance_to(trial.aim) < 70 and g.player.distance_to(trial.aim) > 105)
		return
	if key == 9:
		tide.draw_floor(g, self)
		return
	if key == 4:
		if not swap_seen: keep.bars(g, self)
		elif turn < 0: keep.cage(g, self)
		return
	if key == 1:
		if not g.double_active: return
		var q: Vector2 = g.swap_path.seal_target(g)
		var ready: = keep.tension(self, g.player, q) >= 1
		keep.thread(g.draw_target, g.player, q, g.swap_path.seal_color(ready, keep.SKY))
		return
	if key == 0: keep.trap(g, self)

func draw_seal(g, e):
	if key in trial.GOALS:
		trial.draw(g, self)
		return
	if key == 0:
		keep.bait(g, self, e)
		return
	if key == 4:
		keep.key_flight(g, self, e)
		return
	if key == 9:
		tide.draw(g, self)
		return
	if key == 1:
		keep.tablet(g, self)
		return


func terrain_tick(g, dt: float):
	if not final or not g.boss_spawned or g.exit_open or g.seal_locked or g.boss_phase < 1: return
	strike_clock -= dt
	if strike_clock > 0: return
	strike_clock = 7.0 - g.boss_phase
	var p: Vector2 = g.player
	var first: int = g.biome_marks82.size()
	match region:
		0:
			for i in [-1, 1]: band(g, p + Vector2(110 * i, 0), false, 1.3)
		1:
			for i in range(3): band(g, p + Vector2(0, turn * (i - 1) * 100), true, 1.3 + 0.34 * i)
		2:
			for i in range(6): strike(g, p + Vector2.from_angle(TAU * i / 6) * 142, 1.25 + i * 0.15)
		3:
			strike(g, p, 1.45)
			strike(g, g.double_position, 1.45)
	for i in range(first, g.biome_marks82.size()): g.biome_marks82[i]["dream_strike"] = true

func terrain(g):
	if not final or not g.boss_spawned or g.exit_open or g.boss_phase < 1: return
	var d = g.draw_target
	var c: = Color(tint(), 0.045 if g.seal_locked else 0.13 + 0.04 * g.boss_phase)
	var center: = Vector2(640, 390)
	for i in range(24):
		var a: float = TAU * i / 24 + g.anim_time * 0.08 * turn
		var ray: = Vector2.from_angle(a)
		match region:
			0: d.draw_dashed_line(Vector2(i * 120 - 800, -800), Vector2(i * 120 - 800, 1600), c, 7, 27)
			1:
				var y: = fmod(g.anim_time * 32 + i * 100, 2400) - 800
				d.draw_line(Vector2(-900, y), Vector2(2200, y), c, 12)
			2: d.draw_line(center + ray * 220, center + ray * 1200, c, 5)
			3:
				for j in range(1, 7):
					var p: = center + ray * j * 175
					d.draw_rect(Rect2(p - Vector2(3, 12), Vector2(6, 24)), c)
					d.draw_rect(Rect2(p - Vector2(12, 3), Vector2(24, 6)), c)
