extends "res://lantern_mobs.gd"

const BOSSES: = ["Warden", "Archivist", "Hierophant", "Construct", "Mirror"]


func sprite(id: int, frame: int) -> ImageTexture:
	var im: = Image.create(56, 48, false, Image.FORMAT_RGBA8)
	var lift: = int(frame == 1)
	var cast: = int(frame >= 2)
	var hit: = int(frame == 3)
	var y: = lift + cast * 2
	var hem: = ["e", "v", "R", "t", "p"][id] as String
	if id != 3:
		layer(im, 17, 38, ["..kkk......kkk", "..suk......suk", ".ssuk.....ssuk", "kkkkk....kkkkk"])
		var robe: = ["......uuuuuuuuuu", "....uuuiiuuuiiuuuu", "...uusiiuuuuuiisuuu", "..uussuiugwguuusssuu", "..ussuuuugGguuuussuu", ".uussuusuuggusuussuuu", ".ussuuussuusssuuussuu", "uussuusssuusssuuussuuu", "ussuuussugwgsuuuusssuu", "uggcgggggggggggggggggu", ".ssssssssssssssssssss"]
		for i in robe.size(): robe[i] = robe[i].replace("u", hem)
		layer(im, 13, 29 - lift, robe)
	match id:
		0:
			layer(im, 9, 9 - y, [
				".bb..................bb", ".bcb................bcb", ".bhcb..............bchb", ".bhhcb............bchhb",
				".bhrhcbccwwwwwwccbchrhb", ".bhrhccwwwwwwwwwwcchrhb", ".bcbbccwwwwwwwwwwccbbcb",
				".bccccccccwwwwccccccccb", "bbbbbcccccwwwwccccccccbb", "bcbbbcxxxccwwccxxxcccccb",
				"bcbbcxxwxxcwwcxxwxxccccb", "bcbbcxxxgxwwwwxxxgxccccb", "bcccckgggkwwwwkgggkccccb",
				"bcchhhwwwwwmmwwwwwchhhcb", "bcchhhwwwwwwmwwwwwchhhcb", ".bcwwwwwwwmmwmmwwwwwwcb",
				"..bcwwwwwwwwhwwwwwwwcb", "...bbccwwwwwwwwwwccbb", "....eeeettttttttttee",
				"...eetttttggggtttttte", "....tttttgwwwwgttttt", ".....eeetggbbggteee"])
			layer(im, 13, 5 - y, [".........tttt", "....ttt.teete", "....ttteteet", "...bbbccebbb", "..bcccccccccbb",
				".bcwggccccccccb", "bcgcgcgcgcgcgccb", "bccccccccccccccb", "abbbbbbbbbbbbbba"])
			layer(im, 11, 29 - y, ["..cwwwwwc", ".cwwwwwwwb", "cwwwwwwwwb", "cwwcwwcwwb", ".bbbbbbbbb"])
			var x: = 38 + hit * 4
			var h: = 14 - 7 * cast + 12 * hit
			for j in 9 + hit * 4:
				var shoulder: = roundi(lerpf(31 - lift, h + 14, float(j) / (8 + hit * 4)))
				layer(im, 30 + j, shoulder - 2, ["t", "t", "e", "e", "s"])
			for j in 20: layer(im, x, h + j, ["baG"])
			layer(im, x - 6, h, [".bb.........bb", "bcccbbbbbbbcccb", "bcwcgggggggcwcb", "bcgcbbbbbbbcgcb", "bcgcbaaaabbcgcb", "bcgcbbbbbbbcgcb", "bcgcaaaaaaacgcb", "bGGbbbbbbbbbGGb", ".aaammmmmmmaaa"])
			layer(im, x - 2, h + 13, [".ccccc", "cwwwwwc", "cwccwwc", ".bbbbb"])
		1:
			layer(im, 12, 12 - y, [
				"cc....................cc", "cbbc................cbbc", ".ccbbccccccccccccccbbcc", ".cbbccwwwwwwwwwwwwccbbc",
				".bbccwwwccwwwwccwwwccbb", "bccwwwwwwccwwccwwwwwwccb", "bcwwgggggggbbgggggggwwwcb", "bcwgGwwwwwGggGwwwwwGgwwcb",
				"bcwgwwxxwwwggwwwxxwwgwwcb", "bcwgwwxxwwggggwwxxwwgwwcb", "bccgGwxwwwGggGwwxwwGgwccb", ".bcwgggggggcgggggggwwcb",
				".bccwhhhhwwGwwwhhhhwwcb", "..bbccccwwwwwwwwccccbb", "...abbbccccccccccccbb", "....ppppggggggggpppp"])
			layer(im, 7, 6 - y, [".............pppppp", "..........pplllllllppp", ".......pplllpppppppplllpp", "....ppllpppppppppppppppplppp", ".pplppppppppppggggpppppppppplpp", "ggggpppppppppgwggwgpppppppppgggg", "..g.ggggggggggccccggggggggggg", "..g.....vvvvvvvggvvvvvvv", "..g.....vvggggggggggggvv", "..g", "..g", ".gwg", ".ggg", ".GGG"])
			layer(im, 10, 27 - y, ["...cccc", "..cwwcb", ".cwwcbb", "cwwcbbc", "ccbcbb", "bbbba"])
			layer(im, 24 + hit * 3, 27 - 4 * cast + lift, ["wwwww.........wwwww", "gcwwwwww...wwwwwwcg", "pgcccwwwcwcwwwcccgp", "vppggcccwbwcccggppv", "vppppgggbgbgggppppv", "vpgwgpvvgwgvvpgwgpv", "vppgppvvgcgvvppgppv", "vvppppvvgGgvvppppvv", "..vvppvvgGgvvppvv", "....vvvvgGgvvvv"])
		2:
			for side in [-1, 1]:
				for i in 14:
					var x: int = 25 + side * (10 + i)
					layer(im, x, 20 - i / 2 - y, ["r", "R", "m", "m", "R", "R", "d", "d"])
					if i % 5 == 0: layer(im, x, 28 - i / 2 - y, ["d", "d", "g"])
			layer(im, 12, 7 - y, [
				"......h...h..h...h", ".....rhr.rhhhhr.rhr", "..hr.rhhrhhwwhhrhhr.rh", "..rhr.rhhrhwwhrhhr.rhr",
				"...rhrr.rrrggRrr.rrhr", "....rrrhrrrggRRrrrrr", "....rrrhrggccggRrrr", "...rrrhrrgcwwcgRRrrr",
				"..rrrhrrRggccggRRRrrr", ".rrrhrrRRRggggRRRRRrrr", ".rrhrrRRRmmggmmmRRRRrr", "rrhrrRRmmddggddmmmRRRrr",
				"rrrRRmddxxxxxxxxddmmRRr", "rrRRmdxxxggxxxxggxxdmRr", "rRRmmxxxxwgxxxxwgxxxdmR", "RRmmxxxxxcgxxxxcgxxxmmR",
				"RmmxxxxhhxxxxxxxxhhxxmR", ".mmxxxxxwxxxxxxwxxxxmm", "..mmdddxxxxxxxxxxdddmm", "...rrRRggggggggggRRrr",
				"....gggcgggwggggcggg", ".....rrRRRgcgRRRrrr"])
			layer(im, 36 + cast * 3, 28 - cast * 3, [".rrhhh", "rrrRRrr", "RRmmRRR", "..cccwcc", "...bbbb"])
			layer(im, 36 + cast * 3, 16 - 5 * cast - lift, [".....r", "....rh", "...rhr..r", "..rgggr.r", "rrggwgrrr", ".rggwcggr", "rrgwxxgxr", "rggcwwccr", ".rgcwwcgr", "..rrggrr"])
		3:
			for x in [15, 27]:
				layer(im, x, 35, ["..tttt", "..tooo", ".uuiiuu", "iuuuuuuu", "uggccggu", "ussssssu", "kkkkkkkk"])
			for x in [17, 29]:
				layer(im, x, 4 - y, [".gggg", "gcwwcg", "ggccgg", ".GGGG", "..ss", "..ss", "..ss", "..ss", "..ss"])
			layer(im, 13, 13 - y, [
				"...ijjjjjjjjjjjjjjjiii", "..ijiiiiiggggggiiiiiiii", ".ijiuuuuggcyycgguuuuuiiu", "ijiuuuuuugywwyguuuuuuuiu",
				"iiuuuuuuuugyyguuuuuuuuuiu", "iuussuuuuuuoguuuuuussuuiu", "iuusxxxxxxxxxxxxxxxxxsuui", "uusxxxyyyyxxxxxyyyyxxxssu",
				"uusxxxffffxxxxxffffxxxssu", "susxxxooffxxxxxooffxxxssu", "sussxxxxxxxxxxxxxxxxxsssu", ".suuussxxxxxxxxxxxssuuus",
				"..ssuuuuiiiiiiiiiuuuuss", "...ggggggggggggggggggg", "....ttttttffffftttttt", "...uuiiiugyyyyyguuiiiu", "...uissuugywwwyguussuu", "...uuusuugywwwyguusuuu", "....susuugyyyyyguusus", "....ssuuuggfffgguuuss", ".....sssssuggussssss", "......kkkkkkkkkkkkk"])
			for side in [-1, 1]:
				var x: = 4 if side < 0 else 38 + hit * 3
				layer(im, x, 25 - lift - 9 * cast + 11 * hit, ["..ijjjjjjii", ".ijiiiiiiiiu", "iiuuuuiuuuuiu", "uggccgggggggu", "uuiuuuiuuuiuu", "ssuuuusuuuuus", "ssuuuusuusuus", "ssussssusssus", ".stfffttffts", "..tooooooot", "..kkkkkkkkk"])
		4:
			layer(im, 8, 8 - y, [
				"......ooooo", "....offyyyffo", "...ofyyfffyyffo", "..ofyfoooofffffo", "..ffo...ttooffffo", "..oo.....tttoofffo",
				"..........tttoofffo", "........tttttoogffoo", ".......ttttooogwgofoo", "......ttoooofgwywgfooo", "....ooofffffoggwggfffooo", "..offyyyyffffooggoofffffoo",
				".oyyffffoooottttttttooffffo", "ffffooooottttttttttttttooffo", "ooottttdddxxxxxxxxxxddtttttoo", "tttttdddxxxLLxxxxxxLLxxddttt",
				"...ttddxxxxllxxxxxxllxxdd", "....tddxxxxppxxxxxxppxxdd", "....tddxxffxxxxxxxxxxffdd", ".....ddddxxxxxxxxxxxxddd", ".....lppppppllllllllpppp",
				"...lllpvvvvvvppppppppppp", "..llppvvvppppggggppppvvv", "..ppvvvpppppgwyywgpppvvv", ".lpvvvpppppppggggpppppvv", "ppvvvpppppvvvppppvvppppp"])
			for x in [6, 41]:
				layer(im, x, 18 + lift * 4 - cast * 7, ["...L", "..lyL", ".lfyyl", "lfyyffl", ".ofyyf", "..tof", "...t"])
			layer(im, 34 + hit * 5, 29 - cast * 5, ["..yyfff", "yffooot", "ffooott", "ooottkk"])
	if id == 3:
		var wax: = {Color(COLORS.i): "ffce5e", Color(COLORS.u): "cc793c", Color(COLORS.j): "ffed91",
			Color(COLORS.f): "a7e35e", Color(COLORS.t): "995147", Color(COLORS.o): "4ab97e"}
		for j in im.get_height():
			for i in im.get_width():
				var tone: = im.get_pixel(i, j)
				if wax.has(tone): im.set_pixel(i, j, Color(wax[tone]))
	return outlined(preload("res://keeper_details.gd").new().decorate(im, id, frame))

func paint(g, kind: String, phase: float, pose: int, tint: Color, flip: bool):
	var id: = BOSSES.find(kind)
	var frame: = 1 + mini(2, pose) if pose > 0 else int(sin(phase) > 0)
	var unit: = 3.55 if id == 3 else 3.7
	var bob: = sin(phase * 0.5) * 4 if id in [1, 2, 4] else 0.0
	g.boss_release.paint(g, texture(id, frame), Rect2(Vector2(-27 * unit, -42 * unit + bob).round(), Vector2(56, 48) * unit), Vector2.ZERO, tint, 22, flip)

func texture(id: int, frame: int) -> Texture2D:
	var key: = id * 4 + frame
	if not cache.has(key): cache[key] = sprite(id, frame)
	return cache[key]
