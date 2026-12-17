extends RefCounted

# Each key starts a three-floor encounter. The intervening encounters stay quiet.
const LINES := {
	4: ["분신  “방금 누가 문을 두드렸어.”", "Double  “Someone just knocked.”"],
	7: ["분신  “두 번… 실험실에서도 저랬지.”", "Double  “Twice… just like back at the lab.”"],
	10: ["분신  “다시 들리면 우리 둘이 답해 보자.”", "Double  “Next time, let’s answer together.”"],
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
	85: ["“선생님, 그날 밤 몇 번이나 돌아가셨어요?”", "“How many times did you go back that night?”"]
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
	reply = 4.2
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
		if place(g,start >= 31 and start < 61):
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

func swapped(g,a: Vector2,b: Vector2,prize: bool):
	var start := encounter(g)
	if start == 0 or completed or a == b: return
	if start < 13:
		if prize: respond(g,false)
		return
	if not aligned(a,b): return
	if start >= 61 and not returning:
		returning = true
		hint = 4.0
		g.sfx("chain",1.18)
		return
	respond(g,true)

func draw(g):
	if not point.is_finite() or encounter(g)==0: return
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
	var ready: bool = g.double_active and aligned(g.player,target)
	var tint := GOLD if ready or returning else CYAN
	if second.is_finite():
		for i in range(1,10,2):
			d.draw_rect(Rect2(point.lerp(second,i/10.0)-Vector2.ONE*2,Vector2.ONE*5),tint)
	for p in [point,second]:
		if not p.is_finite(): continue
		var q: Vector2 = p.round()
		var bob := roundi(sin(g.anim_time*4)*4) if g.options84.skill_fx else 0
		for side in [-1,1]:
			for j in 3:
				d.draw_rect(Rect2(q+Vector2(side*(23+4*j)-2,-10+j*4),Vector2(4,20-j*8)),tint)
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
		if start >= 61:
			if returning: line = "Cross the letter once more" if en else "답신 · 편지를 한 번 더 관통"
			else: line = "Swap through the letter twice" if en else "조수의 신호 · 편지를 두 번 관통"
	if line.is_empty(): return
	var tint := GOLD if completed else CYAN
	g.CombatHUD.panel(g,Rect2(413,17,454,61 if start>=13 else 40),tint,DARK,12)
	g.text_center_fit(Vector2(640,43),line,434,18,tint)
	if start>=13:
		g.text_center_fit(Vector2(640,66),"Shield +8 · Gather loot" if en else "보호막 +8 · 전리품 회수",412,15,Color("fff2ce"))
