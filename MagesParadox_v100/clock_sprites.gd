extends "res://keeper_sheet.gd"

const HARE: = 5
const OWL: = 7
const FOX: = 8
const CUCKOO: = 9
const FENNEC: = 10
const MOLE: = 11
const EAGLE: = 12
const MANTIS: = 13

func pose(g) -> int:
	if g.boss_exposure > 0: return STUN
	if g.clockfall.live(g):
		var m: Dictionary = g.boss_counter_regions[0]
		if m.frozen > 0: return STUN
		return STRIKE if m.active else WINDUP
	if g.seal_locked or g.boss_clock < 0.46: return WINDUP
	return INHALE if sin(g.anim_time * 4) > 0 else IDLE

func paint(im: Image, id: int, frame: int):
	var lift: = int(frame == INHALE) + 2 * int(frame == STRIKE) - int(frame == STUN)
	match id:
		HARE: hare(im, frame, lift)
		OWL, EAGLE: bird(im, frame, lift, id == OWL)
		FOX, FENNEC: fox(im, frame, lift, id == FOX)
		CUCKOO: cuckoo(im, frame, lift)
		MOLE: mole(im, frame, lift)
		MANTIS: mantis(im, frame, lift)

func watch(im: Image, y: int, frame: int):
	half(im, y, ["GGggg", "Ggggccc", "Gggckkkkk", "Ggckkkgkkk", "Ggckkkkkkk", "Gggkkkggkk", "GGgkkgwwgg", "GGgkkkggkk", "GGgkkkkkkk", "GGggkkgkkk", "aGGggggg", "aaGGGG"])
	if frame in [WINDUP, STRIKE]:
		layer(im, 19, y + 2, ["w", "gw", ".gw", "..gw", "...gg"])
	else: layer(im, 23, y + 2, [".w", ".w", ".w", ".w", ".g"])

func hare(im: Image, f: int, l: int):
	var y: = 12 - l
	layer(im, 8 - int(f == WINDUP) * 3, y - 9, ["..ccccc", ".cwwwwwc", "cwwhhwwwc", "cwhrrhhwc", "cwhrrrhwc", "cwhhrrhhwc", "ccwhhrhhwc", ".cwhhhhwwc", ".bcwwhhwwc", "..bcwwwwcc", "...bcccccb", "....bbbbb"])
	half(im, y - 6, ["ggg.", "gccgg..", "gg..ggg", "Gg..GGg", "GGGGG", "GGg", "GGg", "GGg"])
	half(im, 32, ["...tttttttttt", "..fttttttttttt", ".fffooooottttt", ".cccooooottttt", "wwwwccbbtttttt", "wwwwccbbbttttt", "cccbbbaaaa....", "bbbbb........."])
	half(im, y + 12, ["nnnnnnnnnnnn", "otttyyyyfffff", "ottttffffftttt", "ttooootttttttt", "....oyyyyyyyy", "....tfffffff"])
	watch(im, 27 - l, f)
	half(im, y, ["bbbbbbbb", "bccccccccc", "cwwwwwwwwww", "cwwwwwwwwwwww", "cwwwwwwwwwwwww", "cwwwwwwwwwwwwww", "cwwwwwwwwwwwwww", "ccwwwwwwwwwwwww", "ccwwwwwwwwwwwww", "bcchhwwwwwwwwwww", "bcchhhwwwwwwwwrr", "bcccwwwwwwwwwm", "bbccccccccccc", "abbbbbbbbbb"])
	eyes(im, 15, y + 4, f)
	layer(im, 7, 28 - l - 4 * int(f == STRIKE), [".bbbbb", "cwwwwbc", "cwwwwcc", "cwwwwcc", "bccccc", "..bbb"])
	layer(im, 10, y + 1, ["..g..", ".gwg.", "gwcwG", ".GgG.", "..G.."])

func bird(im: Image, f: int, l: int, aurora: bool):
	var y: = 9 - l
	var flap: = 5 if f == STRIKE else 3 if f == INHALE else -1 if f == STUN else 0

	half(im, 19 - l, ["..kkkkkkkkkkkkkkkkk", "kksssssssssssssssss", "kssiiiiiiiiissssssk", "ksissssssssskkkkkkk", "ksisskssssssssssss", "ksisskssiiiiiiiiss", "kssssssisssssssssk", "ksssksssssssssssk", "ksskkssssssssssk", "ksskssssssssssk", "kkkssssssssssk", "..ksssssssssk"])
	half(im, 29 - l, ["kkkkkkkkkkk", "ksssssssskk", "ksssssssssk", "ksiiiiiiisk", "ksssssssssk", "kksssssskk", "kkkkkkkkk", "kkk...kkk"])
	var wing: = ["k", "ko", "kff", "kyyf", "kfyffo", "kofffoo", "koooffoo", "ktooooooo", "kfttoooot", "kfyftoott", "koffttott", "ktootttt", "kfttottt", "kffottt", "koottt", "kottt", "kott", "kt"]
	if not aurora: wing = ["k", "kv", "kvl", "kvlL", "kvpllp", "kvppplp", "kpvvpppv", "kgppvvppv", "kgggpppvv", "kckgggppv", "kggggvvvv", "kpgGgkvv", "kvppvvvk", "klpvvvk", "kppvvk", "kpvvk", "kvvk", "kk"]
	layer(im, 3, 16 - flap - l, wing)
	half(im, 27 - l, ["kssssssssssss", "kssssssssssss", "ksttoooofffyy", "ksktttooffff", "kssktttooo", "ksssktttt", "kkkkkkkk"])
	layer(im, 14, 35, [".GGGGGGG", "gggggggg", "gGgcGgcG", "GGggGGGG", "..G..G"])
	if aurora:
		half(im, y - 4, ["zz.............", "eyyzz..........", "efyyyzz........", "nffyyyyze......", "nofffffyyyzzzzz", "nofzzzzzzzyyyyff", "toyffffffffffttt", "otooofffffftttt", "oooooffffttttkn", "oooyyyyyfffttkk", "nofywwwwyffffnk", "neeywwwwwwyfftn", "neeywwwwwwwyytn", "neeywwwwwwwwyyt", "neeywwwwwwwwygG", "neeywwwwwwwgggg", "eezzwwwwwwGGg", "nneezzzzzzGG", "nneeffffff", "nnnnooo"])
		half(im, 24 - l, ["nettttooeettn", "nteooffffteet", "nntooyyyffff", "nntttfffftt"])
		half(im, 28 - l, ["ntttttyyyt", "tffyffffyyf", "ttfyytfffyt", "kttyyfttf", "ktttffyy", "kktttf", "ktt"])
		half(im, y - 1, ["w", "gyg", "gggg", "Ggg", "G"])
	else:
		half(im, y - 4, ["ll.............", "plll...........", "vpLLll.........", "vppLLlll.......", "vpppLLllllppppp", "kvpppplllppggg", "kkvvpppppgggg", "kklpppppggGc", "kppGGGgggcGc", "kvpcccGGgggg", "kvppLwwwccccc", "kvppLwwwwwwcc", "kvvplwwwwwccGg", "kkvvpllwwccGgg", "kvvvpppplcGG", "kkvvvvpppcG", "kksvvvvppp", "kkksssss", "kkkkkk"])
		half(im, 24 - l, ["kpvvvvgggg", "kvvvvcccccg", "kvvcccccccg", "kpppccwwwwc", "kvvvccwwwcc", "kvvvccwwcc", "kvvvccccc", "kkvvvvvv", "kkkkkk"])
		half(im, y - 3, ["g...g", "gg.gg", "ggggg", "Gggg", "GgG"])
	eyes(im, 14, y + 6, f)
	half(im, y + 10, ["Gg", "Ggc", "Gggg" if f == STRIKE else "Ggg", "GG", "G"])
	if f == STRIKE: half(im, y + 13, ["xx", "rrr", "Gg"])

func fox(im: Image, f: int, l: int, dusk: bool):
	var y: = 13 - l
	layer(im, 2, 21 - l - 4 * int(f == STRIKE), ["..ww", "..www", "..wwww", ".ccwwwc", ".bccccc", "..bppppp" if dusk else "..bggggg", "...vppppp" if dusk else "...GGgggg", "...vvppppp" if dusk else "...aGGgggg", "...kvvppppp" if dusk else "...maGGgggg", "....kvvvvvvv" if dusk else "....maGGGGGG", ".....kkkkkkk" if dusk else ".....mmmmmmm"])
	half(im, 32, ["pppppvvvvvvvv" if dusk else "GGGggggGGGGGG", "vvppppvvvvvv" if dusk else "aGGggggggGGG", "kvvvppllvvvv" if dusk else "maaGGggggGGG", "kvvvppllvvvv" if dusk else "maaGGggggGGG", "kkvvcccbbbkk" if dusk else "mmaacccbbbaa", "..ccccccc...", "..ccwccc....", "..bbbbbb...."])
	if dusk:
		layer(im, 7, 4 - l, ["kk", "klk", "kplk", "kpllk", "kplllk", "kvpLLlk", "kvplLLlk", "kvvplLllk", ".kvvpppppk", ".kvvpppv", ".kkvvv", "..kkk"])
		half(im, y, ["vvvvvvvvv", "vvppppppppp", "vppppplllpppp", "vppppllllllppp", "vpppppppplllppp", "kvvvvvppppppppp", "kpllllllvppppppp", "kvpllllllppppppp", "kpppppplpppppppp", "lccccpppplpppccc", "vccwwccccccwwwwx", "kvcccwwwwwwwwxxx", "..kvccwwwwwwwxm", "kvcccccccccc", "kvvvvvvvvv"])
		half(im, y - 5, ["gg", "ggg", "gg...", "gg....", "GGg...", "GGggg", "GGg"])
		half(im, 28 - l, ["kkvvvvvvvvvv", "kppvvpppppppp", "kvvpplllpppp", "kvvvplllppp", "kvvppplppp", "kvvvvvvv", "kkkk"])
		half(im, 29 - l, ["gg", "gcg", "GLll", "GgG", "G"])
	else:
		layer(im, 3, 4 - l, ["GGG", "Gccgg", "Gwwccgg", "Gwhhhccgg", "Gghrrhhccgg", "Ggghrrrhhccg", ".Ggghrrrrhhcg", ".Ggghhrrrhhcg", "..Gggghhhhcgg", "..aGGggggggg", "...aGGggggg", "....aGGGGG", ".....aaaa"])
		half(im, y, ["GGGGGGGGG", "GGggggggggg", "GGggggggggggg", "GGgggggggggggg", "Gggggggggggggg", "Ggggggggggggggg", "Ggggggggggggggg", "Ggggggggggggggg", "Ggghhhgggggggggg", "Gccchhggggggcccc", "cccwwccccccwwwwx", "bcccwwwwwwwxxx", "bcccwwwwwwxm", "abbbbbbbbbb"])
		half(im, 25 - l, ["aaGGggggGGGG", "aaGGggggGGGG", "amGGGGGGGGGG", "aaaGGGGGGG", "maaaaaaaaa", "mmmGGGGG", "mmmmmmm", "mbbbbm", "mbbbbm"])
		half(im, 27 - l, ["tooooyyyyfffff", "ttoofffffooooo", "tttyyyyffffoo", "toottttoooo", "ttttttttt"])
		layer(im, 11, y - 3, ["..GGGGGG.", "GGcgggggGG", "GggttyyyogG", "GgtwwffyogG", "GgtyyfffoGG", "GGotooooGG", "..GGGGGG"])
	eyes(im, 14, y + 5, f)

func cuckoo(im: Image, f: int, l: int):

	half(im, 12, ["aaaGGGGGGGGGGGGG", "aGgggggggggggggg", "aGcaaaaaaaaaaaaa", "aGgaaGGGGGGGGGG", "aGgaGggccccccgc", "aGgGgGmmmmmmmmm", "aGgGgamdddddddd", "aGgGgamdddddddd", "aGgGgamdddddddd", "aGgGgamdddddddd", "aGgGgamdddddddd", "aGgGgamdddddddd", "aGggggggggggggg", "aGGGGGGGGGGGGGG", "aGggGaaaaaaaaam", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "aGggGmmmmmmmmmm", "Gggggggggggggggg", "aGGGGGGGGGGGGGGG", "aaaaaa....."])
	half(im, 2, ["g", "ccc", "cgggg", "cggGGgg", "cggGrRrGG", "cggGrRRRRrG", "cggGRRrRRRRrG", "cggGRRRcrRRRrRG", "cggGrrrrggrrrrrRG", "cggGGGGgggggGGGGGGG", "GGGGGGGGGGGGGGGGGGGG", "aaa............"])
	half(im, 13 - l, ["fff", "yfffff", "yffffff", "offfffff", "ofyyyffff", "ofyywwyyy", "ofyyyyyww", "toffyywGGg", "tooffyyGg", "ttooooff", "ttttttt"])
	eyes(im, 17, 15 - l, f)
	half(im, 19 - l, ["Gg", "gcg", "Gg", "x" if f == STRIKE else "G"])
	layer(im, 8, 18 - l, [".ooo", ".yffo", "yyffoo", "yfffoo", ".ffoot", "..oot"])
	watch(im, 26, f)
	layer(im, 4, 24, ["g", "G", "g", "G", "g", "G", "g", "G", "g", "."])
	layer(im, 2, 32 - l, ["..g..", ".ggg.", "gcggG", "gggGG", ".GGG."])

func mole(im: Image, f: int, l: int):
	var y: = 10 - l
	half(im, 26, ["aaaaaaaaa", "RRrrrrrrrRRR", "RRrrrhhrrRRRR", "RRRRrrrrRRRRRR", "RRmmRRRRmmRRRRR", "aamGGmmGGGGGGG", "aamGGmmGgggggG", "ammGGmmGgfyyfg", "mmGGGaaGgffofg", "aaaGGaaGgggggg", "maaGGaamGGGGGG", "mmaaaaammmmmmm", "maaaaammm.....", "mmmmm........."])
	half(im, y, ["aaaaaaaaaa", "aaaaaaaaaaaa", "mmaaaaaaaaaaaa", "maaaaabbbbbaaaa", "maaaaaaaaaaaaaaa", "mmaaaabbbbaaaaaa", "mmaaaaaaaaaaaaaa", "mmaaaaaaaaaaaaaa", "mmaaaaaaaaaabbbb", "mmmaaaaaaabbbccc", "maaahhaaabbccccc", "mmmaaaabbcccccch", "mmaaabbbccccrhr", "mmaabbbccccRrr", "mmmaaabbbccRR", "mmmaaaaabbb", "mmmmmmmmm"])
	eyes(im, 14, y + 5, f)
	half(im, y - 6, ["RRRRRRR", "Rrrrrrrrrr", "rhhrrrrrrrrr", "rhhrrrrrrRrRrr", "RrrrrrrrrRrRrrr", "RrrrrrrrrRrRrrr", "RRRRRRRRRRRRRRR", "Ggggggggggggggggg", "GGGGGGGGGGGGGGGGG", "aaaaaaaaaaaaaa"])
	half(im, y - 5, ["ggg", "Ggggg", "Ggywyf", "Ggywww", "Ggfyww", "GGgfo", "aGGG"])
	layer(im, 3, 27 - l - 5 * int(f == STRIKE), ["...aaaaa", "..bbbbbbb", ".bbccccccb", "bbcccccccb", "abccccccba", "aabbbbbbba", "wwcjwccjww", "jwciwcjiwj", ".ic.iij.i.", ".i...i...."])

func mantis(im: Image, f: int, l: int):
	var y: = 10 - l
	half(im, 26, ["nnnnnn", "nnneezzzeee", "nonefffnnee", "nnenttnneee", "ntnnnettttt", "onezzeeffff", "onenntyyyee", "ntenneeffee", "ntenntooff", "tt.nnnnttt", "ot.nnnnnn", "nt..nnnn", "k...nnn", "k....n"])
	layer(im, 10, y - 7, [".g", "ggg", ".Gn", "..ne", "...ne", "....nf", ".....ff", "......of", ".......o"])
	half(im, y, ["...ooffffff", "ooeffyyyyyyff", "oeyyyffffffffff", "oeyfffffffzzzzz", "ooffffzzzeennee", "oofffzzzeeennnne", "ooffzzzzzeennnne", "oofzzzzzeeeennn", "ooefzzzzeeennee", "noeeezzzeeeffe", "nneezzzzfffff", "nneeezzffft", "nneezzzee", "nnneee", "nnn"])
	eyes(im, 12, y + 4, f)
	half(im, y + 11, ["nnyyf", "nyff", "nff", "nt"])
	var slash: = f == STRIKE
	layer(im, 7, 22 - l, ["....nnnnnne", "...neezzzzz", "..neyyzzzze", ".neeezzzzn", "neeeeeenn", "nezeennn", "nzeenn", "nzzzen", ".nezzzn", "..neeennn", "...nneennnn"])
	layer(im, 2, 15 - l if slash else 19 - l, [".w", ".ww", ".gyw", ".gffw", ".Goofw", ".Gtoffw", ".Gttffw", "..Gtffw", "..Gtffw", "..Gtffw", "..Gtofww", "...Gtoff", "...GGtyf", "....gGooon", "....gGttnne", ".....ggnnnz", "......nnnez", ".......nne"])
	half(im, 23 - l, ["knnnooooonnn", "..kneeeeeen", "..nnneeennn"])
	half(im, 25 - l, ["gg", "gggg", "gwwgg", "Gggg", "Ggg", "G"])
