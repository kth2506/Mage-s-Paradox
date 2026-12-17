extends RefCounted

const LOFT := preload("res://art/reboot100/pet-loft.png")
const ENTRY := Rect2(975,170,253,48)
const CHORUS := Rect2(1026,632,216,57)
const PET := Rect2(585,632,205,57)
const EQUIP := Rect2(810,632,196,57)
const PREV := Rect2(36,633,54,54)
const NEXT := Rect2(315,633,54,54)
const GOLD := Color("ffdd94")
const CREAM := Color("fff3df")
const HOUSE := ["....g....","...gwg...","..gwawg..",".gwaaawg.","gwaawaawg","..aawaa..","..awwwa..","..aawaa..","..aaaaa.."]
const SNACK := ["..aaa..",".agwga.","agwggog","aggoggg","aggggoa",".aogga.","..aaa.."]
const SPOTS := [
	Vector2(703,518),Vector2(270,394),Vector2(1123,514),Vector2(635,321),
	Vector2(861,444),Vector2(124,553),Vector2(399,523),Vector2(793,590),
	Vector2(483,598),Vector2(991,508),Vector2(316,327),Vector2(146,452),
	Vector2(753,401),Vector2(281,555),Vector2(1112,389),Vector2(606,603),
	Vector2(431,412),Vector2(919,590),Vector2(268,245),Vector2(802,324)]
var gait := preload("res://mage_stride.gd").new()
var active := false
var focus := -1
var friends: Array[int] = []
var slots := {}
var started := {}
var from := {}
var called := -10.0
var wave_at := -10.0

func enter(g,r):
	friends.clear()
	slots.clear()
	started.clear()
	from.clear()
	wave_at=-10
	called=-10
	for id in range(r.FIRST,r.NAMES.size()):
		if r.unlocked(g,id):
			slots[id]=friends.size()
			friends.append(id)
			started[id]=-10.0
	if friends.is_empty(): return
	active=true
	focus=r.focus if r.focus in friends else int(g.meta.climb_pal)
	if focus not in friends: focus=friends[0]
	slots[friends[0]]=slots[focus]
	slots[focus]=0
	started[focus]=g.anim_time
	g.sfx("tap")

func close(g,book):
	active=false
	book.rewards.focus=focus
	book.rewards.mark_visible(g)
	if g.keyboard.active: book.focus_request=book.rewards.card(focus)
	g.sfx("tap")

func seat(id:int,now:float) -> Vector2:
	var place: Vector2=SPOTS[slots[id]]
	if from.has(id) and now-called<0.58:
		var u:=smoothstep(0,0.58,now-called)
		place=Vector2(from[id]).lerp(place,u)
		place.y-=sin(PI*u)*(68 if id==focus else 15)
	return place.round()

func hitbox(id:int,now:float) -> Rect2:
	var w:=72 if id==focus else 46
	return Rect2(seat(id,now)-Vector2(w,w*1.55),Vector2(2*w,w*1.75))

func greet(g,id:int):
	if id!=focus:
		for who in friends: from[who]=seat(who,g.anim_time)
		slots[focus]=slots[id]
		slots[id]=0
		focus=id
		called=g.anim_time if g.options84.skill_fx else -10.0
	elif g.anim_time-started[id]<0.25 and g.anim_time>=started[id]: return
	started[id]=g.anim_time
	g.sfx("tap")
	if g.touch.enabled: g.touch.buzz(g)

func chorus(g,_r):
	if g.anim_time-wave_at<2.4: return
	wave_at=g.anim_time
	for id in friends:
		started[id]=wave_at+0.38+float(slots[id])*0.05
	g.sfx("reward")

func cycle(g,direction:int):
	greet(g,friends[posmod(friends.find(focus)+direction,friends.size())])

func handle(g,book,event):
	var r=book.rewards
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE,KEY_G: close(g,book)
			KEY_LEFT,KEY_A,KEY_UP,KEY_W: cycle(g,-1)
			KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S: cycle(g,1)
			KEY_SPACE,KEY_ENTER,KEY_KP_ENTER: greet(g,focus)
			KEY_E: r.choose(g,focus)
			KEY_F: chorus(g,r)
	if event is InputEventMouseButton and event.pressed:
		var p:Vector2=g.make_input_local(event).position
		if event.button_index==MOUSE_BUTTON_RIGHT or book.BACK.has_point(p):
			close(g,book)
		elif event.button_index==MOUSE_BUTTON_LEFT:
			if CHORUS.has_point(p): chorus(g,r)
			elif EQUIP.has_point(p): r.choose(g,focus)
			elif PET.has_point(p): greet(g,focus)
			elif PREV.has_point(p): cycle(g,-1)
			elif NEXT.has_point(p): cycle(g,1)
			elif hitbox(focus,g.anim_time).has_point(p): greet(g,focus)
			else:
				for id in friends:
					if hitbox(id,g.anim_time).has_point(p):
						greet(g,id)
						break

func button(g,box:Rect2,label:String):
	var face:Rect2=g.button_face(box,false,g.button_hot(box))
	g.seal_art.tile(g,"loft_door",HOUSE,face.position+Vector2(27,box.size.y/2),3)
	g.text_center_fit(face.get_center()+Vector2(11,7),label,box.size.x-54,19,CREAM)

func fire(g):
	var t:float=g.anim_time if g.options84.skill_fx else 0.0
	var p:=Vector2(973,341)
	g.draw_texture_rect(g.GLOW_ART,Rect2(p-Vector2(142,142),Vector2(284,284)),false,Color("ff8031",0.4+0.09*sin(t*7)))
	for i in 9:
		var flicker:=sin(t*8.1+i*2.8)+sin(t*4.5+i*1.7)
		var h:=maxi(3,10-abs(i-4)+roundi(flicker*2))
		for j in h:
			var tip:=roundi(j*0.25*sin(i+j*0.3+t*5.3))
			var at:=p+Vector2(12*(i-4)+tip*4,-j*4)
			var w:=4 if j==h-1 else (12 if j>h-4 else 20)
			g.draw_rect(Rect2(at-Vector2(w/2,0),Vector2(w,4)),Color("ff6d23") if j>=h-2 else GOLD if j>=h-5 else CREAM)
	if g.options84.particles<=0: return
	for i in 14:
		var u:=fposmod(i*0.59+t*0.57,1)
		var at:=p+Vector2(38*sin(i*2.1+u),-80*u)
		g.draw_rect(Rect2(at.round(),Vector2(4,4)),Color(GOLD,sin(PI*u)))
	for i in 18:
		var star:=Vector2(641+118*sin(i*4.6),158+82*cos(i*2.1))
		g.MoonUI.glint(g,star,2.8+1.8*sin(t*2+i),Color("ffffff",0.5+0.4*sin(i+t*2)))

func friend(g,r,id:int):
	var now:float=g.anim_time
	var pos:=seat(id,now)
	var size:=3.6 if friends.size()<9 else 3.1
	if id==focus: size=6.0 if friends.size()<9 else 5.2
	var age:float=now-started[id]
	var at:=pos-Vector2(0,7*size)
	var shade:=Vector2(size*11,size*2.5)
	g.draw_texture_rect(g.SOFT81,Rect2(pos-shade,shade*2),false,Color("160e20d2"))
	r.pals.body(g,g,at,id-r.FIRST,r.crowned(g,id),size,age)
	if g.button_hot(hitbox(id,now)):
		for sign_x in [-1,1]: g.MoonUI.glint(g,at+Vector2(sign_x*size*12,-9),5,GOLD)
	if age>0 and age<1.2:
		r.pals.heart(g,g,at+Vector2(size*7,-size*9),age,3.5)
	var snack_time:float=now-wave_at-0.05*slots[id]
	if snack_time>=0 and snack_time<0.45:
		var u:=snack_time/0.45
		var crumb:=Vector2(1008,563).lerp(at,u)-Vector2(0,96*sin(PI*u))
		g.seal_art.tile(g,"loft_biscuit",SNACK,crumb.round(),3)

func draw(g,book):
	var r=book.rewards
	var en:bool=g.options84.english
	g.draw_texture(LOFT,Vector2.ZERO)
	fire(g)
	for id in friends:
		if id!=focus: friend(g,r,id)
	var feet:=Vector2(548,504)
	g.draw_texture_rect(g.SOFT81,Rect2(feet-Vector2(65,12),Vector2(130,25)),false,Color("181024ca"))
	g.skins.walk(g,gait,feet,0.34)
	friend(g,r,focus)
	g.cute_panel(Rect2(22,20,245,62),Color("1e132cef"),Color("a16c59"),18,2)
	g.text_center_fit(Vector2(144,60),"Apprentice’s loft" if en else "조수의 다락방",229,24,CREAM)
	g.cute_button(book.BACK,"Back" if en else "돌아가기")
	g.text_center_fit(Vector2(202,656),r.name_for(g,focus),205,23,CREAM)
	g.text_center_fit(Vector2(202,685),"%d / %d"%[friends.find(focus)+1,friends.size()],176,17,GOLD)
	for box in [PREV,NEXT]:
		g.button_face(box,false,g.button_hot(box))
		g.button_arrow(box.get_center(),GOLD,box==PREV)
	var here:bool=r.equipped(g,focus)
	var pet:="Pet" if en else "쓰다듬기"
	var equip:=("Leave here" if en else "동행 해제") if here else ("Take along" if en else "동행하기")
	var treat:="Treats" if en else "간식 주기"
	if not g.touch.enabled:
		pet+="   Space"
		equip+="   E"
		treat+="   F"
		if friends.size()>1: g.text_center_fit(Vector2(475,667),"←  Call  →" if en else "←  부르기  →",175,18,GOLD)
	g.cute_button(PET,pet)
	g.cute_button(EQUIP,equip,true)
	g.cute_button(CHORUS,treat)
