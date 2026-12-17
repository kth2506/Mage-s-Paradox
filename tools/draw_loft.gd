extends SceneTree
# Run from the Godot project with godot --headless --script ../tools/draw_loft.gd
# One logical pixel is four game pixels. The flames, stars and pets are live.
var img := Image.create(320,180,false,Image.FORMAT_RGBA8)
var rng := RandomNumberGenerator.new()
var colors := {}
const INK := "1d1329"
const EDGE := "412239"
const WOOD := "783944"
const LIGHT := "ac5647"
const GOLD := "ffa755"
const PALE := "ffe698"
const LEAVES := ["19303e","255052","348067","72aa68","b3c873"]

func box(x:int,y:int,w:int,h:int,c:String):
	if not colors.has(c): colors[c]=Color(c)
	img.fill_rect(Rect2i(x,y,w,h),colors[c])

func line(x:int,y:int,a:int,b:int,c:String,w:=1):
	var n:=maxi(1,maxi(absi(a),absi(b)))
	for i in n+1: box(x+roundi(float(a*i)/n),y+roundi(float(b*i)/n),w,w,c)

func oval(x:int,y:int,w:int,h:int,c:String):
	for i in range(-h,h+1):
		var a:=roundi(w*sqrt(1.0-pow(i/float(h),2)))
		box(x-a,y+i,2*a+1,1,c)

func shine(x:int,y:int,c:String):
	box(x-1,y,3,1,c)
	box(x,y-2,1,5,c)

func light(x:int,y:int,w:int,h:int,col:String,strength:float):
	var shade := Color(col)
	for j in range(maxi(0,y-h),mini(180,y+h)):
		for i in range(maxi(0,x-w),mini(320,x+w)):
			var d:=Vector2(float(i-x)/w,float(j-y)/h).length()
			if d<1:
				var base:=img.get_pixel(i,j)
				var add:=shade*strength*pow(1-d,2)
				img.set_pixel(i,j,Color(base.r+add.r,base.g+add.g,base.b+add.b))

func shelf(x:int,y:int,w:int):
	box(x-1,y-1,w+2,6,INK)
	box(x,y,w,4,EDGE)
	box(x,y,w,2,WOOD)
	box(x+1,y,w-2,1,LIGHT)
	for i in range(x+3,x+w-4,13): box(i,y+1,3,1,"934039")

func walls():
	img.fill(Color(INK))
	for y in range(0,93,6):
		for x in range(-10 if y%12 else 0,320,18):
			box(x,y,17,5,["392039","342039","41233b","39213d"][rng.randi_range(0,3)])
			box(x+1,y,14,1,"492741")
	for side in [0,1]:
		for i in 110:
			var x:int=319-i if side else i
			var top:=64-int(i*0.71)
			box(x,0,1,top+13,"27162f")
			for j in 4: box(x,top-20*j,1,15,"331b34")
			box(x,top+1,1,10,INK)
			box(x,top+3,1,5,WOOD)
			box(x,top+6,1,2,EDGE)
			box(x,top+2,1,1,LIGHT)
		for x in ([4,34,106] if not side else [307,277,205]):
			var start:=maxi(0,70-int(mini(x,319-x)*0.71))
			box(x-2,start,12,93-start,INK)
			box(x,start,8,93-start,EDGE)
			box(x+1,start,3,93-start,WOOD)
			for y in [start+7,75]:
				box(x-1,y,10,4,INK)
				box(x,y+1,8,1,"9c5a4a")
			for j in 4: box(x+2,rng.randi_range(start,88),1,4,EDGE)
	shelf(0,89,320)
	for i in 11:
		var y:=94+i*8
		for x in range(-rng.randi_range(12,62),320,61):
			box(x,y,60,7,["623044","54283d","5d2b40","682e40"][rng.randi_range(0,3)])
			box(x+2,y,57,1,"7e3843")
			for n in 6: box(x+rng.randi_range(1,46),y+rng.randi_range(1,6),rng.randi_range(1,13),1,"50243a" if n%2 else "743344")
			for nail in [2,57]: box(x+nail,y+3,1,1,"39203a")

func window():
	for i in 7:
		var c:String=[INK,"683142",LIGHT,EDGE,"bb604e","46223b",INK][i]
		oval(160,47,46-i,46-i,c)
		box(114+i,47,93-i*2,37,c)
	for y in range(9,82):
		var w:=39 if y>=48 else int(sqrt(39*39-(y-48)*(y-48)))
		box(160-w,y,2*w+1,1,["20194d","2d2160","402e84","5743a7","7751bd","b570c8","f794aa"][int((y-9)/11)])
	for i in 82:
		var p:=Vector2i(rng.randi_range(-36,36),rng.randi_range(-36,17))
		if p.length()<37: box(160+p.x,48+p.y,1,1,"ebbdff" if i%3 else "9383e2")
	for pt in [Vector2i(140,34),Vector2i(176,26),Vector2i(151,19),Vector2i(191,40)]: shine(pt.x,pt.y,"fff8e3")
	oval(161,32,10,10,"ffe1b3")
	oval(161,32,9,9,"fff6c9")
	oval(165,29,8,8,"56439b")
	light(159,32,21,21,"ffd2ff",0.41)
	for i in range(13):
		var x:=rng.randi_range(128,190)
		var y:=rng.randi_range(49,65)
		oval(x,y,6,2,"a272cd")
		box(x-6,y,13,3,"865cc0")
	for x in range(121,200):
		var h:=int(56+absf(x-163)*0.23+sin(x*0.26)*3+sin(x*0.16)*4)
		box(x,h,1,82-h,"553e94")
		h=int(66+sin(x*0.22)*3)
		box(x,h,1,82-h,"352965")
		h=rng.randi_range(69,78)
		box(x,h,1,82-h,"28204d")
	# The tower, visible across the valley.
	box(174,52,9,23,"2c225a")
	for j in 7: box(178-j,40+j*2,1+j*2,2,"302461")
	box(178,37,1,6,"544188")
	for h in [54,61]:
		box(173,h,11,1,"544188")
		for x in [176,180]: box(x,h+2,1,2,PALE)
	for x in [142,187]:
		box(x-2,15 if x==142 else 24,3,65 if x==142 else 57,INK)
		box(x,16 if x==142 else 25,1,64 if x==142 else 56,"916093")
	box(120,45,80,3,INK)
	box(120,45,80,1,"97547e")
	for side in [-1,1]:
		for j in 60:
			var x:int=160+side*37
			var w:=int(5+9*pow(absf(j-40)/40.0,1.5))
			box(x-w if side==1 else x-3,24+j,w+4,1,"411f4b")
			box(x-w+1 if side==1 else x-2,24+j,w+2,1,"773465")
			for k in range(0,w,5): box(x-side*k,24+j,2,1,"9c4665" if k%2 else "582451")
		box(160+35*side-5,63,11,3,"ed874e")
		box(160+35*side-5,63,11,1,PALE)
	shelf(112,81,97)
	for x in [119,193]: box(x,85,7,6,EDGE)
	light(160,63,69,86,"7569ff",0.46)

func book(x:int,y:int,w:int,h:int,c:String):
	box(x,y-h,w,h,c)
	box(x,y-h,1,h,"412343")
	box(x+1,y-h,w-1,1,"c68177")
	box(x+1,y-3,w-1,1,"dc966a")
	if w>=5:
		box(x+1,y-h+3,w-1,1,GOLD)
		box(x+2,y-6,1,2,PALE)

func stack(x:int,y:int,n:int):
	for i in n:
		var c:String=["84324c","276264","845189","b55942"][i%4]
		box(x,y-4,16,4,c)
		box(x+2,y-3,13,2,"c99475")
		box(x+4,y-2,1,4,"df5946")
		y-=4
		x+=rng.randi_range(-3,1)

func flask(x:int,y:int,c:String):
	oval(x,y-4,4,4,INK)
	oval(x,y-4,3,3,"69547c")
	oval(x,y-3,3,2,c)
	box(x-1,y-9,3,4,"9472a3")
	box(x-2,y-10,5,2,"be6c4b")
	box(x-2,y-6,1,2,"ffecd9")
	box(x-1,y-3,3,1,"ffdda4")
	light(x,y-3,14,14,c,0.6)

func bookcase():
	box(43,26,63,66,INK)
	for j in 3:
		var y:=45+j*19
		box(47,y-16,55,16,"301731")
		var x:=48
		var special:=rng.randi_range(1,3)
		for k in 14:
			if k==special:
				if j==1: stack(x,y,3)
				else: flask(x+5,y,["4ac4b9","ffc85c","ff646c"][j])
				x+=18 if j==1 else 11
			var w:=rng.randi_range(3,6)
			if x+w>=102: break
			book(x,y,w,rng.randi_range(8,14),["ac4a4f","674269","a56146","327076","81334e","415282"][rng.randi_range(0,5)])
			x+=w
		shelf(44,y,61)
	shelf(41,24,67)
	for x in [44,101]:
		box(x,28,4,61,EDGE)
		box(x+1,28,1,58,LIGHT)
	shelf(41,88,67)
	stack(84,24,3)

func hearth():
	box(219,0,49,89,INK)
	for j in 15:
		for x in range(220,267,12):
			box(x,j*6,11,5,["553043","673541","52283c","6b3742"][rng.randi_range(0,3)])
			box(x,j*6,10,1,WOOD)
	for i in range(5):
		oval(243,76,24-i*2,21-i*2,[INK,"74404a","b56450","562c3a",INK][i])
		box(219+2*i,76,49-4*i,17,[INK,"74404a","b56450","562c3a",INK][i])
	box(227,88,33,4,"af3828")
	for j in 23: oval(rng.randi_range(228,258),rng.randi_range(87,90),1,1,["db592a",GOLD,"c04827"][j%3])
	for x in [219,260]:
		for y in [75,81,87]: shelf(x,y,8)
	shelf(213,51,61)
	shelf(211,92,65)
	for y in [51,92]: box(216,y,56,1,"de8652")
	# A small wood clock on the mantel.
	oval(243,40,9,9,INK)
	box(234,40,19,10,INK)
	oval(243,40,7,7,"cd7342")
	oval(243,40,6,6,"ffda8b")
	line(243,40,0,-4,EDGE)
	line(243,40,3,2,EDGE)
	box(242,39,2,2,WOOD)
	shelf(232,48,23)
	for x in [222,228,260,265]:
		var h:=10 if x%2 else 7
		box(x,51-h,3,h,"eba555")
		box(x,51-h,1,h,PALE)
		oval(x+1,48-h,1,2,PALE)
		light(x+1,48-h,16,17,GOLD,0.65)
	light(244,85,82,68,"ff6b22",0.85)

func vine(x:int,y:int,n:int):
	for i in n:
		var side:=1 if i%2 else -1
		box(x,y,1,4,LEAVES[1])
		var w:=rng.randi_range(2,5)
		var a:=x if side==1 else x-w
		box(a,y,w,3,LEAVES[1])
		box(a+1,y,w-1,2,LEAVES[2])
		box(a+1,y,w-2,1,LEAVES[3])
		box(x+side*w,y+2,1,2,LEAVES[2])
		x+=rng.randi_range(-1,1)
		y+=3

func plant(x:int,y:int,n:int):
	for i in n:
		var dx:=rng.randi_range(-8,8)
		var dy:=rng.randi_range(7,17)
		line(x,y-4,dx,-dy,LEAVES[2])
		var a:=x+dx
		var b:=y-4-dy
		oval(a,b,3,4,LEAVES[0])
		oval(a,b-1,3,3,LEAVES[1+i%2])
		line(a,b+1,signi(dx)*2,-5,LEAVES[3])
		if i%4==0: shine(a,b,["ff8791","ffd872"][int(i/4)%2])
	box(x-5,y-8,11,8,WOOD)
	box(x-4,y-7,8,6,LIGHT)
	box(x-6,y-10,13,3,"da6e48")
	box(x-6,y-10,12,1,GOLD)
	box(x-4,y-4,8,1,"ec8953")

func lantern(x:int,y:int):
	box(x,0,1,y,INK)
	for i in range(4,y,5): box(x-1,i,3,1,"aa5a49")
	oval(x,y,6,7,INK)
	oval(x,y,5,6,"ff6a27")
	oval(x,y+1,4,5,GOLD)
	oval(x,y+1,2,4,"fff8b2")
	for k in [-1,1]:
		box(x+3*k,y-5,1,11,WOOD)
		box(x-4,y+k*6,9,2,EDGE)
		box(x-3,y+k*6,7,1,GOLD)
	box(x-1,y+8,3,3,LIGHT)
	light(x,y,41,44,"ff9031",0.78)

func mat(x:int,y:int,w:int,h:int):
	for i in 7:
		oval(x,y,w-3*i,h-i,["28162d","8a404e","e58c56","943e50","78304b","c66450","8d3752"][i])
	for j in 32:
		var dx:=roundi((w-10)*cos(TAU*j/32))
		var dy:=roundi((h-3)*sin(TAU*j/32))
		box(x+dx-1,y+dy,3,1,"ffc472")
	for i in 4:
		line(x-30+i,y,30,-12,"a64652")
		line(x+30-i,y,-30,-12,"a64652")
		line(x-30+i,y,30,12,"a64652")
		line(x+30-i,y,-30,12,"a64652")
	for k in [-1,1]:
		for a in [40,56,70]: shine(x+k*a,y,"c0625b")
	light(x,y,w,2*h,"e45835",0.18)

func cushion(x:int,y:int,c:String):
	oval(x,y+2,18,5,INK)
	oval(x,y,17,6,"572844")
	oval(x,y-1,17,5,c)
	oval(x,y-2,14,3,"ae6574")
	for side in [-1,1]:
		box(x+15*side,y,2,5,GOLD)
		box(x+14*side,y,2,1,PALE)

func _initialize():
	rng.seed=9014
	walls()
	window()
	bookcase()
	hearth()
	shelf(16,93,24)
	plant(28,93,9)
	plant(54,24,11)
	plant(194,81,7)
	plant(287,90,12)
	vine(50,17,8)
	vine(56,18,5)
	vine(111,0,12)
	vine(115,2,8)
	vine(201,3,6)
	vine(209,0,10)
	vine(290,55,10)
	lantern(75,12)
	lantern(115,47)
	lantern(203,39)
	lantern(284,45)
	stack(131,81,2)
	flask(177,81,"71e4fc")
	stack(275,101,4)
	stack(40,107,3)
	cushion(67,99,"aa4a5e")
	cushion(282,129,"a54f65")
	cushion(31,139,"82396c")
	mat(155,124,92,28)
	light(147,89,84,75,"6c55dc",0.26)
	light(236,97,94,60,"ff812e",0.44)
	# A scattering of books, a brass food bowl and a ball of yarn.
	oval(252,145,11,3,INK)
	oval(252,142,9,4,LIGHT)
	oval(252,141,9,3,GOLD)
	oval(252,141,7,2,WOOD)
	for i in 8: box(246+rng.randi_range(0,10),rng.randi_range(139,141),2,1,"d77843")
	for x in [74,79]: line(x,143,6,1,"ec6d6f")
	oval(72,143,4,4,"dc5a6a")
	for k in 3: line(69+k,143+k,4,-3,"ff9b78")
	stack(293,151,3)
	plant(14,154,12)
	plant(309,147,12)
	for y in 180:
		for x in 320:
			var v:=clampf((absf(x-160)-93)/70,0,1)*0.46+smoothstep(142,178,y)*0.86
			img.set_pixel(x,y,img.get_pixel(x,y).lerp(Color("130f23"),minf(0.95,v)))
	img.resize(1280,720,Image.INTERPOLATE_NEAREST)
	quit(img.save_png("res://art/reboot100/pet-loft.png"))
