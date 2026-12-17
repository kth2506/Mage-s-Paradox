extends RefCounted

const OPEN := Rect2(532, 109, 180, 46)
const ACTION := Rect2(458, 546, 364, 60)
const PRICES := [0, 2500, 5000, 10000]
const KO := ["달빛 마법사", "벚꽃의 전령", "서리 결정", "태양의 왕관"]
const EN := ["Moon Mage", "Cherry Blossom", "Frost Crystal", "Sun Crown"]
const TINT := [Color.WHITE, Color(1.85, 0.86, 0.88), Color(0.65, 1.95, 1.45), Color(2.05, 1.52, 0.46)]
const COLORS := [Color("c8aeff"), Color("ff99bc"), Color("74f7ff"), Color("ffcd60")]
const CHARMS := [
	[],
	["..xx...", "..x*..x", "xx.*.xx", ".x***x.", "..x*x..", ".xx.xx.", ".x...x."],
	["...*...", ".x.x.x.", "..xxx..", "*xx*xx*", "..xxx..", ".x.x.x.", "...*..."],
	["...*...", "*..x..*", "xx.x.xx", "x*xxx*x", ".xx*xx.", ".xxxxx."]
]
var selected := 0
var failed := false

func normalize(g):
	g.meta.skins = g.saved_ids(g.meta.skins, PRICES.size())
	if 0 not in g.meta.skins: g.meta.skins.append(0)
	var equipped: Array = g.saved_ids([g.meta.skin], PRICES.size())
	g.meta.skin = equipped[0] if not equipped.is_empty() and equipped[0] in g.meta.skins else 0

func tint(g) -> Color:
	return TINT[g.meta.skin]

func walk(g, gait, feet: Vector2, scale: float, evolved := false):
	var fabric := {}
	if evolved:
		var c = g.clone_growth
		var key: String = c.attire.current(c)
		c.attire.behind(g, key, false, feet, scale / g.MAGE_ART_SCALE)
		fabric = c.attire.fabric(g, key)
	gait.draw(g, feet, scale, tint(g), gait.frame, gait.left, gait.row, fabric)
	charm(g, feet, scale, g.meta.skin)

func charm(g, feet: Vector2, scale: float, id: int):
	if id == 0: return
	var unit := scale * 10
	var origin := feet + Vector2(-35, -448 + 12 * sin(g.anim_time * 3)) * scale
	for y in CHARMS[id].size():
		var row: String = CHARMS[id][y]
		for x in row.length():
			if row[x] == ".": continue
			var box := Rect2(origin + Vector2(x, y) * unit, Vector2.ONE * (unit + 0.2))
			g.draw_target.draw_rect(box, Color.WHITE if row[x] == "*" else COLORS[id])

func card(i: int) -> Rect2:
	return Rect2(84 + 282 * i, 168, 266, 330)

func equip(g):
	var old: int = g.meta.skin
	var owned: bool = selected in g.meta.skins
	var price: int = 0 if owned else PRICES[selected]
	if selected == old or g.meta.shards < price: return
	g.meta.shards -= price
	if not owned: g.meta.skins.append(selected)
	g.meta.skin = selected
	g.save_meta()
	failed = g.climb_save.failed
	if failed:
		g.meta.skin = old
		g.meta.shards += price
		if not owned: g.meta.skins.erase(selected)
		return
	g.sfx("rise")

func handle(g, event) -> bool:
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	var p: Vector2 = g.make_input_local(event).position if click else Vector2.INF
	if g.state == "meta" and OPEN.has_point(p):
		selected = g.meta.skin
		failed = false
		g.state = "skins"
		return true
	if g.state != "skins": return false
	if g.sanctuary.BACK.has_point(p) or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT):
		g.state = "meta"
	elif ACTION.has_point(p): equip(g)
	elif click:
		for i in PRICES.size():
			if card(i).has_point(p):
				selected = i
				failed = false
				break
	return true

func draw(g):
	var en: bool = g.options84.english
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 67, "Mage Skins" if en else "마법사 스킨 상점")
	g.draw_currency_value(Rect2(75, 28, 158, 44), g.Currency.SHARD, str(g.meta.shards), 24, Color("b6edff"))
	g.cute_button(g.sanctuary.BACK, "Back" if en else "영구 강화로")
	g.centered(122, "Cosmetic only · Keep forever across climbs" if en else "외형만 바뀌며 한 번 구매하면 모든 등반에서 사용할 수 있어요", 18, Color("d6ccea"))
	for i in PRICES.size():
		var box := card(i)
		var x := box.get_center().x
		var c: Color = COLORS[i]
		g.cute_panel(box, Color("191631").lerp(c, 0.14 if selected == i else 0.03), c if selected == i else Color("645580"), 20, 3 if selected == i else 1)
		if g.button_hot(box): g.draw_hover_rim(box, 20)
		g.text_center_fit(Vector2(x, 218), (EN if en else KO)[i], 240, 23, c)
		var feet := Vector2(x + 8, 405)
		g.draw_texture_rect(g.GLOW_ART, Rect2(x - 110, 222, 220, 220), false, Color(c, 0.45))
		g.draw_texture_rect(g.SOFT81, Rect2(x - 68, 393, 136, 26), false, Color("100e23"))
		g.gait.draw(g, feet, 0.36, TINT[i], g.gait.IDLE, false, g.gait.SIDE)
		charm(g, feet, 0.36, i)
		var label := ("%d shards" if en else "파편 %d개") % PRICES[i]
		if i in g.meta.skins: label = "Owned" if en else "보유 중"
		if i == g.meta.skin: label = "Equipped" if en else "착용 중"
		g.text_center_fit(Vector2(x, 466), label, 225, 20, c)
	var owned: bool = selected in g.meta.skins
	var cost: int = PRICES[selected]
	var action := ("Equip" if en else "착용하기") if owned else ("Buy & equip · %d" if en else "구매 후 착용 · 파편 %d개") % cost
	if selected == g.meta.skin: action = "Equipped" if en else "착용 중"
	elif not owned and cost > g.meta.shards: action = ("Need %d more shards" if en else "파편 %d개 부족") % (cost - g.meta.shards)
	g.cute_button(ACTION, action, true, selected != g.meta.skin and (owned or g.meta.shards >= cost))
	if failed: g.centered(654, "Could not save changes" if en else "저장에 실패해 변경을 취소했어요", 18, Color("ffadb9"))
