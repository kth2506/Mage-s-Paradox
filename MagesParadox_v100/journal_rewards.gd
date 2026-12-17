extends RefCounted



const FIRST: = 10
const NAMES: = ["살구 꽃잎", "물방울", "반딧불", "초승달", "서리 결정", "고양이 발자국", "리본 매듭", "혜성 꼬리", "거울 조각", "오로라",
	"달토끼", "거울냥", "꼬마 유령", "단풍여우", "빙하 펭귄", "새싹 젤리", "책방 부엉이", "별빛 아기용",
	"주머니 너굴", "수정 풍뎅이", "불씨 병아리", "눈꽃 물범", "번개 다람쥐", "독버섯 요정", "새벽 사슴", "밤박쥐", "온천 잉어", "전류 집게", "쌍별 가오리", "시계 달팽이"]
const EN: = ["Petals", "Raindrops", "Fireflies", "Crescents", "Frost", "Paw prints", "Ribbons", "Comets", "Mirrors", "Aurora",
	"Moon bunny", "Mirror kitten", "Little ghost", "Maple fox", "Ice penguin", "Sprout jelly", "Book owl", "Star drake",
	"Pouch Raccoon", "Gem Beetle", "Ember Chick", "Snow Seal", "Spark Squirrel", "Spore Sprite", "Dawn Fawn", "Dusk Bat", "Spring Koi", "Volt Crab", "Twin Ray", "Clock Snail"]
const COLORS: = ["ffa8be", "91dfff", "faf69a", "d7acff", "abdfff", "ffb690", "ffacca", "aceadb", "d9befa", "b8fff0",
	"ffe6b5", "c0b4ff", "91f3e5", "ffb36f", "99d8ff", "aaf7b6", "ffd589", "8be4fa",
	"eec58a","86e6db","ff986c","abe6ff","ffe29d","e9a9fe","fff2bc","bbacff","ffa591","9effb8","9acaff","ffb7df"]
const NEED: = [1, 3, 6, 10, 15, 21, 28, 36, 50, 70, 10, 3, 1, 3, 3, 3, 6, 3,
	2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]

const PINCER: = -2
const CATEGORY: = [-1, PINCER, 7, 3, 2, 5, 0, 9,
	6, 1]
const GOAL: = ["도전 달성", "보스 협공", "등반 도전", "봉인 해제", "궁극기 발동", "원소 사냥", "주문 도전", "지역 수호자",
	"룬 수집", "원소 연계"]
const GOAL_EN: = ["Goals", "Twin strikes", "Climb goals", "Seals", "Ultimates", "Element hunts", "Spells", "Guardians",
	"Rune goals", "Reactions"]
const GOLD: = Color("ffdf9e")
const MINT: = Color("9ceadf")
const FADED: = Color("c6bedf")
const SKY: = Rect2(49, 188, 361, 251)
const PREVIEW := Rect2(53,192,353,42)
var previewing := false
var preview_start := 0.0
var growth := preload("res://pal_growth.gd").new()
var combat := preload("res://pal_combat.gd").new()
var pals: = preload("res://journal_pals.gd").new()
var demo: = preload("res://pincer_preview.gd").new()
var garden: = preload("res://pal_garden.gd").new()
var cheer_at: = -10.0
var friends: = true
var focus: = FIRST
var sources: = []
var counts: = []
var last_size: = -1
var fresh: = 0

func setup(book):

	var basics: Array = book.pages[7]
	sources = [basics + book.goals.keys().filter( func(k): return k not in basics)]
	for page in CATEGORY.slice(1):
		if page == PINCER: sources.append([])
		elif page == book.FIELD_PAGE:
			sources.append(book.goals.keys().filter( func(k): return k.begins_with("guardian")))
		else: sources.append(book.pages[page])
	for u in growth.ULTIMATES: sources.append(["ult%d"%u,"finish%d"%u])
	last_size = -1

func refresh(g):
	var earned: Dictionary = g.meta.climb_stamps
	if earned.size() == last_size: return
	last_size = earned.size()
	counts = [last_size + int(g.meta.retired_stamps)]
	for i in range(1, sources.size()):
		var total: = 0
		for key in sources[i]:
			if earned.has(key): total += 1
		counts.append(total)

func progress(g, id: int) -> int:
	if id>=growth.SPECIAL:
		var keys: Array = sources[id-FIRST]
		if not g.meta.climb_stamps.has(keys[0]): return 0
		return 1+int(g.meta.climb_stamps.has(keys[1]))
	if id == FIRST + 1: return int(g.meta.twin_strikes)
	refresh(g)
	return counts[maxi(0, id - FIRST)]

func unlocked(g, id: int) -> bool:
	return id >= 0 and id < NEED.size() and progress(g, id) >= NEED[id]

func crown_target(id: int) -> int:
	if id == FIRST + 1: return 15
	return 70 if id == FIRST else sources[id - FIRST].size()

func crowned(g, id: int) -> bool:
	return id >= FIRST and progress(g, id) >= crown_target(id)

func name_for(g, id: int) -> String:
	return EN[id] if g.options84.english else NAMES[id]

func equipped(g, id: int) -> bool:
	return int(g.meta.climb_pal if id >= FIRST else g.meta.climb_trail) == id

func normalize(g):
	growth.normalize(g)
	var old: = int(g.meta.climb_trail)
	if old in [FIRST, FIRST + 1]:
		g.meta.climb_pal = old
	if old < 0 or old >= FIRST: g.meta.climb_trail = -1
	if int(g.meta.climb_pal) < FIRST or int(g.meta.climb_pal) >= NAMES.size(): g.meta.climb_pal = -1
	last_size = -1

func badge(id: int, crown: bool) -> int:
	var bit := (id if crown else id-FIRST) if id<18 else 18+2*(id-18)+int(crown)
	return 1 << bit

func badges(g) -> int:
	var bits: = 0
	for id in range(FIRST, NAMES.size()):
		if unlocked(g, id): bits |= badge(id,false)
		if crowned(g, id): bits |= badge(id,true)
	return bits

func pending(g) -> int:
	return badges(g) & ~ int(g.meta.seen_pals)

func open(g, book, preview: = -1):
	garden.active = false
	previewing = false
	growth.failed = false
	demo.start = -1
	book.suggested = ""
	book.page = book.REWARDS_PAGE
	book.challenge = 0
	book.receipt = ""
	friends = true
	fresh = pending(g)
	focus = preview
	if focus < FIRST:
		focus = int(g.meta.climb_pal) if int(g.meta.climb_pal) >= FIRST else FIRST
		for id in range(FIRST, NAMES.size()):
			if is_new(id):
				focus = id
				break
	mark_visible(g)

# A visit to one pet tab must not clear notifications for the other.
func mark_visible(g):
	if not friends or not fresh: return
	var seen := int(g.meta.seen_pals)
	for id in range(first_index(),first_index()+visible()):
		seen |= fresh & (badge(id,false) | badge(id,true))
	if seen != int(g.meta.seen_pals):
		g.meta.seen_pals = seen
		g.save_meta()

func is_new(id: int) -> bool:
	return id >= FIRST and (fresh & (badge(id,false) | badge(id,true))) != 0

func toggle_box(i: int) -> Rect2:
	return Rect2(443 + i * 174, 170, 163, 48)

func columns() -> int:
	return 5

func visible() -> int:
	return 10

func first_index() -> int:
	return (growth.SPECIAL if focus>=growth.SPECIAL else FIRST) if friends else 0

func card(id: int) -> Rect2:
	var i: = id - first_index()
	var gap: = 812.0 / columns()
	return Rect2(443 + gap * (i % columns()), 237 + 187 * (i / columns()), gap - 12, 174)

func key_box(i: int) -> Rect2:
	return card(i + first_index())

func keyboard_focus(rect: Rect2):
	for i in visible():
		if rect == key_box(i):
			if focus != first_index() + i: demo.start = -1
			focus = first_index() + i
			return

func choose(g, id: int):
	demo.start = -1
	focus = id
	if not unlocked(g, id): return
	var next: = -1 if equipped(g, id) else id
	if id >= FIRST:
		g.meta.climb_pal = next
		g.meta.lessons["solo_climb"] = next<0
		if next >= 0: celebrate(g)
	else: g.meta.climb_trail = next
	g.save_meta()
	g.sfx("tap")

func preview(g):
	previewing = not previewing
	demo.start = -1
	preview_start = g.anim_time
	g.sfx("tap")

func handle(g, p: Vector2):
	growth.failed=false
	if friends and SKY.has_point(p) and demo.start<0:
		preview(g)
		return
	if EQUIP.has_point(p):
		choose(g,focus)
		return
	if friends and UPGRADE.has_point(p):
		if growth.buy(g,self,focus):
			previewing=false
			demo.start=-1
		return
	for i in 3:
		if toggle_box(i).has_point(p):
			demo.start=-1
			friends=i!=2
			previewing=false
			var start: int = [FIRST,growth.SPECIAL,0][i]
			focus=int(g.meta.climb_pal if friends else g.meta.climb_trail)
			if focus<start or focus>=start+10: focus=start
			mark_visible(g)
			return
	for i in visible():
		if key_box(i).has_point(p):
			focus=first_index()+i
			demo.start=-1
			if not friends or g.keyboard.active or p.y>=key_box(i).get_center().y+38: choose(g,focus)
			return

func companion(g, p: Vector2, scale: float, opening: float = -1.0):
	var id := int(g.meta.climb_pal)
	if g.state=="first_spell":
		if id<FIRST or not unlocked(g,id): return
	else:
		if not combat.active(g,self): return
		id=combat.current(g)
	g.draw_texture_rect(g.SOFT81, Rect2(p + Vector2(-9, 5) * scale, Vector2(18, 4) * scale), false, Color("100e25b0"))
	pals.body(g, g, p, id - FIRST, crowned(g, id), scale, opening)
	if opening >= 0 and g.options84.particles > 0:
		pals.heart(g, g, p + Vector2(24, -30), g.anim_time - opening, 2.1)

func celebrate(g):
	cheer_at = g.anim_time

const GIFT: = Rect2(183, 561, 235, 99)


func result(g):
	var id: = newest(g)
	if id < 0: return
	var face: Rect2 = g.button_face(GIFT, false, g.button_hot(GIFT))
	var at: = face.get_center()
	var crown: = crowned(g, id)
	pals.body(g, g, at + Vector2(-75, 6), id - FIRST, crown, 3.5)
	var caption: = "New friend" if g.options84.english else "새 친구"
	if crown: caption = "New crown" if g.options84.english else "왕관 획득"
	if not g.touch.enabled: caption += "  ·  P"
	g.text_center_fit(at + Vector2(32, -8), caption, 140, 16, GOLD)
	g.text_center_fit(at + Vector2(32, 21), name_for(g, id), 140, 21, g.MOON_TEXT)
	g.MoonUI.glint(g, face.position + Vector2(18, 17), 5, GOLD)

func newest(g) -> int:
	var bits: = pending(g)
	if bits:
		for id in range(FIRST, NAMES.size()):
			if bits & (badge(id,false) | badge(id,true)): return id
	return -1

func progress_line(g, id: int) -> String:
	if id>=growth.SPECIAL:
		var u := growth.stat_name(g,id)
		return (("Finish · " if g.options84.english else "마무리 · ") if unlocked(g,id) else "")+u
	var i: = maxi(id - FIRST, 0)
	var title: String = GOAL_EN[i] if g.options84.english else GOAL[i]
	var next: int = crown_target(id) if id >= FIRST and unlocked(g, id) else NEED[id]
	return "%s   %d / %d" % [title, mini(progress(g, id), next), next]

func preview_banner(g, id:int):
	var en: bool = g.options84.english
	var label := "Preview evolution" if en else "진화 미리보기"
	if growth.evolved(g,id): label = "Preview attack" if en else "공격 미리보기"
	if previewing: label = "Back to pet" if en else "미리보기 닫기"
	if not g.touch.enabled: label += "   V"
	var x := PREVIEW.get_center() if previewing else Vector2(229,415)
	var size := Vector2(200 if en else 174,32)
	var box := Rect2(x-size/2,size)
	g.cute_panel(box,Color("392954") if g.button_hot(SKY) else Color("18142cf2"),GOLD if previewing else Color("9779b5"),12,1)
	g.text_center_fit(x+Vector2(0,6),label,size.x-8,16,GOLD if previewing else g.MOON_TEXT)

func preview_attack(g,id:int):
	var kind := id-FIRST
	var magic = combat.Magic
	var age:float = fposmod(g.anim_time-preview_start,1.95)
	var origin := Vector2(164,322)
	var target := Vector2(331,321)
	var tone:=Color(COLORS[id])
	g.draw_texture_rect(g.SOFT81,Rect2(80,365,109,19),false,Color("151324be"))
	pals.body(g,g,Vector2(134,330),kind,crowned(g,id),4.8,age-0.15 if g.options84.skill_fx else -1.0,1)
	g.seal_art.tile(g,"pet_target",["...g...","..g.g..",".g.w.g.","g.wgw.g",".g.w.g.","..g.g..","...g..."],target,3.0,Color(tone,0.7))
	if not g.options84.skill_fx:
		magic.glyph(g,kind,Vector2(251,294),2.6)
	elif age<0.3:
		if g.options84.particles>0: magic.charge(g,kind,origin,age/0.3)
	elif age<1.03:
		magic.shot(g,kind,origin,target,(age-0.3)/0.73,true)
	elif age<1.58:
		magic.burst(g,kind,target,(age-1.03)/0.55,true)
	g.text_center_fit(Vector2(230,417),"Final form · Preview" if g.options84.english else "최종 진화 모습",316,17,GOLD)

func scene(g, book, id: int):
	var center: = SKY.get_center()
	var tone: = Color(COLORS[id])
	g.draw_texture_rect_region(g.TITLE_SCENE_ART, SKY, Rect2(1040, 367, 626, 435), Color("e1ddff"))
	g.draw_texture_rect(g.GLOW_ART, Rect2(center - Vector2(123, 123), Vector2(246, 246)), false, Color(tone, 0.6))
	for i in 17:
		var pt: = SKY.position + Vector2(15 + (i * 89) % 329, 17 + (i * 37) % 146 + sin(g.anim_time * 1.8 + i) * 6)
		if absf(pt.x - center.x) > 87 or pt.y < 222:
			g.MoonUI.glint(g, pt, 2 + i % 4, Color(tone, 0.72 + 0.27 * sin(g.anim_time * 2 + i * 1.7)))
	if demo.start >= 0 and id == book.CAT:
		demo.draw(g, SKY)
		g.cute_panel(SKY.grow(1), Color.TRANSPARENT, Color(tone, 0.72), 3, 2)
		return
	if id>=FIRST and previewing:
		preview_attack(g,id)
		preview_banner(g,id)
		g.cute_panel(SKY.grow(1),Color.TRANSPARENT,tone,3,2)
		return
	var base: = Vector2(229, 399)
	for j in 5:
		var side: = Vector2(115 - j * 9, 10 - j * 0.65)
		g.draw_colored_polygon(PackedVector2Array([base - Vector2(side.x, 0), base - Vector2(0, side.y * 2), base + Vector2(side.x, 0), base + Vector2(0, side.y * 2)]), [Color("181333"), Color("736192"), Color("322552"), tone, Color("45376a")][j])
		base.y -= 3
	for sign_x in [-1, 1]:
		for i in 4:
			var p: = base + Vector2(sign_x * (70 + i * 9), -7 - (i % 2) * 5)
			g.draw_rect(Rect2(p, Vector2(3, 10)), Color("6eb79a"))
			g.MoonUI.glint(g, p, 4, tone if i % 2 else GOLD)
	g.draw_texture_rect(g.SOFT81, Rect2(base - Vector2(64, 10), Vector2(128, 24)), false, Color("120f36cc"))
	if id >= FIRST:
		var age: float=g.anim_time-growth.started if growth.changed==id and g.options84.skill_fx else 10.0
		var jump := sin(PI*clampf(age/0.8,0,1))
		var evolved:=growth.evolved(g,id)
		var changing:=evolved and age<1.0
		var anchor:=base-Vector2(0,68+5*jump)
		var scale:=6.0 if evolved else 6.8
		var form:=0 if changing and age<0.33 else -1
		if changing:
			scale *= 1.0-0.32*sin(PI*clampf(age/0.66,0,1))
			if age>=0.33: combat.Magic.burst(g,id-FIRST,anchor,(age-0.33)/0.67,true)
		pals.body(g,g,anchor,id-FIRST,crowned(g,id),scale+0.5*jump,age if age<1.2 else (g.anim_time-cheer_at if equipped(g,id) else -1.0),form)
		preview_banner(g,id)
		if jump>0 and g.options84.particles>0:
			for i in 10:
				var ray := Vector2.from_angle(TAU*i/10+age)
				g.MoonUI.glint(g,anchor+ray*Vector2(95+35*age,85),roundi(6*jump),GOLD)
		if equipped(g, id): pals.heart(g, g, base + Vector2(94, -120), cheer_at, 3.5)
	else:
		var phase: = fposmod(g.anim_time * 0.48, 1.0)
		var from: = center + Vector2(-135, 45)
		var to: = center + Vector2(135, 45)
		for i in 14:
			var u: float = i / 14.0 + phase / 14
			var point: = from.lerp(to, u) - Vector2(0, 75 * sin(PI * u))
			book.ornament(g, point, id, 6 + i % 3, 0.6 + 0.4 * sin(PI * u))
		var friend: = int(g.meta.climb_pal)
		if friend >= FIRST and unlocked(g, friend):
			var travel: = smoothstep(0, 1, phase if phase < 0.5 else 1 - phase) * 2
			var point: = from.lerp(to, travel) - Vector2(0, 75 * sin(PI * travel))
			pals.body(g, g, point, friend - FIRST, crowned(g, friend), 3.2)
	g.cute_panel(SKY.grow(1), Color.TRANSPARENT, Color(tone, 0.72), 3, 2)

const UPGRADE := Rect2(50,540,359,51)
const EQUIP := Rect2(50,607,166,48)
const TRACK := Rect2(224,607,185,48)
const ROLE := [["범용","General"],["궁극기","Ultimate"],["교대 흔적","Trails"]]

func has_target(g) -> bool:
	return not crowned(g, focus) and (friends or not unlocked(g, focus))

func next_goal(g, book, id: int) -> String:
	if crowned(g, id) or (id < FIRST and unlocked(g, id)): return ""
	# The pet requires the final wave. Its finisher challenge only awards the crown.
	if id >= growth.SPECIAL: return sources[id-FIRST][int(unlocked(g,id))]
	var best: = -1.0
	var pick: = ""
	for key in sources[maxi(id - FIRST, 0)]:
		if g.meta.climb_stamps.has(key): continue
		if g.meta.climb_pin == key: return key
		var fraction: float = float(g.meta.mission_bests.get(key, 0)) / book.goals[key].target
		if fraction > best:
			best = fraction
			pick = key
	return pick

func can_visit(g) -> bool:
	return friends and badges(g) != 0

func draw(g, book):
	var en: bool = g.options84.english
	for i in 3:
		var owned := 0
		var count_new := false
		var start: int = [FIRST,growth.SPECIAL,0][i]
		for id in range(start,start+10):
			if unlocked(g,id): owned+=1
			if is_new(id): count_new=true
		var tab := toggle_box(i)
		g.sanctuary.chip(g,tab,ROLE[i][int(en)]+"   %d/10"%owned,first_index()==start)
		if count_new: g.MoonUI.glint(g,tab.position+Vector2(14,12),5,GOLD)
	if can_visit(g):
		var label: = "Pet loft" if en else "조수의 다락방"
		garden.button(g, garden.ENTRY, label if g.touch.enabled else label + "   G")
	for i in visible():
		draw_card(g, book, first_index()+i)
	var owned_focus := unlocked(g,focus)
	var tone := Color(COLORS[focus])
	g.cute_panel(Rect2(32,170,395,504),Color("191932fa"),Color("6b6894"),22,2)
	scene(g,book,focus)
	var caption := name_for(g,focus)
	if friends:
		if growth.evolved(g,focus): caption+= "  ✦ " + ("Evolved" if en else "진화 완료")
		elif owned_focus: caption+="  +%d / 3"%growth.rank(g,focus)
	g.text_center_fit(Vector2(230,465),caption,356,22,g.MOON_TEXT)
	var action := "Remove" if equipped(g,focus) else "Equip"
	if not en: action="해제" if equipped(g,focus) else "동행"
	if not friends and not en and not equipped(g,focus): action="장착"
	g.cute_button(EQUIP,action,true,owned_focus)
	if has_target(g):
		var goal := "Find goal" if en else "목표 보기"
		if focus==book.CAT:
			goal="Demo" if en else "협공 시범"
			if demo.start>=0: goal="Return" if en else "돌아가기"
		g.cute_button(TRACK,goal)
	else:
		g.text_center_fit(TRACK.get_center()+Vector2(0,7),("Crowned" if en else "왕관 획득") if friends else ("Owned" if en else "보유 중"),174,18,GOLD)
	if not friends:
		g.text_center_fit(Vector2(230,518),progress_line(g,focus),345,20,tone)
		g.centered(705,"Equip a friend and a trail together." if en else "친구 한 마리와 교대 흔적 하나를 함께 쓸 수 있어요.",18,FADED)
		return
	var level := growth.rank(g,focus)
	var passive := growth.stat_name(g,focus)
	if focus>=growth.SPECIAL: passive+=" damage" if en else " 피해"
	var bonus := growth.amount(focus,level)
	if owned_focus and level<growth.COST.size(): bonus+=" → "+growth.amount(focus,level+1)
	g.text_center_fit(Vector2(230,494),("Passive · " if en else "보유 · ")+passive+" "+bonus,364,16 if en else 18,tone)
	var note := "All owned bonuses stack" if en else "동행하지 않아도 보유 효과 적용"
	if not owned_focus: note=("Trigger the final wave" if en else "해당 궁극기의 마지막 파동 발동") if focus>=growth.SPECIAL else progress_line(g,focus)
	elif not crowned(g,focus):
		note=("Crown · " if en else "왕관 · ")+progress_line(g,focus)
	if growth.failed: note="Save failed · Refunded" if en else "저장 실패 · 파편을 돌려줬어요"
	g.text_center_fit(Vector2(230,522),note,350,16,FADED)
	if not owned_focus:
		g.text_center_fit(UPGRADE.get_center()+Vector2(0,6),"Unlock to train" if en else "친구를 얻으면 강화할 수 있어요",344,19,GOLD)
	elif level==growth.COST.size():
		g.text_center_fit(UPGRADE.get_center()+Vector2(0,6),"Fully evolved" if en else "최종 진화 · 강화 완료",344,20,GOLD)
	else:
		var price: int = growth.COST[level]
		var label := ("Evolve" if en else "진화") if level==growth.COST.size()-1 else ("Train" if en else "강화")
		label+=(" · %d shards" if en else " · 파편 %d")%price
		g.cute_button(UPGRADE,label,true,g.meta.shards>=price)
	var selected := focus
	var skill: Array=combat.TRAITS[selected-FIRST]
	var power := str(roundi(growth.pet_power(g,selected)*100))
	if owned_focus and level<growth.COST.size():
		power+=" → "+str(roundi(growth.pet_power(g,selected,level+1)*100))
	var info := ("When equipped · %s · %s%% of first spell every 1.5s" if en else "동행 · %s · 1.5초마다 첫 주문 위력의 %s%%")%[skill[int(en)],power]
	g.text_center_fit(Vector2(842,623),info,780,18,Color(COLORS[selected]))
	g.text_center_fit(Vector2(842,654),("Every 3 hits · " if en else "3회 명중마다 · ")+str(skill[2+int(en)]),788,18,g.MOON_TEXT)
	g.text_center_fit(Vector2(842,692),"All owned bonuses stack, even without a companion." if en else "보유 효과는 모두 적용돼요. 동행 공격은 한 마리만, 봉인 중에는 쉬어요.",782,16,FADED)

func draw_card(g, book, id: int):
	var r: = card(id)
	var c: = r.get_center()
	var active: = equipped(g, id)
	var owned: = unlocked(g, id)
	var tone: = Color(COLORS[id])
	var ink: = Color("171629")
	var stroke: = GOLD if active else tone if focus == id else Color("514e78")
	var fill: = Color("23223e").lerp(tone, 0.17 if active else 0.085 if owned else 0)
	g.cute_panel(r, fill, stroke, 19, 3 if active else 2 if focus == id else 1)
	var mid: = c - Vector2(0, 37 if friends else 30)
	g.draw_texture_rect(g.GLOW_ART, Rect2(mid - Vector2(52, 52), Vector2(104, 104)), false, Color(tone, 0.52 if owned else 0.24))
	if id >= FIRST:
		var crown: = crowned(g, id)
		pals.body(g, g, mid, id - FIRST, crown, 2.8 if crown else 3.5, g.anim_time - cheer_at if active else -1.0)
	else:
		book.paint_trail(g, id, mid + Vector2(-56, 14), mid + Vector2(56, -3), fposmod(g.anim_time * 0.84, 1))
	if friends:
		var passive := growth.stat_name(g,id)+" "+growth.amount(id,growth.rank(g,id))
		var size := 16
		while size>11 and g.fit_text(passive,r.size.x-10,size).ends_with("…"): size-=1
		g.text_center_fit(c+Vector2(0,33),passive,r.size.x-10,size,tone)
	g.text_center_fit(c + Vector2(0, 12 if friends else 27), name_for(g, id), r.size.x - 14, 20, g.MOON_TEXT if owned else FADED)
	if owned:
		var action: = ("Equipped" if active else "Equip") if g.options84.english else ("장착 중" if active else "장착")
		g.cute_panel(Rect2(c + Vector2(-53, 40), Vector2(106, 32)), GOLD if active else Color("383858"), Color.TRANSPARENT, 14, 0)
		g.text_center_fit(c + Vector2(0, 62), action, 103, 16, ink if active else MINT)
	else:
		var goal := progress_line(g,id)
		if id>=growth.SPECIAL: goal="Final wave" if g.options84.english else "마지막 파동"
		g.text_center_fit(c + Vector2(0, 56), goal, r.size.x - 12, 15, FADED)
		var width: = r.size.x - 42
		g.sanctuary.meter(g, Rect2(c + Vector2( - width / 2, 67), Vector2(width, 5)), float(progress(g, id)) / NEED[id], tone)
	if friends and owned and growth.rank(g,id)>0:
		var level := "✦" if growth.evolved(g,id) else "+%d"%growth.rank(g,id)
		g.text_center_fit(r.position+Vector2(r.size.x-19,24),level,33,16,GOLD)
	if is_new(id):
		g.MoonUI.glint(g, r.position + Vector2(19, 20), 6, GOLD)
	if g.button_hot(r): g.draw_hover_rim(r, 19)


func featured(book) -> int:
	if not book.suggested.is_empty(): return focus
	return FIRST + maxi(CATEGORY.find(book.page), 0)

func has_footer(book) -> bool:
	return book.page in [3, 4, 5, 6, 7] and featured(book) >= FIRST

func reward_box(page: int) -> Rect2:
	return Rect2(319, 537 if page == 7 else 477, 642, 91)

func mission_footer(g, book):
	var id: = featured(book)
	var line: = name_for(g, id)
	var complete: = crowned(g, id)
	if id >= FIRST and unlocked(g, id): line += (" crown" if g.options84.english else " 왕관")
	if has_footer(book) and id >= FIRST:
		var r: = reward_box(book.page)
		var p: = r.get_center()
		g.cute_panel(r, Color("24203e"), Color("766899"), 20, 1)
		pals.body(g, g, p - Vector2(260, 0), id - FIRST, complete, 3)
		g.label_fit(p - Vector2(202, 5), line, 344, 21, GOLD)
		g.label_fit(p + Vector2(-202, 22), progress_line(g, id), 344, 17, FADED)
		var action: = Rect2(p + Vector2(116, -24), Vector2(181, 48))
		g.sanctuary.chip(g, action, "View reward" if g.options84.english else "보상 보기", false)
		if g.button_hot(r): g.draw_hover_rim(r, 20)
	elif not book.suggested.is_empty() or (book.page in CATEGORY and not complete):
		g.centered(627, line + "    ·    " + progress_line(g, id), 18, g.MOON_GOLD)
