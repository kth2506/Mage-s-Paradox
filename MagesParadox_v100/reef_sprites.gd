extends "res://keeper_sheet.gd"

enum {JELLY = 4, OTTER, KNIGHT, OCTOPUS, ANGLER}

func pose(g) -> int:
	if g.boss_exposure > 0: return STUN
	if g.reef_net.live(g):
		var m: Dictionary = g.boss_counter_regions[0]
		if m.has("returning"): return STUN
		return STRIKE if m.active else WINDUP
	if g.seal_locked or g.boss_clock < 0.48: return WINDUP
	return INHALE if sin(g.anim_time * 4) > 0 else IDLE

func paint(im: Image, id: int, f: int):
	var lift: = int(f == INHALE) + 2 * int(f == STRIKE) - int(f == STUN)
	match id:
		JELLY: jelly(im, f, lift)
		OTTER: otter(im, f, lift)
		KNIGHT: knight(im, f, lift)
		OCTOPUS: octopus(im, f, lift)
		ANGLER: angler(im, f, lift)

func pearl(im: Image, x: int, y: int):
	layer(im, x, y, ["..fff..", ".fyyyf.", "fywwyyf", "fywyfyf", "ofyyffo", ".offfo.", "..ooo.."])

func jelly(im: Image, f: int, l: int):
	var y: = 10 - l
	for i in 3:
		var x: = 8 + i * 6
		for j in range(14 - i % 2 * 4):
			var wave: = roundi(sin(j * 0.45 + i + l) * 2.3)
			layer(im, x + wave, y + 15 + j, ["vllp" if j < 7 else "vppy"])
	half(im, y, ["pppppp", "pllllllll", "pllLLLLlllll", "plLwwwLLllllll", "plwwwLLlllllllll", "plLLLlllvllvvllll", "plllllllLlvLLvllll", "pllllllllvllvllllll", "pllllllllvvvlllllll", "plllllllpllllllllll", "plpppplllllllllllll", "plpppppllllllrrrllll", "pvpppplllllllrrlllll", "vpllllllllllllllllll", "vvpppllllpppllplllpp", "kvvvppppvvvvpppvppvv", "..kvvvvvkkkvvvvkvvvk"])
	eyes(im, 13, y + 6, f)
	half(im, y - 6, ["....gg", "g...gwg", "gc.ggcg", "gggggcg", "Ggggwgg", "GGggggg", "GGGGG"])
	layer(im, 22, y + 10, ["x...x", ".xxx."])

func otter(im: Image, f: int, l: int):
	var y: = 10 - l
	half(im, 26, ["aaaabbbbb", "abbccccccccc", "abccccccccccc", "abccwwwwwwwww", "aabcwwwwwwwwww", "aabcwwwwwwwwww", "aaabcwwwwwwwww", "aaabbccccccccc", "aaaabbbbbbbbb", "aamaaaaaaaaa", "mmmmm......."])
	layer(im, 9, 36, [".aaaaaa", "abbbbbaa", "aaabaaaa", ".mmmmmm"])
	layer(im, 8, y - 3, ["..aaaaa", ".abbbbaa", "abcccbba", "abhrhhba", "abhhhhaa", "aabbbaa", ".aaaa"])
	half(im, y, ["bbbbbb", "bbccccbbbb", "bccccbbbbbbb", "bcbbbbbbbbbbbb", "abbbbbbbbbbbbbb", "abbbbbbccbbbccb", "abbbbbbbbbbbbbbb", "abbbbbbbccbbbbbb", "abbbbbbccccccccc", "abcccbbccccwwwww", "acccccccwwwwwwww", "acchhhccwwwwwwww", "acchhhccwwwwwwww", "abcccccccwwwwwww", "abbccccccccccccc", "aaabbbbbbbbbbbb", "aaaaaaabaaaaa", "tttoooooooo", "oooyyyyyyyyy"])
	eyes(im, 14, y + 6, f)
	half(im, y + 9, ["xxx", "xx", "x", "..x", "xx."])
	var h: = 25 - l - 3 * int(f == STRIKE)
	layer(im, 19, h, ["...ooooo..", ".ooyyyyyoo", "oyywwwyyyy", "oywwyyyyyf", "oywyyyyyff", "oyyyyyffff", "ofyyffffff", "ooffffffot", ".oooootttt", "..tttttt"])
	layer(im, 11, h + 2, ["..aaaabb", "abbbbcccb", "abbbccccb", "abbbccccb", "aaabbbba", ".maaaaa"])

func knight(im: Image, f: int, l: int):
	var y: = 9 - l + int(f == WINDUP)
	layer(im, 6, y - 6, ["..rr", "..rra", "..raa..aa", "a..ra.ara", "aa.ar.rr", ".arraar", "..rrra", "....ar", "....ra", ".....r"])
	half(im, 25, ["kktttttt", "ttttoooooo", "tooofffffffo", "tooffoggfoott", "tttofoGgGoott", "tttttoGgGoot", "tttttoGGGoott", "kttttooooottt", "kktttttttttt", "kkktttkkttt", "kt....kkk"])
	layer(im, 11, 35, [".ttttooo", "toooofff", "oyyyfooo", "ooooottt", "tttttttt"])
	half(im, y, ["ooooo", "offfffffoo", "ofyyyyfffooo", "ofyyyfffffffoo", "offfffofffffoo", "ooooooottttooo", "otttttkkkktttoo", "ttkkkxxxxxkkktt", "okkxxxxxxxxxxkk", "okkxxxxxxxxxxkk", "otkkxxxxxxxxxkk", "ottkkkkkkkkkkkk", "offfooottttttoo", "ofyyffoooooooff", "offfooooottttoo", "oottttttttttttt", "ttttttttttttt", "kkttttttttt"])
	layer(im, 15, y + 7, ["yyyy.", "yyffy", ".fffy", "..ff."] if f != STUN else ["y...y", ".y.y.", "..y..", ".y.y.", "y...y"])
	half(im, y + 1, ["gg", "gcg", "gggg", "Ggggg", "GGggg", "GGgg", "Ggg", "Gg", "G"])
	var h: = 22 - 5 * int(f == STRIKE) + 2 * int(f == WINDUP)
	layer(im, 3, h, ["....GGGGG", "..Gggggggg", ".Gggccggggg", "Ggggggggggg", "Gggrrrraaaag", "Ggraaaarrarg", "GgrawwaaarrG", "GgrawwaarrG", ".GgrraarrGG", "..GgrrrrGG", "...GgggGG", "....GGGG"])

func octopus(im: Image, f: int, l: int):
	var y: = 7 - l
	for i in 2:
		layer(im, 3 + i * 10, 21 + 5 * i - l + 2 * int(f == STUN), ["....pp", "..plllp", ".plLLlp", "pllllvp", "pllpvp..pppp", "pllpv..pllllp", "vpllp..pllllp", "vplllpppllllp", "vpllllllllpvv", ".vpplllllpvv", "..vvvvvvvv"])
	half(im, y, ["ppppp", "pllllllll", "plLLLllllpp", "plLwwLLllllp", "plwwwLllllllp", "plLLLllllllllp", "pllllllllvllllp", "plllllllplllplp", "pllllllpppllppp", "plllllllllllllp", "plllllllllllllp", "plllllllllllllp", "plhhhhllllllllp", "plhhhlllppplllp", "vpllllllppplppp", "vpplllllppppppp", "vppppppppppppp", "vvppppppppppp", "vvvvppppppp"])
	eyes(im, 14, y + 8, f)
	half(im, y + 12, ["hhh", "hccr", "hrrd", "hcrr", "rrr"])
	pearl(im, 18, y - 3)
	layer(im, 18, 31 - l, ["..vppp", ".plllp", "plllpp", "plllpv", "plpppv", "vpppv", ".vvv"])

func angler(im: Image, f: int, l: int):
	var y: = 12 - l
	layer(im, 4, y + 4, ["f", "fyf", "fyff", "offff", "offfoo", "oofottoo", "totttto", "ttttttt", "kttttt", "kkttt", "kktt"])
	half(im, y, ["tttttt", "tooofffoo", "tooffffffooo", "toofffffoooooo", "toooooottttoooo", "toooooottkttttto", "toooooottkkktttto", "tttooooottkkttttt", "tttttttttttttttttt", "kttoootttttttttttt", "ktofffoooottttoooo", "kttoooffffffffffff", "kkttttttttttttttt", "kkktkkttttkkkkkk", "kkkkkkkxxxxxxxx", "kkkkkkxxxxxxx", "kkkkkkkkkkk"])
	eyes(im, 12, y + 4, f)
	half(im, y + 11, ["ttttffffff", "ffyyyyyyyfff", "oywwwyyywwwyy", "tywwwwwwwwwyy", "tywxwwxxwwxxx", "tyxxwxxxxxxxx", "tyxxxxxxxxxxx"])
	var drop: = 5 if f == STRIKE else 0
	for i in drop: half(im, y + 18 + i, ["tyxxxxxxxxxxx"])
	half(im, y + 18 + drop, ["tyxwxxxwxxwxx", "tywwwxwwwxwww", "tywwwwwwwwwww", "ofyyyyyyyyyy", "oofffffffff", "tttooooooo", "ttttttttt"])
	half(im, y - 6, ["tt", "to", "to", "to", "to", "tt", "tt"])
	pearl(im, 21, y - 9)

func detail_kind(id: int) -> int:
	return 9 if id == JELLY else 10 + id
