extends RefCounted

const Scene := preload("res://thread_scene.gd")
const Page := preload("res://vault_ui.gd")
const OPEN := Rect2(466,630,348,50)
const REGIONS := [
	["달빛 군도", "Moonlit Isles", "85eaff"],
	["천문 시계탑", "Astral Clocktower", "ffcf84"],
	["꿈왕의 영역", "Dream Realm", "dfacff"],
	["구름 항구", "Cloud Harbor", "99ffdf"],
	["먹빛 서고", "Ink Library", "aebeff"],
	["탑의 순환", "Tower Loop", "ffe39b"]
]
# Each pair is legible from the first frame, even if the player holds Up.
const LETTERS := [
	["조개껍데기 안에서 똑, 똑.", "실험실 문을 두드리던 그 애의 버릇이다.",
	"Two knocks inside a shell.", "Just like my apprentice at the lab door."],
	["“선생님, 시계가 거꾸로 돌아도", "제가 죽던 그 순간은 잊히지 않아요.”",
	"“Even when the clock runs backwards,", "I remember the moment I died.”"],
	["“꿈속에 선생님이 몇 명이나 계세요.", "다들 저를 찾다가 길을 잃었대요.”",
	"“There are so many of you in my dream.", "They all got lost looking for me.”"],
	["“밧줄을 놓으면 다들 사라져요.", "그래서 전 배에 타지 않았어요.”",
	"“They fade when I let go of the rope.", "So I stayed on the pier.”"],
	["“내일의 선생님께 편지를 부탁했어요.", "첫 상자에 넣으면 꼭 읽으실 테니까.”",
	"“I asked tomorrow’s you to write.", "I knew you’d check the first chest.”"],
	["“제가 이쪽 끝을 잡고 있을게요.", "선생님, 들리면 한 번만 두드려 줘요.”",
	"“I’ll hold this end of the rope.", "Knock once if you can hear me.”"],
	["“들렸어요! 조개를 귀에 대니까", "선생님 심장 뛰는 소리까지 들려요.”",
	"“I heard you! Through the shell", "I can even hear your heartbeat.”"],
	["“시곗바늘에 밧줄을 묶었어요.", "이제 두 손으로 한 분씩 끌어올려요.”",
	"“I tied the rope to the clock hand.", "Now I can pull them up one by one.”"],
	["“어젯밤엔 한 분이 실험실 꿈을 꿨어요.", "문을 열자 제 의자가 그대로 있었어요.”",
	"“One of you dreamed of our lab.", "My chair was still by the door.”"],
	["“첫 배가 떠났어요. 갑판에서 다들", "똑같은 손으로 인사를 하시더라고요.”",
	"“The first ship sailed. From the deck", "you all waved with the same hand.”"],
	["“이젠 제가 직접 쓸 수 있어요.", "잉크 얼룩은 좀 봐주세요, 선생님.”",
	"“I can write to you myself now.", "Please forgive the ink stains.”"],
	["360° · 한 바퀴 돌아 실험실 문 앞이다.", "“찻잔은 세 개 꺼내 둘게요.”",
	"360° · Back at the lab door.", "“I’ll set out three cups.”"]
]
const Reunion := preload("res://reunion.gd")
const REPLAY := Rect2(674,565,336,54)
var replay: Reunion
var gallery := preload("res://ending_gallery.gd").new()
const LOG := Rect2(64,24,280,48)
var signals := false
var region := 0
var visible := false
var index := 0

func chapter(g) -> int:
	var n: int = g.tower_floor()
	if not g.exit_open or g.clone_growth.pending > 0 or n <= 0 or n % g.TOWER_SPAN != 0: return -1
	var i := int(n / g.TOWER_SPAN) - 1
	return i if i < LETTERS.size() else REGIONS.size() + i % REGIONS.size()

func remember(g):
	var i := chapter(g)
	if i >= 0: g.meta.apprentice_pages = maxi(count_pages(g), i + 1)

func count_pages(g) -> int:
	return clampi(int(g.meta.apprentice_pages), 0, LETTERS.size())

func tint(i: int) -> Color:
	return Color(REGIONS[i % 6][2])

func title(i: int, en: bool) -> String:
	return (("F%d" if en else "%d층") % ((i + 1) * 30)) + "  ·  " + REGIONS[i % 6][int(en)]

func emblem(g, p: Vector2, i: int, t: float):
	var c := tint(i)
	var gold := Page.GOLD
	if not g.options84.skill_fx: t = 0
	for radius in [50, 56]:
		g.draw_circle(p, radius, Color(c, 0.32), false, 1.5, true)
	for j in 8:
		Page.glint(g, p + Vector2.RIGHT.rotated(j * PI / 4 + t * 0.22) * 53, 3 if j % 2 else 5, gold)
	p.y += sin(t * 2) * 3
	match i % 6:
		0:
			for j in range(-4,5):
				var foot := p + Vector2(0,22)
				var tip := foot + Vector2.UP.rotated(j * 0.22) * 47
				g.draw_line(foot, tip, c.lerp(gold, absf(j) / 5), 6, true)
				g.draw_circle(tip, 5, c)
			g.draw_circle(p + Vector2(0,13), 8, gold)
		1:
			for j in 12:
				var hand := Vector2.UP.rotated(j * PI / 6)
				g.draw_line(p + hand * 30, p + hand * 36, c, 3)
			for speed in [0.2, 1.8]:
				g.draw_line(p, p + Vector2.UP.rotated(speed * (1 - t)) * (20 + speed * 5), gold, 4, true)
			g.draw_circle(p, 5, Color.WHITE)
		2:
			g.draw_circle(p, 30, c)
			g.draw_circle(p + Vector2(11,-8), 27, Page.INK)
			for j in 3: Page.glint(g, p + Vector2(5 + j * 11, sin(t+j*3) * 12), 6, gold)
		3:
			g.draw_line(p + Vector2(0,-32), p + Vector2(0,15), gold, 3)
			for side in [-1,1]:
				g.draw_colored_polygon(PackedVector2Array([p + Vector2(side*4,-28), p + Vector2(side*4,9), p + Vector2(side*27,9)]), c)
			g.draw_colored_polygon(PackedVector2Array([p + Vector2(-35,14), p + Vector2(35,14), p + Vector2(19,26), p + Vector2(-19,26)]), gold)
		4:
			g.draw_rect(Rect2(p - Vector2(32,21), Vector2(64,42)), c)
			for side in [-1,1]: g.draw_line(p + Vector2(32*side,-21),p + Vector2(0,5),Page.INK,3)
			g.draw_circle(p + Vector2(0,5),8,Color("b24765"))
			Page.glint(g,p + Vector2(0,5),6,gold)
		5:
			for j in 12:
				var angle := j*TAU/12
				var ray := Vector2.UP.rotated(angle)
				var light := gold if j<6 else Scene.MINT
				g.draw_line(p+ray*32,p+ray*41,light,3)
			var progress := smoothstep(0,1.2,t) if g.options84.skill_fx and not visible else 1.0
			for j in 60:
				var ray := Vector2.UP.rotated(j*TAU/60)
				if j<=30 or j<=30+30*progress:
					g.draw_rect(Rect2((p+ray*44).round()-Vector2.ONE*2,Vector2.ONE*4),gold if j<30 else Scene.MINT)
			var hand := Vector2.UP.rotated(PI+PI*progress)
			g.draw_line(p,p+hand*39,Scene.MINT,3)
			Page.glint(g,p+hand*44,6,Color.WHITE)
			Page.glint(g,p,8,gold)

func draw_letter(g, p: Vector2, i: int, t: float, wide: bool, answered := false):
	var en: bool = g.options84.english
	var w := 680 if wide else 438
	g.cute_panel(Rect2(p - Vector2(w/2,157), Vector2(w,314)), Page.INK, tint(i), 20, 2)
	if i in [2,3,4,5]:
		Scene.draw(g,p+Vector2(0,-83),i,t,answered or wide)
	else: emblem(g,p + Vector2(0,-78),i,t)
	var heading := title(i,en)+"   ·   %d°"%((i+1)*30)
	if i==5: heading = "180° · Across the circle" if en else "180° · 원의 반대편"
	if i==11: heading = "360° · Full circle" if en else "360° · 다시 시작점"
	if not wide and g.tower_floor() > LETTERS.size() * g.TOWER_SPAN:
		heading = ("Echo · " if en else "메아리 · ") + REGIONS[i % 6][int(en)]
	g.text_center_fit(p + Vector2(0,17),heading,w-30,23,tint(i))
	for j in 2:
		var words: String = LETTERS[i][j+2*int(en)]
		if answered and i==5:
			words = ["똑. 손끝에서 밧줄이 떨렸다.", "“선생님… 들려요!”","One knock. The rope trembles.", "“Teacher… I hear you!”"][j+2*int(en)]
		g.text_center_fit(p + Vector2(0,59+j*34), words, w-30, 25 if wide else 21, Page.CREAM)
	var tip := "Journal · Apprentice" if en else "등반 일지 · 조수의 흔적"
	if wide: tip = "Select a page" if en else "기록을 선택하세요"
	if i==0: tip = "One degree per floor · Half Moon at 180°" if en else "한 층에 1도 · 180°에서 반월의 궤도 해금"
	if i==5: tip = "One floor, one degree. Halfway home." if en else "한 층에 1도. 반 바퀴 너머에서 네 목소리가 들린다."
	elif not g.touch.enabled: tip += "   N"
	g.text_center_fit(p + Vector2(0,134),tip,w-30,16,Page.LILAC)

func stairs(g,v):
	var i := chapter(g)
	if i < 0: return
	var p := Vector2(266 if v.selected != 0 else 1014, 306)
	draw_letter(g,p,i,v.time,false,v.pos.y<=lerpf(v.BASE,v.TOP,0.86))
	if not g.options84.skill_fx: return
	var origin := p + Vector2(0,-78)
	var progress := inverse_lerp(v.BASE,v.TOP,v.pos.y)
	for j in 3:
		var u := clampf(progress * 2 - [0.0,0.36,1.0][j],0,1)
		if u <= 0 or u >= 1: continue
		if j == 2: u = 1-u
		for k in 9:
			var a := clampf(u + (1 if j == 2 else -1) * k * 0.012,0,1)
			var point := origin.lerp(v.pos - Vector2(0,44),a) + Vector2.UP * sin(a*PI)*94
			Page.glint(g,point,10-k,Page.GOLD if j == 2 else tint(i))

func row(i: int) -> Rect2:
	return Rect2(74,100+i*47,360,43)

func can_replay(g) -> bool:
	return visible and not signals and index in [7,11] and index < count_pages(g)

func handle(g,event) -> bool:
	if replay != null:
		replay.input(g,event)
		if replay.finished: replay = null
		return true
	var key := KEY_NONE
	var p := Vector2(-1,-1)
	if event is InputEventKey and event.pressed and not event.echo: key = event.keycode
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		p = g.make_input_local(event).position
	if gallery.visible:
		gallery.handle(g,key,p)
		return true
	if not visible and (key==KEY_G or gallery.OPEN.has_point(p)):
		gallery.visible = true
		return true
	if can_replay(g) and (key in [KEY_ENTER,KEY_KP_ENTER] or REPLAY.has_point(p)):
		replay = Reunion.new()
		replay.replay_floor = (index+1)*g.TOWER_SPAN
		replay.begin(g)
		return true
	var last := count_pages(g)-1
	if not visible:
		if key != KEY_N and not OPEN.has_point(p): return false
		visible = true
		signals = false
		index = maxi(0,last)
		return true
	if key in [KEY_N,KEY_ESCAPE] or g.JOURNAL_BACK.has_point(p): visible = false
	elif key == KEY_TAB or LOG.has_point(p):
		signals = not signals
		if signals:
			region = 0
			for n in g.signal_mail.LINES:
				if g.meta.heard_signals.has(str(n)): region = int(n/30)
	elif signals:
		if key in [KEY_UP,KEY_LEFT]: region = maxi(0,region-1)
		if key in [KEY_DOWN,KEY_RIGHT]: region = mini(11,region+1)
		for i in 12:
			if row(i).has_point(p): region = i
	elif key in [KEY_UP,KEY_LEFT]: index = maxi(0,index-1)
	elif key in [KEY_DOWN,KEY_RIGHT]: index = maxi(0,mini(last,index+1))
	if signals: return true
	for i in count_pages(g):
		if row(i).has_point(p): index = i
	return true

func draw(g):
	if replay != null:
		replay.draw(g)
		return
	var en: bool = g.options84.english
	var heading := ("Apprentice" if en else "조수의 흔적") + "   %d / %d" % [count_pages(g), LETTERS.size()]
	if not visible:
		gallery.draw(g)
		if gallery.visible: return
		g.cute_button(OPEN, heading + ("" if g.touch.enabled else "   N"))
		return
	var toggle := ("Sanctuaries" if en else "성소 기록") if signals else ("Signals" if en else "받은 신호")
	g.cute_button(LOG,toggle+("" if g.touch.enabled else "  Tab"))
	g.MoonUI.heading(g,66,("Signals" if en else "받은 신호") if signals else heading)
	g.cute_button(g.JOURNAL_BACK,"Back · ESC" if en else "돌아가기 · ESC")
	if signals:
		draw_signals(g,en)
		return
	for i in LETTERS.size():
		var found := i < count_pages(g)
		var label := title(i,en) if found else ("F%d   ·   ?" if en else "%d층   ·   ?") % ((i+1)*30)
		g.cute_panel(row(i),Page.INK,tint(i) if found and index == i else Color("504368"),10,1)
		g.text_center_fit(row(i).get_center()+Vector2(0,7),label,330,19,tint(i) if found else Color("a295af"))
	if count_pages(g) > 0:
		draw_letter(g,Vector2(842,365),index,g.anim_time,true)
		if can_replay(g):
			g.cute_button(REPLAY,("Replay scene" if en else "장면 다시보기")+("" if g.touch.enabled else " · Enter"))
	else:
		g.text_center_fit(Vector2(842,365),"Clear floor 30 and take the sanctuary stairs." if en else "30층 돌파 후 성소의 계단에서 첫 단서를 찾으세요.",690,24,Page.CREAM)

func draw_signals(g,en: bool):
	for i in 12:
		var label := ("F%d – %d" if en else "%d ~ %d층") % [i*30+1,(i+1)*30]
		var total := 0
		var heard := 0
		for n in g.signal_mail.LINES:
			if int(n/30) != i: continue
			total += 1
			if g.meta.heard_signals.has(str(n)): heard += 1
		g.cute_panel(row(i),Page.INK,Page.GOLD if i==region else Color("504368"),10,2)
		g.text_center_fit(row(i).get_center()+Vector2(0,7),label+"    %d / %d" % [heard,total],330,19,Page.GOLD if i==region else Page.LILAC)
	var k := 0
	for n in g.signal_mail.LINES:
		if int(n/30)!=region: continue
		var heard: bool = g.meta.heard_signals.has(str(n))
		var line: String = g.signal_mail.LINES[n][int(en)] if heard else ("Unheard signal" if en else "아직 받지 못한 신호")
		var y := 100+k*78
		g.cute_panel(Rect2(468,y,750,68),Page.INK,Color("51426e"),12,1)
		g.text_center_fit(Vector2(526,y+41),("F%d" if en else "%d층")%n,90,18,Page.GOLD)
		if heard and g.signal_mail.Memory.REPLIES.has(n):
			g.signal_mail.Memory.draw(g,Vector2(655,y+34),n,g.anim_time)
			g.text_center_fit(Vector2(970,y+27),line,446,19,Scene.MINT)
			g.text_center_fit(Vector2(970,y+53),g.signal_mail.Memory.REPLIES[n][int(en)],446,19,Page.CREAM)
		else:
			g.text_center_fit(Vector2(884,y+41),line,610,20,Page.CREAM if heard else Color("9d90b4"))
		k+=1
	if region>=3 and count_pages(g)>=region:
		Scene.draw(g,Vector2(842,505),(region-1)%6,g.anim_time)
	if region==0:
		g.text_center_fit(Vector2(838,625),"F4, 7, 10 · Swap before the boss to recall a day together." if en else "4·7·10층 구간에서 보스 등장 전 교대하면 조수와 보낸 하루가 떠오릅니다.",720,18,Page.LILAC)
		return
	g.text_center_fit(Vector2(838,625),"Swap through a signal before the boss arrives." if en else "해당 층부터 보스 등장 전까지 교대로 신호에 답하세요.",720,18,Page.LILAC)
