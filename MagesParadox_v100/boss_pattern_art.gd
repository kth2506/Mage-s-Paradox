extends RefCounted



const MOTIFS: = [
	["87adf6", "ffc56a", ["...aaaaa...", "..aw...aa..", "..aa...aa..", "..aa...aa..", ".bbbbbbbbb.", ".bwwwwwwwb.", ".baakkkaab.", ".baaakaaab.", ".baakkkaab.", ".bbbbbbbbb."]],
	["c27eff", "ffe097", ["a.........a", "abbb...bbba", "abwwb.bwwba", "abbbbwbbbba", "abwwbwbwwba", "abbbbwbbbba", "abwwbwbwwba", "aaaaabaaaaa", "....aba....", ".....a....."]],
	["ed4369", "ffb85e", [".....b.....", "....bwb....", "...bwaab...", "..bwaaaab..", "..baawaab..", ".baawwwaab.", ".baaawaaab.", ".baaaaaaab.", "..baaaaab..", "...bbbbb..."]],
	["59e7ec", "ffe279", [".....bw....", "....bwb....", "...bwb.....", "..bwb...aa.", "..bwwwwwba.", "aabbbbbwb..", ".aa...bwb..", ".....bwb...", "....bwb....", "....wb.....", "....b......"]],
	["aa72f7", "76e9ff", [".....w.....", "....bwb....", "...bwwab...", "..bwwaaab..", ".bwbaaaabb.", "bwbaaaaabbw", ".abaaaabb..", "..abaabb...", "...abbb....", "....ab.....", ".....b....."]],
	["6dd078", "ffb8ce", [".....b.....", "..b.bwb.b..", "..bbwwwbb..", "..bbbwwbb..", "...bbbbb...", ".aaaabwaaa.", "awwaa.aaawa", "aaaa...aaaa", ".aaaaaaaaa.", "...aaaaa..."]],
	["4ea7f2", "97fff4", [".....b.....", "....bwb....", "...aaaaa...", "..awbbbba..", "..awabbba..", "..abbabba..", ".abbbaabba.", "awwwwwwwwwa", "aaaaaaaaaaa", "....bbb...."]],
	["9a93ff", "c4faff", ["b....w....b", "bba..b..abb", "bwba.b.abwb", "awwbababwwa", ".abbbwbbba.", "...aawaa...", "..bbbwbbb..", ".bwa.b.awb.", ".ba..b..ab.", ".....b....."]],
	["7cdfe6", "ffc6a2", ["....bbb....", "...bwwab...", "...bwaab...", "...baaab...", "....bbb....", "a....w....a", "awaa...aawa", "abwabaabwba", ".abwbabwba.", "..aabbbaa..", "....aaa...."]],
	["bd7aff", "ffc755", [".....b.....", "b...bwb...b", "bb.bbbbb.bb", "bwbbbabbbwb", ".bbaawaabb.", ".baawwwaab.", ".bbaawaabb.", ".bbbbbbbbb.", ".waaaaaaaw."]],
	["f0a353", "fff1a3", ["....bbb....", ".bb.bab.bb.", ".bbaaaaabb.", "..aawwbaa..", "bbaaw..aabb", "baab...baab", "bbaa..baabb", "..aabbbaa..", ".bbaaaaabb.", ".bb.bab.bb.", "....bbb...."]],
	["ff663e", "ffcf56", ["........a.a", "......aaa..", "....abba.aa", "...awwbaaa.", "..awwwbba..", ".awwakabb..", "awbakkkab..", "abakkkkba..", "abbakkba...", ".aabbaa...."]],
	["5ae7c6", "b2a5ff", ["........bbb", "......bbwwb", "....bbawwb.", "...baawwa..", "..baawabba.", ".baawab....", ".aawabbb...", ".awab......", ".wab.......", "b.........."]],
	["b280fd", "ffc56d", ["....bbb....", "..bbkkkb...", "..bkkkkaa..", ".bkkkkkaab.", ".bkkkkkaab.", ".bkkkkkaab.", "..bkkkaaa..", "..abbaaab..", "...baabb...", ".....b....."]],
	["f0a860", "fff2b2", ["..bbbbbbb..", "..awwwwwa..", "..abbbaba..", "...abbba...", "....aba....", ".....w.....", "....aba....", "...a.b.a...", "..a.bbb.a..", "..abwwwba..", "..bbbbbbb.."]],
	["ff9559", "fff5b6", [".....a.....", "....aba....", "...aabaa...", "..aabbbaa..", ".waabbbaaw.", ".wwabbbaww.", ".bwwaaawwb.", "..bwwawwb..", "...bbabb...", ".....b.....", "..........."]],
	["ffcc59", "ff9467", ["....bbb....", "...b...b...", "..bbbbbbb..", "...aaaaa...", "..aawwwaa..", "..awwwwwa..", "..aawwwaa..", "...aaaaa...", "..bbbbbbb..", ".....b.....", "....bbb...."]],
	["79efad", "fff4b5", ["....bb.....", "...bb......", "..bb....w..", ".abw...www.", ".abw....w..", ".abbw......", ".aabbw.....", "..aabbb..b.", "...aabbbb..", "....aaaa...", "..........."]],
	["79ddff", "e4ffff", [".....b.....", "..a.aba.a..", "..aa.b.aa..", "...abbba...", ".a..bwb..a.", "bbbbwwwbbbb", ".a..bwb..a.", "...abbba...", "..aa.b.aa..", "..a.aba.a..", ".....b....."]],
	["bc8aff", "ffe3ae", [".....b.....", "....bbb....", "....bwb....", "...abwba...", "..abwwwba..", "bbwwwkwwwbb", "..abwwwba..", "...abwba...", "....bwb....", "....bbb....", ".....b....."]],

	["ef8758", "ffe07c", ["...........", ".......bb..", ".....bbwwb.", "...bbwwbbb.", ".bbwbbbaab.", ".bbbbaaaab.", ".abbaabbaa.", ".aakaaaaak.", ".aaaaaakaa.", ".bbbbbbbbb."]],
	["9586ff", "9ffff6", ["...........", "..aaaaaaa..", "..awwwwwa..", "..awbbawa..", "..awwwwwa..", "..awbkbwa..", "..awwwwwa..", ".aaaaaaaba.", ".awwwwakwa.", "..aaaaaaba."]],
	["ff6142", "ffd879", ["...........", "......a....", "....aaa....", "..a.aba.a..", "..aaabaaa..", ".aabbabbaa.", ".abbawabba.", ".abawwwaba.", "..abwwwaa..", "...aaaaa..."]],
	["6cdccc", "ffabdf", ["...........", ".......aaa.", "......awak.", ".....aw.ka.", "....aw.aa..", "...awaa....", "..awa...bb.", ".awa...b.b.", ".a.bbb.b...", "...b..b...."]],
	["9974ef", "ffce51", ["...........", "..bbba.....", ".bwbbw.....", ".bwkkb.....", ".bwkkb.....", "..bbbbb....", "......bb.b.", ".......bbb.", "......b.bb.", ".....bb..b."]],
	["f98eaa", "fff4cf", ["...........", "...bbbbb...", "..bwwwwwa..", ".bwwwbbbaa.", ".bwbbbbbaa.", ".bwbbbaaaa.", ".baabaaaaa.", "..baaaaaa..", "...aaaaa...", "....bbb...."]],
	["f06072", "ffce86", ["...........", "..b.....b..", "..b..b..b..", "..ab.b.ba..", "...abbba...", ".b...a...b.", ".ab.aaa.ba.", "..baaaaab..", ".....a.....", "...baaaa..."]],
	["ba6dff", "83efff", ["...........", "....aaa....", "...abbba...", "..abwbbba..", ".abwwbbbba.", "..aaaaaaa..", "..ba.b.ab..", "..ba.b.ab..", ".a..a.a..a.", "..a.....a.."]],
	["4479cb", "f3ff87", ["...........", ".....aaa...", "....a...a..", "....a...a..", "....b...a..", "...bbb..a..", "..bbwwb.a..", "..bbwbb.a..", "...bbb..a..", ".......a..."]],
	["4788e7", "9cffef", ["...........", "....bbb....", "...bwawb...", "....bbb....", ".....a.....", "..bbbbbbb..", ".....a.....", ".b...a...b.", ".bb.aaa.bb.", "..bbbabbb..", "....bbb...."]],
	["e09a4f", "b4fcff", ["...........", "..b..a..b..", "..bb.a.bb..", "...baaab...", "..bbaaabb..", ".abakwkaba.", "..bbaaabb..", "...baaab...", "..bb.a.bb..", "..b..a..b.."]],
	["e3684e", "ffb152", ["...........", "..aaaaaa...", "..awwwwwb..", "..abbbbbb..", "...aaaab...", "....bb.....", "....bb.....", "...abb.....", "..aaa......", "..aa......."]],
	["8560d3", "ffff94", ["...........", ".......bb..", ".....bbwb..", "....bwwba..", "...bwwaba..", "..bbwaaa...", "..bwaba....", "..bab......", "..aa.......", ".a........."]],
	["56ce98", "cfff70", ["...........", ".a.......a.", ".aw.....wa.", "..aw...wa..", "...aw.wa...", "....bbb....", "...bbbbb...", "..bkbbbkb..", "..bb...bb..", "...b...b..."]],

	["e93f66", "ff9862", ["....aaa....", ".ba.aba.ab.", ".abbaabbba.", "..abwwwba..", "aaawkkkwaaa", "abbwkkkwbba", "aaawkkkwaaa", "..abwwwba..", ".abbbaabba.", ".ba.aba.ab.", "....aaa...."]],
	["ed553a", "ffcb5a", ["...........", ".....b.....", "..b.bbb.b..", "..abbbaba..", "..aaabaaa..", ".baabbbaab.", "..baaaaab..", "...baaab...", "..aa.b.aa..", ".....b....."]],
	["e35597", "98fff5", ["...........", ".a.......a.", ".ab.....ba.", ".abbaaabba.", "..awwwwwa..", "..bkkwkkb..", "..wawwwaw..", "...wwkww...", "....awa....", ".....a....."]],
	["df74c5", "fffba7", ["...........", "....bbb....", "..bbbwbbb..", ".bwwwawwwb.", "..bwababw..", "...baaaa...", "..bwababw..", ".bwwwawwwb.", "..bbbwbbb..", "....bbb...."]],
	["76bfee", "c1faff", ["...........", ".....b.....", "....bwb....", "....bwa....", "..b.bwa.b..", ".bwwbwabwa.", ".bwaawabwa.", "..baaabaa..", "...baaab...", "....aaa...."]],
	["ab77ef", "ffe88a", ["...........", "....bbb....", "...bw......", "..bw...b...", "..ba..bwb..", "..ba...b...", "..baa......", "...baaa.b..", "....bbbbb..", "......b...."]],
	["7bc8f6", "ffdf98", ["...........", "....www....", "..wwwwwaa..", ".bwwwwwwwb.", "bwbaaaaabwb", "babwkakwbab", "bb.aawaa.bb", "...aaaaa...", "....bbb....", "...a...a...", "..........."]],
	["e39049", "abef74", [".......aa..", ".aaaa.aawa.", ".awaa.aaa..", "..aa.b.a...", "....bwb....", "...bbwbb...", "....bwb....", "...a.b.aa..", "..aaa.aawa.", ".awaa.aaaa.", "..aa......."]],
	["f8b376", "fb646f", ["...........", "...........", ".aaaaaaaaa.", "awwwwwwwwwa", "aawwwwwwwaa", "awaaabbbaaw", "awwaabwbawa", "awaawbbbawa", "aaawwwwwaaa", ".aaaaaaaaa.", "..........."]],
	["c4adfc", "69f3fe", [".....b.....", "....bwb....", "....bwb....", "...bwawb...", "...bwaab...", "..bwaaaab..", "..bwaaaab..", "..baaawwb..", "...baaab...", "....bbb....", "..........."]],
	["ffaa4c", "8df3d6", ["..bb...bb..", ".bwwbabwwb.", ".bwwbabwwb.", "..baaaaab..", "..aawwwaa..", "..akaaaak..", "..aakkkka..", "...aaaaa...", "....aka....", ".....k.....", "..........."]],
	["89d369", "ff96af", [".........b.", "..bbbb..bwb", ".bwwbab..b.", ".bwaaab.b..", "..baab..b..", "...bb..baab", "....b.baaab", ".bb.bbaabb.", "baabb.bb...", ".abb.......", "..b........"]],
	["f59d50", "fff9ad", [".....b.....", ".b..bbb..b.", "..baaaaab..", "..aawwwaa..", ".bawwwwwab.", "bbawwwwwabb", ".bawwwwwab.", "..aawwwaa..", "..baaaaab..", ".b..bbb..b.", ".....b....."]],
	["8875f1", "fbdf52", [".....bbbb..", "....bwwb...", "...bwwb..a.", "..bwwb..aa.", "..bwwbbbb..", ".abwwwwwb..", "aabbbbwb...", "....bwb..a.", "...bwb..aa.", "..bwb......", "..bb......."]],
	["54dfd7", "ff98c7", ["....aaa....", "...bwwwb...", "..bwbbawb..", "..bwbkbaa..", "..baabbaa..", "...baaaa...", "....baa....", ".....a.....", "....a......", "...a.......", "..a........"]],
	["6399e8", "ffcb59", ["a....b....a", "wa..bbb..aw", "wwaaabwaaww", "awwawwwawwa", ".aawkwkwaa.", ".aawbbbwaa.", "..aawbwaa..", "...aawaa...", "....bwb....", "...bb.bb..."]],
	["805bc7", "82eee3", ["....b......", "...bwb.....", "..bwaab..b.", "..baabb....", "...bb..a...", "....a.aaa..", "..aaaaaaka.", ".aawaakaaka", "aaawaaaaaaa", "..aaa.aaa..", ".a..a....a."]],
	["efb785", "ff7179", ["b.........b", "ab...b...ba", "awb.bwb.bwa", "awwbwwwbwwa", ".awwwbwwwa.", ".aawwbwwaa.", "..baawaab..", ".bwb.ab.b..", "bb...a...b.", "....a......", "..........."]],
	["f77141", "ffdf65", ["......b....", "....bbw....", "...bwwab...", "..bawwwab..", "...baaab...", ".....k.....", "..bwwwwab..", "..bwwabab..", "..bwaaaab..", ".bbbbbbbbb.", ".bawwwaaab."]],
	["7e99c9", "f5edda", ["......bbbbb", "....bbwwwab", "...bwwwaab.", "..bwwwabb..", "..bwabaaab.", ".baababb...", ".baaabb....", "..bba......", ".aba..bbbb.", ".ba........", "a...bbbbbbb"]],
	["52cbd8", "fd92d1", ["...aaaa....", "..awwbaa...", ".aww...ba..", "awba..a.ba.", "aw....a.ba.", "ab..aaa.ba.", ".aa...baa..", "..aaaaa..a.", "......a.awb", "..aw...a.ab", "..aa....bb."]],
	["e45e7e", "ffc75c", [".b.......b.", ".b.aaaaa.b.", ".bbaawaabb.", "..baaaaab..", "bbbaabaabbb", "..baaaaab..", ".bbakakabb.", "b.bwwawwb.b", "b..baabb..b", "b.b.....b.b", "..b.....b.."]],
	["ae94c5", "b4f864", ["..aaaaaaaa.", ".awwwwwwwaa", "awaaaaaaaak", "akbbbbbbaka", "akaabbaakaa", "akaabbaakaa", "akaabbaakaa", "akaabbaakaa", "akbbbbbbak.", "akkkkkkkak.", "aaaaaaaaaa."]],
	["bb5cdb", "ffab56", [".....b.....", "..a..b..a..", "...aaaaa...", ".aabbbbbba.", "aawbakabwaa", "awbakkakbwa", "aawbakkbwaa", ".aabbbbbaa.", "...aaaaa...", "..b..a..b..", ".....a....."]],
	["eba44f", "a4dfff", [".bbbbbbbbb.", "..bwwwwab..", "..baaaaab..", "..baaaabb..", "...baabb...", "....bb.....", "...bawb....", "..bw.a.ab..", "..b.aaa.b..", "..baaaaab..", ".bbbbbbbbb."]],
	["9e77ef", "ffe288", [".......bbbb", ".....bbbwbb", "....bbwwbb.", "....awwb.b.", "...abwbbb..", "..aawb.ba..", "..aw.bba...", ".awaaaa....", ".wb........", "b........b.", "......bbbbb"]],
]
var cache: Dictionary = {}

func icon(id: int) -> Texture2D:
	if cache.has(id): return cache[id]
	var entry: Array = MOTIFS[id]
	var palette: = {"w": Color("fffce3"), "k": Color("30213e"), "a": Color(entry[0]), "b": Color(entry[1])}
	var img: = Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	for y in entry[2].size():
		var row: String = entry[2][y]
		for x in row.length():
			if row[x] == ".": continue
			var p: = Vector2i(x + 1, y + 1)
			for v in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if img.get_pixelv(p + v).a == 0: img.set_pixelv(p + v, Color("21132e"))
			img.set_pixelv(p, palette[row[x]])
	cache[id] = ImageTexture.create_from_image(img)
	return cache[id]

func stamp(g, id: int, p: Vector2, size: float, alpha: float, stretch: = Vector2.ONE):
	var span: Vector2 = (Vector2.ONE * size * stretch).round()
	var c: = Color(MOTIFS[id][0])
	if g.options84.glow and alpha > 0.45:
		g.draw_target.draw_texture_rect(g.GLOW_ART, Rect2(p - span, span * 2), false, Color(c, alpha * 0.55))
	g.draw_target.draw_texture_rect(icon(id), Rect2((p - span / 2).round(), span), false, Color(Color.WHITE, alpha))

func theme(g) -> int:
	if g.crown == g.upper: return 40 + g.upper.k
	if g.crown == g.sovereign: return 20 + g.sovereign.key
	if g.crown.id >= 0: return 15 + g.crown.id
	return g.island_region + 5 if g.island_region >= 0 else g.stage

func attack(g, m: Dictionary):
	var id: = theme(g)
	var active: bool = m.active
	var wind: = 1.0 - smoothstep(0.0, 1.45, m.warning)
	var t: = clampf(1.0 - m.duration / m.get("art_span", 0.34), 0, 1) if active else 0.0
	var c: = Color(MOTIFS[id][0])
	var gold: = Color(MOTIFS[id][1])
	var alpha: = 1.0 if active else lerpf(0.24, 0.96, wind * wind)
	if m.radius <= 0:
		strip(g, id, m.rect, c, gold, alpha, wind, active, t)
	else:
		bloom(g, id, m, c, gold, alpha, wind, t)
		if m.has("jump_from") and not active and m.warning <= 1.08:
			var origin: Vector2 = m.jump_from
			for i in range(1, 13):
				var u: = i / 13.0
				var spot: = origin.lerp(m.pos, u) - Vector2(0, 260 * u * (1 - u))
				var lit: = absf(1.0 - m.warning / 1.08 - u) < 0.11
				var size: = 8 if lit else 4
				g.draw_target.draw_rect(Rect2(spot.round() - Vector2.ONE * size * 0.5, Vector2.ONE * size), gold if lit else Color(c, 0.7))

func strip(g, id: int, band: Rect2, c: Color, gold: Color, alpha: float, wind: float, active: bool, t: float):
	var d = g.draw_target
	var dir: = Vector2.RIGHT if band.size.x > band.size.y else Vector2.DOWN
	var side: = dir.orthogonal()
	var half: = band.size.dot(side.abs()) * 0.5
	var length: = band.size.dot(dir)
	var mid: = band.get_center()
	var power: = sin(PI * t) if active else wind * 0.52
	var start: = mid - dir * length * 0.5
	var end: = mid + dir * length * 0.5
	d.draw_rect(band, Color("24112f", 0.18 + alpha * 0.25))
	d.draw_rect(band, Color(c, alpha * (0.39 if active else 0.15)))
	for s: float in [-1, 1]:
		var off: = side * s * (half - 2)
		d.draw_line(start + off, end + off, Color("ff674e", alpha), 3)
		d.draw_dashed_line(start + off, end + off, Color("fff2a6", alpha if active else alpha * 0.55), 2, 12)
	var n: = maxi(1, roundi(length / (60 if id == 1 else 48)))
	var unit: = length / n
	var amp: float = half * (0.23 + power * 0.54)
	var wave: = float(g.anim_time) * 5
	for j in n:
		var p: = start + dir * (j + 0.5) * unit
		if p.distance_squared_to(g.player) > 970 * 970: continue
		if id == 1 and j % 4 == 1:
			stamp(g, id, p, 34 + power * 13, alpha, Vector2(0.65 + power * 0.55, 1))
			continue
		var a: = p - dir * unit * 0.5
		var b: = p + dir * unit * 0.5
		var sign_j: = 1 if j % 2 else -1
		var path: PackedVector2Array
		match id:
			0, 24:
				var h: = amp * (0.44 if j % 2 else 0.84)
				path = PackedVector2Array([a, p - dir * 10 + side * h, p + dir * 10 + side * h, b, p + dir * 10 - side * h, p - dir * 10 - side * h, a])
			1:
				var flutter: = wave * 1.6 + j * 1.3
				var sheet: = p + side * amp * 0.4 * sin(flutter)
				var spine: = dir.rotated(cos(flutter) * 0.44)
				var across: = spine.orthogonal() * (6 + 5 * absf(sin(flutter)))
				var corner: = sheet - spine * 10 - across
				path = PackedVector2Array([corner, sheet + spine * 10 - across, sheet + spine * 10 + across * 0.4, sheet + spine * 6 + across, sheet - spine * 10 + across, corner])
				d.draw_colored_polygon(path.slice(0, 5), Color(gold, alpha * 0.95))
				for line in range(2):
					var origin: = corner + spine * 4 + across * (0.5 + line * 0.5)
					d.draw_line(origin, origin + spine * (12 - 4 * line), Color("622d6d", alpha), 2)
			2:
				var root: = p + side * (half - 5) * sign_j
				var tip: = p - side * amp * sign_j
				path = PackedVector2Array([root - dir * 14, tip, root + dir * 14])
				d.draw_colored_polygon(path, Color(c, alpha * 0.85))
			3:
				path = PackedVector2Array([a, p - dir * 4 + side * amp * sign_j, p + dir * 4 - side * amp * sign_j, b])
			4, 7, 18, 33, 38, 39:
				path = PackedVector2Array([a, p - side * amp, b, p + side * amp, a])
				d.draw_colored_polygon(PackedVector2Array([a, p - side * amp, b]), Color(gold, alpha * 0.42))
			9, 26, 29:
				path = PackedVector2Array()
				for k in range(7):
					var f: = j + k / 6.0
					path.append(start + dir * f * unit + side * sin(f * 1.8 + wave) * amp * 0.74)
				d.draw_polyline(path, Color(c, alpha * 0.72), 11)
				d.draw_circle(path[3] + side * 4, 3, Color(gold, alpha))
			10:
				path = PackedVector2Array([a, p + side * amp, b, p - side * amp, a])
				d.draw_line(p - dir * amp + side * amp, p + dir * amp - side * amp, Color(gold, alpha), 3)
			_:
				path = PackedVector2Array([a, p + side * amp * sign_j, b])
		d.draw_polyline(path, Color("29132c", alpha), 4 if id == 1 else 6)
		d.draw_polyline(path, Color(gold if active else c.lightened(0.35), alpha), 2 if id == 1 else 3)
		if id != 1 and j % 3 == 1:
			stamp(g, id, p, minf(half * 1.8, 34 + 14 * power), alpha)
		elif active and g.options84.particles > 0:
			var shard: Vector2 = p + side * sign_j * half * sqrt(t)
			d.draw_rect(Rect2(shard.round(), Vector2.ONE * 5), Color(gold, 1 - t))

func bloom(g, id: int, m: Dictionary, c: Color, gold: Color, alpha: float, wind: float, t: float):
	var d = g.draw_target
	var center: Vector2 = m.pos
	var inner: float = m.inner
	var r: float = m.radius
	var active: bool = m.active
	var reach: = r - inner
	var petals: = clampi(roundi(r / 14), 5, 14)
	var flash: = sin(t * PI)
	var clock: = float(g.anim_time)

	if active and g.options84.glow:
		for sign_x in [-1, 1]:
			var spot: = center + Vector2(sign_x * (inner + reach * 0.53), 0)
			var span: = Vector2.ONE * reach * 0.5
			d.draw_texture_rect(g.GLOW_ART, Rect2(spot - span, span * 2), false, Color(gold, flash * 0.92))
	for k in range(32):
		var u: = Vector2.from_angle(TAU * k / 32)
		var v: = Vector2.from_angle(TAU * (k + 1) / 32)
		var face: = PackedVector2Array([center + u * r, center + v * r, center + v * inner])
		if inner > 0: face.append(center + u * inner)
		d.draw_colored_polygon(face, Color(c, alpha * (0.38 if active else 0.16)))
	if id == 6 and inner > 0:

		var foam: = PackedVector2Array()
		var edge: = lerpf(r - 7, inner + 7, wind)
		for j in 97:
			var angle: = TAU * j / 96
			foam.append(center + Vector2.from_angle(angle) * (edge + sin(angle * 12 - clock * 6) * 5))
		d.draw_polyline(foam, Color("217fcf", alpha), 8)
		d.draw_polyline(foam, Color("b5fffc", alpha), 3)
		for j in range(0, 96, 4):
			d.draw_rect(Rect2(foam[j] - Vector2(3, 3), Vector2(6, 6)), Color(Color.WHITE, alpha))
	for k in petals:
		var u: = Vector2.from_angle(TAU * k / petals)
		var side: = u.orthogonal()
		var edge: = center + u * r
		var size: = minf(r * 0.16, 12)
		var depth: = minf(reach * 0.33, 9 + wind * 11)
		var warn: = Color("ff7856", alpha)
		for radius in ([r, inner] if inner > 0 else [r]):
			var p: Vector2 = center + u * radius
			var peak: = p - u * depth * (1 if radius == r else -1)
			var bracket: = PackedVector2Array([p - side * size, peak, p + side * size])
			d.draw_polyline(bracket, Color("351733", alpha), 6)
			d.draw_polyline(bracket, Color("fff3b0") if active else warn, 3)
		if not active and wind < 0.08: continue
		var root: = edge - u * depth
		var point: = root - u * (reach - depth) * 0.54
		var width: = side * size
		var poly: PackedVector2Array
		match id:
			5, 12, 17, 22, 32, 37:
				poly = PackedVector2Array([point, root - width, edge - u * 6, root + width])
			6, 8, 13, 16, 19, 25, 27, 29, 36:
				var wave: = sin(k * 2 + clock * 5)
				var p: = root - u * (reach - depth) * 0.23
				d.draw_circle(p, 6 + wave * 2, Color("281934", alpha))
				d.draw_circle(p, 5 + wave * 2, Color(gold, alpha))
				d.draw_circle(p - Vector2(1, 2), 2, Color(Color.WHITE, alpha))
				continue
			11:
				poly = PackedVector2Array([point - width, root - u * 3, edge + width * 0.45, point + width])
			14, 34:
				d.draw_line(root, root - u * size, Color(gold, alpha), 4)
				continue
			_:
				poly = PackedVector2Array([point, root - width, root + width])
		d.draw_colored_polygon(poly, Color(c, alpha * 0.76))
		d.draw_line(point, root, Color(gold, alpha * 0.8), 2)
	if inner > 0:
		for i in range(4):
			var angle: = i * PI / 2 + clock * (0.45 if id == 6 else -0.6)
			stamp(g, id, center + Vector2.from_angle(angle) * (inner + reach * 0.49), minf(reach * 0.7, 42 + flash * 13), alpha)
	elif wind > 0.02 or active:
		var p: = center
		if id == 11: p += Vector2(40, -74) * (1 - wind)
		elif id == 5: p.y -= 25 * (1 - wind)
		elif id == 12: p.x += sin(clock * 5) * 8
		elif id in [14, 34]:
			var hand: = Vector2.from_angle(clock * 2) * r * 0.65
			d.draw_line(center, center + hand, Color(gold, alpha), 4)
		stamp(g, id, p, minf(r * 0.9, 32 + 10 * wind + flash * 21), alpha)
	if active and g.options84.particles > 0:
		for i in petals:
			var u: = Vector2.from_angle(TAU * i / petals + 0.18)
			var p: = center + u * (inner + reach * (0.25 + sqrt(t) * 0.6))
			var tail: = p - u * minf(15, reach * 0.22)
			d.draw_line(tail, p, Color(gold, 1 - t), 4)
			d.draw_rect(Rect2(p.round() - Vector2.ONE * 2, Vector2.ONE * 4), Color(Color.WHITE, 1 - t))

func caster(g, pos: Vector2):
	if g.seal_locked or g.room_clear: return
	var remaining: = INF
	var striking: = false
	for m in g.biome_marks82:
		if not m.get("major", false) or m.get("seal", false): continue
		if m.active: striking = true
		else: remaining = minf(remaining, m.warning)
	if remaining == INF and not striking: return
	var id: = theme(g)
	var d = g.draw_target
	var power: = 1.0 if striking else 1.0 - smoothstep(0, 1.45, remaining)
	var offset: = 140 if id < 5 else 136
	if g.crown == g.sovereign:
		offset = roundi((g.sovereign.ART[g.sovereign.key].count(" ") + 3) * (9 if g.sovereign.final else 8) * (1 + 0.05 * g.boss_phase)) + 30
	elif g.crown.id >= 0: offset = 207 if g.crown.hard else 164
	elif g.island_region >= 0: offset = g.archipelago.height(g.island_region) + 31
	if g.upper.dives.live(g):
		offset = roundi(160 + g.upper.dives.art.lift(g.upper.dives, g.boss_counter_regions[0]))
	var center: = pos - Vector2(0, offset + sin(g.anim_time * 4) * 3)
	var color: = Color(MOTIFS[id][1])
	for side: float in [-1.0, 1.0]:
		var tip: = center + Vector2(side * (36 - 12 * power), 0)
		var wing: = PackedVector2Array([tip + Vector2(side * 14, -7), tip, tip + Vector2(side * 14, 7)])
		d.draw_polyline(wing, Color("291635"), 6)
		d.draw_polyline(wing, color, 3)
		if g.options84.particles > 0:
			for j in range(3):
				var t: = fposmod(g.anim_time * 1.8 + j / 3.0, 1.0)
				var spark: = tip + Vector2(side * (1 - t) * 24, sin(PI * t) * side * 8)
				d.draw_rect(Rect2(spark.round(), Vector2.ONE * 4), Color(color, t))
	stamp(g, id, center, 31 + power * 11, 0.78 + power * 0.22)
