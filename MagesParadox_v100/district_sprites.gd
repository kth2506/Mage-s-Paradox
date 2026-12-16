extends RefCounted




const DESIGNS: = [

	["45b7a0", "ffaea8", "yy..yy ywwyywwy ywywwywy yyyyyyyyy .aggg.ggga. ageeggaeea ageeggaeea ggrwwwwrgg gdwwkkwwdg .ggwwwwgg. yy.gddg.yy"],
	["53cde3", "ffe784", "y...y g.g aaaaa .awggggga. awggyyyggga awgyeweygga aggyeweygga .aggyyygga. agwwywwga agyyyga ygddy .y."],

	["ed7679", "82e7cb", "y.....y yyy...yyy .yy.y.y.yy. .yyyyyyy. aag..ggggg..gaa aggggawwwagggga dg.gegggeg.gd .g.rgggr.g. .agggwwwggga. gd.ggddgg.dg d..d..d..d"],
	["ae7dac", "ffad7e", "y yyy ygygy yagdgy .yaggyggy. .yaagggygy..g.g yyggyygyy.ggg .gddggdgaaewge agggygggggrwga dgggaaaagggd .ddddddddd."],

	["688cd5", "ffd379", "wwwwwww .wwyww. .yyyyyyy. ..ag.ag.ag. .aaaggaagga. .agggwwwwwgg. aggggwewwweg. .dgggwewwwegy .dgddwrwwrwg gggdwwwwgd ddd..dd."],
	["49b8cc", "ffe1ab", "g.........g ag...y.y...ga aag...g...gaa waag.aga.gaaw wwaagggggaaww .yyyyeweyyyy. ..aggewegga.. .gwwgygygwwg. gay.ggg.yag gd..ydy..dg d...y...d"],

	["7376cc", "82ffee", "....yy .ag..wy .ag...y ggggggg .agaaaggg. agewgggwega agewgggwega ggrwwkwwrgg ggwwwwwwgg .daggwwwggad. .dgddgggddgd. dd...dd"],
	["749cde", "6ffcea", "y..y .gyygy. .aaggg. .agwwggg. a..agewwwgyyy aagggwwwwgyy .agyggwwwgg. dgayyggwwg .ggddggg. y..y"],

	["7b94d5", "ffe293", "y.y.y yyyyyyy aawaaaaga awgggggggga awggyyggggga .aggywwyggga. g.aggyygggag.g gg.dgdddgdd.gg gg.gewggweg.gg .dgggrwwrgggd. dg.gddd g.gd"],
	["be91ed", "ffd586", "y..y..y yyyyyyyyy .wyyyyyyw. aaaaaaa awagggggga aggwwwwwggga ggyewwwewygg dgyewwwewygd .gyywwyyyg. wy.y.y.yw .g.y.g.y.g. d...d"],

	["c69063", "ffd364", "yy.yy y.y.y yyy .aaa.y.aaa. agyyaggayyga agyggggggyga .dgaawwwaagd. .ggwewwwewg. g.ggrwwkwrg. .ggdgywwygd. .ddggyyyygg. ddd..ddd"],
	["619ac6", "ffd685", "y y.g.y .yyyyyyy. yygggagggyy yaggwwwwwggy .gyyewwweyyg. .gyyewwweyyg. yawagggggaway yygggygggyy .dggyyggd. dy...yd y...y"],

	["be5147", "ffba4b", "y .y.ay.y. ya.ywy.ay aayawawyyaa .ygagayagggy. .agggyyggggg. .gggwwwwwwwgg gggggewwweg. ggdggrwwywrgg .dgddwwwwwgd. dgdd..ddgd"],
	["df6963", "ffd47d", "y.........y yy.......yy ywy..a.a..ywy .ywyg.g.gywy. gyyygggggyyyg .gaagewwegaag. .gyygerregyyg. .dgaygggyagd. agy.ydy.yga yg...y...gy g.........g"],

	["57bba8", "ffcb85", "...aaa.. aaggggga .aggggggga. agwwgggwwga agewwgwwega agewwgwwega ggrwwywwrgg .yyagggggggayy. ywwygygyywy ywwywwywwy dyygggggyyd"],
	["6da8ce", "85f6d1", "y....y yya..ayy .yyaggggayy. agggayagggga gywwwgwwwyg gwwewywewwg gwwewywewwg .ggwwywwgg. gdgyyyyygd .dggyagggd. y..y"],

	["a477d1", "ffd58f", "y.......y yy.....yy yagy.y.ygay .agggggggga. .dgaggyggagd. .ggwwgggwwgg. .agewwgwwega..y .ggrwwkwwrgg.yy .dgwwwywwwgagy .gdyyyyydgd. dgg...ggd"],
	["8c73ce", "ffdd8a", "yy yyyy.y. .yyyyagg. .yaaagggga. ygagggggggg .ygggegggegg. .yyggewwwegg. ggyywwyygg .dggyyyyggd. g.ggg.ggg.g y.g.y.g.y .d...d."],

	["788cda", "ffd479", "y .yyyyy. .ywwwwwy. ay.ywwkwwy.ya gy.ywwkkwy.yg gggyyyyyyyggg .dgagggggagd. .g.gewggweg.g. .g.grwwwrg.g. dg.gddddg.gd d..d..d..d"],
	["86afe3", "ffca72", "y yyy .gyg. .ggggg. .aagwwgg. .ggwewgyyy a.ggwwggyy aagagygygg .aggywwyg. dgagykygd .dggyyygg. y..y"],

	["df9b71", "80f5db", "aaa...aaa agga.agga agaggggaga .ggyyyyygg. .gyyyyyyyg. .gwwwwwwwg. .gwewwwewg. .gwerrrewg. yyyggyyyyygg .yyydgyyydg. ggdd..ddgg"],
	["4bb8b0", "ffda76", "yy ywwy ywwy y.yyyy.y ygggygggy agggyygggga .agwewwwewga. .agwewwwewga. gygggydgggyg ygdygydgydgy .ygdgdgdgy. g..y..g"],

	["b66449", "ffcc78", "yy..yy..yy ygyygyyygyy .yaggggggay. ..aggyyygga.. .aggydggyggy. ggagygggygagg .dgagyyyggd. .ggygewwegagg .dggggyyggggd. ydy.dyd.ydy"],
	["cb7548", "ffe07b", "aaa.......aaa ayay..y..yaya .aygayyyagya. .aygywyywygya. yyaagygggyaayy .ggygewwweygg. ddygerrreygdd .ayagggggaya. yy.dgggd.yy y...y...y"],

	["df7972", "fff198", "gyyyg .yaawwy. .ayggggya. .aggggggga. ggwwwgwwwgg ggewgggwegg .ggrwwywwrgg. yyyggyyyyygg .y.yagggggay. .dggwwwwwggd. .ddgggggdd. gd..dg"],
	["b7578f", "ffb673", "y......y yy.yyyy.yy yyyaaaayyy .yyggggggyy. .agwwggwwga. agwweggewwga .gwweyewwg. .gywwywwyg. dgyyyyyygd ygdgwwgdgy .yygddgyy. y..y"],

	["6bb789", "ffda69", "y.....y gy..g..yg gygygygyg .aggggggga. .dgawgggwagd. .ggwegggewgg.y .ggwewwwewgg.ay .dgrwwkwwrgagy .gyyyyyyygyg. ggyyyggggd .gd..dg."],
	["62caba", "ffc875", "yy yyyy .yywwyy. yyyywwyyyy .yywwwwyy. .agyyyyyga. aagggggggaa aggewgggwegga .dgewgggwegd. ggyyyyyyygg y.g.g.g.y g.y.y.g"],

	["a878dc", "ffda7e", "y.y.y yywywyy y..yyyyy..y yay.ygy.yay ygyagggggaygy ggagwwwwwgagg .gggewwweggg. .dygerrregyd. .gygyyygyg. dgggdydgggd d..d.d..d"],
	["a186ea", "ffe192", "yyyyyyy y..y..y ygaagy .ayyyga. agggggga .gwwywwg. .ggweweggyyy .gywwkwwgyy ggyyyyyyygg .aggyyygga. .dgyyygd. yg..gy"]
]

var cache: Dictionary = {}



func texture(index: int, blink: = false) -> Texture2D:
	var key: = 2 * index + int(blink)
	if cache.has(key): return cache[key]
	var art: Array = DESIGNS[index]
	var body: = Color(art[0])
	var ink: = Color("201a36")
	var colors: = {"a": body.lightened(0.48), "g": body, "d": body.darkened(0.29),
		"y": Color(art[1]), "r": Color("f78599"), "w": Color("fff4dc"), "k": ink, "e": ink}
	var rows: PackedStringArray = art[2].split(" ")
	var img: = Image.create_empty(18, 15, false, Image.FORMAT_RGBA8)
	for contour in [true, false]:
		for i in rows.size():
			var row: = rows[i]
			for j in row.length():
				var ch: = row[j]
				if ch == ".": continue
				var x: = j + (18 - row.length()) / 2
				var y: = i + 14 - rows.size()
				if contour:
					for v in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
						img.set_pixel(x + v.x, y + v.y, ink)
				else:
					if blink and ch == "e" and i + 1 < rows.size() and rows[i + 1].contains("e"): ch = "w"
					if blink and ch == "y" and (i + j) % 5 == 0: ch = "w"
					img.set_pixel(x, y, colors[ch])
	cache[key] = preload("res://region_art.gd").finish(img, 1 if index < 10 else 2)
	return cache[key]
