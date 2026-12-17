extends RefCounted

const ATLAS := preload("res://art/reboot100/sanctuary-regions.png")
enum { SEA, CLOCK, DREAM, PORT, LIBRARY, ECLIPSE }
const LIGHT := [Color("7dffff"),Color("ffce61"),Color("ffadf6"),Color("fff0ae"),Color("86ffc1"),Color("ff6043")]
const STONE := [Color("15738a"),Color("94562b"),Color("8957ac"),Color("a55735"),Color("236653"),Color("393351")]
const RUNNER := [Color("184aa0"),Color("7d3020"),Color("b53387"),Color("183f65"),Color("185243"),Color("a41632")]

# A claim decrements pending before the staircase appears. Both views belong
# to the same room, even when an old shortcut save still has several picks.
static func hall(g) -> int:
	var c = g.clone_growth
	var remaining: int = c.pending - int(not c.vault.climbing)
	return posmod(int(g.tower_floor()/g.TOWER_SPAN)-1-maxi(0,remaining),6)

static func field(g) -> int:
	return posmod(int(g.tower_floor()/g.TOWER_SPAN)-1,6)

static func backdrop(g,zone: int,time: float):
	var src := Rect2((zone%2)*1280,int(zone/2)*720,1280,720)
	g.draw_texture_rect_region(ATLAS,Rect2(0,0,1280,720),src)
	if not g.options84.skill_fx or g.options84.particles <= 0: return
	for i in 18:
		var t := fposmod(time*0.14+i*0.37,1)
		var p := Vector2(52+posmod(i*263+i*i*13,1170)+sin(t*5+i)*38,610-t*470)
		p = p.snapped(Vector2(4,4))
		var c := Color(LIGHT[zone],sin(t*PI)*0.68)
		match zone:
			SEA:
				g.draw_rect(Rect2(p,Vector2(8,8)),c,false,2)
			DREAM:
				p.y = snappedf(120+t*480,4)
				g.draw_rect(Rect2(p,Vector2(8,4)),c)
				g.draw_rect(Rect2(p+Vector2(4,4),Vector2(4,4)),c)
			PORT:
				p.x = 1380-t*1500
				p.y = 110+posmod(i*47,440)+15*sin(i+t*6)
				g.draw_line(p,p+Vector2(52,0),Color(c,c.a*0.42),2)
			LIBRARY:
				g.draw_rect(Rect2(p,Vector2(8,11)),c)
				g.draw_line(p+Vector2(1,4),p+Vector2(6,4),STONE[zone],1)
			ECLIPSE:
				g.draw_rect(Rect2(p,Vector2(4,8)),c)
			CLOCK: g.MoonUI.glint(g,p,3+i%4,c)
