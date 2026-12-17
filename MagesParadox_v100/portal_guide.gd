extends RefCounted

const Stone := preload("res://moon_stone.gd")
const MINT: = Color("8fffdc")
const GOLD: = Color("ffdc92")
const INK: = Color("151a34")
const RIM: = 48.0



func available(g) -> bool:
	return g.exit_open and g.endless_mode and g.replay_id < 0 and g.state == "play" and not g.room_clear and not g.boss_spawned and not g.seal_locked and g.double_active and not g.at_portal()

func anchored(g) -> bool:
	return available(g) and g.double_position.distance_to(g.exit_position) <= g.EXIT_REACH

func in_reach(g) -> bool:
	return available(g) and g.player.distance_to(g.exit_position) <= g.swap_path.RANGE + RIM



func landing(g) -> Vector2:
	if not in_reach(g) or g.double_recharge > 0 or g.twin.queued: return Vector2.INF
	if anchored(g) and not g.boss_link.landing_risk(g, g.double_position, 0): return g.double_position
	var center: Vector2 = g.exit_position
	var toward: Vector2 = center.direction_to(g.player) * RIM
	for turn in [null, 0, 1, -1, 2, -2, 3, -3, 4]:
		var seat: = center if turn == null else center + toward.rotated(turn * PI / 4)
		if seat.distance_to(g.player) > g.swap_path.RANGE or not g.on_floor(seat, 13): continue
		if g.boss_link.occupied(g, seat) or g.boss_link.threatened(g, seat, g.boss_link.PLACE_DELAY): continue
		return seat
	return Vector2.INF

func place(g, swap: bool):
	var seat: = landing(g)
	if not seat.is_finite(): return
	if seat == g.double_position:
		if swap: g.begin_time_double()
		return
	g.mirror.place(g, seat, true)
	if swap: g.boss_link.request(g)

func offer(g) -> bool:
	return available(g) and g.double_recharge <= 0 and not g.swap_path.directing and g.touch.finger < 0 and g.swap_path.portal_seat.is_finite() and g.swap_path.portal_seat != g.double_position

func next_area(g, next: int) -> String:
	var district: int = g.districts.slot(next)
	if district >= 0: return g.districts.NAMES[district]
	var slot: = posmod(next - 1, 6 * g.TOWER_SPAN)
	if slot >= 3 * g.TOWER_SPAN: return g.dream.NAMES[(slot - 3 * g.TOWER_SPAN) / 3]
	var region: int = g.tower_echo.region(next)
	return g.THEMES[region] if region < 5 else g.archipelago.REGIONS[region - 5]

func destination(g) -> String:
	if not g.endless_mode or g.replay_id >= 0: return "Portal" if g.options84.english else "포탈"
	if vault(g): return "Clone sanctuary" if g.options84.english else "분신 성소 입장"
	var next: int = g.tower_floor() + 1
	var name: = next_area(g, next)
	return ("%dF  " % next if g.options84.english else "%d층  " % next) + g.ui_text(name)

func sign_position(g, feet: Vector2, size: Vector2) -> Vector2:
	var hero: Vector2 = g.cues.screen(g, g.player)

	var away: = hero
	var actors: Array[Rect2] = [Rect2(hero - Vector2(40, 69), Vector2(80, 84))]
	if g.double_active:
		var clone: Vector2 = g.cues.screen(g, g.double_position)
		actors.append(Rect2(clone - Vector2(39, 68), Vector2(78, 80)))
		if g.at_portal(): away = clone
	var facing: = 1.0 if away.x < feet.x else -1.0
	var side: = Vector2(facing * (size.x / 2 + 62), -46)
	var top: = 156 if g.feedback.trophy > 0 else 127
	for offset in [Vector2(0, -105 - size.y / 2), side, Vector2( - side.x, side.y), Vector2(0, 38 + size.y / 2)]:
		var center: Vector2 = feet + offset
		var box: = Rect2(center - size / 2, size)
		if box.position.x < 8 or box.end.x > g.W - 8 or box.position.y < top or box.end.y > 590: continue
		if g.feedback.overlaps(box, actors) or box.intersects(g.FIELD_MINI.grow(6)): continue
		if g.compass.under_control(g.touch, center) or g.compass.under_control(g.touch, center + Vector2(size.x / 2, 0)): continue
		return center.round()
	return Vector2.INF



func hud(g):
	var near: bool = g.at_portal()
	if not near and g.pincer.finishing() and g.options84.skill_fx and not anchored(g): return
	var feet: Vector2 = g.cues.screen(g, g.exit_position)
	if stairs(g) and not vault(g) and g.player.distance_to(g.exit_position) < 200:
		var chapter: int = g.apprentice.chapter(g)
		if chapter >= 0:
			var side := 266 if feet.x > 640 else 1014
			g.apprentice.draw_letter(g,Vector2(side,326),chapter,g.anim_time,false)
	if not near and g.compass.Kind.PORTAL in g.compass.pin_roles: return
	var hint: bool = g.options84.hints and not g.swap_path.aiming
	var move: bool = hint and offer(g)
	var swap: bool = hint and anchored(g) and not g.swap_path.danger and not g.boss_link.queued and (g.double_recharge <= 0 or g.boss_link.can_buffer(g))
	var queued: bool = anchored(g) and g.boss_link.portal_return and g.boss_link.queued
	var key: = "" if g.touch.enabled else "E" if near else "Q" if move else "R" if swap or queued else ""
	var stone: bool = g.clone_growth.stone.is_finite()
	var warn: bool = near and (stone or not g.gems.is_empty())
	var title: = destination(g)
	if near and stairs(g): title = ("Walk up · " if g.options84.english else "↑ 올라가기 · ") + title
	var size: = 20 if g.touch.enabled else 17
	var width: float = g.font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var key_w: = 33 if not key.is_empty() else 0
	var span: = Vector2(clampf(width + 58 + key_w, 202 if warn else 128, 304), 62 if warn else 40)
	var center: = sign_position(g, feet, span)
	if not center.is_finite():
		if not near: return
		center = Vector2(640, 193)
	var box: = Rect2(center - span / 2, span)
	var line: = box.position + Vector2(0, 20)
	var crest: int = g.tower_echo.region(g.tower_floor() + 1)
	var treasure: = vault(g)
	var tint: = GOLD if treasure else MINT
	g.CombatHUD.panel(g, box, tint, INK, 15)
	if treasure or not g.endless_mode:
		g.props.symbol(g, "Portal", Rect2(line + Vector2(6, -15), Vector2(30, 30)))
	else:
		g.tower_echo.stamp(g, crest, line + Vector2(21, 0), 23)
	var room: = span.x - 50 - key_w
	g.text_center_fit(line + Vector2(39 + room / 2, 6), title, room, g.CombatHUD.fit_size(g, title, room, size), Color("fff5df"))
	if not key.is_empty():
		var at: = Vector2(box.end.x - 22, line.y)
		g.cute_panel(Rect2(at - Vector2(14, 13), Vector2(28, 26)), MINT if queued else tint, Color.TRANSPARENT, 8, 0)
		if queued:
			g.draw_polyline(PackedVector2Array([at + Vector2(-7, 0), at + Vector2(-2, 5), at + Vector2(7, -5)]), INK, 3)
		else:
			g.text_center_fit(at + Vector2(0, 6), key, 24, 18, INK)
	if warn:
		var loss: = ("%d drops will vanish" if g.options84.english else "남은 전리품 %d개 소멸") % g.gems.size()
		if stone:
			loss = "Stone left behind" if g.options84.english else "각성석을 두고 떠납니다"
			if g.tower_floor() == 9: loss = "Evolution stone left" if g.options84.english else "진화석을 두고 떠납니다"
			elif g.tower_floor() != 3: loss = "Rune left behind" if g.options84.english else "교대 룬을 두고 떠납니다"
		g.text_center_fit(Vector2(center.x, box.end.y - 10), loss, span.x - 12, 16 if g.touch.enabled else 15, GOLD)
	if g.endless_mode and not g.touch.enabled and box.has_point(g.ui_cursor.position):
		var detail: String = g.tower_echo.CRESTS[crest][1]
		var below: = box.end.y < 540
		var tip: = Vector2(clampf(center.x, 165, 1115), box.end.y + 22 if below else box.position.y - 22)
		g.cute_panel(Rect2(tip - Vector2(156, 17), Vector2(312, 34)), INK, tint, 12, 1)
		g.text_center_fit(tip + Vector2(0, 5), detail, 300, g.CombatHUD.fit_size(g, detail, 300, 15), tint)



func collect(g, from: Vector2, to: Vector2, width: float):
	if not g.exit_open or not g.endless_mode or g.replay_id >= 0 or from == to: return
	var radius: float = g.swap_path.BASE_WIDTH + width + 12
	for i in range(g.gems.size() - 1, -1, -1):
		var drop: Dictionary = g.gems[i]
		if not drop.get("boss_drop", false) or drop.kind not in ["xp", "loot"]: continue
		var point: = Geometry2D.get_closest_point_to_segment(drop.p, from, to)
		if point.distance_squared_to(drop.p) <= radius * radius:
			g.take_drop(drop)
			g.gems.remove_at(i)

const WING: = [
	"wg.............",
	"gwwgg..........",
	".gwwwgggg......",
	".agwwwwwgggg...",
	"..aaglllllwwg..",
	".ggwwwwwllllga.",
	"..aggglllvvvvga",
	"....gwwwlllvvga",
	".....aggllvvva.",
	".......aglvva..",
	".........gaa..."]
var right_wing: Array = []

func _init():
	for row in WING: right_wing.append(row.reverse())

const CROWN: = [
	".....w.....",
	"g...gwg...g",
	"wg..gmg..gw",
	"gwwggbggwwg",
	"agwwgggwwga",
	".gaggtggag.",
	".gggwwwggg.",
	".aaaaaaaaa."]

func stairs(g) -> bool:
	return g.endless_mode and g.replay_id < 0

func vault(g) -> bool:
	return stairs(g) and g.tower_floor() % g.TOWER_SPAN == 0 and g.clone_growth.cleared_floor < g.tower_floor()

# Accessibility shortcut follows the same stairs and stops on manual input.
var walking := false

func direction(g, input: Vector2) -> Vector2:
	if not walking: return input
	if not g.at_portal() or input != Vector2.ZERO or not stairs(g):
		walking = false
		return input
	return g.player.direction_to(g.exit_position)

func arrived(g, before: Vector2) -> bool:
	if not g.exit_open or not stairs(g): return false
	var offset: Vector2 = g.player - g.exit_position
	if walking:
		if g.player == before: walking = false
		elif offset.length() <= 10:
			walking = false
			return true
	if before.y > g.exit_position.y and offset.y <= 0 and absf(offset.x) <= 34 and g.at_portal():
		walking = false
		return true
	return false

func draw_steps(g):
	var d = g.draw_target
	var zone := Stone.Region.field(g)
	var tint: Color = Stone.Region.LIGHT[zone]
	var t: float = g.anim_time if g.options84.skill_fx else 0.0
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART,Rect2(-92,-80,184,166),false,Color(tint,0.55))
	for i in 7:
		var w := 36 + i * 3
		var y := i * 8 - 5
		var stone: Color = Stone.Region.STONE[zone].lerp(tint,(6-i)*0.07)
		d.draw_rect(Rect2(-w,y,w*2,10),INK)
		d.draw_rect(Rect2(-w,y,w*2,6),stone)
		d.draw_rect(Rect2(-w,y,w*2,2),Color(tint,0.65))
		d.draw_rect(Rect2(-19,y,38,6),Stone.Region.RUNNER[zone])
		for side in [-1,1]:
			d.draw_rect(Rect2(side*18-1,y,2,7),GOLD)
			d.draw_rect(Rect2(side*13-1,y,2,6),Color("c48173"))
			d.draw_rect(Rect2(side*(w-9),y,2,6),Color("615888"))
			if i % 3 == 0:
				Stone.lantern(g,Vector2(side*w,y+3),tint,true,1 if g.at_portal() else 0.35,zone)
		Stone.diamond(d,Vector2(0,y+3),5,3,GOLD)
		Stone.diamond(d,Vector2(0,y+3),3,2,INK)
	for j in 2:
		var peak := Vector2(0,-24-j*11+sin(t*3)*3)
		d.draw_polyline(PackedVector2Array([peak+Vector2(-10,7),peak,peak+Vector2(10,7)]),tint,3)


func placement(g) -> String:
	if vault(g): return "To sanctuary" if g.options84.english else "성소 입구 배치"
	return "To stairs" if g.options84.english else "계단 배치"

func arch(g):
	var d = g.draw_target
	var treasure: = vault(g)
	var tint: = GOLD if treasure else MINT
	var clock: float = g.anim_time if g.options84.skill_fx else 0
	var bob: = roundf(sin(clock * 3) * 3)
	var alpha: = 0.36 if g.at_portal() else 1.0
	if treasure:
		g.seal_art.tile(d, "vault_crown", CROWN, Vector2(-2, -88 + bob), 3, Color(Color.WHITE, alpha))
		for side in [-1, 1]:
			var p: = Vector2(-2 + side * 58, -56 + bob)
			g.seal_art.tile(d, "vault_right" if side > 0 else "vault_left", right_wing if side > 0 else WING, p, 3, Color(Color.WHITE, alpha))
	if g.options84.glow:
		d.draw_texture_rect(g.GLOW_ART, Rect2(-58, -96, 112, 112), false, Color(tint, 0.43 * alpha))
	for side in [-1, 1]:
		var center: = Vector2(-2 + side * 51, -26 - bob)
		g.MoonUI.glint(g, center, 7, Color(tint, alpha))
		g.MoonUI.glint(g, center, 3, Color(Color.WHITE, alpha))
	for i in 3:
		var y: = roundf(fposmod(clock * 0.65 + i / 3.0, 1) * 9)
		var w: = 16 - y
		var p: = Vector2(-2, -8 - 2 * y)
		d.draw_rect(Rect2(p - Vector2(w, 1), Vector2(2 * w, 3)), Color(tint, alpha * sin(PI * y / 9.0)))

func flight(g):
	if not g.options84.skill_fx or not g.boss_link.portal_return or not anchored(g): return
	var u: = clampf(1.0 - g.double_recharge / g.boss_link.PLACE_DELAY, 0, 1)
	var start: Vector2 = g.player + Vector2.UP * 28
	var end: Vector2 = g.double_position + Vector2.UP * 35
	for i in 7:
		var t: = u - i * 0.043
		if t <= 0: break
		var p: = start.lerp(end, t) + Vector2.UP * (sin(PI * t) * 42)
		var color: = Color(MINT if i > 0 else Color.WHITE, 1.0 - i * 0.12)
		g.MoonUI.glint(g, p, 10 - i, color)
