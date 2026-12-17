extends RefCounted

const Art := preload("res://thread_scene.gd")
const Stone := preload("res://moon_stone.gd")
const Region := preload("res://sanctuary_region.gd")
const SKIP := Rect2(1020,38,202,52)
const MEET := [
	[0,"선생님. 손을 좀 내밀어 보세요.", "Teacher. Give me your hand."],
	[1,"…따뜻해.", "…You’re warm."],
	[0,"이젠 들리죠? 조개 없이도.", "Can you hear me now? Without the shell?"],
	[1,"미안하다. 널 혼자 두고 자꾸 처음으로 돌아갔어.", "I’m sorry. I kept going back to the start and leaving you here."],
	[0,"그럼 이번엔 여기서부터 같이 가요.", "Then let’s start from here. Together."],
	[0,"아직 밧줄 저편에 선생님들이 기다리고 있어요.", "The others are still waiting at the far end of the rope."]
]
const HOME := [
	[0,"마지막 배가 도착했어요. 다들 집으로 갔어요.", "The last ship came in. Everyone’s home."],
	[1,"다들? 문 앞에 한 명 더 있는데.", "Everyone? There’s still someone at the door."],
	[0,"…처음에 시간을 되감은 선생님이네요.", "…It’s you. The first one to turn back time."],
	[1,"그날 이후로 한 번도 이 문을 열지 못했어.", "I haven’t been able to open this door since that night."],
	[0,"제가 두 번 두드리면, 선생님이 한 번. 기억하죠?", "I knock twice, you knock once. Remember?"],
	[1,"그래. 다녀왔다.", "Yes. I’m home."],
	[0,"어서 와요, 선생님. 차가 아직 따뜻해요.", "Welcome home, Teacher. The tea’s still warm."]
]
enum { OFF, APPROACH, TALK, LEAVE }
var phase := OFF
var line := 0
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
	phase = APPROACH
	gait.reset()
	g.sfx("tap",0.93)

func script_for(g) -> Array:
	return HOME if homecoming(g) else MEET

func next(g,skip := false):
	if g.passage.active(): return
	if skip:
		depart(g)
		return
	if phase != TALK:
		auto_walk = true
		return
	if age < 0.18: return
	line += 1
	age = 0
	if line == script_for(g).size():
		phase = LEAVE
		g.sfx("rise")
	else: g.sfx("tap",1.08 if script_for(g)[line][0]==0 else 0.9)
	if replay_floor == 0: g.climb_save.capture(g)

func input(g,event,p := Vector2.INF):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE: next(g,true)
		elif event.keycode in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_KP_ENTER]: next(g)
	elif event is InputEventScreenTouch and event.pressed: next(g,SKIP.has_point(p))
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		next(g,SKIP.has_point(g.make_input_local(event).position))

func tick(g,dt: float):
	var old := age
	age += dt
	if phase == TALK:
		if homecoming(g) and line==4 and old<0.42 and age>=0.42: g.sfx("tap",1.08)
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
	Region.backdrop(g,4 if home else 1,clock)
	var opened := phase==LEAVE or (home and phase==TALK and line>=5)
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
		if not opened: Art.sprite(g,Art.MAGE,center-Vector2(0,31),5)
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
	var stride := 0
	if phase!=TALK and child.x<952 and (child.x>672 or child.y<430):
		stride = roundi(absf(sin(clock*12))*5)
	var scale := lerpf(0.18,0.31,inverse_lerp(183,430,hero.y))
	var size := roundi(scale*20)
	for feet in [hero,child]:
		g.draw_rect(Rect2(feet-Vector2(36,6),Vector2(72,12)),Color("100e2499"))
	g.skins.walk(g,gait,hero,scale,true)
	Art.sprite(g,Art.CHILD,child-Vector2(0,8*size+stride),size,true)
	if phase==TALK:
		Art.sprite(g,Art.SCARF,Vector2(640,393),4)
		g.MoonUI.glint(g,Vector2(640,355),8+roundi(sin(clock*4)*3),Art.GOLD)
	elif phase==APPROACH:
		for j in 4:
			g.MoonUI.glint(g,hero.lerp(child,(j+1)*0.2)-Vector2(0,12),4+j,Art.MINT)
	g.cute_button(SKIP,"Skip · Esc" if en else "건너뛰기 · Esc")
	Stone.panel(g,Rect2(218,508,844,163),Art.NIGHT,Art.GOLD)
	var speaker := ("Homecoming" if en else "귀환") if home else ("Reunion" if en else "재회")
	var words := "Walk to your apprentice" if en else "조수에게 다가가세요"
	var tip := "→ / ↑  ·  Tap" if en else "→ / ↑  ·  화면 누르기"
	if phase==TALK:
		var entry: Array = script_for(g)[line]
		speaker = ["Apprentice","Mage"][entry[0]] if en else ["조수","마법사"][entry[0]]
		words = entry[1+int(en)]
		tip = "Next · Space / Tap" if en else "다음 · Space / 화면 누르기"
	elif phase==LEAVE:
		words = "Walk on together" if en else "나란히 계단을 올라가세요"
		tip = "↑ / W  ·  Tap" if en else "↑ / W  ·  화면 누르기"
	g.text_center_fit(Vector2(640,549),speaker,760,22,Art.GOLD)
	g.text_center_fit(Vector2(640,602),words,784,26,Color("fff4da"))
	g.text_center_fit(Vector2(640,644),tip,760,17,Art.MINT)
