extends "res://lantern_mobs.gd"

var reef: = preload("res://reef_sprites.gd").new()
var clocks: = preload("res://clock_sprites.gd").new()
const FEET: = 41
const UNIT: = 4
const FROG: = 0
const SHELL: = 1
const MOTH: = 2
const PONY: = 3
const NEWT: = 6
enum {IDLE, INHALE, WINDUP, STRIKE, QUENCHED}

func pose(g, id: int, winding: bool, release: float) -> int:
	if id == 4 or g.reef_net.live(g): return reef.pose(g)
	if id in [5, 7, 8, 9] or g.clockfall.live(g): return clocks.pose(g)
	if g.boss_exposure > 0: return QUENCHED
	if g.seal_locked:
		if id == FROG:
			var s = g.island_seal
			if s.linked: return QUENCHED
			if s.committed: return WINDUP if s.clock > s.reef.LASH else STRIKE
		elif id == SHELL:
			for m in g.boss_counter_regions:
				if not m.has("surge"): continue
				if m.active and m.duration > 0: return STRIKE
				if not m.active and m.warning < 0.56: return WINDUP
		elif id == MOTH:
			if g.island_seal.linked: return WINDUP
			if g.island_seal.charge > 0: return STRIKE
		elif id == PONY:
			var sea = g.island_seal
			if sea.charge > 0: return STRIKE
			if sea.reef.ready(g, sea) and g.double_recharge <= 0: return WINDUP
		else:
			if g.island_seal.linked: return QUENCHED
			if g.clock_echo.left > 0: return STRIKE
			if g.island_seal.clock > 0.8: return WINDUP
	if release > 0: return STRIKE
	if winding: return WINDUP
	return INHALE if sin(g.anim_time * 4.0) > 0 else IDLE

func texture(id: int, frame: int) -> ImageTexture:
	if id == 4: return reef.texture(id, frame)
	if id in [5, 7, 8, 9]: return clocks.texture(id, frame)
	var key: = id * 5 + frame
	if not cache.has(key):
		var im: = Image.create_empty(50, 44, false, Image.FORMAT_RGBA8)
		if id == FROG: frog(im, frame)
		elif id == SHELL: shell(im, frame)
		elif id == MOTH: moth(im, frame)
		elif id == PONY: pony(im, frame)
		else: newt(im, frame)
		cache[key] = outlined(preload("res://keeper_details.gd").new().decorate(im, 5 + id, frame))
	return cache[key]



func frog(im: Image, frame: int):
	var cast: = frame == STRIKE
	var held: = frame == QUENCHED
	var puff: = frame == WINDUP
	var rise: = 2 if puff else int(frame == INHALE)
	layer(im, 2, 28, [
		"....eeeee",
		"..eezzzeeeennnn",
		".eeyyzzzeeeennnnnn",
		".eyzzzeeeeeennnnnnnnn",
		"ezzeeeeeennnnnnn",
		"eeeeennnnnnnn",
		"ennnnnnnn",
		"nnnnnnnn",
		".nnnnnnnnnnnn",
		"...nnnnnnnnnnn"])
	layer(im, 10, 24, [
		"....eeennnnnnnn",
		".eezzzzzzzzzeee",
		"ezzzzzzzccccccc",
		"ezzzzzcwwwwwwww",
		"ezzzzcwwwwwwwww",
		"eezzzcwwwwwwwww",
		"eezeecwwwwwwwww",
		"eeeencwwwwwwwww",
		"eeennbcwwwwwwww",
		"neennbccccccccc",
		".nennbbcccccccc",
		"..nnnnbbbbbbbbb",
		"....nnnnnnnnnnn"])
	layer(im, 3, 35, [
		"....ennn..eeeennn",
		"..ezzzeennezzzeenn",
		".ezzyzzeeeyzyyzzze",
		".zeeeeenneezeeeeeen",
		".nn.nnn.nneennnennn",
		"..........nnn.nnn.n"])
	layer(im, 7, 26, [
		"nnneezzeeeeeeeenng",
		".nezyyzzzzeennnnGG",
		"..nezzzeennnnenggg",
		"....nnnennneezgwwg",
		".......nnnzzeegggG",
		"..........nennnGGG"])
	layer(im, 4, 13 - rise, [
		".....eeeeeeeeee",
		"...eezzyyyyzzzzeeeeee",
		"..ezyyyyyyyyyyyzzzzzz",
		"..ezyyyyyyyyyyzzzzzzz",
		".ezyyyyzzzzzzzzzzzzzz",
		".ezzyzzzzzzzzzzzzzzzz",
		"ezzzzzzzzzzzzzzzzzzzz",
		"ezzzzzzzzzzzzzzzzzzzz",
		"ezzzzzzzzzzzzzzzzzeez",
		"ezzzzzzzzzzzzzzzzzzzz",
		"eezzzzzzzzzzzzzzzzzzz",
		"nezzeezzzzccccccccccc",
		".neezzzzcwwwwwwwwwwww",
		"..neeezcwwwwwwwwwwwww",
		"....nebcwwwwwwwwwwwww",
		"......nbccccccccccccc",
		".........nbbbbbbbbbbb"])
	layer(im, 6, 10 - rise, [
		"....eeeeee",
		"..eezyyyyyze",
		".ezzyyyyyyyzz",
		".ezyyccccccyzze",
		"ezyycwwwwwwczze",
		"ezycwwwwwwwwcze",
		"ezycwwwwwwwwcze",
		"ezccwwwwwwwwcze",
		"ezccwwwwwwwwcz",
		".ezzccwwwwccz",
		"...ezzzzzzzz"])
	if held:
		layer(im, 10, 15, [".kk...kk", "..kk.kk.", "...kkk..", "..kk.kk.", ".kk...kk"])
	else:
		layer(im, 11, 14 - rise, ["..xxxx.", "..xwwxx", "..xwwxx", "..xxxxx", "..xkki.", "...kkk."])
	if puff:
		layer(im, 2, 20 - rise, [".ezzyyyzzze", "ezyyyyyzzzzz", "ezyyhhhhhzzz", "ezzzhhhhrzzz", "nezzzzzzzzee", ".nneeeeeeenn", "...nnnnnn"])
	else:
		layer(im, 7, 21 - rise, [".hhhhh", "hhhhhhr", ".rrrrr"])
	if cast:
		layer(im, 17, 22, ["...nnnnn", "..nxdddx", ".nxRRRRR", ".nxRrrrr", "..nrrrrr", "...nGGGG"])
	elif held:
		layer(im, 21, 23, [".xxx", "xRRR", "xRRR", ".xxx"])
	else:
		layer(im, 18, 22 - rise, ["x.....x", ".xxxxx."])

	layer(im, 11, 7 - rise, ["........nggggg", "...eennngggggg", ".eezzzzzzzzeee", "ezzzzzyyyyyzzz", ".eeeezzzzzzzzz", "....nnneeeeeee", "........nnnnnn"])
	layer(im, 17, 3 - rise, [".......w", "g.....wg", "wg...ggg", "ggg.gggg", "gGgggcgr", ".gggcgrh", ".GgggGgr", "..GGGGGG"])
	for y in range(1, 42):
		for x in range(1, 25):
			im.set_pixel(49 - x, y, im.get_pixel(x, y))
	layer(im, 9, 6 - rise, ["..w...h", "..wh.hh", "hhwhhhw", ".hgggr", "..rrr"])


func shell(im: Image, frame: int):
	var rise: = int(frame == INHALE) + 2 * int(frame == WINDUP)
	var drop: = int(frame == STRIKE)
	var y: = 6 - rise + drop
	for x in [11, 29]:
		layer(im, x, 34, ["..fffff", ".foottoo", "foootttto", "oot...ttt", "ttt....tt", "kk.....kk", "kk.....kk"])
	layer(im, 10, y, [
		"............ccccc", ".........ccwwwwwccb", ".......ccwwchhhhcbbb", "......cwcccrRRrrhcbbb",
		"....ccwchrrhcccchrrhba", "...cwwchrcwwwwwwwchrRba", "..cwwchrhwwhrrrhhwcbrRba",
		"..cwchrhcwrRaaaaRcccbrRab", ".cwchrrcwrRahhhhrRbcbrRab", ".cwchrhcwrRhcwwchRbchrRabb",
		".cwchRbcwrhhwcrhcRbcbrRabb", ".cwchRbcwrRccbrhrRbhRRaabb", "cwchhRbbchrrrRrRabbRRaabbbb",
		"cwchhrrbbchhhhhbaaRRaabbbba", "ccchhrRrabbbaaaaRRraabbbbaa", "bcchhrrRRrrrrRRRraabbbbaaaa",
		"abbcchhhrrrrrrhhaabbbbaaaam", "aabbccchhhhhccccbbbaaaammmm", "maaaabbbbbbbbbbaaaaammmaamm"])
	layer(im, 19, y - 1, [".gg...gg", ".gcgggcg", "ggccccggg", ".GGgggGG", "...gGg"])
	layer(im, 9, 23 - rise, [
		"...gggggggggggggggggggggg", "..gwggggccccccwccccggggggg",
		".ggGGGgggggggggggggggGGGGgg", "ggGoooffffffffyyyyffffoooGgg",
		".GtoffyyyyyyyyyyyyyyyyyfooG", "..offyyyyyyyyyyyyyyyyyyyfoo",
		"..ofyfffxxffffffffxxffffyfo", "..ofyyffwxffffffffwxfffyyfo",
		"..ofyyffxxffffffffxxfffyfoo", "..offhhrfffffxfxfffffrhhfoo",
		"...ooffffffffxxfffffffoooo", "....tooooooffffffffoooott",
		".....tttooooogggooooott", ".......tttttgwggttttt", "............GGG"])
	if frame == QUENCHED:
		for eye in [16, 26]: layer(im, eye, 29, ["xffx", "fxxf", "xffx"])

	layer(im, 20, 2 + drop, ["..yyy", ".ywwyf", "fywyff", ".fffo", "..oo"])
	for x in [2, 36]:
		var offset: = 0 if x == 2 else 1
		var top: = 20 + offset - rise * 3 + drop * 6
		layer(im, x + 1, top + 5, ["..ooooff", "..oyyfffoo", ".oyfffoooto", "ofyyfoottt", "fooffott", "ooott"])
		layer(im, x, top, ["....ccg", "...gwwgg", "..gGGGGGg", "..gwggggG", "..gwggggG", "..gcggggG",
			".gwcggggGG", "gwccccccggG", "GGGGGGGGGGG", "....GgG", ".....G"])
		if frame == STRIKE:
			layer(im, x, top - 6, [".y......y", ".fy....yf", "..o....o"])

func flame(im: Image, x: int, y: int, cold: bool):
	var rows: = [".....r", "....rr...r", "..r.rhr..r", "..rrhgrrr", "..rggghr.r", ".rrgwgggrr", "rrgwwcgggr", "rggwwccggr", ".RggccggR", "..RRGGRR"]
	if cold:
		for i in rows.size():
			rows[i] = rows[i].replace("R", "t").replace("r", "o").replace("h", "f").replace("g", "y").replace("G", "f")
	layer(im, x, y, rows)

func newt(im: Image, frame: int):
	var cold: = frame == QUENCHED
	var rise: = int(frame == INHALE) + 2 * int(frame == WINDUP)
	var lean: = 2 * int(frame == STRIKE)
	var y: = 14 - rise + int(cold) * 2
	layer(im, 29, 22 - rise, [
		"..........rrr", "..........gGrg", "..........Gogg", "..........foog", "..........ffot",
		".........ffoot", ".........foot", "........tfoot", "......tffoot", "...ttffooot",
		"tfffoooott", "oooootttt", "ttttt"])
	flame(im, 36, 14 - rise * 2, cold)
	for x in [12, 26]:
		layer(im, x, 34, [".oooooot", "offooott", "foooottt", "oootttt", "ootttt", "yfyfoott", "ootttttt"])
	layer(im, 14, 26, ["..fffffoooooooo", "..ooccccccccooooo", "..ocwwwwwwcccfoooot",
		".ooccwwwwwccccfoooot", "oofccwwwwwcccbboooot", "oofcccccccccbbbooot",
		"tooffcccccbbbboooott", "tttooffbbbbooooott", "..tttoooooooott", "....tttttttt"])
	layer(im, 10 - lean, 27 - rise, ["ggggggggggrrrrgggggg", "GGGGGggggrhggRggggGGG", "..GgggggrgwcgRggggG", ".........rggR"])
	for x in [7 - lean, 29 - lean]:
		layer(im, x, 29 - rise, ["..fffoo", "..yffoo", ".yffoot", "ffooot", "oooott", "yfyftt", "otott"])
	layer(im, 7 - lean, y, [
		"...ffff........ffff", "..fyfffyyffffffyyyfff", "..fyfyyyyyyyyyyyyyyfff",
		".ofyffooooooffffyyyyyfoo", "ofyooxxxooooffffoxxxffooot", "ofooxwwxxoooffffxwwxxffooot",
		"ofooxgxxxoffffffxgxxxffooot", "ofyfoxxxofffffffoxxxfffyfoo",
		"offhhrfffffffffffoffrhhyfoo", "ooffffxwwxxxxxxwwxfffffooo",
		".ooffccwxrrrrrrxwcccffooot", "..toocccchhhhhhccccccoot",
		"....tttccccccccccbboott", ".......tttbbbbbbtttt"])
	for side in [-1, 1]:
		for i in 3:
			var x: int = 17 - lean + side * (12 + i % 2) - 2
			layer(im, x, y + i * 3 - 2, ["..rr", ".rhgr", "rgggGr", ".rGR"])
	flame(im, 15 - lean, y - 9, cold)
	if frame == STRIKE:
		layer(im, 14 - lean, y + 10, ["wxxxxxw", "xxxxxxx", "xrrrrrx", ".hhhhh"])
	if cold:
		for x in [11, 23]:
			layer(im, x, y + 4, ["ooooo", "offfo", "xxxxx", "offfo"])



func moth(im: Image, frame: int):
	var folded: = frame == WINDUP
	var dizzy: = frame == QUENCHED
	var lean: = 3 if folded else (2 if frame == INHALE else 0)
	var y: = 6 + int(dizzy) * 5 - int(frame == STRIKE) * 3
	layer(im, 5 + lean, 22, [
		".........vvvppp",
		"......vppillllpp",
		"....vplLLLLLlllp",
		"...vplLllppplllp",
		"..vplLllpvvvpllp",
		".vplLllpvlLlvlp",
		"vplLllpvllwllvp",
		"vplLlppvlLwLlvp",
		".vpllpvvllwllvp",
		"..vppvsvvlLivvp",
		"...pssvvvvppvp",
		"...pivvppppvp",
		"..plivvvvvvv",
		"..pLp..vvi",
		".plp...vi",
		".gg....g"])
	layer(im, 2 + lean, y, [
		"ppp",
		"pLLlllp",
		"plwwLLllpp",
		"plwwLLLlllp",
		"plLLllllLlllp",
		"vplllppplllllp",
		"vpllpvvvvpplllp",
		"vplpvvvsvvvplllp",
		"vplpvvkgkvvvpllip",
		"vplpvskwksvvpppllp",
		"vplpvkgwgkvvvvpillp",
		"vplskgwwwgksvvvpillp",
		".vllvkgwgkvvvvvvpiip",
		".vpllskwksvvvppvviip",
		"..vpllvskvpppllpvvip",
		"...vplLLlllllllpvvvp",
		"....vpppppppiiipvvv",
		"......vvvvvvvppppv"])
	var top: = 14 + int(dizzy) * 3 - int(folded)
	layer(im, 20, 27, [".vvvpp", "plllLL", "vppppp", ".illll", ".vpppp", "..iggg", "..psss", "...ppl", "....pp"])
	layer(im, 15, top, [
		"......llLL",
		"....lLLwww",
		"...lLwwwww",
		"..LLwwwwww",
		".LwwwwwwLw",
		".Lwwssskkk",
		"Lwwskkkkdd",
		"Lwwskkdddd",
		"Lwwskkdddd",
		".Lwskkkddd",
		".lLwsssskk",
		"lLwwwwwwww",
		".LlLLwwwwL",
		"..lLLlLLll",
		"...llplppp"])
	layer(im, 14, top - 10, [".gg", "gwgg", ".ggg", "...p", "....p", "....lp", ".....lp", ".....lp", "......lp", "......plp", ".......llp"])
	if dizzy: layer(im, 20, top + 6, ["w.w", ".w.", "w.w"])
	elif folded: layer(im, 20, top + 7, [".gg", "g.."])
	else: layer(im, 20, top + 6, [".ww", ".yw", ".ff"])
	layer(im, 16, top + 11, ["..vpp", "..pLLl", ".lwwLl", "..llip"])
	for j in range(1, 42):
		for x in range(1, 25):
			im.set_pixel(49 - x, j, im.get_pixel(x, j))
	layer(im, 22, top + 11, ["..gg", ".gwwg", "ggwwgg", ".gwwg", "..GG"])


func pony(im: Image, frame: int):
	var cast: = frame == STRIKE
	var dizzy: = frame == QUENCHED
	var lit: = frame == WINDUP
	var lift: = int(frame == INHALE) + 2 * int(lit)
	var x: = 11 - 3 * int(cast) + int(dizzy)
	var y: = 9 - lift + 2 * int(dizzy)
	var tail: = int(frame == INHALE) * 2
	layer(im, 22 + tail, 27, [
		"....tttooo",
		"...oofffft",
		"...ofyyffo",
		"...ofyyffo.....oo",
		"...ooyyyffo..offfo",
		"....ofyyyfffottyfo",
		"....oofyyyyfo.ofyo",
		".....tooffffo.offo",
		"......ttoooooffyo",
		"........oofffffot",
		"........tttooot"])
	layer(im, 28, 17 - lift, [".........g", "......gcwg", "....gccggG", "...gccggGh", "..gwwghhr", "..gcghrG", "..ghrrhg", "..hrggcgh", "..Ggchhhhr", "...Ghhrrr", "....GRR"])
	layer(im, 17, 18 - lift, [
		"......ottttooo",
		"....ooyyffooo",
		"...offyyffoo",
		"..offfyyffot",
		".ofyyffffoot",
		"ofyywwccffoot",
		"ofycwwccfffoo",
		"oyycwwccfffoo",
		"ofycwwccfffo",
		"oofycwwccffo",
		".toffcwcfffo",
		"..tooffffffo",
		"....tooofffo",
		"......ttoooo"])
	layer(im, x, y, [
		"..........oooffffo",
		"........offfyyyyyfoo",
		".......ofyyyyyyyyyffo",
		"......ofyywwyyyyyyyffo",
		".....ofyywwyyyyyyyyffo",
		".....ofyyyyyyyyyyyyyfo",
		"....ofyyyyyyyyyyyyyffo",
		"oo..ofyyyyyyyyyyyyyffo",
		"ffoofyyyyyyyyyyyyyfffo",
		"yfffyyyyyyyyyyyyffffo",
		"yfyyyyyyyyyyyyfffffoo",
		"yfffffyywwwyyfffffoo",
		"ooootocwwwwwwcffffo",
		"......occwwwwccffo",
		"........ooooffffo"])
	layer(im, x + 14, y + 9, [".hhh", "hhhhh", ".hhr"])
	if dizzy: layer(im, x + 9, y + 5, ["xx.xx", ".xxx.", "..x..", ".xxx.", "xx.xx"])
	elif cast: layer(im, x + 9, y + 6, ["...xx", ".xxxx", "xx"])
	else: layer(im, x + 9, y + 5, [".xxx.", "xwwxx", "xwwxx", "xxxxx", ".xkk."])
	layer(im, x + 7, y - 6, ["......gg", "g....gwg....g", "wg...gggg..gw", "ggg..gggg.ggg", ".gcggghhggcgG", ".GgcghwrhggG", "..GGggrrggG", "..gGGggggGG", "...GGGGGGG"])
	layer(im, x + 17, y + 2, ["....hcch", "...hccr", "..hccr", ".hccr", "hcccr", ".hhr", ".hr"])
	layer(im, 11, 23 - lift, ["..tt", ".fyfo", "ofyffo", ".offo", "..to"])
	var pearl_y: = 22 - lift + int(dizzy) * 2
	if lit: layer(im, 12, pearl_y, ["..gggg", ".gwwggg", "gwwwwwgg", "gwwwwwgg", "ggwwwggg", "ggggggag", ".ggggaa", "..aaaa"])
	else: layer(im, 12, pearl_y, ["..jjjj", ".jwwwwj", "jwwwwwwl", "jwwwwjjl", "jwwjjjil", "ljjjjiii", ".liiiiv", "..vvvv"])
	layer(im, 18, 24 - lift, ["....ooff", "..ooffyyf", ".offyyyyf", "ofyyfffoo", "offffooo", ".tooot"])
