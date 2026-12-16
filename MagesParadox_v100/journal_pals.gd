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
const ART: = [BUNNY, KITTEN, WISP, FOX, PENGUIN, JELLY, OWL, DRAGON]



func pixels(d, at: Vector2, scale: float, x: float, y: float, w: int, h: int, hex: String):
	d.draw_rect(Rect2((at + Vector2(x, y) * scale).round(), (Vector2(w, h) * scale).round()), Color(hex))


const EYES: = [
	[6, 4, 10, "w"], [7, 4, 10, "p"], [9, 4, 8, "w"], [7, 5, 11, "a"],
	[7, 5, 9, "w"], [9, 5, 10, "m"], [6, 3, 10, "w"], [7, 4, 11, "m"]]
const HEART: = [".rr.rr.", "rwrrrrr", "rrrrrrr", ".rrrrr.", "..rrr..", "...r..."]
const BLOOM: = ["..rrr..", "..rwr..", "rrwgwrr", "rwgagwr", ".rwgwrr", "..rwr..", "..rrr.."]
const MOON: = ["..ggg.", ".gw...", "gw....", "gw....", "gw...g", ".gwwg.", "..gg.."]
const LEAF: = ["..o.g..", ".oaago.", "..aag..", "oaggggo", ".oaago.", "...o..."]
const ICE: = ["...b...", ".b.w.b.", "..bwb..", "bwwwwwb", "..bwb..", ".b.w.b.", "...b..."]
const NOTE: = ["ggggggg", "wawwwaw", "wwawaaw", "wwwawww", "ggggggg"]
const STAR: = ["...g...", "..gwg..", "ggwwwgg", ".gwwlg.", "..glg..", "..g.g.."]
const MOTIFS: = [MOON, HEART, STAR, LEAF, ICE, BLOOM, NOTE, STAR]
const DURATION: = 1.12
var faces: = {}

func face(id: int, frame: int) -> Array:
	if frame == 0: return ART[id]
	var key: = id * 3 + frame
	if faces.has(key): return faces[key]
	var rows: Array = ART[id].duplicate()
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
		_: return Vector2(-1.5 * lift, -3.3 * lift)


func body(g, d, p: Vector2, id: int, crowned: bool, scale: float, elapsed: = -1.0):
	var t: float = g.anim_time + id * 0.77
	var u: = clampf(elapsed / DURATION, 0, 1)
	var joy: = sin(u * PI) if u > 0 and u < 1 else 0.0
	var bob: = sin(t * 3.4)
	var hop: = maxf(0.0, sin(t * 2.3))
	var drift: = Vector2(0, -2.6 * hop if id in [0, 5] else bob)
	if joy > 0: drift = drift * (1 - joy) + offset(id, u)
	var at: Vector2 = (p + drift * scale).round()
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

func follow(g, book, id: int, crowned: bool):
	var t: = clampf((g.anim_time - book.fx_clock) / 0.5, 0, 1)
	var target: Vector2 = g.double_position
	var p: Vector2 = target
	if t < 1 and target.is_equal_approx(book.fx_start):
		p = book.fx_end.lerp(target, smoothstep(0, 1, t))
		p.y -= sin(PI * t) * 51
	var side: float = -1 if g.double_faces_left else 1
	var offset: = Vector2(side * 44, -25)
	if not g.on_floor(target + Vector2(side * 44, 0), 4) or (target + offset).distance_squared_to(g.player) < 44 * 44: offset.x *= -1
	body(g, g.draw_target, p + offset, id, crowned, 2, g.anim_time - book.rewards.cheer_at)
	heart(g, g.draw_target, p + offset + Vector2(0, -32), book.rewards.cheer_at, 2)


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
