extends RefCounted

const DATA: = [
["산들 선착장", "구름 양치기", "솜양", "종달새", "양떼 몰이", "바람 깃발", "바람을 등진 깃발", "24415a", "776454", "7bc8f6", "ffdf98", 1],
["풍차 들판", "프로펠러 두더지", "땅콩쥐", "날개 씨앗", "회전 날개", "맞바람", "날개가 향하는 쪽", "284837", "7c713e", "e39049", "abef74", 3],
["우편 비행장", "우체부 펠리컨", "편지 강아지", "우표 박쥐", "속달 소나기", "반송 우편", "편지가 돌아갈 주소", "374262", "784d4a", "f8b376", "fb646f", 0],
["뭉게 양떼목장", "소나기 알파카", "안개 방울", "무지개 벌", "장대비", "빗물받이", "빗방울이 맺히는 자리", "2e4363", "4f7391", "c4adfc", "69f3fe", 1],
["증기 정비소", "황동 소라벌", "볼트 딱정이", "기름 드론", "증기 분출", "압력 밸브", "두 밸브의 높이가 같다", "422e3c", "80543d", "ffaa4c", "8df3d6", 2],
["하늘덩굴 정원", "넝쿨 카멜레온", "새싹 도마뱀", "꽃잎 요정", "덩굴 채찍", "꽃가루", "꽃가루를 이어 줄 바람", "173e41", "447341", "89d369", "ff96af", 3],
["금빛 전망대", "해바라기 사자", "햇빛 사냥개", "해시계 요정", "일광 굴절", "해 그림자", "빛과 그림자가 겹친다", "423049", "795a50", "f59d50", "fff9ad", 4],
["천둥 구름길", "먹구름 가오리", "폭풍 가재", "뇌운 해파리", "천둥 사다리", "피뢰침", "번개가 닿기 전의 불빛", "222745", "404e78", "8875f1", "fbdf52", 2],
["오색 종착역", "프리즘 공작새", "색유리 달팽이", "유리 나비", "분광 소용돌이", "삼색 유리", "서로 다른 빛 두 줄기", "213952", "705576", "54dfd7", "ff98c7", 4],
["하늘왕의 기함", "천공왕 그리핀", "왕실 병아리", "왕관 올빼미", "천공 함대", "왕의 항로", "닻을 내리고 돛을 펼 때", "202947", "674638", "6399e8", "ffcb59", 2],
["잉크 갯벌", "먹물 문어장", "붓꼬리 수달", "먹방울 유령", "번지는 먹물", "번진 흔적", "먹물이 번진 자리에 남은 발자국", "14263d", "39406b", "805bc7", "82eee3", 5],
["접힌 책장", "종이학 장인", "종이 여우", "학 종이비행기", "접힌 모서리", "접는 선", "종이 한가운데 생긴 금", "453139", "86684f", "efb785", "ff7179", 0],
["촛불 회랑", "심지 도깨비", "불티 강아지", "양초 유령", "촛농 행렬", "꺼진 심지", "불씨가 옮겨붙는 거리", "362136", "743f35", "f77141", "ffdf65", 0],
["깃펜 복도", "결투가 까마귀", "깃털족제비", "펜촉 모기", "십자 필획", "두 획", "먼저 그은 선에 직각으로", "18263d", "375275", "7e99c9", "f5edda", 1],
["물속 자료실", "수정 해마왕", "물갈퀴 사서", "방울 해파리", "기포 기둥", "숨방울", "물거품이 터지기 직전", "143b48", "246774", "52cbd8", "fd92d1", 1],
["봉인 인쇄소", "밀랍 독거미", "도장 벌레", "봉랍 박쥐", "붉은 압인", "복제 인장", "한 장에 두 개의 도장", "381f30", "642840", "e45e7e", "ffc75c", 3],
["활자 공장", "쇳글자 골렘", "문장 갑옷", "잉크 포탑", "활자 낙하", "옮겨 찍기", "빈칸에 글자가 모인다", "27233a", "574764", "ae94c5", "b4f864", 2],
["금서 보관실", "눈먼 마도서", "책갈피 뱀", "눈동자 책", "금지된 문장", "시선의 틈", "눈을 감을 때 생기는 틈", "281f44", "49305c", "bb5cdb", "ffab56", 5],
["지워진 연대기", "모래시계 용", "해골 고양이", "모래시계 나방", "역순의 모래", "되감기", "지나온 길의 반대 방향", "343044", "715943", "eba44f", "a4dfff", 4],
["끝없는 마지막 장", "기록왕 스핑크스", "해골 서기", "금빛 파수꾼", "세계의 마침표", "마지막 서명", "두 서명이 마지막 장에서 만난다", "181633", "4d2866", "9e77ef", "ffe288", 5]]
const TYPES: = ["Hound", "Knight", "Rat", "Golem"]
const RANGED: = ["Tome", "Drone", "Scribe", "Echo"]
var cache: = {}
func profile(i: int) -> Array:
	var row: Array = DATA[i / 2]
	return [row[2 + i % 2], "sky%d" % i, TYPES[i / 2 % 4] if i % 2 == 0 else RANGED[i / 2 % 4], row[9], row[10], row[11]]


func sprite(k: int, kind: = 0) -> ImageTexture:
	var key: = k * 3 + kind
	if cache.has(key): return cache[key]
	var art: = Image.create_empty(25, 25, false, Image.FORMAT_RGBA8)
	var body: = Color(DATA[k][9])
	var gold: = Color(DATA[k][10])
	if kind == 2:
		var tmp: = body
		body = gold
		gold = tmp
	var ink: = Color("211930")
	var dark: = body.darkened(0.42)
	var cream: = Color("fff1ce")
	if kind > 0 and PAINTED.has(k):
		painted_pair(art, k, kind, body, gold)
	elif kind == 1 and k in [18, 19]:
		archive_bones(art, k == 19, body, gold, cream, ink)
	else:
		creature(art, k, kind, body, gold, dark, cream, ink)
	var im: = art.duplicate() as Image
	for y in 25:
		for x in 25:
			if art.get_pixel(x, y).a == 0: continue
			for dir in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var p: Vector2i = Vector2i(x, y) + dir
				if Rect2i(0, 0, 25, 25).has_point(p) and art.get_pixelv(p).a == 0: im.set_pixelv(p, ink)
	cache[key] = preload("res://region_art.gd").finish(im, 4 if k < 10 else 5)
	return cache[key]



func archive_bones(art: Image, scribe: bool, body: Color, gold: Color, cream: Color, ink: Color):
	var dye: = {"x": ink, "w": cream, "b": Color("d49a7e"), "m": body, "s": body.darkened(0.48), "g": gold, "o": Color("ff8293")}
	var hood: = ".......gg .....ggmmg ....gmmsmmg ..ggmmsmmmmmgg .gmmmsmmmmmmmmg gmmmmmggggggmmmg" if scribe else ".ww..........ww .wbw........wbw .wobw......wbow .wobwwwwwwwwbow .wwwwwwwwwwwwww wwwwwwwwwwwwwwww"
	var skull: = "wwwwwwwwwwwwwwww wwwxxxwwwwxxxwww wwxxxxxwwxxxxxww wwxgxxxwwxgxxxww wwxggxxwwxggxxww .wwxxxwxxwxxxww. .bwoowwxxwwoowb. ..bbwwwwwwwwbb.. ....bwbwwbwb"
	var coat: = "...ggggmmgggg ..gmmmmggmmmmg .gmmmsgwwgsmmmg gmssmsmggmsmssmg ...smmssssmms ..gsmmmgmmmmsg .gggggggggggggg" if scribe else "mm..mmmmmmmmmm.. mmgmmmmggmmmmm .mmsssggggsss ..bwbbbbbbbbwb ..bw.wbwwbw.wb .....bb..bb ....wwb..bww"
	var row_no: = 1
	for row in (hood + " " + skull + " " + coat).split(" "):
		for i in row.length():
			if row[i] != ".": art.set_pixel(4 + i, row_no, Color(dye[row[i]]))
		row_no += 1
	if scribe:
		for i in 8:
			art.fill_rect(Rect2i(22 - i / 2, 10 + i, 2, 1), cream if i < 5 else gold)
	else:
		for i in 6: art.fill_rect(Rect2i(1 + i / 3, 14 + i, 2, 2), cream)

func creature(art: Image, k: int, kind: int, body: Color, gold: Color, dark: Color, cream: Color, ink: Color):
	var form: int = (k + kind * 7) % 20
	var width: int = 6 + form % 3
	for s in [-1, 1]:
		for j in 7:
			var x: int = 12 + s * (5 + j)
			var y: int = 10 + j / 2
			if kind == 2 or form in [2, 4, 7, 8, 9, 11, 13, 15, 18]:
				var top: int = 5 + absi(j - 5) if form % 2 else 4 + j % 3 * 2
				art.fill_rect(Rect2i(x, top, 1, 15 - top - j / 2), gold if j % 3 else gold.darkened(0.32))
			elif form in [0, 3, 6, 10, 14, 19]:
				art.fill_rect(Rect2i(x, y - 3, 1, 6 + int(sin(j * 2) * 2)), gold)
			else:
				art.fill_rect(Rect2i(x, 8 + j, 1, 3), dark)
			if j < 5:
				var h: int = 2 + ((j + form) % 4)
				art.fill_rect(Rect2i(12 + s * (3 + j), 7 - h, 1, h + 4), gold if j % 2 else body)
		art.fill_rect(Rect2i(10 + s * 4, 19, 5, 4), dark)
		art.fill_rect(Rect2i(11 + s * 4, 21, 3, 1), gold)
	for j in 14:
		var w: = width - maxi(0, absi(j - 6) - 4)
		if form in [4, 11, 15, 16, 17]: w = width - int(j == 0 or j == 13)
		art.fill_rect(Rect2i(12 - w, 7 + j, w * 2 + 1, 1), body if j < 10 else dark)
		if j >= 3 and j <= 10:
			var face: = mini(w - 1, 5 + int(j > 4 and j < 10))
			art.fill_rect(Rect2i(12 - face, 7 + j, face * 2 + 1, 1), cream if form % 3 == 0 else ink)
	for s in [-1, 1]:
		art.fill_rect(Rect2i(11 + s * 3, 12, 2, 3), ink if form % 3 == 0 else gold)
		art.set_pixel(11 + s * 3, 12, Color.WHITE)
		art.fill_rect(Rect2i(11 + s * 5, 15, 2, 1), Color("f18b92"))
		art.fill_rect(Rect2i(11 + s * 4, 18, 3, 2), gold)
	art.fill_rect(Rect2i(11, 15, 3, 1), gold)
	if kind == 0:
		for j in range(-4, 5):
			var h: = 5 - absi(j) % 4 if k % 10 == 9 else 2 + int(absi(j) == k % 4) * 2
			art.fill_rect(Rect2i(12 + j, 7 - h, 1, h + 1), gold if k % 10 == 9 else dark)
		art.fill_rect(Rect2i(11, 5, 3, 3), cream)
		art.set_pixel(12, 6, body)
		if k in [1, 6, 12, 18]:
			for j in 9: art.fill_rect(Rect2i(8 + j, 1 + absi(j - 4) / 2, 1, 2), gold)
		if k in [2, 9, 11, 13]: art.fill_rect(Rect2i(10, 15, 5, 2), gold)
		if k in [10, 15, 17]:
			for j in 5: art.fill_rect(Rect2i(5 + 3 * j, 19, 2, 3 + j % 2), body)
	traits(art, k, kind, body, gold, dark, cream, ink)


const GRIFFIN: = [
".............",
"........g...g",
"w.......gg.gg",
"ww......ggggg",
"waw.....gggwg",
"awwa...wggggg",
"bawwa..wwwwww",
".bwawa.wwwwww",
"wwbawawwwaaww",
".wwbawwwwwbba",
".aawbawwwwkkw",
"..wwbawwwwkkg",
"....abwawwwgg",
"...wwabwwwwbg",
"....wwawwwwaa",
"......bbawwwa",
".....bbaagggg",
".....baaaagwg",
"......baaaaga",
".......bbbaaa",
".......gggbbb",
"......ggggg..",
"......wgwgw..",
"............."]
const SPHINX: = [
".............",
".....g......g",
".....gg....gw",
".....gag...gg",
".....gbaggggg",
"....ggggggggg",
"...gaaaagawwg",
"..gaabbbggggg",
"..ggggabbbbbb",
"..gaabgkkkkkk",
"..gggabkkwwkk",
"...gaabkkkgkk",
"...gggabkkgkk",
"...gaabbkkkag",
"..gggaabbkkkg",
"..gaaaabbbbbb",
".gggggabggggg",
".gaaaaabagwag",
".gggggbbagggw",
".gaabbbbaaggg",
"..ggggaabbbaa",
"..gaaaagbbbbb",
"..ggggggggggg",
"..gwgwggbbbbb"]
func monarch(art: Image, k: int, body: Color, gold: Color, dark: Color, cream: Color, ink: Color):
	art.fill(Color.TRANSPARENT)
	var half: Array = GRIFFIN if k == 9 else SPHINX
	var palette: = {"a": body, "b": dark, "k": ink, "g": gold, "w": cream}
	for y in half.size():
		for x in half[y].length():
			var token: String = half[y][x]
			if token == ".": continue
			art.set_pixel(x, y, palette[token])
			art.set_pixel(24 - x, y, palette[token])

func traits(art: Image, k: int, kind: int, body: Color, gold: Color, dark: Color, cream: Color, ink: Color):
	if kind == 0 and k % 10 == 9:
		monarch(art, k, body, gold, dark, cream, ink)
		return
	for sign_x in [-1, 1]:
		var x: int = 12 + sign_x * 8
		match k:
			0, 3:
				for j in 4:
					art.fill_rect(Rect2i(x - 2, 8 + j * 3, 5, 4), cream)
					art.fill_rect(Rect2i(10 + sign_x * (2 * j + 1), 6 + j % 2, 4, 4), cream)
				if k == 3: art.fill_rect(Rect2i(x - 1, 1, 3, 7), body)
			1:
				art.fill_rect(Rect2i(3, 2, 19, 2), gold)
				art.fill_rect(Rect2i(11, 1, 3, 5), cream)
				art.fill_rect(Rect2i(x - 2, 15, 4, 5), dark)
				art.fill_rect(Rect2i(10, 14, 5, 2), Color("ff9285"))
			2, 11, 13:
				for j in 4:
					art.fill_rect(Rect2i(8 + j, 14 + j, 9 - 2 * j, 1), gold.darkened(0.09 * j))
				if k == 2:
					art.fill_rect(Rect2i(5, 5, 15, 4), dark)
					art.fill_rect(Rect2i(3, 8, 19, 2), gold)
					art.fill_rect(Rect2i(10, 5, 5, 3), cream)
					art.set_pixel(12, 7, body)
			4, 7:
				for j in 6:
					art.fill_rect(Rect2i(12 + sign_x * (6 + j), 8 + j / 2, 1, 11 - j), body)
					art.fill_rect(Rect2i(12 + sign_x * (6 + j), 10 + j / 2, 1, 2), gold)
				if k == 4: art.fill_rect(Rect2i(x - 1, 3, 3, 3), cream)
			5, 6, 8:
				for j in 5:
					var p: = Vector2.from_angle( - PI / 2 + j * 0.56) * 10
					var q: = Vector2i(12 + roundi(p.x) * sign_x, 12 + roundi(p.y))
					art.fill_rect(Rect2i(q - Vector2i(1, 1), Vector2i(3, 3)), gold)
					art.set_pixelv(q, cream if k == 6 else dark)
			10, 14:
				for j in 3:
					var tip: int = 12 + sign_x * (3 * j + 2)
					art.fill_rect(Rect2i(tip - 1, 18, 3, 5 - j % 2), body)
					art.set_pixel(tip, 21, gold)
			12:
				for j in 6:
					art.fill_rect(Rect2i(12 - j / 2, j + 1, 1 + j / 2 * 2, 1), gold)
				art.fill_rect(Rect2i(10, 6, 5, 4), cream)
			15:
				for j in 3:
					art.fill_rect(Rect2i(x - 2, 8 + j * 5, 5, 2), dark)
					art.fill_rect(Rect2i(x + sign_x * 3 - 1, 8 + j * 5, 2, 5), body)
					art.set_pixel(x + sign_x * 3, 12 + j * 5, cream)
			16:
				art.fill_rect(Rect2i(x - 3, 12, 7, 8), dark)
				art.fill_rect(Rect2i(x - 2, 13, 5, 4), body)
				art.fill_rect(Rect2i(x - 1, 14, 3, 1), gold)
			17:
				for j in 8:
					art.fill_rect(Rect2i(12 + j * sign_x, 17 - j / 3, 1, 5), cream)
					art.set_pixel(12 + j * sign_x, 19 - j / 3, dark)
				art.fill_rect(Rect2i(6, 12, 13, 3), dark)
				art.fill_rect(Rect2i(8, 13, 9, 1), gold)
			18:
				for j in 6: art.fill_rect(Rect2i(x - sign_x * j / 2, 1 + j, 2, 2), cream)
				art.fill_rect(Rect2i(9, 17, 7, 1), gold)
				art.fill_rect(Rect2i(9, 22, 7, 1), gold)
				for j in 4: art.set_pixel(12 + sign_x * absi(j - 2), 18 + j, cream)

# Distinct melee and flying silhouettes for the first harbour and archive encounters.
const PAINTED := {
	0: [
		"....www..www.... ..wwwwwwwwwwww.. .wwwwwwllwwwwww. ggwwllwwwwllwwgg gsgllwwbbwwllgsg .sgwbbddddbbwgs. ..wbdkkkkkkdbw.. .wwdkwkkkkwkdww. wwlkkggkkggkklww wwlkkggkkggkklww .wlkrkkwwkkrklw. .wwkkkkggkkkkww. ..wwwddddddwww.. .wwlwwwwwwwwlww. ..llbbggggbbll.. ....dd.ww.dd.... ....kk....kk....",
		"........gg......... ........gsg........ .......bbggb....... ......blwwblb...... .....blwwwwwlb..... ....bbkwbbbwkbb.... w...bdkkwwwkkdb...w lww.bbrwwgwwrbb.wwl .llwwwwwgggwwwwwll. ..bllbbbbgbbbbllb.. ...ddbbwwwwwbbdd... .....bbwwwwwbb..... ......bbwwwbb...... .......ddbdd....... .......g...g......."],
	10: [
		"....bb......bb..... ...blbb....bblb.... ...brrbbbbbbrrb.... ...bbllllllbbbb.... ..bllbbbbbbbbbbb... ..blbbkwbbwkbbbb... ..bbbdkkbbkkdbbb... ..brwwwkkkkwwwrb..l ..bwwwwwwgwwwwwb.ll .bbwwwwwwwwwwwwbbld .dbbbggggggggbbbdld ..dbbwwggwwwbbbddd. ...dbbwwwwbbbd.dd.. ...dbbbbbbbbbdd.... ....ddbbbbbddd..... ....dd.....dd......",
		"..........l..... .........ll..... ........llb..... ......bblbb..... .....bllbbbbb... ...bbllbbbbbbb.. ..bllbbbbbbbbbb. .blbbbbbbbbbbbb. .bbdkkkkkkkkdbb. bbdkkwkkkkwkkdbb bbdkkggkkggkkdbb .bdkrkkkkkkrkdb. .bbdkkkwwkkkdbb. ..bbddddddddbb.. .bbbbbggggbbbbb. .bbddbbbbbbddbb. bd..ddbbdd..ddb. .......d........"],
	16: [
		".......gg....... ......gwwg...... .....gbggbg..... ...llbbbbbbll... ..lbbbgwwgbbbb.. .lbbbdggggdbbbb. .bbddkkggkkddbb. .dddkwkggkwkddd. .bbkkggkkggkkbb. gbbddkkkkkkddbbg ggdbbbggggbbbdgg bbgdbbddddbbdgbb bbdkgggwwgggkdbb dddkbbgwwgbbkddd ..dbbbbggbbbbd.. ..dddddddddddd.. ...bbbd..dbbb... ...ddd....ddd...",
		".......gg....... ......gwwg...... .....gwwwwg..... ......gwwg...... .......gg....... ....llbbbbll.... ...lbbggggbbb... ..bbddkkkkddbb.. ..bdkkwggwkkdb.. .bbdkkggggkkdbb. .bbddkkkkkkddbb. ..dbbbggggbbbd.. ...ddbbggbbdd... ...gbbbbbbbbg... .ggbbddddddbbgg. .bbddbbbbbbddbb. .dddddddddddddd."]
}

func painted_pair(art: Image, k: int, kind: int, body: Color, gold: Color):
	var palette := {"k": Color("251b3d"), "b": body, "l": body.lightened(0.47),
		"d": body.darkened(0.44), "g": gold.lightened(0.18), "s": gold.darkened(0.42),
		"w": Color("fff2dc"), "r": Color("ff8890")}
	var rows: PackedStringArray = PAINTED[k][kind - 1].split(" ")
	for y in rows.size():
		var row := rows[y]
		for x in row.length():
			if row[x] != ".":
				art.set_pixel((25 - row.length()) / 2 + x, 23 - rows.size() + y, palette[row[x]])
