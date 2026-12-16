extends RefCounted


const ENTRY: = Rect2(975, 170, 253, 48)
const CHORUS: = Rect2(990, 619, 222, 58)
const GOLD: = Color("ffdd94")
const CREAM: = Color("fff3df")
const SEATS: = [Vector2(640, 258), Vector2(809, 224), Vector2(978, 263), Vector2(1147, 230),
	Vector2(681, 489), Vector2(850, 527), Vector2(1019, 480), Vector2(1188, 520)]
const SPROUT: = [
	".....w.....",
	"...pwlwp...",
	"...vlwvv...",
	"...pvlvp...",
	"...tvvvt...",
	".mt.ttt.tm.",
	".tmt.t.tmt.",
	"..ttttttt..",
	"....ttt...."]
const PETAL: = [".ww.", "wgw.", ".ww.", "..t.", "mttm", ".tt."]
const ISLE: = [
	".........bbbblvvvvvlllbbb..........",
	".....btbmwwwmmmmmmmmmmwmmbbtbb.....",
	"...btmmmbbbbbbbbbbbbwbbbmmmmmmtb...",
	".bmmmtbbbbbbvvvvvvvbbbbbbbbtmmmbt..",
	"bmtbbbbvvvvvlllllllllvvvvvvbbmmmbtt",
	"tmbbvvvvvvvlllllllllllllvvvvvvbmtmt",
	"tttmmbbvvvvvvvllllllllllvvvbbmmttmt",
	".ptttmmbbbvvvbbvvbbbbbbbbmmmtmtttp.",
	"..vppttmmwmmmmmmmmmmtmmttmtttpppv..",
	"..pptpttppttttmtpttttttpppttvvpp...",
	"...dvtpptddppptvpddppdpvpttppddp...",
	"....dttvpppdvvppddpvppdpptvddpd....",
	".....ptdppddppdpvpdppppddtddpp.....",
	"......td..pdppdpvvvddpddptd........",
	".....tm..vdddddpllpdpd..ptm........",
	"......t.....ddpvvvdpd....t.........",
	"............pdpbvpd.....tm.........",
	"..............dpd.......t..........",
	"...............d..................."]
const LIGHT: = ["..w..", ".wgw.", "wgagw", ".wgw.", "..w.."]
var active: = false
var focus: = 0
var started: = []
var wave_at: = -10.0

func seat(i: int, time: float) -> Vector2:
	return SEATS[i] + Vector2(0, roundf(5 * sin(time * 1.65 + i * 1.8)))

func hitbox(i: int, time: float) -> Rect2:
	return Rect2(seat(i, time) - Vector2(78, 133), Vector2(156, 192))

func enter(g, r):
	active = true
	wave_at = -10
	started.clear()
	for i in SEATS.size(): started.append(-10.0)
	focus = r.focus - r.FIRST
	if not r.unlocked(g, r.focus):
		for i in SEATS.size():
			if r.unlocked(g, i + r.FIRST):
				focus = i
				break
	if r.unlocked(g, focus + r.FIRST): started[focus] = g.anim_time
	g.sfx("tap")

func chorus(g, r):
	if g.anim_time - wave_at < 0.9: return
	wave_at = g.anim_time

	var delay: = 0.0
	for i in SEATS.size():
		if r.unlocked(g, i + r.FIRST):
			started[i] = wave_at + delay
			delay += 0.085

func greet(g, r, i: int):
	focus = i
	if g.anim_time >= started[i] and g.anim_time - started[i] < 0.24: return
	if r.unlocked(g, i + r.FIRST): started[i] = g.anim_time
	else: started[i] = -10
	if g.touch.enabled: g.touch.buzz(g)

func close(g, book):
	active = false
	if g.keyboard.active: book.focus_request = ENTRY
	g.sfx("tap")

func handle(g, book, event):
	var r = book.rewards
	if g.anim_time - wave_at < 2.5 and event is InputEventMouseButton and event.pressed:

		wave_at = -10
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE, KEY_G: close(g, book)
			KEY_LEFT, KEY_A: focus = posmod(focus - 1, SEATS.size())
			KEY_RIGHT, KEY_D: focus = (focus + 1) % SEATS.size()
			KEY_UP, KEY_DOWN, KEY_W, KEY_S: focus = (focus + 4) % SEATS.size()
			KEY_SPACE, KEY_ENTER, KEY_KP_ENTER: greet(g, r, focus)
			KEY_F: chorus(g, r)
	if event is InputEventMouseButton and event.pressed:
		var p: Vector2 = g.make_input_local(event).position
		if event.button_index == MOUSE_BUTTON_RIGHT or book.BACK.has_point(p):
			close(g, book)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if CHORUS.has_point(p): chorus(g, r)
			for i in SEATS.size():
				if hitbox(i, g.anim_time).has_point(p):
					greet(g, r, i)
					break

func button(g, box: Rect2, label: String):
	var face: Rect2 = g.button_face(box, false, g.button_hot(box))
	g.seal_art.tile(g, "garden_blossom", PETAL, face.position + Vector2(27, box.size.y / 2), 4)
	g.text_center_fit(face.get_center() + Vector2(11, 7), label, box.size.x - 54, 19, CREAM)

func island(g, r, i: int, selected: bool):
	var id: int = r.FIRST + i
	var owned: bool = r.unlocked(g, id)
	var p: = seat(i, g.anim_time)
	var tone: = Color(r.COLORS[id])
	var step: float = g.anim_time - started[i]
	var glow: = 0.66 if selected else (0.35 if owned else 0.13)
	var lit: = Color.WHITE.lerp(tone, 0.4) if owned or selected else Color("9c8cce")
	g.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2(120, 160), Vector2(240, 222)), false, Color(tone, glow))
	g.seal_art.tile(g, "garden_island", ISLE, p + Vector2(0, 14), 4, lit)
	for j in 3:
		var side: = -1 if (j + i) % 2 == 0 else 1
		var stem: = p + Vector2(side * (45 + 7 * j), -11 + 3 * j)
		g.seal_art.tile(g, "garden_blossom", PETAL, stem, 3 if j == 0 else 2, tone if owned else lit)
	if owned:
		var jewel: = p + Vector2(-2, 41)
		g.draw_texture_rect(g.GLOW_ART, Rect2(jewel - Vector2(28, 28), Vector2(56, 56)), false, Color(tone, 0.55))
		g.seal_art.tile(g, "garden_gem", ["..w..", ".www.", "wwwww", ".www.", "..w.."], jewel, 2.5, tone)
	g.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(45, 10), Vector2(90, 22)), false, Color("1e1443a2"))
	if owned:
		r.pals.body(g, g, p - Vector2(0, 46), i, r.crowned(g, id), 5.5, step)
	else:
		g.seal_art.tile(g, "garden_bud", SPROUT, p - Vector2(0, 19), 4, lit)
	if selected:
		for side in [-1, 1]:
			g.MoonUI.glint(g, p + Vector2(side * 63, -45 + 4 * sin(g.anim_time * 4)), 6, GOLD)
	if g.options84.particles > 0 and step >= 0 and step < 1.1:
		for j in 5:
			var u: = clampf((step - j * 0.063) / 0.82, 0, 1)
			if u <= 0 or u >= 1: continue
			var spark: = p + Vector2((-1 if j % 2 else 1) * (34 + 27 * u), -10 - u * (60 + j * 12))
			g.MoonUI.glint(g, spark, 3 + j % 3, Color(tone, sin(u * PI)))

func wave(g, r, t: float):
	if g.options84.particles == 0: return

	var from: = Vector2(370, 413)
	for i in SEATS.size():
		if not r.unlocked(g, i + r.FIRST): continue
		var to: = seat(i, g.anim_time) - Vector2(0, 61)
		var strength: = sin(PI * t / 2.5)
		for k in 16:
			var u: = k / 16.0
			var p: = from.lerp(to, u) - Vector2(0, 42 * sin(PI * u))
			g.draw_rect(Rect2(p.round(), Vector2(3, 3)), Color(GOLD, 0.64 * strength))
		var tip: = clampf(0.5 + (g.anim_time - started[i]) * 1.6, 0, 1)
		if tip > 0 and tip < 1:
			g.seal_art.tile(g, "garden_star", LIGHT, from.lerp(to, tip) - Vector2(0, 42 * sin(PI * tip)), 3)
		from = to

func draw(g, book):
	var r = book.rewards
	var en: bool = g.options84.english
	g.draw_texture_rect(g.TITLE_SCENE_ART, Rect2(0, 0, g.W, g.H), false)
	var t: float = g.anim_time - wave_at
	var playing: = t >= 0 and t < 2.5
	if playing: wave(g, r, t)
	var hot: = focus
	for i in SEATS.size():
		if g.button_hot(hitbox(i, g.anim_time)): hot = i
	for i in SEATS.size(): island(g, r, i, i == hot and not playing)
	if playing: return
	var id: int = hot + r.FIRST
	var owned: bool = r.unlocked(g, id)
	var title: = "Moon Garden" if en else "달빛 정원"
	g.text_center_fit(Vector2(834, 58), title, 314, 33, Color("1b122e"))
	g.text_center_fit(Vector2(834, 55), title, 314, 33, CREAM)
	for side in [-1, 1]:
		var p: = Vector2(834 + side * (135 if en else 106), 43)
		g.MoonUI.glint(g, p, 6, GOLD)
		g.draw_line(p + Vector2(side * 10, 0), p + Vector2(side * 51, 0), Color("c6a1a9"), 1)
	g.cute_button(book.BACK, "Back" if en else "돌아가기")
	var message: String = r.name_for(g, id)
	if not owned: message += "   ·   " + r.progress_line(g, id)
	elif not g.touch.enabled: message += "   ·   " + ("Space to pet" if en else "Space 쓰다듬기")
	g.cute_panel(Rect2(568, 619, 402, 58), Color("181334ee"), Color("60568c"), 20, 1)
	g.text_center_fit(Vector2(769, 655), message, 370, 20, GOLD if owned else CREAM)
	var together: = "All together!" if en else "다 같이!"
	if not g.touch.enabled: together += "    F"
	button(g, CHORUS, together)
