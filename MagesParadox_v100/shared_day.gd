extends RefCounted

const Day := preload("res://lab_memory.gd")
const Stone := preload("res://moon_stone.gd")
const OPEN := Rect2(68,30,239,54)
const BACK := Rect2(353,541,245,59)
const JOIN := Rect2(620,541,307,59)
const PREV := Rect2(167,151,90,54)
const NEXT := Rect2(1023,151,90,54)
const LINES := {
	4: [
		["두 번 두드리면 내가 한 번 답했어.", "Two knocks. I always knocked back once."],
		["난 문 너머에서 두 번만 들었어.", "I heard two knocks. Then silence."],
		["…내가 책상 밑에서 빗자루를 찾고 있었지.", "…I was looking for the broom."],
		["발로 쿵 답했잖아. 둘 다 한참 웃었지.", "Your heel went thump. We both laughed."],
		["“네 발소리, 이번엔 들렸어. 내 주문도 가져가.”", "“I heard your footsteps this time. Take my spell.”"]
	],
	7: [
		["목도리가 너무 꽉 끼어서 투덜댔어.", "I complained the scarf was too tight."],
		["내가 풀어 버렸어. 그 애가 속상했겠지.", "I untied it. That must have hurt."],
		["…잠깐, 내가 왜 목도리를 풀었더라?", "…Wait. Why did I take it off?"],
		["빨개진 그 애 손에 네가 감아 줬어.", "You wrapped it around their cold hands."],
		["“손이 시리면 주문이 흔들려. 이건 내가 맡을게.”", "“Cold hands spoil a spell. Let me cast this one for you.”"]
	],
	10: [
		["내일은 내가 차를 끓이기로 했어.", "I promised to make tea the next day."],
		["내가 깨어났을 땐 잔이 하나뿐이었어.", "I woke up to just one cup."],
		["…그 애 잔은 어디 있었지?", "…Where was the other cup?"],
		["더운 물을 담아 그 애 손에 쥐여 줬어.", "You gave them warm water to hold."],
		["“차는 약하게 우려 줘. 쓴 걸 못 마시잖아.”", "“Make the tea weak. You know they hate it bitter.”"]
	]
}

static func pages(g) -> Array:
	var found := []
	for n in LINES:
		if g.meta.heard_signals.has(str(n)): found.append(n)
	return found

static func handle(g,room,key: int,p: Vector2) -> bool:
	var choices := pages(g)
	if choices.is_empty(): return false
	if room.page == 0:
		if key!=KEY_M and not OPEN.has_point(p): return false
		room.page = choices.back()
	elif key in [KEY_ESCAPE,KEY_M] or BACK.has_point(p):
		room.page = 0
	elif key in [KEY_R,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] or JOIN.has_point(p):
		if room.joined_day == room.page:
			room.page = 0
		else:
			room.joined_day = room.page
			g.meta.restored_days[str(room.page)] = true
			g.sfx("chain",1.1)
	elif choices.size()>1 and (key in [KEY_LEFT,KEY_RIGHT] or PREV.has_point(p) or NEXT.has_point(p)):
		var step := -1 if key==KEY_LEFT or PREV.has_point(p) else 1
		room.page = choices[posmod(choices.find(room.page)+step,choices.size())]
	else: return true
	room.day_time = 0
	g.sfx("tap")
	g.climb_save.capture(g)
	return true

static func draw(g,room,en: bool):
	var n: int = room.page
	var linked: bool = room.joined_day == n
	var choices := pages(g)
	var lang := int(en)
	var title: String = Day.CAPTIONS[n][lang]
	g.text_center_fit(Vector2(640,188),title+"   %d / %d"%[choices.find(n)+1,choices.size()],620,25,room.GOLD)
	if choices.size()>1:
		g.cute_button(PREV,"←")
		g.cute_button(NEXT,"→")
	var t: float = room.day_time
	for i in 2:
		var x := 399+i*482
		var tint: Color = room.MINT if i==0 else room.ROSE
		Stone.panel(g,Rect2(x-222,219,444,260),Day.Art.NIGHT,tint)
		var who := ("Me now" if en else "현재의 나") if i==0 else ("Past self" if en else "과거의 나")
		g.text_center_fit(Vector2(x,254),who,390,19,tint)
		g.draw_set_transform(Vector2(x,332),0,Vector2(2,2))
		Day.draw(g,Vector2.ZERO,n,t,i==1 and not linked)
		g.draw_set_transform(Vector2.ZERO)
		var line: String = LINES[n][(3-i) if linked else i][lang]
		g.text_center_fit(Vector2(x,440),line,412,18,Color("fff2ce"))
	if linked:
		if g.options84.skill_fx and t<0.6:
			for side in [-1,1]:
				var u := smoothstep(0,0.6,t)
				var pos := Vector2(640+side*241*(2*u-1),332+side*30*sin(PI*u))
				g.MoonUI.glint(g,pos,10,room.MINT if side==1 else room.ROSE)
		for j in 3:
			g.MoonUI.glint(g,Vector2(623+j*17,333),5,room.GOLD)
	var hint := "Swap places to see what I forgot." if en else "자리를 바꾸면 내가 잊은 순간이 보여."
	if linked: hint = "“Show me you can get past my counter. Then I’ll trust you with my spell.”" if en else "“이번엔 네가 내 반격을 뚫고 가 봐. 그럼 내 주문을 맡길게.”"
	g.text_center_fit(Vector2(640,518),hint,958,20,room.GOLD)
	g.cute_button(BACK,"Back" if en else "돌아가기")
	var action := ("Choose a spell" if en else "주문 선택으로") if linked else ("Swap memories" if en else "기억 교대")
	g.cute_button(JOIN,("" if g.touch.enabled else "R · ")+action,true)
