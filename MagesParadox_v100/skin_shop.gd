extends RefCounted

const OPEN := Rect2(532, 109, 180, 46)
const ACTION := Rect2(424, 621, 432, 57)
const FIRST_REWARD := 4
const PRICES := [0, 2500, 5000, 10000, -1,-1,-1,-1,-1,-1,-1,-1]
const KO := ["달빛 마법사", "벚꽃의 전령", "서리 결정", "태양의 왕관", "귀향의 별", "새벽 종지기", "설원의 매듭", "홍실의 춤", "흑차의 향", "꿀빛 아침", "동백 찻집", "내일의 날개"]
const EN := ["Moon Mage", "Cherry Blossom", "Frost Crystal", "Sun Crown", "Homeward Star", "Dawn Bell", "Snow Knot", "Scarlet Dance", "Black Tea", "Honey Dawn", "Camellia", "Tomorrow’s Wings"]
const TINT := [Color.WHITE, Color(1.85, 0.86, 0.88), Color(0.65, 1.95, 1.45), Color(2.05, 1.52, 0.46), Color(0.85,1.18,1.65), Color(1.85,1.2,0.79), Color(1.25,1.82,1.65), Color(1.52,0.78,0.82), Color(1.05,0.85,0.64), Color(1.9,1.72,0.91), Color(0.58,1.65,0.99), Color(1.55,1.33,1.85)]
const COLORS := [Color("c8aeff"), Color("ff99bc"), Color("74f7ff"), Color("ffcd60"),Color("94bfff"),Color("ffa477"),Color("befaff"),Color("ff738b"),Color("eabd90"),Color("ffe896"),Color("80ffca"),Color("ffc9fc")]
const CHARMS := [
	[],
	["..xx...", "..x*..x", "xx.*.xx", ".x***x.", "..x*x..", ".xx.xx.", ".x...x."],
	["...*...", ".x.x.x.", "..xxx..", "*xx*xx*", "..xxx..", ".x.x.x.", "...*..."],
	["...*...", "*..x..*", "xx.x.xx", "x*xxx*x", ".xx*xx.", ".xxxxx."],
	["...*...", "...x...", "..xxx..", "*xx*xx*", "..xxx..", "...x...", "...*..."],
	["...*...", "..xxx..", ".xx*xx.", ".xx.xx.", "xxxxxxx", "...*..."],
	["x..*..x", ".xx.xx.", ".x.*.x.", "*.*x*.*", ".x.*.x.", ".xx.xx.", "x..*..x"],
	["xx...xx","xxx.xxx",".x.*.x.",".xx*xx.","..x.x..",".x...x.","x.....x"],
	[".*.*...", "..*....", "xxxxx..", "x***xxx", ".xxxx.x", "..xxxx.", "*******"],
	[".*...*.", "...x...", "x.xxx.x", ".xx*xx.", "x.xxx.x", "...x...", ".*****."],
	["..xxx..", ".x.*.x.", "x.xxx.x", ".x.*.x.", "..xxx..", "xx.x.xx", "..xxx.."],
	["*.....*", "xx.*.xx", "xxx*xxx", ".xx*xx.", "..xxx..", "...*..."]
]
var selected := 0
var failed := false

func unlock(g,id: int):
	var skin := FIRST_REWARD+id
	if skin not in g.meta.skins: g.meta.skins.append(skin)

func normalize(g):
	g.meta.skins = g.saved_ids(g.meta.skins, FIRST_REWARD)
	for id in g.meta.viewed_homecomings: unlock(g,id)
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
	if id>=FIRST_REWARD:
		var t: float = g.anim_time if g.options84.skill_fx else 0.0
		for side in [-1,1]:
			for j in 3:
				var wave := sin(t*2.3+j+id)
				var at := feet+Vector2(side*(103+18*j+wave*13),-115+33*j+wave*10)*scale
				var span := scale*(9-j)
				g.draw_target.draw_rect(Rect2(at,Vector2.ONE*span),COLORS[id])
				if j==0: g.draw_target.draw_rect(Rect2(at+Vector2(0,-span),Vector2(span,3*span)),Color.WHITE)
	var unit := scale * 10
	var origin := feet + Vector2(-35, -448 + (12 * sin(g.anim_time * 3) if g.options84.skill_fx else 0)) * scale
	for y in CHARMS[id].size():
		var row: String = CHARMS[id][y]
		for x in row.length():
			if row[x] == ".": continue
			var box := Rect2(origin + Vector2(x, y) * unit, Vector2.ONE * (unit + 0.2))
			g.draw_target.draw_rect(box, Color.WHITE if row[x] == "*" else COLORS[id])

func card(i: int) -> Rect2:
	return Rect2(72 + 286 * (i%4), 125 + 155 * int(i/4), 278, 144)

func equip(g):
	var old: int = g.meta.skin
	var owned: bool = selected in g.meta.skins
	var price: int = 0 if owned else PRICES[selected]
	if not owned and selected>=FIRST_REWARD: return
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
	for i in PRICES.size():
		var box := card(i)
		var c: Color = COLORS[i]
		g.cute_panel(box,Color("191631").lerp(c,0.15 if selected==i else 0.03),c if selected==i else Color("574975"),14,3 if selected==i else 1)
		if g.button_hot(box): g.draw_hover_rim(box,14)
		var feet := box.position+Vector2(68,121)
		g.draw_texture_rect(g.GLOW_ART,Rect2(feet-Vector2(63,116),Vector2(126,126)),false,Color(c,0.37))
		g.gait.draw(g,feet,0.25,TINT[i],g.gait.IDLE,false,g.gait.SIDE)
		charm(g,feet,0.25,i)
		var label := ("%d shards" if en else "파편 %d개") % PRICES[i]
		if i>=FIRST_REWARD: label = "Locked" if en else "미개방"
		if i in g.meta.skins: label = "Owned" if en else "보유 중"
		if i==g.meta.skin: label = "Equipped" if en else "착용 중"
		var source := "Shop" if en else "파편 상점"
		if i>=FIRST_REWARD: source = ("Ending %02d" if en else "엔딩 %02d")%(i-FIRST_REWARD+1)
		g.text_center_fit(box.position+Vector2(195,42),source,146,15,Color("c6bddd"))
		g.text_center_fit(box.position+Vector2(195,76),(EN if en else KO)[i],152,16 if en else 19,c)
		g.text_center_fit(box.position+Vector2(195,108),label,146,16,Color("fff1ce"))
	var owned: bool = selected in g.meta.skins
	var cost: int = PRICES[selected]
	var action := "Equip" if en else "착용하기"
	if selected==g.meta.skin: action = "Equipped" if en else "착용 중"
	elif not owned:
		if cost<0: action = ("Watch ending %02d" if en else "엔딩 %02d 감상 시 해금")%(selected-FIRST_REWARD+1)
		elif cost>g.meta.shards: action = ("Need %d more shards" if en else "파편 %d개 부족")%(cost-g.meta.shards)
		else: action = ("Buy & equip · %d" if en else "구매 후 착용 · 파편 %d개")%cost
	g.cute_button(ACTION,action,true,selected!=g.meta.skin and (owned or (cost>=0 and g.meta.shards>=cost)))
	if failed: g.centered(705,"Could not save changes" if en else "저장에 실패해 변경을 취소했어요",18,Color("ffadb9"))
