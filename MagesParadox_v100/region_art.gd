extends RefCounted

# Six routes repeat after the archive. The small emblems also appear on the boss fan.
const ACCENTS := [Color("c1ee79"), Color("78f5e9"), Color("ffbe65"), Color("ffabe3"), Color("a6eaff"), Color("c4a0ff")]
const SHADOW := Color("15142d")
const GOLD := Color("ffdb89")
const PALE := Color("fff6de")
const PALETTES := [
	["25453f","447455","87b955","d4e47b","833747","d86243","ffb555"],
	["173e52","206571","3d9790","7cd5ac","a64375","f18c9d","ffccbb"],
	["332743","64404b","b46937","e8a857","244155","338497","7be7da"],
	["3e3460","6b5090","a779bd","f4b5df","b56661","ffb46f","ffeb9e"],
	["283854","496391","759ed1","badff4","88472e","d37b38","ffcf70"],
	["2a2146","50366d","835cac","d4a6ee","483559","965175","f49788"]
]
# x ink, d shadow, m midtone, b bright, l rim, r/s/h secondary ramp
const SIGNS := [
	"......ll. ....lbbm. ...lbbmd. ..lbbmmd. .lbbdmmd. .bbdmmd.. .bdmmd... ..md..... .d.......",
	"....l.... ...lwb... ..lwwbb.. .lwbbbbm. .lbbbbbm. .lbbbbmm. ..lbmmm.. ...mmm...",
	"...lll... .llbbbll. .lbmdmbl. lbm...mbl lbm...mbl lbm...mbl .lbmdmbl. .llbbbll. ...lll...",
	"...hhh... ..hhs.... .hhs..... .whs..... .whs..... .whhs...s ..whhssh. ...hhhh..",
	".......ww .....wwl. ...wwllm. .wwllmmm. wllmmll.. lmmllm... mllmm.... mm.......",
	"......llb .....llbb ....lwbbm ...lwbbm. ...lwbmm. ..lwbb... ..wbm.... .wm...... m........"
]
const VIGNETTES := [
	# Mossy stump and amber shelf fungi
	"...........ll....lb...... ...........blb..lbm...... .......llb.mbbmbmm....... ......lbblbbllbbbbl...... .....bbbmmbbbmmmbbmb..... ....mbmdmmmbmdddmmmd..... .....mdrrddrddrdrmd...... .....ddrsddrddrdrdd...... ..hsshrssrdrddrdrr..hh... .hswsshsrrdrdrddrr.hssh.. hssshsssrdrdrddrrrshsssr. .rrsrrrdrdrdrdrdrr.rrr... ...mddrdrddrdrrddm.mb.... ..lblmddrrrdddmmbblbbll.. .mbbmbmdddddmbbmmmbbbmm.. ...dddmmmbbmmddddddd.....",
	# Floating lotus
	".............h........... .........h..hwh..h....... .........shhwwwhhs....... ......hh.shhwwwhhs.hh.... ......hshhshhwhshhshh.... .......hssshhhssssh...... ..lll...rsssgggssr...lll. .lbbbbl...rrssrr...llbbbl lbbmbbblbbbbllbbblbbmmbbm mbbbmmmbbbllbbbbmmbbbbbmm .mmmmmbbbbmmbbbmmmmmdddm. ...dddmmmbbmmmmmdddd..... ......dddddddddd.........",
	# Observatory and its brass pendulum
	"..........ggg.......... .........gshsg......... .......hhssrsshh....... .....hssrrdddrsssh..... ....hsrdfflllfddrsh.... ...hsrdflfdddflddrsh... ...srdflfd.w.dflddrs... ..hsddlfd..w..dflddsh.. ..srdfld...w...dlfdrs.. .ggsdfld...gwwwdlfdsgg. ..srdfld..ss...dlfdrs.. ..hsddlfd....ddflddsh.. ...srdflfdddddflddrs... ...rsrdfflllllfddrsr... ....rssrdddddddrrsr.... ......rrsssgsssrr...... .......ddrrsrrdd....... ......hhsssgssshh...... .....srrddshsddrrs..... ....rdddddrsrdddddr....",
	# A moon caught in clouds
	"..........hhhhh......... ........hhwwhh.......... .......hwwhs............ ......hwwhs.......l..... .....hwwhs.......lwl.... .....hwwhs........l..... .....hwwhs.............. .....hwwhhs............. ......hwwhhs......h..... .......hwwwhhsssshh..... .......llhwwwwhhhhl..... .....llwllhhhhhhllwl.... ...llwlbbbbllllbbbbbl... ..lbbbbbbmmmbbbmmbbbbl.. llbbmmmmmmbbmmmmmmbbbbl. .mmmmddmmmmmmmmdddmmmm.. ....dddddddddddddd......",
	# Wind cutter
	"............shhh........ ............sr.......... ..........lls.l......... .........llws.ll........ .......lllwws.lll....... ......lllwwws.llbl...... ....lllbllwws.llbbl..... ...llbbbbllls.bbbmml.... ..lbmmmmbbbbs.bmmmmml... .........rrrsrr......... hhs......sssshsh.....hh. .shhhhhhhhhhhhhhhhhhhh.. ..rsssssrggsssggrsssr... ...rrrssrddssrddssrr.... .....rrrssssssssrr...... .......ddddddddd........",
	# Open folio and quill
	".....................llb ....................lwbb ..................llwbbm .................llwbbm. .................lwbbm.. ..hhhh..........lwbb.... .hwwwwhh......hlwb...hh. .hwwhhwwhh..hhwb..hhwwh. .hwssshhwwhhww..hhwsswh. .hwwwwwwhwlwwhhwwwwwwwh. .hwhsshhwwlwhhwwhhsshwh. .hwwwwwwhwlwwhhwwwwwwwh. .hwhhhwwhwlwhhwwwwhhhwh. .shhhhwhhhlhhhwwhhhhhsr. rssssshhhhlhhhhhhssssssr rrrrrrssssrssssssrrrrrrr ..........sr............"
]
const ACCOMPANIMENT := [
	".......ll...... .l.....bl..lll. .bl...bb..blb.. .mbb..mb.bbm... ..mmb.mbbbm..ll ...mmmbbm..bbm. ..ddmmmmmmmmm..",
	".....lllllll..... ...llbbbbbbbl.... ..lbbbbmbbbbbl... .lbbbbbmbbbbbbl.. lbbbbbbmbbbbbbbbl mbbbbbmmmbbbmmmmm .mmmmm...mmmmmmm. ...dd.....ddddd..",
	"......gg...... ..g..hssg..g.. .gshhsrrshhsg. ..hsrddddrsh.. .hsrd.g..drsh. .srd..gg..drs. gsrddggggddrsg gsrddggggddrsg .srd..gg..drs. .hsrd..g.drsh. ..hsrddddrsh.. .gshhsrrshhsg. ..g..hssg..g.. ......gg......",
	".......hh....... ....ll.hhl...... ...lbbllbbl..... ...lbblbbbl..... .llmbbmbbblbl... lbbmmmbbbmbbbl.. .mmmmbbbbmmmmbl. ...dddddddddm...",
	"..........lllll............ ........lllwwlll........... .......llwwwwwwll...lll.... ....lllllwwwwwwlllllwwll... ...llwwllwwwwwwwwwllwwwll.. ..llwwwwwwwwwwwwwwwwwwwlll. llllbbbbbbllllllbbbbbllllll .bbbbbbbbbbbbbbbbbbbbbbb... ....mmmmbbbbbbbbbmmmm......",
	"..sssssssssss.. .rhhhhhhhhhhs.. .rhwwwwwwwwwh.. .rsssssssssssr. ...bbbbbbbbbbbl ...lwwwwwwwwwlb ...bllllllllllb .mmmmmmmmmmmmmm hhhhhhhhhhhhh.. wwwwwwwwwwwwh.. sssssssssssss.."
]
var cache := {}

func route(floor_number: int) -> int:
	return posmod(floor_number - 1, 180) / 30

func stamp(zone: int, small: bool, secondary := false) -> Texture2D:
	var key := zone * 3 + (2 if secondary else int(small))
	if cache.has(key): return cache[key]
	var rows: PackedStringArray = (ACCOMPANIMENT[zone] if secondary else SIGNS[zone] if small else VIGNETTES[zone]).split(" ")
	var width := 0
	for row in rows: width = maxi(width, row.length())
	var img := Image.create_empty(width + 2, rows.size() + 2, false, Image.FORMAT_RGBA8)
	var palette := {"w": PALE, "g": GOLD, "f": Color("36788b")}
	for i in 7: palette["dmblrsh"[i]] = Color(PALETTES[zone][i])
	for y in rows.size():
		for x in rows[y].length():
			var k := rows[y][x]
			if k == ".": continue
			var p := Vector2i(x + 1, y + 1)
			img.set_pixelv(p, palette[k])
			for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if img.get_pixelv(p + step).a == 0: img.set_pixelv(p + step, Color(SHADOW, 0.84))
	cache[key] = ImageTexture.create_from_image(img)
	return cache[key]

func scenery(g):
	if not g.endless_mode or g.replay_id >= 0: return
	var zone := route(g.tower_floor())
	var d = g.draw_target
	var accent: Color = ACCENTS[zone]
	var view := Rect2(-g.dungeon_view.position / g.dungeon_view.scale - g.dungeon_camera_offset(), Vector2(g.W, g.H) / g.dungeon_view.scale).grow(120)
	var art := stamp(zone, false)
	var small := stamp(zone, true)
	var companion := stamp(zone, false, true)
	var time: float = g.anim_time if g.options84.skill_fx else 0.0
	var seed_id: int = posmod(g.tower_floor() - 1, 30) / 3
	# World coordinates keep the decorations stationary when the camera pans.
	for row in range(floori(view.position.y / 430), ceili(view.end.y / 430)):
		for col in range(floori(view.position.x / 670), ceili(view.end.x / 670)):
			var h := posmod(col * 137 + row * 251 + seed_id * 37, 317)
			var p := Vector2(col * 670 + 174 + h % 223, row * 430 + 136 + h % 162)
			if not view.has_point(p) or not g.on_floor(p, 28): continue
			var light := 0.35 if g.seal_locked else 0.78
			if g.options84.glow:
				d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(146, 108), Vector2(292, 216)), false, Color(accent, light * 0.23))
			# Group low-contrast ground details unevenly around the focal sprite.
			for j in (3 if zone == 1 else 2):
				var q := p + Vector2(-68 + j * 121, 16 + (h + j * 39) % 49)
				if zone == 4: q += Vector2(76 * j + 22 * sin(time * 0.3 + h), -23)
				if not g.on_floor(q, 19): continue
				var radius := companion.get_size() * (4 if zone == 4 else 2 + (h + j) % 2)
				d.draw_texture_rect(companion, Rect2(q.round() - radius / 2, radius), false, Color(0.72, 0.84, 0.91, light * (0.31 if zone == 4 else 0.54)))
			var size := art.get_size() * (3 if h % 3 else 4)
			var bob := roundf(4 * sin(time * 1.6 + h)) if zone in [1, 3, 4, 5] else 0.0
			d.draw_texture_rect(g.SOFT81, Rect2(p + Vector2(-64, -16), Vector2(128, 46)), false, Color(SHADOW, light))
			d.draw_texture_rect(art, Rect2(p - Vector2(size.x / 2, size.y - bob), size), false, Color(0.84, 0.88, 0.94, light))
			if zone == 1:
				for j in 3:
					var r := fposmod(time * 0.35 + j / 3.0 + h, 1)
					for side in [-1, 1]:
						d.draw_rect(Rect2(p + Vector2(side * (51 + 26 * r) - 12, j * 6 - 9), Vector2(24, 2)), Color(accent, light * (1 - r)))
			if g.options84.particles <= 0: continue
			for j in 3:
				var phase := fposmod(time * 0.09 + h * 0.13 + j / 3.0, 1)
				var q := p + Vector2(86 + j * 127, 100 * sin(h + j * 8.0) - 108 * phase)
				if zone == 4: q.x += 150 * phase
				if not g.on_floor(q): continue
				var unit := small.get_size() * (2 if j == 1 else 1)
				d.draw_texture_rect(small, Rect2(q.round(), unit), false, Color(1, 1, 1, light * 0.63 * sin(PI * phase)))

const DURATION := 0.82

func entering(g) -> bool:
	return g.endless_mode and g.boss_spawned and not g.seal_locked and not g.room_clear \
		and g.boss_phase == 0 and g.elapsed - g.boss_start_time < DURATION \
		and g.boss_clock > 0.46 and g.boss_counter_regions.is_empty() and g.boss_pending.is_empty()

func frame(g, focus: Vector2, anchor: Vector2, zoom: float) -> Vector2:
	if not g.endless_mode or not g.boss_spawned or g.seal_locked or g.boss_exposure > 0 or g.swap_path.aiming: return focus
	var age: float = g.elapsed - g.boss_start_time
	# Keep the tall final portraits below the health bar even after the entrance.
	if g.crown == g.sovereign and g.sovereign.final and g.boss_release.falling <= 0:
		var clearance: float = g.boss_release.clearance(g, anchor.y, zoom, 108.0)
		if clearance > 0: focus.y = minf(focus.y, g.player.y - clearance)
	if age > 2.0: return focus
	for e in g.enemies:
		if not e.boss or e.hp <= 0: continue
		var pos: Vector2 = anchor + (e.p - focus) * zoom
		var delta := pos - pos.clamp(Vector2(160, 222), Vector2(1060, 534))
		var player_screen: Vector2 = anchor + (g.player - focus) * zoom
		var move := delta.clamp(player_screen - Vector2(1030, 535), player_screen - Vector2(190, 196))
		return focus + move * (1.0 - smoothstep(1.15, 2.0, age)) / zoom
	return focus

func entrance(g, enemy: Dictionary):
	if not entering(g) or not g.options84.skill_fx or enemy.get("major_casting", false) or enemy.get("attack_release", 0.0) > 0: return
	var zone := route(g.tower_floor())
	var accent: Color = ACCENTS[zone]
	var d = g.draw_target
	var t := clampf((g.elapsed - g.boss_start_time) / DURATION, 0, 1)
	var alpha: float = (1.0 - smoothstep(0.44, 1, t)) * g.spell_alpha()
	if alpha <= 0: return
	var spread := 1.0 - pow(1.0 - t, 4)
	var p: Vector2 = enemy.p - Vector2(0, 56)
	var sign_art := stamp(zone, true)
	var royal: bool = g.tower_floor() % 30 == 0
	var span := (181 if royal else 145) * spread
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(156, 156), Vector2(312, 312)), false, Color(accent, alpha * 0.74))
	# Keep the silhouette distinct even with decorative particles off.
	if span < 3: return
	for side in [-1, 1]:
		var base := p + Vector2(25 * side, 21)
		var light := Color(accent, alpha)
		var ivory := Color(PALE, alpha)
		var dark := Color(SHADOW, 0.82 * alpha)
		match zone:
			0: # A climbing branch unfurls from the roots.
				var prev := base
				for i in 7:
					var u := (i + 1.0) / 7.0
					var tip := base + Vector2(side * u, -0.57 * u * u) * span
					d.draw_line(prev, tip, dark, 7)
					d.draw_line(prev, tip, Color(GOLD, alpha), 3)
					var dir := Vector2(0.35 * side, -1 if i % 2 else 0.7)
					var leaf := tip + dir * (32 - i) * spread
					var mid := tip.lerp(leaf, 0.5)
					var w := dir.orthogonal() * 8 * spread
					d.draw_colored_polygon(PackedVector2Array([tip, mid + w, leaf, mid - w]), light)
					d.draw_line(tip, leaf, ivory, 1.5)
					prev = tip
			1: # Breaking crests, each a little later than the previous one.
				for j in 3:
					var wave := PackedVector2Array()
					for k in 25:
						var u := k / 24.0
						var angle := u * 4.3 - 0.2
						var rise := 0.19 + 0.18 * sin(PI * t + 0.4 - j * 0.41)
						var x := (0.72 + sin(angle) * (0.49 - 0.38 * u)) * (1 - 0.19 * j)
						wave.append(base + Vector2(side * span * x, (cos(angle) - 1) * span * rise + j * 9))
					d.draw_polyline(wave, dark, 11)
					d.draw_polyline(wave, light, 6)
					d.draw_polyline(wave, ivory, 2)
			2: # A pair of escapement wheels.
				var hub := p + Vector2(side * span * 0.73, 0)
				var r := 47 * spread
				d.draw_circle(hub, r, dark)
				for i in 12:
					var ray := Vector2.from_angle(i * TAU / 12 + side * t * 2.8)
					d.draw_line(hub + ray * r * 0.93, hub + ray * r * 1.18, light, 7)
					if i % 3 == 0: d.draw_line(hub, hub + ray * r, light, 3)
				d.draw_arc(hub, r, 0, TAU, 32, ivory, 3)
				d.draw_arc(hub, r * 0.76, 0, TAU, 32, light, 2)
				d.draw_circle(hub, 7, ivory)
			3: # Waxing crescents.
				var moon := PackedVector2Array()
				for i in 21:
					var arc := Vector2.from_angle(PI * (i / 20.0 - 0.5))
					moon.append(p + Vector2(side * (0.43 + 0.4 * arc.x), arc.y * 0.49) * span)
				for i in range(19, 0, -1):
					var arc := Vector2.from_angle(PI * (i / 20.0 - 0.5))
					moon.append(p + Vector2(side * (0.43 + 0.24 * arc.x), arc.y * 0.49) * span)
				d.draw_colored_polygon(moon, light)
				d.draw_polyline(moon.slice(0, 21), ivory, 3)
			4: # Feathered wings.
				for i in (5 if royal else 3):
					var dir := Vector2(side, 0).rotated(side * (-0.69 + 0.28 * i + 0.38 * t))
					var tip := base + dir * span * (1 - 0.09 * i)
					var mid := base.lerp(tip, 0.62)
					var edge := dir.orthogonal() * 13 * spread
					d.draw_colored_polygon(PackedVector2Array([base, mid + edge, tip, mid - edge]), dark)
					d.draw_colored_polygon(PackedVector2Array([base, mid + edge, tip]), light)
					d.draw_line(mid + edge, tip, ivory, 2)
					d.draw_line(mid - edge, tip, light, 2)
			5: # Pages opening on a common spine.
				for i in 3:
					var edge := base + Vector2(side * span * (1 - i * 0.09), -10 - 11 * i)
					var rise := Vector2(0, -span * 0.43)
					var page := PackedVector2Array([base, edge, edge + rise, base + rise * 0.66, base])
					d.draw_colored_polygon(page.slice(0, 4), dark)
					d.draw_polyline(page, light, 3)
					for j in 3:
						var q := edge + rise * (0.3 + j * 0.21)
						d.draw_line(q.lerp(base + rise * 0.3, 0.12), q.lerp(base + rise * 0.3, 0.47), ivory, 2)
		if g.options84.particles <= 0: continue
		for i in 4:
			var q := p + Vector2(side * (span + 14 + 28 * i), 0)
			var phase: float = i * 1.6 + t * 5
			match zone:
				0: q += Vector2(side * sin(phase) * 17, 64 - 148 * t + i * 5)
				1: q.y = p.y + 54 - 68 * sin(PI * t) + 22 * cos(phase)
				2: q = p + Vector2.from_angle((i - 1.5) * 0.47 + t + (PI if side < 0 else 0)) * (span + 20)
				3: q.y += sin(phase) * 54
				4: q += Vector2(74 * t, 62 - 30 * i - t * 55)
				5: q.y += -82 + 114 * t + 32 * sin(phase)
			var size := sign_art.get_size() * (3 if i == 0 else 2)
			d.draw_texture_rect(sign_art, Rect2((q - size / 2).round(), size), false, Color(1, 1, 1, alpha))

# Bake two-tone rim light and shadow into the sprite only when its pose is built.
static func finish(im: Image, zone: int) -> ImageTexture:
	var result := im.duplicate() as Image
	var light: Color = ACCENTS[zone].lerp(PALE, 0.45)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			if c.a < 0.5: continue
			var upper := y == 0 or im.get_pixel(x, y - 1).a == 0
			var lower := y == im.get_height() - 1 or im.get_pixel(x, y + 1).a == 0
			if upper and c.v < 0.36:
				c = c.lerp(light, 0.32)
			elif lower:
				c = c.lerp(SHADOW, 0.56)
			elif c.v > 0.36:
				var top := upper or im.get_pixel(x, y - 1).v < 0.36
				var bottom := im.get_pixel(x, y + 1).v < 0.36
				if top: c = c.lerp(light, 0.34)
				elif bottom: c = c.lerp(SHADOW, 0.31)
				else: c = c.lerp(SHADOW, 0.13 * float(y) / im.get_height())
			result.set_pixel(x, y, c)
	return ImageTexture.create_from_image(result)
