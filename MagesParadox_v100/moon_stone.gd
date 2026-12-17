extends RefCounted

const Region := preload("res://sanctuary_region.gd")
const Stars := preload("res://vault_ui.gd")
const INK := Color("161333")
const GOLD := Color("ffda8a")
const BRONZE := Color("a46752")
const BASES := preload("res://art/reboot100/sanctuary-bases.png")

static func diamond(d, p: Vector2, w: float, h: float, c: Color):
	d.draw_colored_polygon(PackedVector2Array([p-Vector2(0,h),p+Vector2(w,0),p+Vector2(0,h),p-Vector2(w,0)]),c)

static func lantern(g, p: Vector2, tint: Color, small: bool, power: float, zone: int):
	var d = g.draw_target
	var s := 1 if small else 2
	var q := p.round() - Vector2(0,13*s)
	d.draw_rect(Rect2(q+Vector2(-4,2)*s,Vector2(8,13)*s),INK)
	d.draw_rect(Rect2(q+Vector2(-2,4)*s,Vector2(4,9)*s),BRONZE)
	d.draw_rect(Rect2(q+Vector2(-1,4)*s,Vector2(1,8)*s),GOLD)
	for y in [3,10]:
		d.draw_rect(Rect2(q+Vector2(-6,y)*s,Vector2(12,2)*s),GOLD)
	# Reuse the right finial from the altar for each matching stair post.
	var unit := 2 if small else 3
	d.draw_texture_rect_region(BASES,Rect2(q-Vector2(7,8)*unit,Vector2(15,14)*unit),Rect2(zone*144+96,0,45,42))
	if g.options84.glow:
		var span := Vector2.ONE * s * (44+power*33)
		d.draw_texture_rect(g.GLOW_ART,Rect2(q-span/2,span),false,Color(tint,0.34+power*0.32))

static func altar(g,p: Vector2,hot: bool):
	var zone := Region.hall(g)
	g.draw_rect(Rect2(p+Vector2(-69,18),Vector2(138,15)),Color("0e0c25aa"))
	g.draw_texture_rect_region(BASES,Rect2(p-Vector2(72,78),Vector2(144,108)),Rect2(zone*144,0,144,108))
	if hot:
		for side in [-1,1]:
			var point := p+Vector2(side*71,0)
			for j in 3:
				g.draw_rect(Rect2(point+Vector2(j*side*4,-j*4),Vector2(4,4+j*8)),GOLD)

static func panel(g,r: Rect2,fill: Color,edge: Color):
	for shade in [INK,edge,fill]:
		g.draw_rect(Rect2(r.position+Vector2(6,0),r.size-Vector2(12,0)),shade)
		g.draw_rect(Rect2(r.position+Vector2(0,6),Vector2(6,r.size.y-12)),shade)
		g.draw_rect(Rect2(r.position+Vector2(r.size.x-6,6),Vector2(6,r.size.y-12)),shade)
		r = r.grow(-3)
	g.draw_rect(Rect2(r.position+Vector2(3,0),Vector2(r.size.x-6,3)),Color(edge,0.2))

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
			band(g,p+Vector2(side*(runner-5),0),dx,2,19,Color(GOLD,reveal))
			band(g,p+Vector2(side*(runner+12),0),dx,1,12,Color(INK,reveal*0.6))
		# Vertical risers give the diagonal flights a visible lip and shadow.
		var lip := p+Vector2(dx,12)
		g.draw_rect(Rect2(lip-Vector2(w,0),Vector2(w*2,7)),Color(INK,reveal))
		g.draw_rect(Rect2(lip-Vector2(runner,0),Vector2(runner*2,6)),Color(carpet.darkened(0.6),reveal))
		g.draw_line(lip-Vector2(w,0),lip+Vector2(w,0),Color(tint,reveal*0.65),2)
		for side in [-1,1]:
			g.draw_rect(Rect2(lip+Vector2(side*(runner-5)-1,0),Vector2(3,6)),Color(BRONZE,reveal))
		var center := p+Vector2(dx*0.5,8)
		if i%3 == 0:
			g.draw_rect(Rect2(center-Vector2(9,2),Vector2(18,4)),Color(GOLD,reveal))
			g.draw_rect(Rect2(center-Vector2(3,6),Vector2(6,12)),Color(GOLD,reveal))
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
