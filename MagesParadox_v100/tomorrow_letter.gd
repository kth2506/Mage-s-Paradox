extends RefCounted

const Art := preload("res://thread_scene.gd")
const Stone := preload("res://moon_stone.gd")
const LETTER := ["#############","#ywwwwwwwwwy#","#wywwwwwwwyw#","#wwywwwwwyww#","#wwwyyryywww#","#wwwwrrrwwww#","#wwwywrwywww#","#wwywwwwwyww#","#############"]
const LINES := [
	[0,"선생님, 서랍에 편지가 여덟 통이나 있어요.", "Teacher, there are eight letters in the drawer."],
	[1,"전부 내 글씨야. 끝에 한 줄씩 비워 뒀네.", "All in my hand. The last line of each one is blank."],
	[2,"그 문을 못 열었을 때 썼어. 어떻게 끝낼지 몰라서.", "I wrote them outside the door. I had no idea how to end them."],
	[0,"그럼 이제 써요. 첫 상자를 열 선생님한테.", "Write it now. For the one who’ll open the first chest."],
	[1,"‘탑 꼭대기에서 그 애의 목소리를 들었어.’", "‘I heard their voice atop the tower.’"],
	[2,"‘내가 네 분신이 될게. 같이 데려오자.’", "‘I’ll be your double. Let’s bring them home.’"],
	[0,"날짜가 내일인데요. 틀린 거 아니에요?", "You dated it tomorrow. Is that right?"],
	[1,"맞아. 그날의 나는 내일이 오는지조차 몰랐거든.", "Yes. Back then I didn’t know tomorrow would come."]
]

static func draw(g,line: int,age: float,en: bool):
	var t: float = g.anim_time if g.options84.skill_fx else 0.0
	var u := smoothstep(0,1.1,age) if g.options84.skill_fx else 1.0
	Art.SKY.backdrop(g,1,t)
	g.draw_rect(Rect2(0,0,1280,720),Color("160e3177"))
	for i in 8:
		var a := TAU*i/8.0+t*0.13
		var p := Vector2(640+cos(a)*344,221+sin(a)*134)
		if line>=3: p = p.lerp(Vector2(640,206),u if line==3 else 1.0)
		if line<4: Art.sprite(g,LETTER,p.round(),4)
		g.MoonUI.glint(g,Vector2(640+cos(a)*379,221+sin(a)*164),7,g.skins.COLORS[g.skins.FIRST_REWARD+i])
	if line>=4:
		var at := Vector2(640,206)
		if line>=6: at.y+=roundi(98*u) if line==6 else 98
		if line>=6: g.title_menu.first_spell.cache(g,Vector2(640,364),1.0)
		Art.sprite(g,LETTER,at,7)
		if line<6: Art.sprite(g,Art.QUILL,at+Vector2(44+roundi(18*sin(t*3)),-42),6)
	Art.mage(g,Vector2(402,387),9,false,true)
	Art.mage(g,Vector2(878,387),9,true)
	Art.sprite(g,Art.CHILD,Vector2(640,432),4,true)
	g.MoonUI.heading(g,55,"Tomorrow’s Letter" if en else "내일의 편지",30)
	Stone.panel(g,Rect2(218,508,844,163),Art.NIGHT,Art.GOLD)
	var entry: Array = LINES[line]
	var names := ["Apprentice","Mage","My first self"] if en else ["조수","마법사","처음 시간을 되감은 나"]
	g.text_center_fit(Vector2(640,549),names[entry[0]],760,22,Art.GOLD)
	g.text_center_fit(Vector2(640,602),entry[1+int(en)],784,24,Color("fff4da"))
	var tip := "Next · Space / Tap" if en else "다음 · Space / 화면 누르기"
	if line==5: tip = "Send to the first chest · Space / Tap" if en else "첫 상자에 편지 보내기 · Space / 화면 누르기"
	g.text_center_fit(Vector2(640,644),tip,760,17,Art.MINT)
