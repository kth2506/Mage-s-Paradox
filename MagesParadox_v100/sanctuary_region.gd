extends RefCounted

const ATLAS := preload("res://art/reboot100/sanctuary-regions.png")
enum { SEA, CLOCK, DREAM, PORT, LIBRARY, ECLIPSE }
const LIGHT := [Color("7dffff"),Color("ffce61"),Color("ffadf6"),Color("fff0ae"),Color("86ffc1"),Color("ff6043")]
const STONE := [Color("15738a"),Color("94562b"),Color("8957ac"),Color("a55735"),Color("236653"),Color("393351")]
const RUNNER := [Color("184aa0"),Color("7d3020"),Color("b53387"),Color("183f65"),Color("185243"),Color("a41632")]
const GOLD := Color("ffda8a")
const INK := Color("18112b")

# A claim decrements pending before the staircase appears. Both views belong
# to the same room, even when an old shortcut save still has several picks.
static func hall(g) -> int:
	var c = g.clone_growth
	var remaining: int = c.pending - int(not c.vault.climbing)
	return posmod(int(g.tower_floor()/g.TOWER_SPAN)-1-maxi(0,remaining),6)

static func field(g) -> int:
	return posmod(int(g.tower_floor()/g.TOWER_SPAN)-1,6)

static func backdrop(g,zone: int,time: float):
	var src := Rect2((zone%2)*683+3,int(zone/2)*384+3,677,378)
	g.draw_texture_rect_region(ATLAS,Rect2(0,0,1280,720),src)
	g.draw_rect(Rect2(0,0,1280,720),Color("0b0b2b27"))
	if not g.options84.skill_fx or g.options84.particles <= 0: return
	for i in 32:
		var t := fposmod(time*0.14+i*0.37,1)
		var p := Vector2(52+posmod(i*263+i*i*13,1170)+sin(t*5+i)*38,610-t*470)
		var c := Color(LIGHT[zone],sin(t*PI)*0.8)
		match zone:
			SEA:
				g.draw_circle(p,3+i%5,c,false,1.4)
				g.draw_circle(p-Vector2(2,2),1.5,c)
			DREAM:
				p.y = 120+t*480
				g.draw_line(p,p+Vector2(7*cos(t*8+i),6),c,4)
			PORT:
				p.x = 1380-t*1500
				p.y = 110+posmod(i*47,440)+15*sin(i+t*6)
				g.draw_line(p,p+Vector2(52,0),Color(c,c.a*0.42),2)
			LIBRARY:
				g.draw_rect(Rect2(p,Vector2(8,11)),c)
				g.draw_line(p+Vector2(1,4),p+Vector2(6,4),STONE[zone],1)
			ECLIPSE:
				g.draw_line(p,p+Vector2(3,10),c,3)
			CLOCK: g.MoonUI.glint(g,p,3+i%4,c)

# Local coordinates are also used in the combat world's transformed draw pass.
static func crest(d,zone: int,p: Vector2,s: float,t: float,light: Color):
	match zone:
		SEA:
			for j in range(-3,4):
				var tip := p+Vector2(0,6*s)+Vector2.UP.rotated(j*0.32)*13*s
				d.draw_line(p+Vector2(0,6*s),tip,INK,4*s)
				d.draw_line(p+Vector2(0,6*s),tip,light if j%2 else Color.WHITE,2*s)
			d.draw_circle(p+Vector2(0,4*s),3*s,GOLD)
		CLOCK:
			for i in 8:
				var dir := Vector2.RIGHT.rotated(i*PI/4+t*0.48)
				d.draw_line(p+dir*6*s,p+dir*11*s,GOLD,4*s)
			d.draw_circle(p,8*s,INK)
			d.draw_circle(p,7*s,GOLD,false,2*s)
			d.draw_line(p,p+Vector2.UP.rotated(t*1.8)*6*s,light,2*s)
			d.draw_line(p,p+Vector2.LEFT*4*s,Color.WHITE,1.5*s)
		DREAM:
			for i in [-1,1,0]:
				var q := p+Vector2(i*6,abs(i)*3)*s
				var h: float = (11-absi(i)*4)*s
				d.draw_colored_polygon(PackedVector2Array([q+Vector2.UP*h,q+Vector2.RIGHT*5*s,q+Vector2.DOWN*h,q+Vector2.LEFT*5*s]),light)
				d.draw_colored_polygon(PackedVector2Array([q+Vector2.UP*h,q+Vector2.RIGHT*5*s,q+Vector2.DOWN*h]),Color("984ec4"))
		PORT:
			d.draw_line(p+Vector2.DOWN*7*s,p+Vector2.UP*12*s,GOLD,2*s)
			var a := p+Vector2.UP*11*s
			d.draw_colored_polygon(PackedVector2Array([a,a+Vector2(17,4+sin(t*4)*2)*s,a+Vector2(0,11)*s]),Color("c22840"))
			d.draw_line(a,a+Vector2(17,4+sin(t*4)*2)*s,light,1.5*s)
		LIBRARY:
			for side in [-1,1]:
				var edge := Vector2(10*side,-4)*s
				var h := Vector2.UP*11*s
				var bottom := p+Vector2.DOWN*6*s
				d.draw_colored_polygon(PackedVector2Array([bottom,bottom+edge,bottom+edge+h,bottom+h]),Color("fff2b9"))
				for j in [0.3,0.6]:
					d.draw_line(bottom+h*j+edge*0.18,bottom+h*j+edge*0.85,STONE[zone],s)
				d.draw_line(bottom,bottom+edge,GOLD,2*s)
		ECLIPSE:
			for i in 8:
				var dir := Vector2.UP.rotated(i*PI/4+t*0.3)
				d.draw_line(p+dir*6*s,p+dir*(10+i%2*3)*s,light,2*s)
			d.draw_circle(p,8*s,light)
			d.draw_circle(p,6*s,INK)
			d.draw_arc(p,6*s,0,PI,16,GOLD,s)
