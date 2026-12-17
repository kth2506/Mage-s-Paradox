extends RefCounted

# Cosmetic only. Combat owns all hit timing, targeting and trait execution.
enum {MOON, MIRROR, STAR, MAPLE, ICE, BLOOM, BOOK, DRAGON, COIN, GEM,
	FLAME, FROST, BOLT, SPORE, SUN, BAT, TIDE, CLAW, TWIN, CLOCK}
const FLARE := 0.32
const COLORS := [
	"ffcd61","bc9bff","75ffe9","ff7746","77d6ff","ff89aa","ffdd83","74eeff","ffba4c","5bf6da",
	"ff7427","9ddfff","ffe85c","ff6994","ffc795","bb71fc","ff985b","acff7b","7de7ff","f9bb71"]
const EDGES := [
	"fff4d1","76ffec","ffde65","ffd568","e7ffff","6bf8af","ff8e56","da94ff","ffed9a","ae91ff",
	"fff785","e2faff","fffdb1","c291ff","ffefb0","f699d1","74edff","ffdf6a","ffbee6","8afff0"]
# Individual projectiles for the final forms, in journal order.
const GLYPHS := [
	["....gggg..","..ggwwg...","..gwwg..g.",".gwwg..gwg","agwg....g.","agwg......","agwwg.....",".agwwgg..g","..agwwwwg.","....aaaa.."],
	[".....m.....","....mwm....","...mbwbm...","..mbwlbbm..",".mbwlvlbbm.","mbwlvpvlbbm",".tbblvlbmt.","..tbbwlmt..","...tbwmt...","....tmt....",".....t....."],
	["....g....","...gwg...","...gwg...","gggwwwggg",".gwfmfwg.","..gwfwg..","..gwgwg..",".gwg.gwg.",".gg...gg."],
	[".....r.....","....rgr....",".r..rgr..r.",".raragaaar.","..ragggar..","ragaggagagr",".raaaaaaar.","..ooagaoo..","..rr.a.rr..",".....o....."],
	["..b..w..b..","..wb.w.bw..","bbwbwwbwwbb","..bwmwmwb..","...wmfmw...","bwwwwfwwwwb","...wmfmw...","..bwmwmwb..","bbwwbwbwwbb","..wb.w.bw..","..b..w..b.."],
	["...rhr...","..rwwhr..","rrrwhhrrr","hwhrgrhwh","rwrgwgrwr","rhhrgrhhr",".rrwwhrr.","..mrhrm..",".mmmtmmm."],
	["g.......g","gww...wwg","gawwgwwag","gwwagawwg","gawwgwwag","gwwagawwg","ggwwgwwgg","..ggggg..","....r...."],
	[".....m.....","....bwm....","b...bwm...b","mbbbwwwbbbm",".mbwfgfwbm.","..bwwgwwb..","..bwgggwb..",".bwg...gwb.","bm.......mb"],
	["...aaaa...","..agwwga..",".agggggga.","agggwwggga","aggwggwgga","aggwggwgga","agggwwggga",".agggggga.","..agggga..","...aaaa..."],
	["....w....","...mwb...","..mwwbb..",".mwmbbbb.","mwwmmbbbb","tmmwtbbbt",".tmmbbbt.","..tbbbt..","...tbt...","....t...."],
	["....r....","....ar...","..r.agr..","..raggr.r",".ragwgar.","raggwwgar","ragwwwgar","raggwggar",".raaagar.","...rrr..."],
	["....b....","...bwb...","..bwmwb..",".bwmwmwb.","bwbwwwbwb","bbmwwwmbb",".bbmmmbb.","..bwwwb..","...btb...","....b...."],
	[".....gggg","....gwwg.","...gwwg..","..gwwg...",".gwwggggg","ggggwwgg.","...gwgg..","..gwgg...",".gwg.....","gg......."],
	["...sss...","..rhwwr..",".rwrrrwr.","rwrrwrrwr","rrrwwwrrr","sssssssss","..wwwww..","..wkwkw..","...lwl..."],
	["....g....",".g..w..g.","..gwgwg..","..gwwwg..","gwgwwwgwg","..gwwwg..","..gwgwg..",".g..w..g.","....g...."],
	["p.........p","vp..p.p..pv","vlpvvlvvplv","pvvrvvvrvvp",".ppvwwwvpp.","..p.vvv.p..",".....p....."],
	["....wwww..","..wmmbbmw.",".wmbb..bm.","wmbb..r...","wmb..wgr..","wmbbwgr...","bwmmbbbbwm",".bbwwwwwb.","..bbbbbb.."],
	["..m...m..",".mw...wm.","mwbb.bbwm","mwwb.bwwm",".mwwgwwm.","..ggwgg..","...mwm...","....b...."],
	["..b.....h..",".bwb...hwh.","bwfwbhhwfwh",".bwb..hhwh.","..b..m..h..","....mwm....",".....m....."],
	["....ggg....","..ggwwwgg..",".gwwwawwwg.",".gwwwawwwg.","gwwwwawwwwg","gwwwwdggwwg","gwwwmwwwwwg",".gwwwwwwwg.",".agwwwwwga.","..aagggaa..","....aaa...."]
]

static func glyph(g,kind:int,p:Vector2,size:float,opacity:=1.0):
	g.seal_art.tile(g.draw_target,"pet_spell_%d"%kind,GLYPHS[kind],p.round(),size,Color(Color.WHITE,opacity))

static func path(kind:int,a:Vector2,b:Vector2,t:float) -> Vector2:
	var p:=a.lerp(b,t)
	var arc:=sin(PI*t)
	match kind:
		MOON,BOOK,COIN,SUN: p.y-=minf(61,a.distance_to(b)*0.28)*arc
		MIRROR,STAR,TWIN,BAT: p+=a.direction_to(b).orthogonal()*sin(TAU*t)*arc*22
		MAPLE,BLOOM,SPORE: p.y-=arc*(26+13*sin(t*TAU))
		ICE,FROST,TIDE: p.y+=sin(TAU*t)*12
		BOLT,CLAW: p.y+=roundf(sin(19*t)*arc)*10
		DRAGON,FLAME: p.y-=arc*38*(2*t)
		CLOCK: p.y-=arc*19
	return p.round()

static func charge(g,kind:int,origin:Vector2,u:float):
	var tone:=Color(COLORS[kind])
	for i in 4:
		var ray:=Vector2.from_angle(i*PI/2+u)
		g.MoonUI.glint(g,origin+ray*(27-21*u),3+2*u,Color(tone,u))

static func shot(g,kind:int,a:Vector2,b:Vector2,u:float,charged:bool):
	var d=g.draw_target
	var head:=path(kind,a,b,u)
	var power:=1.2 if charged else 1.0
	var tone:=Color(COLORS[kind])
	var edge:=Color(EDGES[kind])
	if g.options84.glow:
		g.seal_art.glow(g,head,tone,60.0*power)
	if g.options84.particles>0:
		var last:=head
		var limit:=minf(0.43,84/maxf(1,a.distance_to(b)))
		for j in range(1,12):
			var f:=float(j)/11
			var t:=maxf(0,u-limit*f)
			var tail:=path(kind,a,b,t)
			var offset:=a.direction_to(b).orthogonal()*(7*sin(t*14)*sin(PI*f))
			if kind in [MIRROR,TWIN,CLAW,TIDE]:
				d.draw_line(last-offset,tail-offset,Color(edge,(1-f)*0.86),4*power)
			d.draw_line(last,tail,Color(tone,0.7*(1-f)),ceilf((9-7*f)*power))
			d.draw_line(last,tail,Color(Color.WHITE,0.85*(1-f)),3)
			if j%3==0 and t>0:
				var pos:=tail+Vector2.from_angle(1.8*j+u*6)*f*16
				if kind in [MAPLE,BLOOM,STAR,SPORE,COIN,FLAME]: glyph(g,kind,pos,1.0,1.0-f*0.82)
				else: g.MoonUI.glint(g,pos,4,Color(edge,1-f*0.65))
			last=tail
			if t<=0: break
	if charged or kind in [MIRROR,TWIN,DRAGON]:
		for sign_x in [-1,1]:
			var satellite: Vector2=head+Vector2.from_angle(u*TAU)*Vector2(18,13)*power*sign_x
			g.MoonUI.glint(g,satellite,6*power,edge)
	glyph(g,kind,head,2.2*power)

static func burst(g,kind:int,at:Vector2,t:float,charged:bool):
	var d=g.draw_target
	t=clampf(t,0,1)
	var tone:=Color(COLORS[kind])
	var edge:=Color(EDGES[kind])
	var fade:=1.0-t*t
	var size:=1.28 if charged else 1.0
	var radius:=size*(11+33*sqrt(t))
	var accent:=Color(edge,fade)
	var ink:=Color(tone,fade)
	if g.options84.glow:
		var half:=Vector2.ONE*radius*1.6
		d.draw_texture_rect(g.GLOW_ART,Rect2(at-half,half*2),false,Color(tone,0.52*fade))
	if t<0.31: g.MoonUI.glint(g,at,23*size*(1-t/0.31),Color.WHITE)
	match kind:
		MOON,MIRROR:
			for i in (2 if kind==MIRROR else 3):
				var a:=TAU*i/(2 if kind==MIRROR else 3)+t*1.4
				var prev:Vector2=at+Vector2.from_angle(a)*radius
				for j in range(1,10):
					var p:=at+Vector2.from_angle(a+j*0.18)*radius
					d.draw_line(prev.round(),p.round(),ink,1+6*sin(j*PI/10))
					prev=p
				glyph(g,kind,prev,1.15,fade)
		MAPLE:
			for side in [-1,1]:
				var slash:=Vector2(1,side*0.74)*radius
				d.draw_line(at-slash,at+slash,ink,5)
				d.draw_line(at-slash*0.7,at+slash*0.7,accent,2)
				glyph(g,kind,at+slash*0.82,1.4,fade)
		ICE,GEM,FROST:
			for i in range(-2,3):
				var start:=at+Vector2(i*radius*0.43,16)
				var h:float=(1.0-0.18*abs(i))*radius*1.85
				var tip:=start+Vector2(i*8,-h)
				var mid:=start+Vector2(i*5,-0.5*h)
				d.draw_colored_polygon(PackedVector2Array([start,mid-Vector2(7,0),tip,mid+Vector2(7,0)]),ink)
				d.draw_line(mid-Vector2(4,0),tip,accent,3)
		BOLT,CLAW:
			for side in [-1,1]:
				var last:=at
				for j in range(1,8):
					var p:=at+Vector2(side*j*2+sin(j*7+floorf(t*6))*10,-j*11)
					d.draw_line(last,p,ink,6)
					d.draw_line(last,p,Color(Color.WHITE,fade),2)
					last=p
		DRAGON,FLAME,SUN:
			for i in 9:
				var ray:=Vector2.from_angle(TAU*i/9+t*0.4)
				d.draw_line(at+ray*radius*0.36,at+ray*radius,ink,6)
				g.MoonUI.glint(g,at+ray*radius,6*fade,accent)
		TIDE,TWIN,BAT:
			for i in 2:
				var span:=radius*(1-0.35*i)
				var pivot:=at-Vector2(0,i*9)
				for j in 18:
					var p:=pivot+Vector2.from_angle(j*TAU/18+t*2)*Vector2(span,span*0.53)
					d.draw_rect(Rect2(p.round(),Vector2(5,4)),accent if i else ink)
		BOOK:
			for side in [-1,1]:
				var spine:=at+Vector2(0,radius*0.4)
				for i in 3:
					var tip:=at+Vector2(side*radius*(0.95-0.14*i),-radius*(0.02+i*0.25))
					var top:=Vector2(0,-radius*0.55)
					d.draw_colored_polygon(PackedVector2Array([spine,tip,tip+top,spine+top]),ink if i%2==0 else accent)
					d.draw_line(spine+top,tip+top,Color(Color.WHITE,fade),2)
		CLOCK:
			for i in 12:
				var hand:=Vector2.from_angle(TAU*i/12.0)
				d.draw_line(at+hand*radius*0.8,at+hand*radius,accent,3 if i%3 else 5)
			for angle in [t*TAU,t*PI-1]:
				d.draw_line(at,at+Vector2.from_angle(angle)*radius*0.72,ink,3)
		_:
			for i in 6:
				var p:=at+Vector2.from_angle(i*TAU/6+1.8*t)*radius
				glyph(g,kind,p,1.35*size,fade)
	if g.options84.particles>0:
		for i in 8:
			var p:=at+Vector2.from_angle(i*2.4)*radius*(1.12+0.27*(i%2))
			d.draw_rect(Rect2(p.round(),Vector2(4,4)),accent)
