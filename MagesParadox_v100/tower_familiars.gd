extends RefCounted



const PAIRS: = [
	[["연잎 개구리", "frog", "Hound", "68ae72", "f3b4c9", 3], ["등불 반딧불", "bug", "Drone", "62b3a5", "ffe678", 4]],
	[["산호 집게", "crab", "Knight", "da726e", "ffcd92", 0], ["방울 소라", "snail", "Tome", "70abc1", "f4a3a6", 1]],
	[["유리 고슴도치", "hedgehog", "Rat", "9096cf", "afdbff", 1], ["별가루 나방", "moth", "Echo", "9c77bb", "fff1bb", 4]],
	[["진주 아기물범", "seal", "Rat", "9bbfc8", "ffddd0", 1], ["등대 갈매기", "bird", "Drone", "a8c9c7", "f2bb75", 4]],
	[["왕실 소라게", "snail", "Golem", "ba91ca", "ecc070", 5], ["왕관 해파리", "jelly", "Scribe", "bc8bd8", "f7ce87", 5]],
	[["태엽 생쥐", "mouse", "Rat", "b2947d", "f5c877", 2], ["톱니 풍뎅이", "bug", "Drone", "8c9eaa", "dfad65", 2]],
	[["숯불 고슴도치", "hedgehog", "Hound", "986661", "ff934e", 0], ["불씨 나방", "moth", "Tome", "c26a51", "ffd36a", 0]],
	[["잉크 아기물범", "seal", "Golem", "659eaa", "aae8cb", 1], ["깃펜 부엉이", "owl", "Scribe", "728aa9", "8de1ca", 4]],
	[["그믐 여우", "fox", "Hound", "89739a", "fac678", 5], ["일식 해파리", "jelly", "Echo", "796eab", "ecc765", 5]],
	[["황동 집게", "crab", "Knight", "c3a35e", "f4d78e", 2], ["시침 뻐꾸기", "bird", "Drone", "9b9695", "f4d578", 2]],
	[["도토리 꼬마", "dream0", "Hound", "c47342", "94df68", 0], ["꿀밤 벌", "dream1", "Drone", "ffbb43", "f8fbff", 4]],
	[["복주머니 너구리", "dream2", "Rat", "d8745b", "ffd55e", 0], ["꼬마 풍등", "dream3", "Tome", "f26054", "ffda67", 4]],
	[["연꽃 토끼", "dream4", "Hound", "f0a2bb", "87e5a6", 3], ["달못 가오리", "dream5", "Scribe", "509bd3", "ffe580", 1]],
	[["눈덩이 북극곰", "dream6", "Golem", "9bcae8", "4997cf", 1], ["서리 방울새", "dream7", "Drone", "58cce5", "ffa842", 1]],
	[["초승 꿈냥이", "dream8", "Hound", "9371ce", "ffd076", 5], ["별똥별 요정", "dream9", "Echo", "e783d2", "fff29a", 4]],
	[["단풍 가시밤", "dream10", "Knight", "cc4931", "ffaa3d", 0], ["불꽃 다람쥐", "dream11", "Tome", "ea8346", "ffce76", 0]],
	[["탈 쓴 꼬마", "dream12", "Hound", "437ca6", "65ffda", 5], ["도깨비불", "dream13", "Drone", "5187e3", "63ffda", 2]],
	[["새싹 바위", "dream14", "Golem", "669358", "f7ce65", 3], ["녹각 꽃사슴", "dream15", "Scribe", "b78a67", "ffe088", 3]],
	[["빙하 바다코끼리", "dream16", "Knight", "5d8acc", "87f2ff", 1], ["유빙 수정박쥐", "dream17", "Drone", "746cdc", "85fcff", 1]],
	[["왕관 유령", "dream18", "Hound", "985bca", "ffd355", 5], ["은하 마법모자", "dream19", "Echo", "7754c2", "f6aaff", 5]]
]
const SHAPES: = {
	"dream0": ["....oyyoyyo....", ".....oyyyo.....", "....ooooooo....", "...oggaaaggo...", "..ogggggggggo..", ".ooooooooooooo.", "..oywwwwwwwyo..", "..oywkkwkkwyo..", "..ogawwwwwago..", "...ogggggggo...", "...oo..o..oo..."],
	"dream1": [".....o...o.....", "......ooo......", ".ooo.ogggo.ooo.", "oyyyoawwwaoyyyo", "oyyogwkkkwgoyyo", ".ooygwwwwwgyoo.", "..oookkkkkooo..", "...oggaaaggo...", "....okkkkko....", ".....ogggo.....", "......ooo......"],
	"dream2": ["..oo.......oo..", ".oygooooooogyo.", ".ogggaaaaagggo.", "..ogggggggggo..", ".ogokkowokkogo.", ".ogaawwwwwaago.", "..oyyyyyyyyyo..", ".oggygggggyggo.", ".oggaywwwyaggo.", "..ooooooooooo..", "..oo..ooo..oo.."],
	"dream3": ["......ooo......", "....oyyyyyo....", "...ooooooooo...", "..oggayyyaggo..", ".ogagywwwygago.", ".ogggykkkygggo.", ".ogagywwwygago.", "..ogggyyygggo..", "...ooooooooo...", ".....oyyyo.....", ".....o.g.o....."],
	"dream4": ["...oo.....oo...", "..owyo...oywo..", "..owyoooooywo..", "...owwgggwwo...", "..owwwwwwwwwo..", "..owkkwwwkkwo..", "..ogawwwwwago..", ".oyyyggyggyyyo.", "..ogywwwwwygo..", "...ogaaaaago...", "..ooo..o..ooo.."],
	"dream5": ["......oyo......", ".....oyyyo.....", "o...ooooooo...o", "oo.oggaaaggo.oo", "oyoogwwwwwgooyo", ".oyggkkwkkggyo.", "..ogaawwwaago..", "...ogggggggo...", "....oogogoo....", "....o..o..o...."],
	"dream6": ["..ooo.....ooo..", ".oywyoooooywyo.", ".ogwwwwwwwwwgo.", "..owwwwwwwwwo..", ".owwkkwwwkkwwo.", ".owgaaaoaaagwo.", "..oyyyyyyyyyo..", ".oggywwwwwyggo.", ".ogggwwwwwgggo.", "..oggaaaaaggo..", "..ooo..o..ooo.."],
	"dream7": ["......oyo......", "....ooooooo....", "...ogaaaaago...", "..ogggggggggo..", "o.ogwwwwwwwgo.o", "ogogkkwywkkgogo", ".oggawwwwwaggo.", "..oggggaggggo..", "...oy..o..yo..."],
	"dream8": ["..o.........o..", "..oyoooooooyo..", "..ogggaaagggo..", ".ogggggygggggo.", ".ogwkkgggkkwgo.", ".ogyaawwwaaygo.", "..oogggygggoo..", "o.oggaaaaaggo.o", "ogogggggggggogo", ".ooo..ooo..ooo."],
	"dream9": [".......o.......", "......oyo......", ".....oyyyo.....", "oooooyyyyyooooo", ".oyyywwwwwyyyo.", "..oywkkwkkwyo..", "...oywwwwwyo...", "..oyyyygyyyyo..", "..oyyogggoyyo..", ".oyo..ooo..oyo."],
	"dream10": ["...o..oyo..o...", ".o.yooyyyooy.o.", ".oyyyayyyayyyo.", "ooyggygggyggyoo", ".ogggaaaaagggo.", "oggowkkwkkwoggo", ".oggywwwwwyggo.", ".oygggggggggyo.", "oyyoggaaaggoyyo", ".ooogggggggooo.", "...ooo.o.ooo..."],
	"dream11": [".ooo.oo.oo.ooo.", "ogggooyoyoogggo", "ogaogggggggoago", "ogoggaaaaaggogo", ".ogawkkwkkwago.", "..ogawwwwwago..", "..oggyyyyyggo..", ".ogggwayawgggo.", ".ogggaaaaagggo.", "..oo..ooo..oo.."],
	"dream12": ["..oo...o...oo..", "..oyoooooooyo..", "..owyywwwyywo..", "...owwwywwwo...", "..owykkwkkywo..", "..ogwwwawwwgo..", "...oyyyyyyyo...", "..oggayyyaggo..", "..oggggaggggo..", ".ooggogggoggoo.", "...oo..o..oo..."],
	"dream13": [".......y.......", "....y.yyy.y....", "..y.yyyyyyy.y..", "..oyyaaaaayyo..", ".oyagggggggayo.", ".oggwkkgkkwggo.", "..ogygaaagygo..", "...ogggggggo...", "....oyo.oyo....", ".....y...y....."],
	"dream14": ["...yyy...yyy...", "....oyyoyyo....", "...ooooooooo...", "..oagaaaaagao..", ".ogggggggggggo.", ".ogwkkgwgkkwgo.", "..oggayyyaggo..", "oooogggagggoooo", "oggogggggggoggo", ".oogggooogggoo.", "..ooo..o..ooo.."],
	"dream15": ["..y.y.....y.y..", "..yyy.....yyy..", "o..oyo...oyo..o", "oagooogggooogao", ".ogggaayaagggo.", "..ogaawwwaago..", "..oakkwwwkkao..", "...ogwwawwgo...", "..oggygygyggo..", "..oggaaaaaggo..", "...oo..o..oo..."],
	"dream16": [".....oyyyo.....", "...oogaaagoo...", "..oggaagaaggo..", ".oggwkkgkkwggo.", ".oggggaaaggggo.", ".ogwwgooogwwgo.", ".oowwgggggwwoo.", ".ogwgaaaaagwgo.", "ogggggggggggggo", ".ooogggggggooo.", "...ooooooooo..."],
	"dream17": ["...o..oyo..o...", "..oo.oyyyo.oo..", ".oyo.ogggo.oyo.", "oyyoogaaagooyyo", "oygggkkgkkgggyo", "ogoggywwwyggogo", "o.ooogggggooo.o", "...o.oyyyo.o...", "......oyo......"],
	"dream18": ["....y..y..y....", "....yyyyyyy....", "....ooooooo....", "...oagaaagao...", "..ogggggggggo..", "..owkkwwwkkwo..", ".ogggwwgwwgggo.", "oggygyyyyygyggo", ".ooggggaggggoo.", "..oggoogooggo..", ".oo..o.o.o..oo."],
	"dream19": ["......ooo......", ".....ogygo.....", "....ogggggo....", "....ogayago....", "...ogggggggo...", "..oyyyyyyyyyo..", "oooogggggggoooo", ".ooooooooooooo.", "...okyykyyko...", "...ogggggggo...", "..oo..ooo..oo.."],

	"frog": ["...ooo...ooo...", "..ogggo.ogggo..", "..owkggggkwo...", "..oggggggggo...", "...oaakkaao....", "..oggaaaaaggo..", ".ogggooooggggo.", "..ooo....oooo.."],
	"bug": ["....o...o....", "..ww.ooo.ww..", ".wwwoagaowww.", "..wogwkgoow..", "...oggggo....", "...oyyyyo....", "....oyyo.....", ".....oo......"],
	"crab": [".oo.......oo.", ".ogo.....ogo.", ".ogo.o.o.ogo.", "..oogkgkgoo..", "...ogggggo...", ".oogaayyagoo.", ".o.ooooooo.o."],
	"snail": ["....oooo.....", "...oyyyyo....", "..oyoaoyyo...", "..oyooyyyo.oo", "..oyyyyyo.oko", ".oogggaagggo.", "oggaaaaaaggo.", ".oooooooooo.."],
	"hedgehog": ["...o.o.o.....", "..oyoyoyo....", ".oygygygyoo..", ".oggggggawko.", "oggggggaaaako", ".oaggggaaaao.", "..oo.oo.ooo.."],
	"moth": ["oo.......oo", "oyoo.o.ooyo", "oyyyoogy y o", "oyawogowayo", ".oyogkgoyo.", "..oooa ooo..", ".oyyoaoyyo.", "..ooo.ooo.."],
	"seal": ["....ooooo....", "...ogggggo...", "..ogwggwggo..", "..ogkakkago..", "..ogaaayago..", "ogogaaaaago..", ".ogggggaaggo.", "..ooooggoooo."],
	"bird": ["....ooo.....", "...oyggo....", "..ogggwko...", "..oggggoyyo.", "ooggyaagoo..", ".ogyygaao...", "..oggggoo...", "...oy.oy...."],
	"jelly": ["...y.y.y...", "...oyyyo...", "..ogggggo..", ".ogwkggkwo.", "oggggaagggo", ".oaoaoaoao.", "..og.og.og.", "..o...o..o."],
	"mouse": ["..ooo..ooo...", "..oygoogyo...", "...oggggo....", "..ogawkwgo...", "..ogaakkaoo..", "..oggaaaggo.o", "...oooooo.oo."],
	"owl": [".oo.....oo.", ".ogooooogo.", "..gygggyg..", ".ogwwgwwgo.", ".ogkwyw kgo.", "..ogaaago..", "..oggaggo..", "...oy.oy..."],
	"fox": [".oo......oo.", ".oyo....oyo.", ".oygoooggyo.", "..ogwwgwgo..", "..ogkggkgo..", "...oaakao.o.", "...oggggoyo.", "..ooggaayyo.", "...oo..ooo.."]
}
var textures: Dictionary = {}
var outfits: = preload("res://district_sprites.gd").new()



func costume(g, id: int) -> int:
	if id >= 20: return -1
	if id >= 10: return id + 10 if g.districts.k >= 20 else id
	return id if g.districts.k >= 10 and g.districts.k < 15 else -1

var sky: = preload("res://highlands.gd").new()
func profile(id: int) -> Array: return sky.profile(id - 40) if id >= 40 else PAIRS[id / 2][id % 2]

func texture(id: int) -> ImageTexture:
	if id >= 40: return sky.sprite((id - 40) / 2, 1 + id % 2)
	if id >= 10 and id < 20: return outfits.texture(id)
	if textures.has(id): return textures[id]
	var data: = profile(id)
	var colors: = {"o": Color("32293f"), "g": Color(data[3]), "a": Color(data[3]).lightened(0.42), "y": Color(data[4]), "w": Color("fff2db"), "k": Color("292438")}
	var rows: Array = SHAPES[data[1]]
	var img: = Image.create_empty(16, 12, false, Image.FORMAT_RGBA8)
	for y in range(rows.size()):
		var row: String = rows[y]
		for x in range(row.length()):
			if colors.has(row[x]): img.set_pixel(x + (16 - row.length()) / 2, y + 11 - rows.size(), colors[row[x]])
	textures[id] = ImageTexture.create_from_image(img)
	return textures[id]

func draw(g, e: Dictionary, pos: Vector2, left: bool, lean: float, flash: bool):
	var id: int = e.familiar
	var t: float = g.anim_time + e.p.x * 0.003
	var wave: = sin(t * 5)
	var beat: = absf(wave)
	var lift: = 0.0
	var drift: = 0.0
	var stretch: = Vector2.ONE
	match id:
		0:
			lift = 12 * pow(maxf(0, wave), 1.3)
			stretch = Vector2(1 - wave * 0.07, 1 + wave * 0.14)
		1:
			drift = sin(t * 4) * 5
			lift = 10 + sin(t * 8) * 4
		2:
			drift = wave * 4
			lean += sin(t * 10) * 0.12
		3:
			stretch.x += 0.12 * wave
			lift = 2 + 2 * wave
		4:
			lean += 0.15 * wave
			lift = beat * 5
		5:
			lift = 9 + wave * 4
			stretch.x += 0.17 * sin(t * 16)
		6:
			lift = beat * 6
			stretch.y -= 0.13 * (1 - beat)
		7:
			lift = 12 + sin(t * 3) * 5
			lean += cos(t * 3) * 0.17
		8:
			lean += 0.11 * wave
			stretch.y -= 0.16 * maxf(0, wave)
		9:
			lift = 8 + wave * 6
			stretch = Vector2(1 + 0.1 * cos(t * 5), 1 - 0.12 * cos(t * 5))
		10:
			lift = absf(sin(t * 10)) * 4
			drift = roundf(wave * 2) * 2
		11:
			lift = 7 + 3 * beat
			lean += sin(t * 14) * 0.09
		12:
			lean += 0.18 * wave
			stretch.x += 0.1 * beat
		13:
			lift = 9 + cos(t * 8) * 5
			lean += sin(t * 4) * 0.24
		14:
			drift = sin(t * 3) * 4
			stretch = Vector2(1 + beat * 0.1, 1 - beat * 0.13)
		15:
			lean += 0.15 * roundf(wave)
			lift = 9 + beat * 3
		16:
			lift = 9 * beat
			stretch.x += 0.1 * wave
			lean += cos(t * 5) * 0.13
		17:
			lift = 8 + wave * 4
			drift = cos(t * 5) * 6
		18:
			drift = 3 * signf(wave) * beat
			stretch.y += 0.12 * cos(t * 10)
		19:
			lift = 7 + 7 * maxf(0, cos(t * 4))
			lean += roundf(sin(t * 4) * 2) * 0.09
		_:
			if id % 2 == 1:
				lift = 8 + sin(t * 6) * 4
				drift = cos(t * 4) * 3
				lean += wave * 0.09
			else:
				lift = beat * (3 if e.type in ["Knight", "Golem"] else 7)
				stretch = Vector2(1.08 - beat * 0.1, 0.89 + beat * 0.14)
	var look: = costume(g, id)
	var scale_factor: = 4.1 if e.elite else 3.25
	if look >= 0: scale_factor = 3.9 if e.elite else 3.05
	elif id < 10: scale_factor = 4.8 if e.elite else 4.0
	if e.get("freeze", 0) > 0:
		lift = 0
		lean = 0
		drift = 0
		stretch = Vector2.ONE
	g.upright98((pos + Vector2(drift, 0)).round(), lean, Vector2(-1 if left else 1, 1) * stretch)
	var blinking: bool = look >= 0 and e.get("freeze", 0) <= 0 and fposmod(t + e.p.y * 0.014, 3.15) < 0.14
	var art: = outfits.texture(look, blinking) if look >= 0 else texture(id)
	var size: = (Vector2(15, 15) if id >= 40 else art.get_size()) * scale_factor
	g.draw_target.draw_texture_rect(art, Rect2(Vector2( - size.x / 2, - size.y - lift), size), false, Color("ffadc6") if flash else Color.WHITE)
	if e.elite:
		g.draw_target.draw_colored_polygon(PackedVector2Array([Vector2(-7, - size.y - lift), Vector2(0, - size.y - lift - 6), Vector2(7, - size.y - lift)]), Color("ffd076"))
	g.transform83(Vector2.ZERO)

const DREAM_START: = 20

func approach(id: int, direction: Vector2, distance: float, time: float) -> Vector2:
	if distance > 410: return direction
	var phase: = time * 4.0 + id
	if id >= 40:
		if id % 2 == 1 and distance < 205: return direction.orthogonal() * sin(phase * 0.6) - direction * 0.22
		if id < 60: return direction.rotated(0.72 * sin(phase * (0.55 + 0.1 * (id % 5)))) * (1.35 if cos(phase) > 0 else 0.86)
		return direction.rotated(0.62 if sin(phase) > 0 else -0.62) * (1.72 if sin(phase * 0.72) > 0.35 else 0.65)
	if id % 2 == 1:

		return direction.rotated(sin(phase) * 0.85) if distance > 180 else direction.orthogonal() * cos(phase)
	match (id - DREAM_START) / 2:
		0, 5: return direction * (1.5 if sin(phase) > 0.3 else 0.65)
		1, 6: return direction.rotated(0.88 * sin(phase * 1.6))
		2, 7: return direction.rotated(0.8 if distance > 125 else -0.38)
		3, 8: return direction * (1.65 if distance < 140 else 0.82)
		_: return direction.rotated(-0.75 if distance > 100 else 0.35)


const VOLLEYS: = [
	[[0, 285]], [[-0.22, 185], [0.22, 185]], [[0, 155], [0, 265]],
	[[-0.12, 240], [0.12, 240]], [[-0.42, 165], [0, 190], [0.42, 165]],
	[[-0.32, 210], [0, 280], [0.32, 210]], [[-0.16, 255], [0.16, 255], [0, 145]],
	[[-0.46, 180], [-0.15, 205], [0.15, 205], [0.46, 180]],
	[[-0.25, 270], [0, 180], [0.25, 270]],
	[[-0.65, 160], [-0.32, 190], [0, 240], [0.32, 190], [0.65, 160]]
]

func cast(g, enemy: Dictionary, aim: Vector2):
	var district: int = (enemy.familiar - DREAM_START) / 2
	var element: int = profile(enemy.familiar)[5]
	var pattern: Array = []
	if district < 10: pattern = VOLLEYS[district]
	else:
		var n: = 2 + district % 4
		for j in n:
			var arc: float = (j - (n - 1) * 0.5) * (0.18 + 0.06 * (district % 3))
			pattern.append([arc if district < 20 else arc * 0.65, 171 + district % 5 * 11 + 24 * j])
	enemy.clock = 2.1 + 0.26 * pattern.size()
	for shot in pattern:
		g.shots.append({"p": enemy.p, "v": aim.rotated(shot[0]) * shot[1], "life": 2.7,
			"r": 5.0, "damage": 5.0 * enemy.get("force", 1.0) * (1.65 if enemy.get("elite", false) else 1.0), "color": g.COLORS[element], "hostile": true, "shape": "Bolt", "element": element})
