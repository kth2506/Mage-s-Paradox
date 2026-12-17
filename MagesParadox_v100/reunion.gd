extends RefCounted

const Art := preload("res://thread_scene.gd")
const Stone := preload("res://moon_stone.gd")
const Region := preload("res://sanctuary_region.gd")
const SKIP := Rect2(1020,38,202,52)
const Day := preload("res://reunion_day.gd")
var memories := []
const KNOCK := 6
const Ending := preload("res://homecoming.gd")
const INSIDE := KNOCK + 2
const QUESTIONS := [
	["그날 밤이 기억나니?", "Do you remember that night?"],
	["왜 배를 안 탔니?", "Why did you stay behind?"]
]
const MEET := [
	[0,"선생님. 손을 좀 내밀어 보세요.", "Teacher. Give me your hand."],
	[1,"…따뜻해.", "…You’re warm."],
	[0,"선생님, 저한테 뭐 물어볼 거 있죠?", "What have you been trying to ask me?"]
]
const ANSWERS := [
	[
		[0,"찻잔 깨지는 소리요. 그다음엔 제가 죽었어요.", "A teacup broke. Then I died."],
		[1,"잔이 떨어지기 전으로 돌아가면 널 살릴 수 있을 줄 알았어.", "I thought I could save you if I went back before it fell."],
		[0,"저는 그 소리를 매번 끝까지 들었어요.", "I heard it shatter every single time."],
		[1,"…몇 번이나 그 소리를 듣게 한 거지, 내가.", "How many times did I put you through that?"],
		[0,"다음에 잔이 깨지면 같이 치워요. 빗자루 어디 있는지 아시죠?", "Next time, help me sweep up. You know where the broom is?"]
	],
	[
		[0,"표 뒤에 ‘먼저 가’라고 쓰셨잖아요.", "You wrote ‘Go ahead’ on the back of my ticket."],
		[1,"그래. 널 집에 보내려고.", "I did. I wanted you home safe."],
		[0,"근데 밧줄을 놓으니까 한 분이 손끝부터 사라졌어요.", "When I let go, one of you started fading, fingertips first."],
		[0,"그 손으로 제 목도리를 고쳐 매 주셨는데.", "Those hands had just tucked my scarf in."],
		[1,"…그래서 내 몫까지 네가 붙들고 있었구나.", "So you stayed and held on for both of us."]
	]
]
const TOGETHER := [
	[1,"밧줄 이쪽 끝은 내가 잡을게. 손 좀 펴 봐.", "Let me take this end. Open your hand."],
	[0,"…손가락이 잘 안 펴져요.", "…My fingers won’t uncurl."],
	[1,"천천히. 한 명씩 같이 끌어올리자.", "Take your time. We’ll pull them up together, one by one."]
]
const HOME := [
	[0,"마지막 배가 왔어요. …한 분이 아직 집에 못 가셨대요.", "The last ship is in. One of you still hasn’t made it home."],
	[1,"저 문 앞에 서 있는 나구나. 처음 시간을 되감던 날의 나.", "That’s me at the door. The first time I turned back time."],
	[2,"문을 열면 또 잔이 깨져. 그러면 그 애가…", "If I open it, the cup breaks again. And then…"],
	[0,"선생님. 그 잔은 벌써 깨졌어요.", "Teacher. That cup broke a long time ago."],
	[0,"저 혼자 다 치웠어요. 찬장 밑에 들어간 조각까지.", "I swept up all by myself. Even the bits under the cupboard."],
	[2,"…문밖에서 네가 두드렸을 때, 한 번만 대답할걸.", "…When you knocked, I wish I’d answered. Just once."],
	[0,"그럼 지금 해요. 제가 먼저 할게요.", "Then answer me now. I’ll go first."],
	[2,"…다녀왔다.", "…I’m home."],
	[0,"어서 와요. 오늘은 선생님이 차 끓일 차례예요.", "Welcome home. It’s your turn to make tea."],
	[1,"잔은 세 개면 되겠지?", "Three cups, then?"]
]
const CUP := preload("res://lab_memory.gd").CUP
const Letter := preload("res://tomorrow_letter.gd")
enum { OFF, APPROACH, TALK, LEAVE, SECRET }
var pending_letter := false
var phase := OFF
var line := 0
var question := 0
var age := 0.0
var hero := Vector2(298,430)
var child := Vector2(952,430)
var gait := preload("res://mage_stride.gd").new()
var auto_walk := false

var replay_floor := 0
var finished := false

func homecoming(g) -> bool:
	return (replay_floor if replay_floor else g.tower_floor()) == 360

func depart(g):
	if replay_floor:
		finished = true
	else:
		g.passage.begin(g,true)

func begin(g):
	memories = Day.collect(g)
	phase = APPROACH
	gait.reset()
	g.sfx("tap",0.93)

func script_for(g) -> Array:
	if homecoming(g):
		var id := Ending.variant(memories)
		return HOME if id==0 else HOME.slice(0,INSIDE)+Ending.ENDINGS[id]
	var lines := MEET.slice(0,2)
	for n in memories: lines.append_array(Day.MOMENTS[n])
	if memories.size()==Day.MOMENTS.size(): lines.append_array(Day.WHOLE)
	return lines + [MEET.back()] + ANSWERS[question] + TOGETHER

func moment(g) -> Array:
	if phase!=TALK or homecoming(g) or memories.is_empty(): return []
	var entry: Array = script_for(g)[line]
	return entry if entry.size()>3 else []

func asking(g) -> bool:
	return phase == TALK and not homecoming(g) and script_for(g)[line] == MEET.back()

func button(i: int) -> Rect2:
	return Rect2(246+404*i,601,384,54)

func choose(g,i: int):
	if age < 0.18: return
	question = i
	next(g)

func start_letter(g):
	phase = SECRET
	pending_letter = false
	line = 0
	age = 0
	g.sfx("rise")

func next(g,skip := false):
	if g.passage.active(): return
	if skip:
		depart(g)
		return
	if phase==SECRET:
		if age<0.18: return
		age = 0
		line += 1
		if line==Letter.LINES.size():
			if replay_floor:
				finished = true
				return
			phase = LEAVE
			g.sfx("rise")
		else: g.sfx("chain" if line in [3,6] else "tap")
		if not replay_floor: g.climb_save.capture(g)
		return
	if phase != TALK:
		auto_walk = true
		return
	if age < 0.18: return
	if moment(g)==Day.MOMENTS[4][0] and age<0.6: return
	if homecoming(g) and line == KNOCK and age < 0.65: return
	line += 1
	age = 0
	if pending_letter and line==script_for(g).size():
		start_letter(g)
		if not replay_floor: g.climb_save.capture(g)
		return
	if line == script_for(g).size():
		phase = LEAVE
		g.sfx("rise")
	elif homecoming(g) and Ending.variant(memories)==Ending.ALL and line==INSIDE+4: g.sfx("rise")
	elif homecoming(g) and 4 in memories and line==KNOCK+1: g.sfx("hit",0.82)
	elif moment(g)==Day.MOMENTS[4][1]: g.sfx("hit",0.82)
	elif moment(g)==Day.WHOLE[1]: g.sfx("rise")
	else: g.sfx("tap",1.08 if script_for(g)[line][0]==0 else 0.9)
	# Reaching the final line counts, even if the player skips the walk out.
	if homecoming(g) and line>=script_for(g).size()-1:
		var id := Ending.variant(memories)
		if id not in g.meta.viewed_homecomings:
			g.meta.viewed_homecomings.append(id)
			g.skins.unlock(g,id)
			pending_letter = g.meta.viewed_homecomings.size()==8 and phase==TALK
			if replay_floor: g.save_meta()
	if replay_floor == 0: g.climb_save.capture(g)

func input(g,event,p := Vector2.INF):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE: next(g,true)
		elif asking(g) and event.keycode in [KEY_LEFT,KEY_RIGHT]:
			question = int(event.keycode == KEY_RIGHT)
		elif asking(g) and event.keycode in [KEY_1,KEY_2]:
			choose(g,int(event.keycode == KEY_2))
		elif event.keycode in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_KP_ENTER]: next(g)
	elif event is InputEventScreenTouch and event.pressed: tap(g,p)
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		tap(g,g.make_input_local(event).position)

func tap(g,p: Vector2):
	if SKIP.has_point(p): next(g,true)
	elif asking(g):
		for i in 2:
			if button(i).has_point(p): choose(g,i)
	else: next(g)

func tick(g,dt: float):
	var old := age
	age += dt
	if phase==SECRET: return
	if phase == TALK:
		if old<0.38 and age>=0.38 and moment(g)==Day.MOMENTS[4][0]: g.sfx("tap",1.08)
		if homecoming(g) and line==KNOCK and old<0.42 and age>=0.42: g.sfx("tap",1.08)
		return
	var move: Vector2 = g.move_input()
	var previous := hero
	if phase == APPROACH:
		if old<0.29 and age>=0.29: g.sfx("tap",1.08)
		if auto_walk or move.x>0 or move.y<0: hero.x = move_toward(hero.x,608,dt*272)
		elif move.x<0: hero.x = maxf(260,hero.x-272*dt)
		if hero.x>378: child.x = move_toward(child.x,672,dt*345)
		if hero.x==608 and child.x==672:
			phase = TALK
			auto_walk = false
			age = 0
			g.sfx("reward")
			if replay_floor == 0: g.climb_save.capture(g)
	elif phase == LEAVE and (auto_walk or move.y<0):
		hero.y = move_toward(hero.y,183,dt*220)
		child.y = hero.y
		if hero.y<=183: depart(g)
	gait.advance(hero-previous)
	if phase==TALK: gait.reset()

func draw(g):
	var home: bool = homecoming(g)
	var en: bool = g.options84.english
	var clock: float = g.anim_time if g.options84.skill_fx else 0
	if phase==SECRET:
		Letter.draw(g,line,age,en)
		g.cute_button(SKIP,"Skip · Esc" if en else "건너뛰기 · Esc")
		return
	Region.backdrop(g,4 if home else 1,clock)
	var ending := Ending.variant(memories) if home else 0
	var inside := ending!=0 and phase==TALK and line>=INSIDE
	if inside:
		Ending.draw(g,ending,line-INSIDE,age,clock)
	else:
		draw_landing(g,home,clock)
	draw_dialogue(g,home,en,moment(g),ending,inside)

func draw_landing(g,home: bool,clock: float):
	var opened := phase==LEAVE or (home and phase==TALK and line>KNOCK)
	var center := Vector2(640,226)
	# The old lab door opens with the familiar two knocks and a reply.
	if home:
		g.draw_rect(Rect2(537,12,206,220),Art.NIGHT)
		g.draw_rect(Rect2(548,22,184,210),Art.GOLD if opened else Color("63394a"))
		for side in [-1,1]:
			var x: int = 640+side*(83 if opened else 45)
			var w := 9 if opened else 42
			g.draw_rect(Rect2(x-w,28,2*w,200),Color("38223a"))
			g.draw_rect(Rect2(x-w+4,32,2*w-8,190),Color("854948"))
			g.draw_rect(Rect2(x-side*(w-8)-4,133,8,12),Art.GOLD)
		if phase==TALK and line==KNOCK:
			for i in 2:
				if age>=i*0.42: g.MoonUI.glint(g,Vector2(614+i*52,113),10,Art.GOLD)
		if phase==TALK and line==HOME.size()-1:
			for i in 3:
				if age>=i*0.16: Art.sprite(g,CUP,Vector2(588+i*52,132),4)
	else:
		for j in 46:
			var u := j/45.0
			g.draw_rect(Rect2(640+u*310,112+u*272+sin(u*PI)*55,8,6),Art.GOLD)
		Art.sprite(g,Art.KNOT,Vector2(640,114),5)
	if phase==LEAVE:
		for j in 11:
			var y := 212+j*21
			var w := 75+j*6
			g.draw_rect(Rect2(640-w,y,2*w,21),Art.NIGHT)
			g.draw_rect(Rect2(640-w,y,2*w,13),Color("694255"))
			g.draw_rect(Rect2(640-w,y,2*w,3),Art.GOLD)
	if home:
		var past := center-Vector2(0,31)
		if opened:
			var u := minf(age*1.5,1) if line==KNOCK+1 else 1.0
			past = past.lerp(Vector2(508,389),u)
			if phase==LEAVE:
				var climb := inverse_lerp(430,183,hero.y)
				past = past.lerp(Vector2(640,80),minf(1,climb*1.6))
		Art.mage(g,past,5,false,true)
	var stride := 0
	if phase!=TALK and child.x<952 and (child.x>672 or child.y<430):
		stride = roundi(absf(sin(clock*12))*5)
	var scale := lerpf(0.18,0.31,inverse_lerp(183,430,hero.y))
	var size := roundi(scale*10)
	for feet in [hero,child]:
		g.draw_rect(Rect2(feet-Vector2(36,6),Vector2(72,12)),Color("100e2499"))
	g.skins.walk(g,gait,hero,scale,true)
	Art.sprite(g,Art.CHILD,child-Vector2(0,15*size+stride),size,true)
	var beat := moment(g)
	if not beat.is_empty():
		Day.draw(g,beat[3],beat[4],age)
	elif phase==TALK:
		Art.sprite(g,Art.SCARF,Vector2(640,393),4)
		g.MoonUI.glint(g,Vector2(640,355),8+roundi(sin(clock*4)*3),Art.GOLD)
	elif phase==APPROACH:
		for j in 4:
			g.MoonUI.glint(g,hero.lerp(child,(j+1)*0.2)-Vector2(0,12),4+j,Art.MINT)
func draw_dialogue(g,home: bool,en: bool,beat: Array,ending: int,inside: bool):
	g.cute_button(SKIP,"Skip · Esc" if en else "건너뛰기 · Esc")
	Stone.panel(g,Rect2(218,508,844,163),Art.NIGHT,Art.GOLD)
	var speaker := ("Homecoming" if en else "귀환") if home else ("Reunion" if en else "재회")
	var words := "Walk to your apprentice" if en else "조수에게 다가가세요"
	var tip := "→ / ↑  ·  Tap" if en else "→ / ↑  ·  화면 누르기"
	if phase==TALK:
		var entry: Array = script_for(g)[line]
		speaker = ["Apprentice","Mage","My first self"][entry[0]] if en else ["조수","마법사","처음 시간을 되감은 나"][entry[0]]
		words = entry[1+int(en)]
		if inside:
			speaker += "   ·   "+Ending.TITLES[ending][int(en)]
		if asking(g):
			g.text_center_fit(Vector2(640,538),speaker,760,20,Art.GOLD)
			g.text_center_fit(Vector2(640,577),words,784,24,Color("fff4da"))
			for i in 2:
				var tint := Art.GOLD if i==question else Art.MINT
				Stone.panel(g,button(i),Color("36263a") if i==question else Art.NIGHT,tint)
				g.text_center_fit(button(i).get_center()+Vector2(0,7),str(i+1)+"   "+QUESTIONS[i][int(en)],356,20,tint)
			return
		tip = "Next · Space / Tap" if en else "다음 · Space / 화면 누르기"
		if beat==Day.MOMENTS[4][0]:
			tip = ("Listen…" if en else "똑, 똑…") if age<0.6 else ("Stamp your heel · Space / Tap" if en else "발뒤꿈치로 답하기 · Space / 화면 누르기")
		if home and line==KNOCK:
			tip = ("Listen…" if en else "똑, 똑…") if age<0.65 else ("Knock once · Space / Tap" if en else "한 번 두드리기 · Space / 화면 누르기")
			if 4 in memories and age>=0.65: tip = "Answer with your heel · Space / Tap" if en else "발뒤꿈치로 답하기 · Space / 화면 누르기"
		if home and line==script_for(g).size()-1:
			var skin: int = g.skins.FIRST_REWARD+ending
			var reward: String = (g.skins.EN if en else g.skins.KO)[skin]
			tip = ("Skin · " if en else "보상 스킨 · ")+reward+("   /   Space" if not g.touch.enabled else "")
			if pending_letter: tip += " · Hidden ending" if en else " · 히든 엔딩으로"
		if inside and ending==Ending.ALL and line==INSIDE+2:
			tip = "Pass the broom · Space / Tap" if en else "빗자루 건네기 · Space / 화면 누르기"
	elif phase==LEAVE:
		if ending: speaker = Ending.TITLES[ending][int(en)]
		words = "Walk on together" if en else "나란히 계단을 올라가세요"
		tip = "↑ / W  ·  Tap" if en else "↑ / W  ·  화면 누르기"
	g.text_center_fit(Vector2(640,549),speaker,760,22,Art.GOLD)
	g.text_center_fit(Vector2(640,602),words,784,26,Color("fff4da"))
	g.text_center_fit(Vector2(640,644),tip,760,17,Art.MINT)
