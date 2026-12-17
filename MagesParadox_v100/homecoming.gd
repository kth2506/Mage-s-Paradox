extends RefCounted

const Art := preload("res://thread_scene.gd")
const Day := preload("res://lab_memory.gd")
const MORNING := 1
const SNOW := 2
const TEA := 4
const ALL := MORNING | SNOW | TEA
const TITLES := [
	["귀환","Homecoming"], ["문 안쪽에서","Inside the door"], ["첫눈이 녹을 때","The thaw"],
	["두 손이 바쁠 때","Hands full"], ["세 번째 잔","The third cup"],
	["아침 당번","Morning shift"], ["손이 녹을 때까지","Until our hands are warm"],
	["그다음 날","The day after"]
]
const ENDINGS := {
	MORNING: [
		[2,"매일 아침 문밖에서 그 소리를 기다렸어.", "Every morning I waited outside for that knock."],
		[0,"내일은 선생님이 저 깨워 주세요. 두 번, 알죠?", "Wake me up tomorrow. Two knocks, remember?"],
		[2,"그래. 내일은 내가 먼저 일어날게.", "I’ll get up first tomorrow."]
	],
	SNOW: [
		[2,"아직도 첫눈이 오네. 그날부터 줄곧.", "It’s still snowing. It never stopped that day."],
		[0,"손 줘 보세요. 오늘은 제가 감아 드릴게요.", "Give me your hands. I’ll wrap them up this time."],
		[2,"…소매가 젖었어. 눈이 녹고 있어.", "…My sleeve’s wet. The snow is melting."]
	],
	MORNING | SNOW: [
		[0,"목도리로 두 손을 감았으니 이제 답 못 하시죠?", "Both hands in my scarf. How will you answer?"],
		[2,"쿵.", "Thump."],
		[0,"아, 맞다. 선생님한텐 발뒤꿈치가 두 개나 있죠.", "Oh, right. You’ve got two heels to spare."]
	],
	TEA: [
		[1,"네 잔은 여기. 연하게 우렸어.", "Here you are. I made yours weak."],
		[2,"내 잔까지 꺼냈어? 난 두고 가도 되는데.", "A cup for me too? You could leave me behind."],
		[0,"식잖아요. 얼른 앉아요, 선생님.", "Sit down, Teacher. It’s getting cold."]
	],
	MORNING | TEA: [
		[0,"똑똑. 차 끓일 당번, 일어나세요.", "Knock knock. Time for the tea maker to get up."],
		[1,"…대답이 두 번인데?", "…Did we both answer?"],
		[2,"너도 약속했구나. 그럼 설거지는 내가 할게.", "You promised too? I’ll take the dishes."]
	],
	SNOW | TEA: [
		[0,"뜨거워요. 잔에 목도리를 한 바퀴만 감아 봐요.", "It’s hot. Wrap the scarf around the cup once."],
		[2,"넌 어릴 때 찻잔을 꼭 두 손으로 잡았지.", "You always held your cup in both hands."],
		[0,"지금도 그래요. 선생님이랑 똑같이.", "I still do. Just like you."]
	],
	ALL: [
		[0,"선생님, 잔이 책상 끝에…!", "Teacher, the cup’s right on the edge…!"],
		[2,"잠깐만. 떨어지기 전으로 돌아가면…", "Wait. If I go back to before it fell…"],
		[1,"빗자루는 책상 밑에 있어.", "The broom’s under the desk."],
		[2,"…그래. 이번엔 내가 쓸게.", "…Right. I’ll sweep up this time."],
		[0,"똑똑. 선생님들, 아침이에요.", "Knock knock. Teachers, it’s morning."],
		[2,"처음 보는 날짜야. 오늘은 며칠이지?", "I’ve never seen this date. What day is it?"],
		[0,"글쎄요. 일단 차부터 마실까요?", "No idea. Tea first?"]
	]
}
const BROOM := ["........#y#",".......#y#.","......#y#..",".....#y#...","....#y#....","...#y#.....","..#rrr#....",".#yyyy#....","#yhyhy#....","#######...."]

static func variant(memories: Array) -> int:
	return (MORNING if 4 in memories else 0) | (SNOW if 7 in memories else 0) | (TEA if 10 in memories else 0)

static func draw(g,id: int,step: int,age: float,clock: float):
	var dawn := id==ALL and step>=4
	var fx: bool = g.options84.skill_fx
	var t := age if fx else 2.0
	var sky := Color("ffb879") if dawn else Color("343865")
	var wall := Color("4c2c40")
	# A window inside the old laboratory, framed by the library shelves.
	g.draw_rect(Rect2(356,16,568,310),Art.NIGHT)
	g.draw_rect(Rect2(365,24,550,293),wall)
	for i in 12:
		g.draw_rect(Rect2(383,38+20*i,514,20),sky.lerp(Color("fff1bb") if dawn else Color("a67986"),i/12.0))
	var sun := Vector2(750,132 if dawn else 110)
	for i in range(-7,8):
		var w := roundi(sqrt(55-i*i))*5
		g.draw_rect(Rect2(sun+Vector2(-w,i*5),Vector2(2*w,5)),Color("fff4ca"))
	for i in 43:
		var h := 22+(i*17+i*i)%58
		g.draw_rect(Rect2(383+12*i,278-h,12,h),Color("855369") if dawn else Color("282341"))
	if id & SNOW and not dawn and g.options84.particles>0:
		for i in 40:
			var y := posmod(i*41+int(clock*27),228)
			g.draw_rect(Rect2(390+posmod(91*i+37*i*i+int(8*sin(i+clock)),495),42+y,5,5),Color("fff5de"))
	for x in [379,495,773,889]:
		g.draw_rect(Rect2(x,36,12,246),wall)
		g.draw_rect(Rect2(x,36,3,246),Art.GOLD)
	g.draw_rect(Rect2(380,166,520,9),wall)
	g.draw_rect(Rect2(346,278,588,21),wall)
	g.draw_rect(Rect2(346,278,588,5),Art.GOLD)
	# The first mage stands left, the apprentice between the two teachers.
	Art.sprite(g,Art.MAGE,Vector2(456,336),9)
	Art.sprite(g,Art.CHILD,Vector2(640,339),8,true)
	Art.sprite(g,Art.MAGE,Vector2(824,336),9,true)
	for x in [521,731]: g.draw_rect(Rect2(x,379,28,87),wall)
	g.draw_rect(Rect2(493,371,294,32),Art.NIGHT)
	g.draw_rect(Rect2(497,374,286,22),wall)
	g.draw_rect(Rect2(497,374,286,6),Art.GOLD)
	var broken := id==ALL and not dawn
	if id & TEA:
		for i in 3:
			if broken and i==0: continue
			var cup := Vector2(537+103*i,355)
			Art.sprite(g,Day.CUP,cup,4,i==0)
			for j in 4:
				var h := posmod(int(clock*16)+7*j,29)
				g.draw_rect(Rect2(cup+Vector2(roundi(sin(h*0.35)*4),-19-h),Vector2(4,5)),Color("fff2cfbb"))
	if id & SNOW:
		var wrap := Vector2(534,361) if id==(SNOW|TEA) else Vector2(477,359)
		Art.sprite(g,Art.SCARF,wrap,5)
	if broken:
		var fall := smoothstep(0,0.62,t) if step==0 else 1.0
		var sweep := smoothstep(0,0.85,t) if step==3 else 0.0
		if fall<1:
			Art.sprite(g,Day.CUP,Vector2(497-33*fall,355+100*fall*fall),4)
		else:
			for i in 8:
				g.draw_rect(Rect2(417+13*i+roundi((7-i)*12*sweep),459+i%3*6,9,5),Art.MINT if i%2 else Color.WHITE)
		if step>=2: Art.sprite(g,BROOM,Vector2(433+roundi(94*sweep),420),8)
	if id & MORNING and not broken:
		for i in 2:
			if t>i*0.34: g.MoonUI.glint(g,Vector2(597+86*i,236),9,Art.GOLD)
		if step==1 or dawn: g.MoonUI.glint(g,Vector2(443,413),12,Art.MINT)
