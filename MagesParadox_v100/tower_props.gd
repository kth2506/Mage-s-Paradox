extends RefCounted


const PALETTE: = {
	"k": "20172f", "s": "423354", "v": "67528f", "p": "b490ef", "l": "e4ceff", "w": "fff5d6",
	"b": "733c40", "c": "ba6250", "o": "f39553", "y": "ffcb63", "r": "f25d68", "h": "ffa294",
	"d": "25426c", "i": "397cbc", "a": "5ed2f4", "m": "aeffef", "g": "418879", "t": "8ddf92"
}
const ART: = {
"Reforge": [
"..........w..........",
".........wmw.........",
"........wmmaw........",
".........wai.........",
"....y.....i.....y....",
"...oyy.........yyo...",
"...oyyy.......yyyo...",
"..v.oyyyspppsyyyo.v..",
"..pv.svpllwlppvs.vp..",
"..lpv.vpwwmmlpv.vpl..",
"..vlpsvpwmmaapvsplv..",
"...vpvvplmaiapvvpv...",
"....vvsvpalaivsvv....",
".....vs.vpppv.sv.....",
"......syvsvsvys......",
"...syyyoyyyyoyyys....",
"..syovppvvyvvppvos...",
"..svpsssvywyvssspvs..",
"...svvsvvyayvvsvvs...",
"...syysvvvivvvsyys...",
"..svppvvvvvvvvvppvs..",
".svllpppppppppppllvs.",
".sssssssssssssssssss."],
"Berry": [
"........ggtt.",
"..gtg..gttg..",
"...gtggg.....",
".bhhhb.bhhhb.",
"bhwwhrrrhhhrb",
"bhwhrrrrrrrrb",
"brrrkrrrkrrrb",
"brrrkrrrkrrcb",
".brhrrwrrhcb.",
"..brrrrrrcb..",
"...bcrrrcb...",
"....bcccb....",
".....bbb....."],
"Purse": [
"...yoy.yoy...",
"....oyyyo....",
"...bbbbbbb...",
"...yyyyyyyo..",
"..cooooooc...",
".coooyyyocc..",
"coooywwyyocc.",
"cowoywoyyocc.",
"coooywoyyocc.",
"ccooyyyyoccc.",
".ccoooooccb..",
"..bbbbbbbb..."],
"Frostcap": [
".....www.....",
"...maaaaam...",
"..aawwawwaa..",
".mawwaaawwam.",
".aaaaiiiaaaa.",
"maamiaiiimaam",
"iiiaaamaaaiii",
".ddddddddddd.",
"...mwwwwwm...",
"...mwkwkwm...",
"...mwkwkwm...",
"..aimwwwmia..",
"...ddddddd..."],
"Dice": [
"..lllllllll..",
".lwwwwwwwwlp.",
"lwwppppppplpv",
"lwpkkpppkkppv",
"lwpkkpppkkppv",
"lwppppppppppv",
"lwpppkkpppppv",
"lwpppkkpppppv",
"lwppppppppppv",
"lwpkkpppkkppv",
".lpkkpppkkppv",
".vpppppppppv.",
"..vvvvvvvvv.."],

"Shop": [
"............y............",
"...........ywy...........",
"......ooooooooooooo......",
".....cyyyrrrwwwrrryc.....",
"....coyyyrrrwwwrrryoc....",
"...coyyyrhhhrwwwrryyoc...",
"..coyyyrhhhrrwwwrrryyoc..",
".coyyyrhhhrrrwwwrrryyyoc.",
".ryyyyrrrrwwwwwrrrryyyyr.",
"..oooo.ccccyyy.ccccoooo..",
"...bkssssssssssssssskb...",
"...cksssyysssssyyssskc...",
"...ckssywwyyyyywwysskc...",
"..yykssywwwwwwwwwysskyy..",
".ywyysyywkwwwkwywyssyywy.",
".yooysyoohwwwhwoyyssyooy.",
"..oocssyyyykyyyyyssscoo..",
"...cbsywwwwwwwwwyssbbc...",
"...cyyyyyyyyyyyyyyyyyc...",
"..oywwwwwwwwwwwwwwwwwyo..",
"..bcccccccccccccccccccb..",
"...ocbbcoooyyyooocbbco...",
"...ocbbcooywywyoocbbco...",
"...ocbbcoooyyyooocbbco...",
"...bbbbbbbbbbbbbbbbbbb..."],
"Cache": [
".........w.........",
"........ywy........",
".........y.........",
"...yyyyyyyyyyyyy...",
"..yoccccoooccccoy..",
".yocrrooyyyoorrcoy.",
".yocccooywyoocccoy.",
".yobbbbooyoobbbboy.",
".yoyyyyyyyyyyyyyoy.",
".bkkkkkkyyykkkkkkb.",
".yoocccyamaycccooy.",
".yobcccyaiaycccboy.",
".yobbbboyyyobbbboy.",
".yoyyyyyyyyyyyyyoy.",
".bbb...........bbb."],
"Event": [
".........y.........",
"........ywy........",
".........y.........",
"....ppppplppppp....",
"...plllwwwwwlllp...",
"..plwwpppppwwwwlp..",
".vlwwpvvvvvpwwwwlv.",
".vlwpvvvkkvvpwwwlv.",
".vppvvvvvkkvvppppv.",
"..vvvkkvvkkvvvvvv..",
"...vvvkkkkvvvvvv...",
"....vvvvkvvvvvv....",
"......vvvvvvv......",
"........ywy........",
".yy.....yyy.....yy.",
".oyyyyyyyyyyyyyyyo.",
"..ooccccoooccccoo..",
"...vppvvvyvvvppv...",
"..vvvvvpplppvvvvv.."],
"Spring": [
".........m.........",
"........mam........",
".......mawam.......",
"......mawwaam......",
"......maaaaam......",
"......iakakai......",
".......iaaai.......",
"...m....iii....m...",
"..ma.....a.....am..",
".ma.....mam.....am.",
".i.....mwwwm.....i.",
"...vllmaaaaamllv...",
"..vppimmmammmippv..",
"..svvaaaaiaaaavvs..",
"...stiaivvviaits...",
"..ttgiavpppvaigtt..",
".gtgvilmmmmmlivgtg.",
"..vlammmwwwmmmalv..",
".vliaaaaaaaaaaailv.",
".vpppppppppppppppv.",
"..svvvvvvvvvvvvvs.."],
"Shrine": [
"..........w..........",
".........wmw.........",
"........wmamw........",
".........aia.........",
"..........i..........",
"..yy.............yy..",
"..ywww.........wwwy..",
".oywwwww.....wwwwwyo.",
".oywppwww...wwwppwyo.",
".oywwwwwww.wwwwwwwyo.",
".oywpppwwwwwwwpppwyo.",
".oywwwwwwwywwwwwwwyo.",
".oyyyyyyywywyyyyyyyo.",
"..booooooyyyoooooob..",
"....ssvppplpppvss....",
"......vvllyllvv......",
".......svpapvs.......",
".......svvlvvs.......",
"......vpplllppv......",
".....vvyvvvvvyvv.....",
"....svpppppppppvs...."],
"Challenge": [
"..w.............w..",
"..ww...........ww..",
"..wlw.........wlw..",
"...wlw.......wlw...",
"....wlw.....wlw....",
".....wlw...wlw.....",
"......wlw.wlw......",
".......wlylw.......",
".......lyyyl.......",
"......llryrll......",
"....yllrryrrlly....",
"....oyrrrrrrryo....",
"...vyoorkkkrooyv...",
"..yyvvoryyyrovvyy..",
"..o...rroyorr...o..",
"......rrrorrr......",
".....vvyrrryvv.....",
"....svvvvyvvvvs....",
"...svppvvvvvppvs..."],
"Contract": [
"..yyyyyyyyyyyyy..",
".ywwwwwwwwwwwwwy.",
".yooyyyyyyyyyyoy.",
"..owwwwwwwwwwwo..",
"..owbcccbcbwwwo..",
"..owwwwwwwwwwwo..",
"..owcbbbcbbcwwo..",
"..owwwwwwwwwwwo..",
"..owcbbwwwrrrwo..",
"..owwwwwwrhyhro..",
".yyyyyyyyrywyryy.",
".owwwwwworrorrwo.",
"..bbbbbbbbrrbbb..",
".........r..r...."],
"Rest": [
"........y........",
"......yy.........",
".....ywy.........",
".....ywy....w....",
".....ywwy..yy....",
"......yyyyyy.....",
".................",
"......hhhhhh.....",
"....hhwwrrwwhh...",
"...hrwwrrrrwwrh..",
"..hrrrrwwrrrrrrh.",
".hrrrwwwwwwrrrrrh",
".rrooooooyooooorr",
"...bwwwwwwwwwb...",
"...byykwwwkyyb...",
"...byhhwwwhhyb...",
"..ttbyyyyyyybtt..",
".ggtgggggggggtgg."],
"Treehouse": [
"............tt...........",
"...........ttg..ttt......",
".........tttgtggtt.......",
"............ggggg........",
".............ocb.........",
"........oooyyyooo........",
".......ooyywwwwwyyoo.....",
".......oyyywyyyywyyyo....",
"....oyywyyoooyooyywyyo...",
"....oyyooyyoooyyyooyyo...",
".ooyyyyooywwyooyyyyooyyo.",
".cccoooooyyyooyyoooocccc.",
"..bbbcoccccooooccccocbbb.",
"....boccbkkkkkkkbccob....",
"....bobkktgggggtkkbob....",
"....bobkgtmmmmmmtgkbob...",
"...bobkgmmwwwwwmmgkbob...",
"...bobkgmmkkmkkmmgkbob...",
"...bobkghhmmommhhgkbob...",
"tt.bobkgggaaaaagggkbob.tt",
"tgtboobktttgggtttkboobtgt",
"ggttbyyyyyyyyyyyyyyybttgg",
"..gggbccccccoooccccccbggg",
"ttgggboooyyyyyyyooobgggtt",
"gggggggbbbbbbbbbbbggggggg"],
"Tome": [
"............a............",
"...........ama...........",
"..........amwma..........",
"...a.......ama.......a...",
".aam........a........maa.",
".amm..a...........a..mma.",
".aia..m..a.....a..m..aia.",
"..ia..a..m.....m..a..ai..",
"...a.....a.....a.....a...",
"....kwwww.......wwwwk....",
".l.kwwwmmwww.wwwmmwwwk.l.",
"lpkwwmwwwwmwwwmwwwwmwwkpl",
"pvywmmwwiwwwmwwwiwwmmwyvp",
"pvywmwwwwmiwmwimwwwwmwyvp",
"svywmmwmwwwmmmwwwmwmmwyvs",
".vowmwwiwwwmwmwwwiwwmwov.",
".somwwwwmmwwmwwmmwwwwmos.",
".soyyyywwwmwwwmwwwyyyyos.",
"..vvvppoyyymimyyyoppvvv..",
"..sppvsvvvooyoovvvsvpps..",
"..svsssspvvywyvvpssssvs..",
"....ssspvpsomospvpsss....",
".......svssvivssvs.......",
".........sssssss........."],
"Ritual": [
".............r...........",
"......r....rhr....r......",
".....rhr..rhwhr..rhr.....",
"....rhhrrrhwwwhrrrhhr....",
".....rhwhrrhwhrrhhhr.....",
".....rrhhhhhwhhhhhrr.....",
"....rrrhhyywwwyyhhrrr....",
"...rhhhhyywwywwyyhhhhr...",
"....rrrhhhyyyyyhhhrrr....",
".....ttrhhhhyhhhhrtt.....",
".....tgtrrrrhrrrrtgt.....",
"......tggtttrtttggt......",
".......gggggtggggg.......",
"....oyy..yy...yy..yyo....",
".....oyyoywyhywyoyyo.....",
"..sppsyyyywwywwyyyyspps..",
".svvpppsppyyyyyppspppvvs.",
"svvsysoosovvvvvosoosysvvs",
".ssvvvlyypvhkhvpyylvvvss.",
"...svvppppvpkpvppppvvs...",
"....syvvhhlppplhhvvys....",
".....svvooyyyyyoovvs.....",
"...svpllvyoyoyoyvllpvs...",
"..vpvvppplppppplpppvvpv..",
".svvyovssvvvvvvvssvoyvvs.",
"..sssssssssssssssssssss.."],
"Coil": [
"............y............",
"...........ywy...........",
"..........ywwwy..........",
"...........owo...........",
"......m...yyyyy...m......",
".....am..ymmmmmy..ma.....",
"..m.am..ymaaaaamy..ma.m..",
".am.ai..yaiiiiiay..ia.ma.",
".ia..i..byoooooyb..i..ai.",
"..ia..iooymwwwmyooi..ai..",
"..iiioywwymaaamywwyoiii..",
"...aibbyoyyiiiyyoybbia...",
"...iaaiadyoooooydaiaai...",
".....iiidyyaaayydiii.....",
"...voywwoymwwwmyowwyov...",
"..svpoyybbbiiibbbyyopvs..",
"..pvvsssdiyyyyyidsssvvp..",
"..vvvymmadyyyyydammyvvv..",
"..vvvyiaadyokoydaaiyvvv..",
"..svooyyybyhkhybyyyoovs..",
"...vsvvvvsooooosvvvvsv...",
"..pplppytyyyoyyytypplpp..",
".sppvvvyymmaaammyyvvvpps.",
".svvsssyyiidddiiyysssvvs.",
"..sssssssssssssssssssss.."],
"Mirror": [
"............y............",
"...........ywy...........",
".......o..ypwpy..o.......",
"......oyooylplyooyo......",
"......byyyvpppvyyyb......",
".....oyypviiaiivpyyo.....",
"....oyypaiammmaiapyyo....",
"...oyppmaammimmaamppyo...",
"...oysmammiiviimmamsyo...",
"..oypaamiiivvviiimaapyo..",
"..oysampiipppppiipmasyo..",
"..oyvamiiplllllpiimavyo..",
"..oyvaiiplvsssvlpiiavyo..",
"..oypaipvvswwwsvvpiapyo..",
"..oysaivvvvwkwvvvviasyo..",
"..oypaivpvhwhwhvpviapyo..",
"..boyvapvppsssppvpavyob..",
"...oypavppypppyppvapyo...",
"..yboyppavsvvvsvappyoby..",
"..ooyypppviyyyivpppyyoo..",
"..boyvoyyyywlwyyyyovyob..",
"...bovvsopylplyposvvob...",
"....bypsbvopppovbspyb....",
"....boypssyyyyysspyob....",
"...vpllvpyowowoypvllpv...",
"..vppvvssoyyyyyossvvppv..",
"..sssssssssssssssssssss.."],
"Portal": [
"...........y...........",
"..........ywy..........",
".........ywmwy.........",
"......vvvyyayyvvv......",
".....vlpppoyoppplv.....",
"....vlpvvlllllvvplv....",
"...vlpvslaaaaalsvplv...",
"..vlpvslaimmmialsvplv..",
"..vpvslaiddddmialsvpv..",
".vlvslaiddkkddmialsvlv.",
".vpvslaiddkkkddialsvpv.",
".vpvslaidkkkkddialsvpv.",
".vpvslaiddkkkkdialsvpv.",
".vpvslaidkkwkkdialsvpv.",
".vpvslaidkwwwkdialsvpv.",
".vpvslaidwwwwwdialsvpv.",
".vpvslaidkkwkkdialsvpv.",
".vpvslaidddwdddialsvpv.",
".vyyvslaidddddialsvyyv.",
".voyvslaaiiiiiaalsvyov.",
".svvvvsllaaaaallsvvvvs.",
".vpplpvsslllllssvplppv.",
"svvvvvvvvvvvvvvvvvvvvvs"]
}
const DEVICES: = ["Treehouse", "Tome", "Ritual", "Coil", "Mirror"]
const INK: = {"Reforge": "83efff", "Shop": "ffca68", "Event": "cca8ff", "Cache": "ffb755", "Spring": "80efea", "Challenge": "ff9070", "Contract": "ffae91", "Rest": "aee8ad", "Shrine": "d0adff", "Portal": "8cffe8", "Treehouse": "a1e993", "Tome": "8edcff", "Ritual": "ff8692", "Coil": "fddc75", "Mirror": "c2afff"}
var cache: Dictionary = {}

func texture(kind: String, stage: int = 0) -> Texture2D:
	var key: = kind + str(stage) if kind == "Portal" else kind
	if cache.has(key): return cache[key]
	var rows: Array = ART[kind]
	var img: = Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	var ink: = PALETTE.duplicate()
	if kind == "Portal":
		ink.a = ["64e7ee", "c993ff", "ff7974", "8af891", "ffcb64"][stage]
		ink.i = Color(ink.a).darkened(0.36).to_html(false)
	for y in rows.size():
		var row: String = rows[y]
		assert (row.length() == rows[0].length())
		for x in row.length():
			if row[x] == ".": continue
			var p: = Vector2i((32 - row.length()) / 2 + x, 30 - rows.size() + y)
			for off in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if img.get_pixelv(p + off).a == 0: img.set_pixelv(p + off, Color(ink.k))
			img.set_pixelv(p, Color(ink[row[x]]))
	img.resize(96, 96, Image.INTERPOLATE_NEAREST)
	cache[key] = ImageTexture.create_from_image(img)
	return cache[key]

func symbol(g, kind: String, box: Rect2):
	if kind == "Device": kind = DEVICES[g.stage]
	var size: float = ART[kind].size()
	var width: float = ART[kind][0].length()
	var unit: = box.size.x / (maxf(size, width) + 3)
	g.draw_texture_rect_region(texture(kind, g.stage), Rect2(box.get_center() - Vector2(16, 31 - size / 2) * unit, Vector2.ONE * 32 * unit), Rect2(0, 0, 96, 96))

func prop(g, kind: String, point: Vector2, near: bool, used: bool = false):
	var d = g.draw_target
	var tint: = Color(INK[kind])
	var unit: = 4 if kind == "Portal" or kind in DEVICES or (g.touch.enabled and kind in ["Spring", "Shop", "Shrine", "Reforge"]) else 3
	var rel: Vector2 = g.player - point
	var height: float = ART[kind].size() * unit
	var clock: float = g.anim_time * 3 + point.x * 0.03
	var bob: = roundf(sin(clock) * 3) if kind in ["Event", "Contract", "Tome", "Mirror"] else 0.0
	var alpha: = 0.43 if absf(rel.x) < 42 and rel.y < 0 and rel.y > - height - 12 else 1.0
	var center: = Vector2(0, - height * 0.5)
	d.draw_texture_rect(g.SOFT81, Rect2(-47, -10, 94, 22), false, Color(0, 0, 0, 0.8))
	if g.options84.glow and not used:
		d.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2.ONE * 69, Vector2.ONE * 138), false, Color(tint, (0.56 if near else 0.24) * alpha))
	var tone: = Color("7a758b") if used and g.helper.id < 0 else (Color(1.16, 1.12, 1.06) if near else Color.WHITE)
	d.draw_texture_rect(texture(kind, g.stage), Rect2(-16 * unit, -30 * unit + bob, 32 * unit, 32 * unit), false, Color(tone, alpha))
	if used: return
	if kind == "Shop" and fmod(clock, 9) > 8.35:
		for x in [-12, 6]:
			d.draw_rect(Rect2(x, -33, 6, 3), Color("20172f", alpha))
	if kind == "Spring" or kind == "Portal":
		for j in 5:
			var t: = fposmod(clock * 0.28 + j * 0.2, 1.0)
			var p: = Vector2(sin(j * 3.9 + t) * 26, -10 - height * 0.8 * t)
			d.draw_rect(Rect2(p.round(), Vector2.ONE * 3), Color(tint, alpha * sin(PI * t)))
	for i in (5 if near and g.options84.particles > 0 else 2):
		var phase: = clock + i * 2.45
		var q: = Vector2((-1 if i % 2 else 1) * (32 + 6 * sin(phase)), - height * 0.56 - 18 * cos(phase))
		g.evolution.glint(d, q, 4, 2.6 + 1.2 * cos(phase), tint, alpha * (0.55 + 0.4 * sin(phase)))


func covers_seal(g, box: Rect2) -> bool:
	if g.boss_link.in_focus(g):
		var space: = box.grow(68)
		if space.has_point(g.player) or space.has_point(g.double_position) or space.has_point(g.swap_path.flank_point): return true
		var boss: Dictionary = g.mirror.boss(g)
		if not boss.is_empty() and space.has_point(boss.p): return true
	if not g.seal_locked: return false
	var margin: = box.grow(64)
	if margin.has_point(g.player) or (g.double_active and margin.has_point(g.double_position)): return true
	if g.crown == g.sovereign:
		var c = g.sovereign
		if c.key == 1 and margin.has_point(g.player.lerp(g.double_position, 0.5)): return true
		if c.key == 3 and margin.intersects(g.seal_view.zone([c.trial.needle.start, c.trial.needle.finish], 1)): return true
		if c.key == 5:
			var shells = c.trial.shells
			for i in 3:
				if margin.has_point(shells.position(i, c.trial.elapsed)): return true
		if c.key == 4 and not c.swap_seen:
			var ends: Array = c.keep.gate_ends(c)
			if margin.intersects(g.seal_view.zone(ends, 1)): return true
	for goal in g.compass.goals:
		if margin.has_point(goal): return true
	return false

func label(g, p: Vector2, title: String, tint: Color, active: bool, dy: float, tip: String = ""):
	var mobile: bool = g.touch.enabled
	var size: = (24 if active else 22) if mobile else (15 if active else 14)
	var tip_size: = 19 if mobile else 13
	var h: = 36 if mobile else 24
	var width: = clampf(g.font.get_string_size(g.ui_text(title), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 28, 72, 336 if mobile else 230)
	var rel: Vector2 = g.player - p
	if absf(rel.x) < width / 2 + 18 and rel.y < 0 and rel.y > dy - h: dy = h * 2.3 if not tip.is_empty() else h
	var pos: = p + Vector2(0, dy)
	var w: = 0.0 if tip.is_empty() else minf(380, g.font.get_string_size(g.ui_text(tip), HORIZONTAL_ALIGNMENT_LEFT, -1, tip_size).x + 22)
	if covers_seal(g, Rect2(pos - Vector2(width / 2, h / 2), Vector2(width, h))): return
	if w > 0 and covers_seal(g, Rect2(pos - Vector2(w / 2, 1.5 * h + 2), Vector2(w, h))): return

	if not active and dy < 0:
		var area: = Rect2(pos - Vector2(width * 0.5 + 18, h * 0.5), Vector2(width + 36, h + 54))
		for foe in g.enemies:
			if area.has_point(foe.p): return
			if foe.boss and area.intersects(Rect2(foe.p - Vector2(97, 198), Vector2(194, 210))): return
		if g.double_active and area.grow(30).has_point(g.double_position): return
		if mobile and g.boss_link.opening > 0:
			var screen: Vector2 = g.dungeon_view.position + g.project_ground(pos) * g.dungeon_view.scale
			if absf(screen.x - g.touch.FLANK.x) < width * 0.5 + 54 and absf(screen.y - g.touch.FLANK.y) < h * 0.5 + 54: return
	g.upright98(pos)
	g.cute_panel(Rect2( - width / 2, - h / 2, width, h), Color("211931", 0.95 if active or mobile else 0.82), Color(tint, 1 if active else 0.55), h / 2, 1)
	g.text_center_fit(pos + Vector2(0, roundf(size * 0.35)), title, width - 10, size, tint)
	if not tip.is_empty():
		g.upright98(pos)
		g.cute_panel(Rect2( - w / 2, -1.5 * h - 2, w, h - 1), Color("13152b", 0.94), Color.TRANSPARENT, 10, 0)
		g.text_center_fit(pos + Vector2(0, - h - 2 + tip_size * 0.35), tip, w - 10, tip_size, Color("ffefd3"))
