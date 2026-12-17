extends RefCounted

const Region := preload("res://sanctuary_region.gd")
const Stars := preload("res://vault_ui.gd")
const INK := Color("161333")
const GOLD := Color("ffda8a")
const BRONZE := Color("a46752")
const PEARL := Color("fff7cc")
const IRIS := Color("554982")
const EDGE := Color("b7b2fc")

static func diamond(d, p: Vector2, w: float, h: float, c: Color):
	d.draw_colored_polygon(PackedVector2Array([p-Vector2(0,h),p+Vector2(w,0),p+Vector2(0,h),p-Vector2(w,0)]),c)

static func lantern(g, p: Vector2, tint: Color, small: bool, power: float, zone: int):
	var d = g.draw_target
	var s := 1 if small else 2
	var clock: float = g.anim_time if g.options84.skill_fx else 0.0
	var light := tint.lerp(PEARL,power*0.58)
	var q := p.round() - Vector2(0,13*s)
	d.draw_rect(Rect2(q+Vector2(-4,2)*s,Vector2(8,13)*s),INK)
	d.draw_rect(Rect2(q+Vector2(-2,4)*s,Vector2(4,9)*s),BRONZE)
	d.draw_rect(Rect2(q+Vector2(-1,4)*s,Vector2(1,8)*s),GOLD)
	for y in [3,10]:
		d.draw_rect(Rect2(q+Vector2(-6,y)*s,Vector2(12,2)*s),GOLD)
	Region.crest(d,zone,q,s,clock,light)
	if g.options84.glow:
		var span := Vector2.ONE * s * (44+power*33)
		d.draw_texture_rect(g.GLOW_ART,Rect2(q-span/2,span),false,Color(tint,0.34+power*0.32))

static func altar(g,p: Vector2,tint: Color,hot: bool,time: float):
	var zone := Region.hall(g)
	var gem := p-Vector2(0,61)
	var clock := time if g.options84.skill_fx else 0.0
	var metal: Color = GOLD if hot else Region.LIGHT[zone]
	g.draw_texture_rect(g.SOFT81,Rect2(p+Vector2(-94,5),Vector2(188,42)),false,Color("0a092be0"))
	# The crest and frame follow the hall, while the gem keeps its skill color.
	for side in [-1,1]:
		if zone in [Region.LIBRARY,Region.PORT]:
			g.draw_line(gem+Vector2(39*side,40),gem+Vector2(53*side,-32),INK,9)
			g.draw_line(gem+Vector2(39*side,40),gem+Vector2(53*side,-32),metal,3)
			Region.crest(g,zone,gem+Vector2(53*side,-21),1.55,clock,metal)
		elif zone in [Region.CLOCK,Region.ECLIPSE]:
			Region.crest(g,zone,gem+Vector2(48*side,0),2.2,clock,metal)
		for j in (2 if zone in [Region.SEA,Region.DREAM] else 0):
			var center := gem+Vector2(side*(9+j*5),0)
			var start := -0.72 if side == 1 else PI-1.78
			g.draw_arc(center,42+j*6,start,start+2.5,26,INK,6)
			g.draw_arc(center,42+j*6,start,start+2.5,26,metal,2)
			var tip := center+Vector2(side*0.75,-0.66)*(42+j*6)
			diamond(g,tip,4,7,tint)
		if hot:
			var star := gem+Vector2(side*10,0)+Vector2(side*cos(clock*2),sin(clock*2))*43
			Stars.glint(g,star,6,PEARL)
	for i in 4:
		var w: int = [61,51,36,48][i]
		var q := p+Vector2(0,16-i*11)
		g.draw_rect(Rect2(q-Vector2(w,0),Vector2(w*2,13)),INK)
		g.draw_rect(Rect2(q+Vector2(3-w,1),Vector2(w*2-6,9)),Region.STONE[zone])
		g.draw_rect(Rect2(q+Vector2(5-w,3),Vector2(w*2-10,3)),Color("342957"))
		g.draw_rect(Rect2(q-Vector2(w,0),Vector2(w*2,2)),metal if i%2 else EDGE)
		for side in [-1,1]:
			g.draw_rect(Rect2(q+Vector2(side*(w-8)-3,1),Vector2(6,9)),BRONZE)
			g.draw_rect(Rect2(q+Vector2(side*(w-8)-1,1),Vector2(2,8)),GOLD)
			diamond(g,q+Vector2(side*(w-15),5),3,4,tint)
	diamond(g,p,17,20,INK)
	diamond(g,p,14,17,metal)
	diamond(g,p,11,14,IRIS)
	diamond(g,p,7,11,tint)
	Stars.glint(g,p,6,PEARL)
	for side in [-1,1]:
		lantern(g,p+Vector2(side*56,16),Region.LIGHT[zone],true,1 if hot else 0,zone)

# A tread follows the selected altar's vanishing line, including its carpet.
static func band(d,p: Vector2,dx: float,half: float,h: float,c: Color):
	d.draw_colored_polygon(PackedVector2Array([p+Vector2(-half,0),p+Vector2(half,0),p+Vector2(half+dx,h),p+Vector2(dx-half,h)]),c)

static func bridge(g,v):
	var base: Vector2 = v.altar(v.selected)
	var delta := Vector2(base.x-640,v.BASE-v.TOP)/15
	var clock: float = v.time if g.options84.skill_fx else 1
	var feet: float = inverse_lerp(v.TOP,v.BASE,v.pos.y)
	var zone := Region.hall(g)
	var tint: Color = Region.LIGHT[zone]
	var carpet: Color = Region.RUNNER[zone]
	var material: Color = Region.STONE[zone]
	for i in 16:
		var t := i/15.0
		var reveal := smoothstep((1-t)*0.4,(1-t)*0.4+0.2,clock)
		if reveal <= 0: continue
		var p := (Vector2(640,v.TOP)+delta*i+Vector2(0,20*(1-reveal))).round()
		var w := 71+61*t
		if zone == Region.DREAM: w += 12*cos(i*PI*0.5)
		if zone == Region.ECLIPSE: w += (i%2)*16
		var runner := (27+31*t) * (0.64 if zone == Region.PORT else 1.0)
		var dx := delta.x
		var lit := maxf(0,1-absf(feet-t)*6)
		var stone := material.lerp(tint,(1-t)*0.35+lit*0.36)
		band(g,p+Vector2(0,6),dx,w+3,22,Color(INK,reveal))
		band(g,p,dx,w,19,Color(INK,reveal))
		band(g,p,dx,w-3,12,Color(stone,reveal))
		band(g,p,dx,runner,19,Color(carpet,reveal))
		band(g,p,dx,runner-9,19,Color(carpet.darkened(0.36),reveal))
		for side in [-1,1]:
			for edge in [runner-5,w-8]:
				band(g,p+Vector2(side*edge,0),dx,1.5,19,Color(GOLD,reveal))
			band(g,p+Vector2(side*(runner+12),0),dx,1,12,Color(INK,reveal*0.6))
			diamond(g,p+Vector2(dx*0.5+side*(runner-14),9),3,4,Color(GOLD,reveal))
		# Vertical risers give the diagonal flights a visible lip and shadow.
		var lip := p+Vector2(dx,12)
		g.draw_rect(Rect2(lip-Vector2(w,0),Vector2(w*2,7)),Color(INK,reveal))
		g.draw_rect(Rect2(lip-Vector2(runner,0),Vector2(runner*2,6)),Color(carpet.darkened(0.6),reveal))
		g.draw_line(lip-Vector2(w,0),lip+Vector2(w,0),Color(tint,reveal*0.65),2)
		for side in [-1,1]:
			g.draw_rect(Rect2(lip+Vector2(side*(runner-5)-1,0),Vector2(3,6)),Color(BRONZE,reveal))
		var center := p+Vector2(dx*0.5,8)
		diamond(g,center,9,6,Color(GOLD,reveal))
		diamond(g,center,6,4,Color(INK,reveal))
		if lit > 0.0: Stars.glint(g,center,3+lit*6,Color(tint,reveal))
		if i%3 == 0 and reveal > 0.55:
			for side in [-1,1]:
				var seat := p+Vector2(side*w,5)
				if i > 0 and zone in [Region.PORT,Region.CLOCK]:
					var prev := seat-delta*3-Vector2(12.2*side,0)
					var cord := PackedVector2Array([prev-Vector2(0,19),seat.lerp(prev,0.5)-Vector2(0,6),seat-Vector2(0,19)])
					g.draw_polyline(cord,INK,6)
					g.draw_polyline(cord,GOLD,2)
				lantern(g,seat,tint,false,lit,zone)
	if g.options84.particles > 0 and g.options84.skill_fx:
		for j in 16:
			var age := fposmod(clock*0.85+j*0.19,1)
			var u := clampf(feet+age*0.24,0,1)
			var spark := Vector2(640,v.TOP)+delta*15*u+Vector2(sin(j*21)*40,-age*52)
			Stars.glint(g,spark,2+j%4,Color(tint,sin(PI*age)))
