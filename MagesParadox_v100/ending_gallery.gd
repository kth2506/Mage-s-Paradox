extends RefCounted

const Scene := preload("res://reunion.gd")
const Ending := preload("res://homecoming.gd")
const Art := preload("res://thread_scene.gd")
const OPEN := Rect2(70,24,278,48)
const SECRET := Rect2(70,24,276,50)
const PLAY := Rect2(836,592,352,66)
const LABELS := [["아침","Morning"],["낮","Noon"],["저녁","Evening"]]
var visible := false
var selected := 0

func card(id: int) -> Rect2:
	return Rect2(76+572*(id%2),109+112*floori(id/2.0),556,100)

func available(g,id: int) -> bool:
	if id in g.meta.viewed_homecomings: return true
	var restored := Ending.variant(Scene.Day.collect(g))
	return g.apprentice.count_pages(g)>=12 and (restored & id)==id

func play(g):
	if not available(g,selected): return
	var replay := Scene.new()
	replay.replay_floor = 360
	replay.begin(g)
	replay.memories.clear()
	for i in 3:
		if selected & (1<<i): replay.memories.append(4+3*i)
	g.apprentice.replay = replay

func handle(g,key: int,p: Vector2):
	if g.meta.viewed_homecomings.size()==8 and (key==KEY_H or SECRET.has_point(p)):
		g.apprentice.replay = Scene.new()
		g.apprentice.replay.replay_floor = 360
		g.apprentice.replay.start_letter(g)
	elif key in [KEY_ESCAPE,KEY_G] or g.JOURNAL_BACK.has_point(p):
		visible = false
	elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or PLAY.has_point(p): play(g)
	elif key==KEY_UP: selected = posmod(selected-2,8)
	elif key==KEY_DOWN: selected = (selected+2)%8
	elif key in [KEY_LEFT,KEY_RIGHT]: selected ^= 1
	else:
		for i in 8:
			if card(i).has_point(p):
				if selected==i: play(g)
				else: selected = i
				return

func combination(id: int,en: bool) -> String:
	if id==0: return "No memories" if en else "기본 귀환"
	var names := PackedStringArray()
	for i in 3:
		if id & (1<<i): names.append(LABELS[i][int(en)])
	return " + ".join(names)

func draw(g):
	var en: bool = g.options84.english
	var count: int = g.meta.viewed_homecomings.size()
	if not visible:
		g.cute_button(OPEN,("Endings" if en else "엔딩 도감")+"   %d / 8"%count+("" if g.touch.enabled else "   G"))
		return
	g.MoonUI.heading(g,66,("F360 · Endings" if en else "360층 · 엔딩 도감")+"   %d / 8"%count)
	if count==8: g.cute_button(SECRET,("Hidden ending" if en else "히든 엔딩")+("" if g.touch.enabled else " · H"),true)
	g.cute_button(g.JOURNAL_BACK,"Back · Esc" if en else "돌아가기 · Esc")
	for i in 8:
		var r := card(i)
		var seen: bool = i in g.meta.viewed_homecomings
		var ready := available(g,i)
		var tint := Art.GOLD if seen else (Art.MINT if ready else Color("b2a6c8"))
		var active := selected==i
		g.cute_panel(r,Color("392d48") if active else Color("18152f"),Art.GOLD if active else Color("55496b"),14,3 if active else 1)
		if r.has_point(g.ui_cursor.position): g.draw_hover_rim(r,14)
		var c := r.position+Vector2(70,50)
		if seen:
			var skin: int = g.skins.FIRST_REWARD+i
			var feet := c+Vector2(0,39)
			g.gait.draw(g,feet,0.19,g.skins.TINT[skin],g.gait.IDLE,false,g.gait.SIDE)
			g.skins.charm(g,feet,0.19,skin)
		elif i==0: Art.mage(g,c,4)
		else:
			var k := 0
			var total := int(bool(i&1))+int(bool(i&2))+int(bool(i&4))
			for j in 3:
				if i & (1<<j):
					Art.sprite(g,[Art.KNOT,Art.SCARF,Ending.Day.CUP][j],c+Vector2((2*k-total+1)*18,0),4)
					k+=1
		var title: String = Ending.TITLES[i][int(en)] if seen else "???"
		var status := ("Viewed" if en else "감상 완료") if seen else (("Unseen" if en else "미감상") if ready else ("Locked" if en else "미개방"))
		g.label_fit(r.position+Vector2(142,41),"%02d   "%(i+1)+title,290,18 if en else 22,Color("fff4da"))
		g.label_fit(r.position+Vector2(142,75),combination(i,en),382,17,Color("c9bfde"))
		g.text_center_fit(r.position+Vector2(481,40),status,120,17,tint)
	var unlocked := available(g,selected)
	var help := "Reach the F360 sanctuary stairs." if en else "360층 성소의 계단을 올라가면 열려요."
	if unlocked:
		help = "Viewing the last line records this ending." if en else "마지막 대사까지 보면 감상 완료로 기록돼요."
		var reward: String = (g.skins.EN if en else g.skins.KO)[g.skins.FIRST_REWARD+selected]
		help = (("Skin owned · " if en else "보유 스킨 · ") if selected in g.meta.viewed_homecomings else ("Watch to unlock · " if en else "감상 보상 · "))+reward
		var action := ("Replay" if en else "다시보기") if selected in g.meta.viewed_homecomings else ("Watch" if en else "감상하기")
		g.cute_button(PLAY,action+("" if g.touch.enabled else "   Enter"),true)
	elif g.apprentice.count_pages(g)>=12:
		var missing := selected & ~Ending.variant(Scene.Day.collect(g))
		help = ("Restore in the Memory Room · " if en else "기억의 방에서 복원할 기억 · ")+combination(missing,en)
	g.label_fit(Vector2(88,612),combination(selected,en),708,22,Art.GOLD)
	g.label_fit(Vector2(88,652),help,720,18,Art.MINT)
