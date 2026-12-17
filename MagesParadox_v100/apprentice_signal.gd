extends RefCounted

# Each key starts a three-floor encounter. The intervening encounters stay quiet.
const Scene := preload("res://thread_scene.gd")
const Memory := preload("res://lab_memory.gd")
const LINES := {
	4: ["조수  “똑똑. 선생님, 일어나셨어요?”", "Apprentice  “Knock knock. Awake?”"],
	7: ["조수  “한 번 더 묶으니까 따뜻하죠?”", "Apprentice  “One more knot. Warmer?”"],
	10: ["조수  “내일은 선생님 차례예요.”", "Apprentice  “Tea’s on you tomorrow.”"],
	13: ["“선생님…? 제 말 들리세요?”", "“Teacher… can you hear me?”"],
	19: ["“같이 주문을 외울 때만 목소리가 닿아요.”", "“I only hear you when you cast together.”"],
	25: ["“파도 소리가 나요. 거기서도 들려요?”", "“I hear waves. Can you hear them too?”"],
	31: ["“조개를 귀에 대 보세요. 들리죠?”", "“Hold the shell to your ear. Hear that?”"],
	37: ["“파도가 거꾸로 밀려가고 있어요.”", "“The waves are rolling backwards.”"],
	43: ["“모래에 찍힌 발자국도 하나씩 지워져요.”", "“Even the footprints are coming undone.”"],
	49: ["“근데 제 발자국만 그대로예요.”", "“Only my footprints are still here.”"],
	55: ["“또 종이 울려요. 아까도 열두 시였는데…”", "“The bell again. Wasn’t it just midnight?”"],
	61: ["“시곗바늘이 돌아갈 때마다 문이 열려요.”", "“A door opens each time the hands turn back.”"],
	67: ["“문 너머에서 제 이름을 불러요.”", "“Someone’s calling my name behind the door.”"],
	73: ["“다른 문에서도요. 똑같은 목소리로.”", "“Another door. The very same voice.”"],
	79: ["“한 분은 제가 준 목도리를 하고 있어요.”", "“One of them is wearing the scarf I made you.”"],
	85: ["“선생님, 그날 밤 몇 번이나 돌아가셨어요?”", "“How many times did you go back that night?”"],
	91: ["“목도리 끝에 매듭이 하나씩 있어요.”", "“Each scarf has a knot at the end.”"],
	97: ["“그날 아침, 제가 묶어 드린 매듭이에요.”", "“I tied that knot for you that morning.”"],
	103: ["“아무도 그날 저녁을 기억하지 못해요.”", "“None of you remember that evening.”"],
	109: ["“한 올을 풀었더니 바닷바람이 불었어요.”", "“I pulled a thread. It smelled of the sea.”"],
	115: ["“실을 다 이으면 부두까지 닿을 것 같아요.”", "“Together the threads could reach the pier.”"],
	121: ["“손이 시려요. 밧줄을 놓을 수도 없고…”", "“My hands are numb. I can’t let go.”"],
	127: ["“한 분이 제 목도리를 고쳐 매 주셨어요.”", "“One of you tucked my scarf in.”"],
	133: ["“배에는 제 이름이 적힌 표가 딱 한 장.”", "“One ticket on board. It has my name on it.”"],
	139: ["“뒷면엔 선생님 글씨로 ‘먼저 가’라고요.”", "“On the back, in your hand… ‘Go ahead.’”"],
	145: ["“표를 뒤집으니 내일의 날짜가 떠올라요.”", "“Tomorrow’s date just appeared on the ticket.”"],
	151: ["“책을 펼치면 같은 밤이 또 시작돼요.”", "“Every book opens on the same night.”"],
	157: ["“끝까지 읽었어요. 딱 한 줄이 비었어요.”", "“I read to the end. One line was blank.”"],
	163: ["“제가 이름을 쓰면 잉크가 사라져요.”", "“When I sign my name, the ink fades.”"],
	169: ["“그런데 두드린 자국은 남아 있어요.”", "“But the dents from my knocks stay.”"],
	175: ["“책을 밧줄에 댈게요. 딱 두 번, 잘 들어요.”", "“The book is against the rope. Listen. Twice.”"],
	187: ["“한 번. 분명히 한 번 울렸어요.”","“Once. I felt one knock.”"],
	199: ["“손을 떼지 마세요. 제가 그쪽으로 갈게요.”","“Hold on. I’m coming your way.”"],
	205: ["“저도 박자가 좀 빨라졌어요. 들켜 버렸네요.”","“My heart’s racing too. Now you know.”"],
	217: ["“밧줄이 너무 무거워요. 손이 자꾸 미끄러져요.”","“The rope’s so heavy. My hands keep slipping.”"],
	229: ["“시계가 멈췄어요. 지금이 기회예요.”","“The clock stopped. This is our chance.”"],
	235: ["“큰 바늘에 묶었어요. 계단 위에서 만나요.”","“I tied it to the big hand. Meet me upstairs.”"],
	247: ["“맨날 등만 봤는데, 옆에서 걸으니 이상해요.”","“I used to follow you. Now we walk side by side.”"],
	259: ["“저기 잠든 분, 우리 실험실을 꿈꾸고 있어요.”","“That sleeper is dreaming of our lab.”"],
	265: ["“꿈속에선 찻잔이 아직도 떨어지고 있어요.”","“In the dream, the teacup is still falling.”"],
	277: ["“꿈에서 깬 분들께 표를 한 장씩 드렸어요.”","“I gave each waking mage a ticket.”"],
	289: ["“모두 같은 자리에 앉겠대요. 창가 맨 뒤요.”","“They all want your seat. Back row, by the window.”"],
	295: ["“저기 봐요. 첫 배가 돛을 올려요!”","“Look! The first ship is raising sail!”"],
	307: ["“승객 명단에 같은 이름이 한가득이에요.”","“The passenger list is all one name.”"],
	319: ["“빈 줄이 하나 있어요. 누가 빠졌을까요?”","“One line is empty. Who’s missing?”"],
	325: ["“제 이름을 써 봤어요. 이번엔 번지기만 해요.”","“I wrote my name. This time it only smudged.”"],
	337: ["“아직 실험실 문밖에 있는 분이 계세요.”","“Someone’s still outside the lab.”"],
	349: ["“맨 처음 그날 밤에 멈춰 계신 거예요.”","“They’re stuck on that very first night.”"],
	355: ["“문을 열 용기가 날 때까지 같이 기다려요.”","“Let’s wait together until they’re ready.”"]
}
const CYAN := Color("8bffe5")
const GOLD := Color("ffe396")
const DARK := Color("14132c")
const RADIUS := 40.0
var point := Vector2.INF
var second := Vector2.INF
var returning := false
var completed := false
var reply := 0.0
var flight := 0.0
var hint := 0.0
var knock := 0.0

func reset():
	point = Vector2.INF
	second = Vector2.INF
	returning = false
	completed = false
	reply = 0
	flight = 0
	hint = 0
	knock = 0

func encounter(g) -> int:
	if not g.endless_mode or g.replay_id >= 0 or g.boss_spawned or g.exit_open or g.room_clear or g.seal_locked or g.past_mage.duel >= 0: return 0
	var n: int = g.tower_floor()
	var start := n-posmod(n-1,3)
	return start if LINES.has(start) else 0

func respond(g, reward: bool):
	completed = true
	var start := encounter(g)
	g.meta.heard_signals[str(start)] = true
	reply = 5.4 if Memory.REPLIES.has(start) else 4.2
	knock = 0
	if not reward: return
	flight = 0.6
	g.shield_hp += 8
	for drop in g.gems:
		if drop.kind != "magnet": drop.magnetized = true
	g.sfx("rise",1.14)

func place(g, pair: bool) -> bool:
	# Aim along a reachable line without consuming the combat RNG.
	var angle: float = (g.tower_floor()%5-2)*0.4
	if g.double_active and g.player.distance_to(g.double_position) > 90:
		angle = (g.double_position-g.player).angle()
	for turn in [0,1,-1,2,-2,3,-3,4]:
		var dir := Vector2.from_angle(angle+turn*PI/4)
		var a: Vector2 = g.player+dir*122
		var b: Vector2 = g.player+dir*226
		if not g.on_floor(a,13) or not g.on_floor(b,13): continue
		if not Rect2(55,132,1170,448).has_point(g.cues.screen(g,b)): continue
		point = a if pair else b
		second = b if pair else Vector2.INF
		return true
	return false

func tick(g,dt: float):
	var start := encounter(g)
	if start == 0: return
	if completed:
		flight = maxf(0,flight-dt)
		if can_read(g): reply = maxf(0,reply-dt)
		return
	if start < 13 or g.boss_cycle_elapsed < 4.0: return
	if not point.is_finite():
		if place(g,(start >= 31 and start < 61) or start >= 91):
			hint = 5.5
			knock = 0.28
			g.sfx("tap",0.82)
		return
	if knock > 0:
		knock -= dt
		if knock <= 0: g.sfx("tap",1.18)
	if can_read(g): hint = maxf(0,hint-dt)
	# Keep a stationary target while aiming. Reposition only after leaving it behind.
	if not g.swap_path.aiming and not Rect2(0,0,1280,720).has_point(g.cues.screen(g,point)):
		place(g,second.is_finite())

func crosses(a: Vector2,b: Vector2,p: Vector2) -> bool:
	return p.is_finite() and a != b and Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p) <= RADIUS

func aligned(a: Vector2,b: Vector2) -> bool:
	return crosses(a,b,point) and (not second.is_finite() or crosses(a,b,second))

# Second ascent alternates a rescue (two knots), a relay and a written reply.
func pattern(start: int) -> int:
	if start<=180: return start
	return [121,91,151,121,151,91][int((start-181)/30)]

func matches(start: int,a: Vector2,b: Vector2) -> bool:
	start = pattern(start)
	if start>=91 and start<121: return crosses(a,b,second if returning else point)
	if start>=151 and returning: return crosses(a,b,second)
	return aligned(a,b)

func swapped(g,a: Vector2,b: Vector2,prize: bool):
	var start := encounter(g)
	if start == 0 or completed or a == b: return
	if start < 13:
		if prize: respond(g,false)
		return
	if not matches(start,a,b): return
	var kind := pattern(start)
	if (kind >= 61 and kind < 121 or kind >= 151) and not returning:
		returning = true
		hint = 4.0
		g.sfx("chain",1.18)
		return
	respond(g,true)

func draw(g):
	var start := encounter(g)
	if not point.is_finite() or start==0: return
	var d = g.draw_target
	if completed:
		if flight > 0 and g.options84.skill_fx:
			var u := 1.0-flight/0.6
			for p in [point,second]:
				if not p.is_finite(): continue
				var head: Vector2 = p.lerp(g.player,u)-Vector2(0,65*sin(PI*u))
				g.MoonUI.glint(g,head,11,GOLD)
		return
	var target: Vector2 = g.swap_path.target if g.swap_path.aiming else g.double_position
	var ready: bool = g.double_active and matches(start,g.player,target)
	var tint := GOLD if ready or (returning and start<91) else CYAN
	if second.is_finite():
		for i in range(1,10,2):
			d.draw_rect(Rect2(point.lerp(second,i/10.0)-Vector2.ONE*2,Vector2.ONE*5),tint)
	for p in [point,second]:
		if not p.is_finite(): continue
		var other: bool = p == second
		if start>=91 and returning and not other: continue
		var q: Vector2 = p.round()
		var bob := roundi(sin(g.anim_time*4)*4) if g.options84.skill_fx else 0
		if start>=91:
			var waiting := pattern(start)<121 and not returning and other
			Scene.sprite(d,Scene.clue(pattern(start),other),q+Vector2(0,bob-8),4)
			if waiting: continue
			g.MoonUI.glint(g,q+Vector2(0,bob-34),8,tint)
		for side in [-1,1]:
			for j in 3:
				d.draw_rect(Rect2(q+Vector2(side*(23+4*j)-2,-10+j*4),Vector2(4,20-j*8)),tint)
		if start>=91: continue
		q.y += bob-8
		d.draw_rect(Rect2(q-Vector2(18,14),Vector2(36,28)),DARK)
		d.draw_rect(Rect2(q-Vector2(15,11),Vector2(30,22)),tint)
		for j in 4:
			for side in [-1,1]:
				d.draw_rect(Rect2(q+Vector2(side*(13-4*j)-2,3*j-10),Vector2(4,4)),DARK)
		g.MoonUI.glint(g,q+Vector2(0,-21),7,GOLD)

func can_read(g) -> bool:
	return g.state == "play" and g.cues.key == "" and g.notice_time83 <= 0 and g.floor_intro <= 0

func hud(g):
	var start := encounter(g)
	if start == 0 or not can_read(g): return
	var en: bool = g.options84.english
	var line := ""
	if completed and reply > 0:
		line = LINES[start][int(en)]
	elif not completed and hint > 0 and g.options84.hints:
		line = "Swap through the letter" if en else "조수의 신호 · 편지를 가로질러 교대"
		if second.is_finite(): line = "Cross both letters in one swap" if en else "조수의 신호 · 한 번의 교대로 편지 두 장 관통"
		var kind := pattern(start)
		if kind>=151:
			line = "Cross quill and book together" if en else "깃펜과 책을 한 번에 관통"
			if returning: line = "Cross the book again" if en else "답신 · 책을 한 번 더 관통"
		elif kind>=121:
			line = "Cross both knots in one swap" if en else "한 번의 교대로 두 매듭 연결"
		elif kind>=91:
			line = "Cross the crystal first" if en else "꿈의 수정을 먼저 관통"
			if returning: line = "Now cross the scarf" if en else "다음 교대로 목도리 관통"
		elif start >= 61:
			if returning: line = "Cross the letter once more" if en else "답신 · 편지를 한 번 더 관통"
			else: line = "Swap through the letter twice" if en else "조수의 신호 · 편지를 두 번 관통"
	if line.is_empty(): return
	var tint := GOLD if completed else CYAN
	if Memory.REPLIES.has(start):
		g.CombatHUD.panel(g,Rect2(413,10,454,78),GOLD,DARK,12)
		Memory.draw(g,Vector2(496,49),start,5.4-reply)
		g.text_center_fit(Vector2(714,30),Memory.CAPTIONS[start][int(en)],270,14,GOLD)
		g.text_center_fit(Vector2(714,53),line,270,17,CYAN)
		g.text_center_fit(Vector2(714,75),Memory.REPLIES[start][int(en)],270,17,Color("fff2ce"))
		return
	g.CombatHUD.panel(g,Rect2(413,17,454,61),tint,DARK,12)
	g.text_center_fit(Vector2(640,43),line,434,18,tint)
	g.text_center_fit(Vector2(640,66),"Shield +8 · Gather loot" if en else "보호막 +8 · 전리품 회수",412,15,Color("fff2ce"))
