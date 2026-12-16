extends RefCounted

const Art := preload("res://awakening_scene.gd")
enum {LANCE, WARD, RELAY}
const COLORS := [Art.PURPLE, Art.ICE, Art.AMBER]
const NAMES := [["별빛 창", "Star Lance"], ["달의 방패", "Moon Ward"], ["번개 발걸음", "Lightning Step"]]
const CONDITIONS := [["거리 220 이상", "Distance ≥ 220"], ["거리 150 이하", "Distance ≤ 150"], ["한 번에 2명 이상 관통", "Pierce 2 or more at once"]]
const EFFECTS := [["관통 피해 +50%", "+50% piercing damage"], ["보호막 +6 (최대 24)", "+6 shield (cap 24)"], ["교대 대기시간 최대 0.6초", "Swap cooldown capped at 0.6s"]]
var active := -1
var choosing := false
var uses := 0
var flash := 0.0
var start := Vector2.ZERO
var finish := Vector2.ZERO

func reset():
	active = -1
	choosing = false
	uses = 0
	flash = 0

func equip(id: int):
	if active != id: uses = 0
	active = id
	choosing = false

func available(g) -> bool:
	return active >= 0 and not g.seal_locked and not g.room_clear and not g.exit_open

func lance_ready(g, a: Vector2, b: Vector2) -> bool:
	return active == LANCE and available(g) and a.distance_to(b) >= 220

func ready(g, a: Vector2, b: Vector2, hits: int) -> bool:
	if hits < 1 or a == b or not available(g): return false
	match active:
		LANCE: return lance_ready(g, a, b)
		WARD: return a.distance_to(b) <= 150 and g.shield_hp < 24
		RELAY: return hits >= 2
	return false

func trigger(g, a: Vector2, b: Vector2, hits: int):
	if not ready(g, a, b, hits): return
	match active:
		WARD: g.shield_hp = minf(24, g.shield_hp + 6)
		RELAY:
			if g.double_recharge <= 0.6: return
			g.double_recharge = 0.6
			g.tower_echo.cooldown_factor = g.double_recharge / g.SWAP_COOLDOWN
	uses += 1
	start = a
	finish = b
	flash = 0.38

func aim_hint(g, target: Vector2, hits: int):
	if not available(g): return
	var distance: float = g.player.distance_to(target)
	var label := "%d / 2" % hits
	if active == LANCE: label = "%d / 220+" % floori(distance)
	if active == WARD: label = "%d / ≤150" % ceili(distance)
	var lit := ready(g, g.player, target, hits)
	var ink: Color = COLORS[active] if lit else Color("c2b9d7")
	g.upright98(target + Vector2(0, 38))
	g.cute_panel(Rect2(-58, -13, 116, 26), Art.INK, ink, 10, 1)
	if lit: g.twin.star(g.draw_target, Vector2(-43, 0), 7, ink)
	g.draw_target.draw_string(g.font, Vector2(-50, 5), label, HORIZONTAL_ALIGNMENT_CENTER, 100, 15, ink)
	g.transform83(Vector2.ZERO)

func draw_fx(g):
	if flash <= 0 or active < 0 or not g.options84.skill_fx: return
	var d = g.draw_target
	var t := 1 - flash / 0.38
	var tint := Color(COLORS[active], 1 - t)
	if active == WARD:
		d.draw_arc(finish, 34 + 34 * t, 0, TAU, 36, tint, 4)
		for i in 6: g.twin.star(d, finish + Vector2.from_angle(i * TAU / 6 + t) * 44, 7, tint)
	else:
		var side := start.direction_to(finish).orthogonal()
		for i in [-1, 1]:
			var delta: Vector2 = side * i * (6 + 18 * t)
			d.draw_line(start + delta, finish + delta, tint, 3)
			var progress := t if active == LANCE else 1 - t
			g.twin.star(d, start.lerp(finish, progress) + delta, 11, tint)

func preview(g, center: Vector2, id: int, hot: bool):
	var t := fposmod(g.anim_time * 0.65, 1.0) if hot and g.options84.skill_fx else 0.54
	var tint: Color = COLORS[id]
	Art.stage(g, center, tint, t, hot)
	var span := 57 if id == WARD else 106
	var a := center + Vector2(-span, 33)
	var b := center + Vector2(span, 33)
	var u := smoothstep(0.15, 0.54, t)
	if id == RELAY: u -= smoothstep(0.64, 0.96, t)
	var p := a.lerp(b, u)
	for x in ([-31, 31] if id == RELAY else [0]):
		Art.foe(g, center + Vector2(x, 31), t)
	Art.beam(g, a + Vector2.UP * 16, b + Vector2.UP * 16, t, tint, id == LANCE)
	Art.mage(g, b.lerp(a, u), true, u < 0.5, t)
	Art.mage(g, p, false, u >= 0.5, t)
	if id == WARD: g.draw_arc(p + Vector2.UP * 22, 30, 0, TAU, 36, tint, 3)
	else: Art.spark(g, center + Vector2.UP * 6, fposmod(t + 0.68, 1), tint)

func draw(g):
	var lang := int(g.options84.english)
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 96, ("F%d · Swap rune" if lang else "%d층 · 교대 룬") % g.tower_floor(), 34)
	g.centered(143, "Pierce an enemy to trigger your equipped rune" if lang else "교대로 적을 관통하면 장착한 룬이 발동해요", 19, Art.WHITE)
	for id in 3:
		var r: Rect2 = g.clone_growth.rect(id)
		var x := r.get_center().x
		var ink: Color = COLORS[id]
		var hot: bool = g.button_hot(r)
		g.cute_panel(r, Art.INK.lerp(ink, 0.13 if hot else 0.04), ink, 22, 2)
		if hot: g.draw_hover_rim(r, 22)
		preview(g, Vector2(x, 273), id, hot or id == active)
		g.text_center_fit(Vector2(x, 377), NAMES[id][lang], 310, 26, ink)
		g.text_center_fit(Vector2(x, 433), CONDITIONS[id][lang], 310, 20, Art.WHITE)
		g.text_center_fit(Vector2(x, 472), EFFECTS[id][lang], 310, 19, ink)
		g.cute_panel(Rect2(x - 133, 522, 266, 54), ink, Color.TRANSPARENT, 16, 0)
		var action := "Equip" if lang else "장착"
		if id == active: action = "Keep" if lang else "현재 룬 유지"
		g.text_center_fit(Vector2(x, 556), ("" if g.touch.enabled else "%d   " % (id + 1)) + action, 245, 20, Art.INK)
	g.centered(659, "Equip one rune at a time · A new rune replaces the previous one" if lang else "한 번에 하나만 장착할 수 있어요. 새 룬을 고르면 이전 효과는 사라져요.", 17, Art.AMBER)

func pause(g):
	if active < 0: return
	var lang := int(g.options84.english)
	var count := ("%d triggers" if lang else "발동 %d회") % uses
	var label := "%s  ·  %s  ·  %s  →  %s" % [NAMES[active][lang], count, CONDITIONS[active][lang], EFFECTS[active][lang]]
	g.text_center_fit(Vector2(640, 49), label, 940, 18, COLORS[active])
