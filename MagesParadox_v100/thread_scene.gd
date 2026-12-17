extends RefCounted

# Pixel silhouettes shared by the staircase, field clues and recovered messages.
const SKY := preload("res://sanctuary_region.gd")
const NIGHT := Color("14132c")
const GOLD := Color("ffe396")
const MINT := Color("8bffe5")
const RED := Color("ff5966")
const COLORS := {"a":Color("633248"),"c":Color("de8051"),"s":Color("ee996b"),"l":Color("267375"),"u":Color("f77f87"),"#":NIGHT,"r":RED,"o":Color("a13259"),"h":Color("a05a4b"),"f":Color("ffcc93"),"w":Color("fff8da"),"t":MINT,"b":Color("31848e"),"p":Color("714b99"),"v":Color("bc82df"),"y":GOLD}
const CHILD := [
	"........#####.......",
	".......#ahhch#......",
	"......#ahcchha#.....",
	"......#aahhha#......",
	".......#rrry#.......",
	".....##ahhhh##......",
	"....#ahhccchhh#.....",
	"...#ahhchhhhchh#....",
	"..#ahchhhhhhfhch#...",
	"..#ahhhahhhfffhh#...",
	"..#ahhaahhfffffh#...",
	"..#ahaahfsffffsf#...",
	"..#aaahff##fff#f#...",
	"..#aafsff#wfffwf#...",
	"...#asfffssfffss#...",
	"....##ssffffffs#....",
	".....#orrruuur#.....",
	"...##rrroorrry#.....",
	"..#rrro#lbttwwb#....",
	".#uroo#lblbttwtb#...",
	"#rrro#lbb#lttbtbf#..",
	".#ro#bsff#yyyyyl#...",
	"..###l#ff#bbbybl#...",
	"....#ll##btbtbtl#...",
	"...#llbbttbtbtbtb#..",
	"...#lbttbtbtbtbbl#..",
	"...##yyyyyyyyyyl##..",
	".....###aa##aa##....",
	"......#aoo##aoo#....",
	"......####.#####...."
]

static func mage(g,p: Vector2,s: int,flip := false,past := false):
	var scale := s*0.041
	var feet := p+Vector2(0,7*s)
	var tint: Color = Color("c7c7ff") if past else g.skins.tint(g)
	if not past and s>=5: g.skins.Orbit.draw(g,feet,scale,g.meta.skin)
	g.gait.draw(g,feet,scale,tint,g.gait.IDLE,flip,g.gait.SIDE)
	if not past: g.skins.tailor.draw(g,feet,scale,g.meta.skin,null,false,0,flip)
	if not past and s>=5: g.skins.charm(g,feet,scale,g.meta.skin)

const CRYSTAL := ["....#....","...#w#...","..#wvv#..",".#wvvvp#.","#wvvvppp#",".#vvppp#.","..#vpp#..","...#p#...","....#...."]
const SCARF := [".#######.","#rrrrrrr#","#r#####r#","#rrrorr#.","#orrrr#..",".##rrro#.","...#ror#.","..#rro#..","..#r#r#.."]
const KNOT := ["..#####..",".#ywwwy#.","#yw###wy#","#y#...#y#","#y#.###y#","#yw#rywy#",".#yyrry#.","..##yy#..","...#y#..."]
const QUILL := [".....####","....#wtw#","...#wtt#.","..#wtw#..","..#tw#...","..#y#....",".#y#.....","#y#......","##......."]
const BOOK := [".........","####.####","#www#www#","#wyw#wyw#","#www#www#","#wyw#wyw#","#www#www#","#ooo#ooo#",".#######."]

static func sprite(d,rows: Array,p: Vector2,s: int,flip := false):
	var origin := (p-Vector2(rows[0].length(),rows.size())*s*0.5).round()
	for y in rows.size():
		var row: String = rows[y]
		var x := 0
		while x < row.length():
			var k := x+1
			while k<row.length() and row[k]==row[x]: k+=1
			if row[x]!=".":
				var col := row.length()-k if flip else x
				d.draw_rect(Rect2(origin+Vector2(col,y)*s,Vector2(k-x,1)*s),COLORS[row[x]])
			x=k

static func clue(start: int,other: bool) -> Array:
	if start<121: return SCARF if other else CRYSTAL
	if start<151: return KNOT
	return BOOK if other else QUILL

static func draw(g,p: Vector2,zone: int,time: float,answer := false):
	var t := time if g.options84.skill_fx else 0.0
	var area := Rect2(p-Vector2(182,60),Vector2(364,120))
	g.draw_rect(area.grow(3),NIGHT)
	g.draw_texture_rect_region(SKY.ATLAS,area,Rect2((zone%2)*1280+276,int(zone/2)*720,728,240))
	g.draw_rect(area,Color("110f3244"))
	g.draw_rect(Rect2(p+Vector2(-182,46),Vector2(364,14)),NIGHT)
	g.draw_rect(Rect2(p+Vector2(-182,46),Vector2(364,3)),SKY.LIGHT[zone])
	var child := p+Vector2(-99,14)
	var teacher := p+Vector2(98,14)
	var bob := roundi(sin(t*3))*2
	if zone>=3:
		for j in 46:
			var u := j/45.0
			var sag := roundi(sin(u*PI)*(3 if answer else 10+bob))
			g.draw_rect(Rect2(child+Vector2(8+4*j,10+sag),Vector2(4,4)),GOLD)
	sprite(g,CHILD,child,2)
	mage(g,teacher,4,true)
	if zone==2:
		sprite(g,SCARF,p+Vector2(0,18+bob),4)
	elif zone==3:
		sprite(g,KNOT,p+Vector2(0,22+bob),4)
	elif zone==4:
		sprite(g,BOOK,p+Vector2(0,24),4)
		sprite(g,QUILL,p+Vector2(14+bob,-2),3)
	else:
		var phase := fposmod(t,2.4)/2.4
		var u := 1.0-phase if answer else phase
		g.MoonUI.glint(g,child.lerp(teacher,u)-Vector2(0,12),9,GOLD if answer else MINT)
		if answer: g.MoonUI.glint(g,child-Vector2(0,43),8,GOLD)
