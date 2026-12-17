extends RefCounted


const BUNNY: = [
	"....ww...ww....",
	"...wlw...wlw...",
	"...wrw...wrw...",
	"...wlwwwwwlw...",
	"..wwwwwwwwwww..",
	".wwwwwwwwwwwww.",
	".wwwdwwwwwdwww.",
	".wwwdwwwwwdwww.",
	".wrrwwwowwwrrw.",
	"..lwwwwwwwwwl..",
	"...vgggagggv...",
	"...lwwgagwwl...",
	"...wwlwwwwwl...",
	"...ll.....ll..."]
const KITTEN: = [
	"..v.........v..",
	"..lv.......vl..",
	"..lrvvvvvvvrl..",
	"..vppvvvvvppv..",
	".vpppvvmvvpppv.",
	"vppvpvmmmpvpppv",
	"vpppppvmvpppppv",
	"vpwwdpppppdwwpv",
	"vpbbdppwppdbbpv",
	"vprrplwdwlprrpv",
	".vpplwwwwwlppv.",
	"..vbbbtmtbbbv..",
	"...pvlwmwlvp...",
	"...ll.....ll..."]
const CROWN: = [
	"g...g...g",
	"gg.gwg.gg",
	"gwgggggwg",
	".gagwgag.",
	".aaaaaaa."]

const WISP: = [
	".........g.......",
	".......ggg.......",
	"......vvpg.......",
	".....vvvpp.......",
	"....vvlvppp......",
	"...ppgggggap.....",
	".vvvpppppppppp...",
	"...bwwwwwwb......",
	"..bwmwwwwmwb.....",
	"..mwddwwddwm.....",
	"..mmddwmddmm.....",
	".wmrrmmmmrrmmw...",
	".bbmmmmmmmmbbb...",
	"..tbbbbbbbbt.....",
	"...tbttbtbt......",
	".......t........."]
const FOX: = [
	".o.............o.",
	".aao.........oaa.",
	".awao.......oawa.",
	".awwaaaaaaaaawwa.",
	".aagggagaggggaaa.",
	"..agggaaaagggaa..",
	"..agwwaaawwwaaa..",
	".wgaadaaaaadaagw.",
	".wwaadaaaaadaaww.",
	"..wrrwwddwwwrrw..",
	"...lwwwwwwwwwl...",
	"....oattggtto....",
	".....awtgatwa....",
	".....aawwwaa.....",
	".....oawwwao.....",
	".....oo...oo....."]
const PENGUIN: = [
	".......b.........",
	"......wtbb.......",
	".....bbbtbb......",
	"....bttttttt.....",
	"...bttttttttt....",
	"..btwwttttwwtp...",
	"..twwwwttwwwwt...",
	"..twwddwwddwwp...",
	"..twwddggddwwp...",
	"..blrrwaawrrlp...",
	"...rrrrrrrrrs....",
	"..ttssrrrrsstt...",
	".ttwlllllllrstt..",
	".pbwwwwwwwwrspp..",
	"..pwlwwwwwlggp...",
	"...ppllllllpp....",
	"....ggg...ggg...."]
const JELLY: = [
	"..........ttt....",
	"...tt....tmmt....",
	"...tmmt.tmt......",
	".....ttttt.......",
	".......tt........",
	".....mmwmmm......",
	"...mmwwmmmmmm....",
	"..mmwwmmmmmmmt...",
	"..mwmmmmmwmmmt...",
	".mmmmddmmmddmmt..",
	".mmmmddmmmddmmt..",
	".mmrrmmmdmmmrrt..",
	".mmmmmmdmdmmmmt..",
	"..tmmmmmmmmmmt...",
	"...tttttttttt...."]
const OWL: = [
	"..o...........o..",
	"..aao.......oaa..",
	"..aaaggaaaggaaa..",
	"..aggagggagggga..",
	".aagwwaaawwgggaa.",
	".gdwwwdagdwwwdag.",
	".dwddwwdwdwddwwd.",
	".dwddwwdgdwddwwd.",
	".gdwwwdgggdwwwdg.",
	".oagggwwawggggao.",
	"..oawwwwwwwwwao..",
	".oavvvvlllvvvvao.",
	".oaappplllpppaao.",
	"..ooppglvlgppoo..",
	"....ppplllppp....",
	"...ggg.....ggg..."]
const DRAGON: = [
	"...g.........g...",
	"...ga...g...ag...",
	"...gag.ag...gg...",
	"...tgggagggggt...",
	".mttmmmbbmmmttm..",
	".bmtbmmbmmmmtmb..",
	"..tmmmmmmmmmmtt..",
	".ttmddmmmmddmttt.",
	".bmmddmmmmddmmbb.",
	"..tvrwwwwwwrvt...",
	"...twgwwwwgwt....",
	"....tmwwwwwt.....",
	"...mmmtgggtmm....",
	"...ttwwgggwtt....",
	"....mbwwwbbm.....",
	"...gggttttggg...."]
const RACCOON := [
	"..ooo.......ooo..",
	".owwogggggggowwo.",
	".owhaagggggaahwo.",
	"..oaaagwwwaaaao..",
	".oaoooowwwooooao.",
	".aokfkoowookfkoa.",
	"waokkkoowookkkoaw",
	"wwwokoowwwookowww",
	".wwhhwwdddwwhhww.",
	"..wwwwwodowwwww..",
	"...oaggwwwggao...",
	"...aawoaaaowaa...",
	"...oowagwgawoo...",
	"....ooaaaaaoo....",
	".....oo...oo....."]
const BEETLE := [
	"......m...m......",
	"......tmbmt......",
	".......tmt.......",
	"...t..ttmtt..t...",
	"...bttmmwmmbtb...",
	"..tmmwmmmmmbbmt..",
	"..mdddmmmmmdddm..",
	".bmdmdmbbbmdmdmb.",
	".bmdtdmmmmmdtdmb.",
	"..thhmmmdmmmhht..",
	"..bttttgggttttb..",
	"..pvbtmwgwmtbvp..",
	"...vvttmmmttvv...",
	"....tbt...tbt...."]
const CHICK := [
	"..........r......",
	".......r.rg......",
	".......argga.....",
	".....agggggga....",
	"...agggwwggggga..",
	"..agggggggggggga.",
	"..ggggggggggggg..",
	"..gggkkgagkkggg..",
	"..ggkggaooggkgg..",
	"..ahhhgaoaghhha..",
	".aggwwwgagwwwgga.",
	".oagwwwwwwwwwgao.",
	"..aagwwwwwwwgaa..",
	"....aagggggaa....",
	"....aaa...aaa...."]
const SEAL := [
	".......bb........",
	"......bwwbb......",
	"....bbwwwwbbb....",
	"...bwwwwwwwwwb...",
	"..bwwwwwwwwwwwb..",
	".bwkfkwwwwwkfkwb.",
	".bwkkkwwwwwkkkwb.",
	".bwpkpwdddwpkpwb.",
	".blhhwwpdpwwhhlb.",
	"bwwwwwwpppwwwwwwb",
	"blbwwwwwwwwwwwblb",
	"bwwbbwwwwwwwbbwwb",
	".bbllbbbbbbbllbb.",
	"....blb...blb...."]
const SQUIRREL := [
	"...a.........a...",
	"..aga.......aga..",
	"..awagaagaagawa..",
	"..aaggawwwaggaa..",
	".agggaawwwaaggga.",
	".aggkkagwgakkgga.",
	"wagkfkggwggkfkgaw",
	"wwagkogwwwgokgaww",
	"wwhhwwwwowwwwhhww",
	".wwwwwwodowwwwww.",
	"..aawwwwfwwwwaa..",
	"...oawgggggwao...",
	"....aoagwgooa....",
	".....oaaaaao.....",
	".....oo...oo....."]
const SPORE := [
	"......sssss......",
	"....srrrgrrrs....",
	"..srwwrrrrrwwrs..",
	".srwwwrrwrrwwwrs.",
	".srrrrrwwwrrrrrs.",
	"srrrwrrrwrrrwrrrs",
	"srrwwwrrrrrwwwrrs",
	".sssssssssssssss.",
	"...wwwwwwwwwww...",
	"...wkwwwwwwwkw...",
	"...wwkkwhwkkww...",
	"...lhhwwwwwhhl...",
	"..ttlwmmgmmwltt..",
	"....tmmmmmmmt....",
	".....tt...tt....."]
const FAWN := [
	".g..g.......g..g.",
	".ggag.......gagg.",
	"..aggg.....ggga..",
	"....agawwwaga....",
	"awaaagaaaaagaaawa",
	".ahagagwwwgagaha.",
	"..akkkagwgakkka..",
	"..aafkagwgakfaa..",
	"..aaokwwwwwkoaa..",
	"..whhwwwowwwhhw..",
	"...awwwodowwwa...",
	"....awgwwwgwa....",
	"....oargggrao....",
	"....oaawwwaao....",
	"....oo.....oo...."]
const BAT := [
	".p.............p.",
	".pv...........vp.",
	".plvp.......pvlp.",
	".pvlvpvvvvvpvlvp.",
	"..ppvvmgggmvvpp..",
	"..pvvvvvvvvvvvp..",
	".pvkkkvvvvvkkkvp.",
	".pvvgvvvvvvvgvvp.",
	"..phhvdddddvhhp..",
	"...pvwdrdrdwvp...",
	"...ppvwrrrwvpp...",
	"....ppvgggvpp....",
	".....ppvvvpp.....",
	"......p...p......"]
const KOI := [
	"..........a......",
	"......aaagr......",
	"....aawwwwwa.....",
	"..aawwwrrrwwwa...",
	".awwwwrrrrrwwwa..",
	".awwkkwrrrwkkwwa.",
	"gawkfkwwrwwkfkwag",
	"agwwokwwwwwkowwga",
	".owhhwwaaawwhhwo.",
	"..awwwworowwwwa..",
	"...arrwwwwwrra...",
	"....awrrwrrwa....",
	"....awwrrrwwa....",
	"...agwww.wwwga...",
	"..aa.........aa.."]
const CRAB := [
	".a..a.......a..a.",
	".agag...g...gaga.",
	".agg...mwm...gga.",
	"..oaaa..m..aaao..",
	"..agkkgaaagkkga..",
	"..agkfkgggkfkga..",
	".oagkkgggggkkgao.",
	"aaghhhggggghhhgaa",
	"a.aagggdodgggaa.a",
	"..oagggwwwgggao..",
	".aa.ogggggggo.aa.",
	"a..a.ooooooo.a..a",
	"..a...........a.."]
const RAY := [
	"........b........",
	".......bmb.......",
	"b....bbbwbbb....b",
	"mb..bbwwgwwbb..bm",
	"bmmbbwwwwwwwbbmmb",
	".bbwwwwwwwwwwwbb.",
	"..bwkkwwwwwkkwb..",
	"..bkwwwwwwwwwkb..",
	"...bhhwdwdwhhb...",
	"....bwwwdwwwb....",
	"......bbmbb......",
	"........t........",
	".......t.........",
	"......tg........."]
const SNAIL := [
	"..g.........g....",
	".gwg.......gwg...",
	"..a....ggg..a....",
	"..a..agwawgga....",
	".aagggggggggaa...",
	"..gwwwwwwwwwga...",
	"..wwwwwwwwwwwa...",
	".gwkkkwwwkkkwgg..",
	".gwwpkwwwkpwwgga.",
	".ghhwwwowwwhhgoa.",
	".wwwwwwwwwwwwaao.",
	"..bmmtgggtttbbbo.",
	".bmmwmmmmmmmbbb..",
	"..tttttttttttt..."]
const ART: = [BUNNY, KITTEN, WISP, FOX, PENGUIN, JELLY, OWL, DRAGON,
	RACCOON, BEETLE, CHICK, SEAL, SQUIRREL, SPORE, FAWN, BAT, KOI, CRAB, RAY, SNAIL]



func pixels(d, at: Vector2, scale: float, x: float, y: float, w: int, h: int, hex: String):
	d.draw_rect(Rect2((at + Vector2(x, y) * scale).round(), (Vector2(w, h) * scale).round()), Color(hex))


const EYES: = [
	[6, 4, 10, "w"], [7, 4, 10, "p"], [9, 4, 8, "w"], [7, 5, 11, "a"],
	[7, 5, 9, "w"], [9, 5, 10, "m"], [6, 3, 10, "w"], [7, 4, 11, "m"]]
# Eye row, left and right positions, then the closed and happy eye pairs.
const EXPRESSIONS := [
	[5,3,11, ["oooooo", "kkkkkk", "oooooo"], ["okokfk", "kokkkk", "ooooko"]],
	[6,3,11, ["mmmmmm", "dddddd", "mmmmmm"], ["mwmmwm", "wmwwmw", "mwmmwm"]],
	[6,4,10, ["gggggg", "gggggg", "kkkkkk"], ["gkggkg", "kgkkgk", "gggggg"]],
	[5,3,11, ["wwwwww", "wwwwww", "kkkkkk"], ["wwwwww", "wkwwkw", "kwkkwk"]],
	[5,3,11, ["gggggg", "kkkkkk", "gggggg"], ["gkgkkg", "kgkkfk", "gggokg"]],
	[8,4,10, ["wwwwww", "wwwwww", "kkkkkk"], ["wkwwkw", "kwkkwk", "wwwwww"]],
	[6,3,11, ["aaaaaa", "kkkkkk", "aaaaaa"], ["akaaka", "kakkak", "aaaaaa"]],
	[5,3,11, ["vvvvvv", "vvvvvv", "kkkkkk"], ["vkvvkv", "kvkkvk", "vvvvvv"]],
	[5,3,11, ["wwwwww", "kkkkkk", "wwwwww"], ["wwwkkw", "wkwkfk", "kwkkow"]],
	[4,4,10, ["gggggg", "kkkkkk", "gggggg"], ["gkggkg", "kgkkgk", "gggggg"]],
	[5,3,11, ["wwwwww", "wwwwww", "kkkkkk"], ["wkwwkw", "kwkkwk", "wwwwww"]],
	[6,3,9, ["wwwwww", "wwwwww", "kkkkkk"], ["wwwwww", "wkwkkk", "kwkkpw"]]]
const HEART: = [".rr.rr.", "rwrrrrr", "rrrrrrr", ".rrrrr.", "..rrr..", "...r..."]
const BLOOM: = ["..rrr..", "..rwr..", "rrwgwrr", "rwgagwr", ".rwgwrr", "..rwr..", "..rrr.."]
const MOON: = ["..ggg.", ".gw...", "gw....", "gw....", "gw...g", ".gwwg.", "..gg.."]
const LEAF: = ["..o.g..", ".oaago.", "..aag..", "oaggggo", ".oaago.", "...o..."]
const ICE: = ["...b...", ".b.w.b.", "..bwb..", "bwwwwwb", "..bwb..", ".b.w.b.", "...b..."]
const NOTE: = ["ggggggg", "wawwwaw", "wwawaaw", "wwwawww", "ggggggg"]
const STAR: = ["...g...", "..gwg..", "ggwwwgg", ".gwwlg.", "..glg..", "..g.g.."]
const COMET: = ["....a..b.", "...awaab.", "..awwwa..", ".bwwgwab.", "aawwawb..", ".baaab...", "...b....."]
const MOTIFS: = [MOON, HEART, STAR, LEAF, ICE, BLOOM, NOTE, COMET,
	NOTE, ICE, COMET, ICE, STAR, BLOOM, HEART, MOON, LEAF, COMET, STAR, NOTE]
const DURATION: = 1.12
var faces: = {}

func face(id: int, frame: int) -> Array:
	if frame == 0: return ART[id]
	var key: = id * 3 + frame
	if faces.has(key): return faces[key]
	var rows: Array = ART[id].duplicate()
	if id >= EYES.size():
		var expr: Array = EXPRESSIONS[id-EYES.size()]
		var pair: Array = expr[2+frame]
		for j in pair.size():
			var n: int = expr[0]+j
			var line: String = rows[n]
			for side in 2:
				var x: int = expr[1+side]
				line = line.left(x)+pair[j].substr(3*side,3)+line.substr(x+3)
			rows[n]=line
		faces[key]=rows
		return rows
	var eyes: Array = EYES[id]
	var y: int = eyes[0]
	for i in [1, 2]:
		var x: int = eyes[i]

		for j in 2:
			var line: String = rows[y + j]
			var patch: String = [".d.", "d.d"][j] if frame == 2 else ["...", "ddd"][j]
			patch = patch.replace(".", eyes[3])
			rows[y + j] = line.left(x - 1) + patch + line.substr(x + 2)
	faces[key] = rows
	return rows

func offset(id: int, u: float) -> Vector2:
	var lift: = sin(u * PI)
	match id:
		0: return Vector2(0, - absf(sin(2 * PI * u)) * (5 - 2 * u))
		1: return Vector2(1.7 * sin(TAU * u), -2 * lift)
		2: return Vector2(3 * sin(TAU * u), -4 * lift)
		3: return Vector2(0, -3.3 * lift)
		4: return Vector2(4.2 * sin(TAU * u), -1.4 * lift)
		5: return Vector2(0, 1.5 * sin(3 * PI * u) - 4 * lift)
		6: return Vector2(0, -4.7 * lift)
		8,12: return Vector2(sin(2*TAU*u)*2, -absf(sin(TAU*u))*4)
		9,10,17: return Vector2(2*sin(TAU*u), -4.8*lift)
		11,13,19: return Vector2(1.8*sin(TAU*u), -1.6*lift)
		15,16,18: return Vector2(4*sin(TAU*u), -4.5*lift)
		_: return Vector2(-1.5 * lift, -3.3 * lift)


# One half of each evolved silhouette. Placed behind the original animated face.
const FORMS := [
	["....ww","...wlw","..wlrw","..wlww",".wwww.","wlww..","ww...."],
	["......",".....m","....mb","...mbv","..mbvp",".mbvp.","mbvp..","bvp..."],
	[".....b","..b.bm",".bm.bw","bmwbwm","mwwmmt","bmmtt.","btt..."],
	["...a.w","..awww",".awwwg","awwgga","agaaao","aaooo.","oo...."],
	["....b.","..b.bw","..w.wb",".bwbbb","bwbtt.","bbtt..","tt...."],
	["..rr..",".rwwrr",".rwgwr","..rwr.","t..rtm","mttmt.","tmmt.."],
	[".....o","....oa","..oawg","owawga","wagago","agogo.","goo..."],
	[".....p","....pv","..ppvb",".pvbmb","pvbmmt","pvpbt.","pp.p.."],
	["....oo","...oao","..oago",".ogwga","oaggga","ooaaa.","ooo..."],
	["....m.","...mwm","..mwbm",".mwbtt","mwbtp.","mttp..","tp...."],
	[".....r","...r.a","..raag",".raggg","ragwwg","aagga.","ara..."],
	["....b.","...bwb","..bwbb",".bwbbt","bwbbt.","bbtt..","bt...."],
	["...ggg","..gwwg","..gga.","...gg.",".ggg..","gwg...","gg...."],
	["...tt.","..ttmt",".ttmmt","tmmt..",".t.rrr","..rwwr","..rsrr"],
	["..g.g.","g.g.g.","ggggg.","..ag.g",".agggg","ggg...","ga...."],
	[".....p","...ppv",".ppvvv","pvvsps","pssp.p","sp.p..","p....."],
	[".....a","...awa","..awwg",".awrlw","awrlwa","arla.a","a....a"],
	["..a.ga",".agaag",".aggga","gggggo","aagao.","aooo..","o....."],
	[".....m","....mw","..bmwb","bmwwbv","bwbvv.","bvvp..","vp...."],
	["..ggg.",".gwwag","gwagwg","gag.ag","gwwwwg",".gaag.","..gg.."]
]
const LIFT := [-6,-1,0,1,1,-2,1,-1,1,-2,0,0,1,-2,-5,-1,2,0,0,0]
const FORMS_BASE := {
	8:[".ooaa","aawwa","aaoo.","ooaa.","aa..."],
	12:[".aggga","agwwgg","agagga",".aaga.","aaao.."],
	15:["..pp","ppvv","pvs.","ps.."],
	17:[".a.a","ggag","aago","oo.."],
	18:["..b.","bbmb","bmt.","bt.."],
	19:[".ggga","gwawg","gagwg","gggga","aaaa."]
}

func silhouette(g,d,at: Vector2,id: int,scale: float,evolved: bool,t: float):
	if not evolved and not FORMS_BASE.has(id): return
	var rows: Array=FORMS[id] if evolved else FORMS_BASE[id]
	var spread := 8.0 if evolved else 7.0
	var flap := roundf(sin(t*6)) if id in [6,7,10,15,18] else 0.0
	for side in [-1,1]:
		if not evolved and id in [8,12,19] and side<0: continue
		var wings: Array=rows
		if side<0: wings=rows.map(func(line): return line.reverse())
		var lift: float=LIFT[id] if evolved else 0.0
		g.seal_art.tile(d,"pet_form_%d_%d_%d"%[id,int(evolved),side],wings,at+Vector2(side*spread,lift+flap)*scale,scale)

func body(g, d, p: Vector2, id: int, crowned: bool, scale: float, elapsed: = -1.0):
	var t: float = g.anim_time + id * 0.77
	var u: = clampf(elapsed / DURATION, 0, 1)
	var joy: = sin(u * PI) if u > 0 and u < 1 else 0.0
	var bob: = sin(t * 3.4)
	var hop: = maxf(0.0, sin(t * 2.3))
	var drift: = Vector2(0, -2.6 * hop if id in [0, 5] else bob)
	if joy > 0: drift = drift * (1 - joy) + offset(id, u)
	var at: Vector2 = (p + drift * scale).round()
	var evolved: bool = g.collection.rewards.growth.evolved(g,id+g.collection.rewards.FIRST)
	silhouette(g,d,at,id,scale,evolved,t)
	match id:
		1, 3:
			for i in range(7):
				var y: = 4 - i + roundf(1.5 * cos(t * 3 + i * 0.46 + u * TAU * 2))
				var x: = 5 + roundf(3.0 * sin(i * 0.41) + joy * (2.0 + sin(u * TAU * 3)))
				if id == 1:
					pixels(d, at, scale, x, y, 2, 2, "94efff" if i > 4 else "ab92df")
				else:
					pixels(d, at, scale, x - 1, y, 4, 3, "fff9dd" if i > 4 else "ef9755")
		2:
			for i in range(3):
				var angle: = t + i * 2.1 + TAU * u
				pixels(d, at, scale, roundf((11 + joy * 2) * sin(angle)), roundf(7 * cos(angle)), 1, 1, "ffdb88")
		4:
			for i in range(4):
				pixels(d, at, scale, 6 + i + joy * 1.5, 2 + roundf(sin(t * 4 + i * 0.7 + u * TAU)), 2, 2, "ffdb88" if i == 3 else "e94b73")
		6:
			if joy > 0:
				for side in [-1, 1]:
					for j in 5:
						var y: = 3 - roundi(joy * (5 + sin(u * TAU * 3) * 3) * j / 4.0)
						pixels(d, at, scale, side * (5 + j) - 1, y, 2, 4, "ad5539")
						pixels(d, at, scale, side * (5 + j) - 1, y, 2, 2, "ffdb88")
		7:
			for side in [-1, 1]:
				for j in range(7):
					var rise: = roundf((j + 1) * 0.6 * (1.6 + 0.7 * bob + 0.7 * joy * sin(u * TAU * 3)))
					var x: int = side * (5 + j) - 1
					pixels(d, at, scale, x, 2 - rise, 2, 7 - j / 2, "39294c")
					pixels(d, at, scale, x, 3 - rise, 2, 5 - j / 2, "ab92df")
					pixels(d, at, scale, x, 2 - rise, 2, 1, "92e8ff")
	var frame: = 2 if joy > 0.32 else int(fposmod(t, 3.25 + id * 0.17) < 0.11)
	g.seal_art.tile(d, "journal_friend_%d_%d" % [id, frame], face(id, frame), at, scale)
	if evolved:
		var sigil := ["..g..",".gwg.","gawag",".gag."]
		g.seal_art.tile(d,"pet_brooch",sigil,at+Vector2(0,5 if id>=8 else 4)*scale,scale)
	if crowned:
		g.seal_art.tile(d, "pal_crown", CROWN, at - Vector2(0, 10) * scale, scale)
	if joy > 0 and scale >= 3 and g.options84.particles > 0:
		var side: = 1 if id % 2 == 0 else -1
		var path: = Vector2(side * (9 + 3 * u), -5 - 7 * u)
		if id == 5 and not crowned: path = Vector2(2, -8)
		if id == 7: path = Vector2(8 + 6 * u, 1 - 9 * u)
		if id == 4: path = Vector2(-10, 7 - 4 * u)
		var icon: = at + path * scale
		g.seal_art.tile(d, "pal_token_%d" % id, MOTIFS[id], icon, scale * 0.72, Color(1, 1, 1, minf(1, joy * 2.5)))

func heart(g, d, p: Vector2, at: float, scale: float):
	var t: float = (g.anim_time - at) / 0.83
	if t < 0 or t > 1: return
	var size: = 0.55 + 0.45 * smoothstep(0, 0.2, t)
	g.seal_art.tile(d, "pal_heart", HEART, p - Vector2(0, 18 * t), size * scale, Color(1, 1, 1, 1 - smoothstep(0.52, 1, t)))



class Escort:
	var side: = 1.0
	var horizontal: = 1.0

	func reset():
		side = 1
		horizontal = 1

	func tick(x: float, center: float, dt: float):
		if absf(x - center) > 48: side = - signf(x - center)
		horizontal = move_toward(horizontal, side, dt * 5.0)

	func position(feet: Vector2) -> Vector2:
		var a: = horizontal * PI * 0.5
		return feet + Vector2(54 * sin(a), -23 - 70 * cos(a))
