extends RefCounted

# A companion comes out of the chest in the vault itself. Nothing is committed
# until the player crosses the threshold, so backing out remains harmless.
var choices: Array[int] = []
var selected := -1
var matching := -1
var appeared := -10.0
var origin := Vector2.ZERO
var first := false

func prepare(g, v):
	var r = g.collection.rewards
	var u: int = g.ACTIVE_ULTIMATES[v.near]
	matching = r.growth.specialist(u)
	choices.assign([matching])
	for id in range(r.FIRST, r.NAMES.size()):
		if id != matching and r.unlocked(g,id): choices.append(id)
	choices.append(-1)
	first = not g.meta.lessons.has("pet_intro") and g.options84.tutorial and g.options84.hints
	var current := int(g.meta.climb_pal)
	selected = current if current in choices and (current >= 0 or g.meta.lessons.get("solo_climb",false)) else matching
	appeared = g.anim_time
	origin = v.chest(v.near) - Vector2(0,20)

func cycle(g, v, direction: int):
	selected = choices[posmod(choices.find(selected)+direction,choices.size())]
	origin = v.pos + Vector2(0,-12)
	appeared = g.anim_time
	g.sfx("tap")

func commit(g) -> int:
	var r = g.collection.rewards
	g.meta.lessons["pet_intro"] = true
	g.meta.lessons["solo_climb"] = selected<0
	if selected == matching and not r.unlocked(g,selected): return selected
	g.meta.climb_pal = selected
	return -1

func beside(g, feet: Vector2):
	if selected < 0: return
	var r = g.collection.rewards
	var age: float = g.anim_time-appeared
	var t := smoothstep(0,0.51,age) if g.options84.skill_fx else 1.0
	var at := origin.lerp(feet,t)
	g.draw_texture_rect(g.SOFT81,Rect2(at-Vector2(21,2),Vector2(42,11)),false,Color("171125bb"))
	at.y -= 46*sin(PI*t)
	r.pals.body(g,g,at,selected-r.FIRST,r.crowned(g,selected),2.7,age)
	if g.options84.particles>0: r.pals.heart(g,g,at+Vector2(24,-29),age-0.48,2)

func panel(g, v):
	var r = g.collection.rewards
	var page = v.Page
	var en: bool = g.options84.english
	var x: int = page.X
	var center := Vector2(x,174)
	var tone: Color = Color(r.COLORS[selected]) if selected >= 0 else page.LILAC
	var u: int = g.ACTIVE_ULTIMATES[v.near]
	g.text_center_fit(Vector2(x,105),g.ui_text(g.ULT_NAMES[u]),330,18,page.GOLD)
	g.draw_texture_rect(g.SOFT81,Rect2(x-67,219,134,18),false,Color("140f29"))
	for side in [-1,1]:
		var b: Rect2 = page.browse_box(side)
		g.cute_panel(b.grow(-3),Color("453962") if g.button_hot(b) else page.INK,Color("9284be"),15,2)
		g.button_arrow(b.get_center(),page.GOLD,side<0)
	var name := "Go alone" if en else "혼자 출발"
	var lines: Array
	if selected >= 0:
		var kind: int = selected-r.FIRST
		var skill: Array = r.combat.TRAITS[kind]
		var owned: bool = r.unlocked(g,selected)
		name = r.name_for(g,selected)
		r.pals.body(g,g,center,kind,r.crowned(g,selected),5.4,g.anim_time-appeared)
		var quote := ("“Keep my teacher company, okay?”" if en else "“선생님 혼자 두면 안 돼. 알았지?”") if first else ("Your companion" if en else "이번 등반의 동행")
		if first: quote = ("A note · " if en else "조수의 쪽지  ")+quote
		g.text_center_fit(Vector2(x,303),quote,364,16,page.CREAM)
		var title := ("Every 3 hits · " if en else "자동 공격 3회 명중 · ")+str(skill[int(en)])
		g.text_center_fit(Vector2(x,349),title,345,19,tone)
		var detail: String = skill[2+int(en)]
		var split := detail.length()
		if g.fit_text(detail,344,16).ends_with("…"):
			split = detail.rfind(" ",int(detail.length()*0.58))
			if split < 0: split = int(detail.length()*0.5)
		g.text_center_fit(Vector2(x,380),detail.left(split),345,16,page.CREAM)
		g.text_center_fit(Vector2(x,403),detail.substr(split).strip_edges(),345,16,page.CREAM)
		if owned:
			var stat: String = r.growth.stat_name(g,selected)
			if selected>=r.growth.SPECIAL: stat += " damage" if en else " 피해"
			lines = ["Always active, even at home" if en else "동행하지 않아도 보유 효과 적용", stat+" "+r.growth.amount(selected,r.growth.rank(g,selected))]
		else:
			lines = ["A guest until your ultimate’s last wave" if en else "이번 등반에서 함께 싸워요", "Then keep this friend · Damage +2%" if en else "마지막 파동에 정식 합류 · 궁극기 피해 +2%"]
	else:
		g.draw_fusion_icon(center,u,88)
		g.text_center_fit(Vector2(x,335),"No pet attacks this time" if en else "이번에는 펫 없이 출발해요",347,20,page.CREAM)
		lines = ["You keep all owned bonuses" if en else "모아 둔 친구들의 보유 효과는", "Choose a pet later in the journal" if en else "혼자 출발해도 그대로 적용돼요"]
	g.text_center_fit(Vector2(x,265),name,345,26,tone)
	g.cute_panel(Rect2(872,421,352,68),Color("272140"),Color("57436b"),13,1)
	for i in 2: g.text_center_fit(Vector2(x,449+24*i),lines[i],342,16,page.GOLD if i else page.LILAC)
	g.text_center_fit(Vector2(x,518),("Choose a companion" if en else "동행 선택") if g.touch.enabled else ("Tab · Change companion" if en else "Tab · 동행 바꾸기"),350,17,page.LILAC)
	if v.phase==v.WALK:
		page.action(g,("Go alone" if en else "혼자 출발") if selected<0 else ("Go together" if en else "함께 출발"),true)
