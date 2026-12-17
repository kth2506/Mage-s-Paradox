extends SceneTree
# From the Godot project run godot --headless --script ../tools/draw_sanctuary.gd
# Palette indices 0..4 masonry, 5..8 sky, 9..12 local light, 13..15 brass.
const PALETTES := [
	"10152c 14253e 1d3651 254560 416485 191c50 263782 3061ac 41aecb 177792 39b6ba 78e6db e4fff5",
	"170f25 29182d 3c2233 502f3c 76504b 251430 45213c 793440 b9533c 894228 d77732 ffbb50 fff2ad",
	"190f33 281942 392355 492c69 67418c 321958 552a86 9044a2 d478ba 933886 ca50a0 ff97ca ffe4ed",
	"1d162f 302039 492f40 5c3943 825047 504283 986196 e98b89 ffc785 973d4c cf5654 ffaa65 fff2b5",
	"0b1221 112034 192f3d 203d49 365561 102433 124046 196153 37996b 277665 4abc81 98ed9b eaffe0",
	"0d0a21 19132f 241c3e 32264a 4b3455 191032 3d1947 792453 c13c56 902042 d33546 ff6841 ffc576"
]
var img: Image
var colors: Array[Color] = []
var rng := RandomNumberGenerator.new()
var zone: int

func _initialize():
	var atlas := Image.create(640,540,false,Image.FORMAT_RGBA8)
	var bases := Image.create(288,36,false,Image.FORMAT_RGBA8)
	for i in 6:
		zone = i
		rng.seed = 301+i
		colors.clear()
		for code in (PALETTES[i]+" 915344 e7a95b ffe3a0").split(" "): colors.append(Color(code))
		img = Image.create(320,180,false,Image.FORMAT_RGBA8)
		sky()
		floor_tiles()
		frame()
		atlas.blit_rect(img,Rect2i(0,0,320,180),Vector2i(320*(i%2),180*int(i/2)))
		img = Image.create(48,36,false,Image.FORMAT_RGBA8)
		pedestal()
		bases.blit_rect(img,Rect2i(0,0,48,36),Vector2i(i*48,0))
	# Bake at native resolution to keep the UI's linear sampler off the pixel edges.
	atlas.resize(2560,2160,Image.INTERPOLATE_NEAREST)
	bases.resize(864,108,Image.INTERPOLATE_NEAREST)
	var err := atlas.save_png("res://art/reboot100/sanctuary-regions.png")
	var other := bases.save_png("res://art/reboot100/sanctuary-bases.png")
	quit(0 if err == OK and other == OK else 1)

func box(x:int,y:int,w:int,h:int,c:int):
	img.fill_rect(Rect2i(x,y,w,h),colors[c])

func dot(x:int,y:int,c:int):
	box(x,y,1,1,c)

func disc(x:int,y:int,r:int,c:int):
	for j in range(-r,r+1):
		var w := int(sqrt(r*r-j*j+0.4*r))
		box(x-w,y+j,2*w+1,1,c)

func ray(x:int,y:int,a:int,b:int,c:int):
	var n := maxi(1,maxi(absi(a),absi(b)))
	for i in n+1: dot(x+roundi(a*i/float(n)),y+roundi(b*i/float(n)),c)

func star(x:int,y:int,c:int):
	box(x-1,y,3,1,c)
	box(x,y-2,1,5,c)
	dot(x,y,12)

func cloud(x:int,y:int,c:int):
	for i in 6:
		var r := rng.randi_range(2,7)
		disc(x+i*6,y-r,r,c)
	box(x-5,y-4,40,5,c)
	box(x-12,y,51,1,c)

func sky():
	img.fill(colors[0])
	for i in 4: box(0,[0,15,27,37][i],320,16,5+i)
	for i in 80:
		var x: int = rng.randi_range(0,319)
		var y := rng.randi_range(0,36)
		if i%10 == 0: star(x,y,11)
		else: dot(x,y,8 if i%2 else 12)
	if zone in [0,2,3,5]:
		for i in 9: cloud(i*42-22,rng.randi_range(40,49),7 if zone != 3 else 12)
		for x in 320:
			var y := 42+int(3*sin(x*0.19)+4*cos(x*0.055))
			box(x,y,1,20,6)
	match zone:
		0:
			disc(160,22,15,7)
			disc(160,22,12,11)
			disc(160,21,11,12)
			disc(154,20,3,11)
			disc(159,24,2,11)
			for x in [14,80,112,207,252,296]:
				var h := rng.randi_range(9,24)
				box(x-7,44-h,14,h,1)
				box(x-5,42-h,11,3,2)
				box(x+4,44-h,2,h,4)
				box(x-7,44-h,14,2,9)
				for j in 4: disc(x-5+j*3,43-h,2,9)
				box(x-9,40,18,4,1)
				box(x-11,42,22,2,3)
				box(x-4,46-h,2,h-5,3)
				box(x,46-h,1,h-8,2)
				ray(x,43-h,2,-8,1)
				for k in [-1,1]:
					ray(x+2,35-h,k*6,-2,9)
					ray(x+2,35-h,k*4,-4,10)
					ray(x+2,35-h,k*5,2,9)
					dot(x+2+k*5,38-h,9)
			box(0,44,320,18,9)
			for i in 95: box(rng.randi_range(0,319),rng.randi_range(44,61),rng.randi_range(1,15),1,3 if i%3 else 10)
			for i in 14: box(rng.randi_range(144,161),44+i,10+i%6,1,11 if i%3 else 12)
		1:
			for x in range(0,320,16):
				box(x,0,3,60,1)
				box(x,0,1,60,13)
			for x in [38,99,221,282]: gear(x,38,17)
			gear(160,26,25)
			disc(160,26,21,13)
			disc(160,26,19,11)
			disc(160,26,18,0)
			disc(160,26,16,2)
			for i in 12:
				var v := Vector2.UP.rotated(i*PI/6)
				ray(160+roundi(v.x*13),26+roundi(v.y*13),roundi(v.x*3),roundi(v.y*3),15)
			ray(160,26,-9,-5,11)
			ray(160,26,6,-11,12)
			disc(160,26,2,14)
		2:
			for x in [22,54,96,117,203,224,266,298]:
				var y := rng.randi_range(20,37)
				box(x-5,y,11,36,2)
				for j in 11: box(x-int(j/2),y-10+j,j+1,1,5)
				box(x-1,y+3,2,6,11)
				star(x,y-10,12)
			for j in range(-15,16):
				var w := 10-int(absf(j)*0.66)
				box(160-w,23+j,2*w+1,1,11)
				box(160,23+j,w,1,9 if j>0 else 10)
				dot(160-w,23+j,12)
			ray(150,23,10,4,12)
			ray(160,27,10,-4,11)
			ray(160,8,0,19,12)
			star(152,18,12)
			for i in 8: cloud(i*44,56,8)
		3:
			disc(160,28,15,11)
			disc(160,28,12,12)
			for i in 8: cloud(i*48-18,53,8)
			for x in [64,195,274]:
				var y := 25 if x==195 else 32
				for j in range(-8,9):
					var w := int(14*sqrt(1.0-j*j/72.0))
					box(x-w,y+j,w*2+1,1,1)
					box(x-w+1,y+j,w*2-1,1,10 if j<4 else 9)
					if j in [-4,-3,1]: box(x-w+1,y+j,w*2-1,1,15)
					for k in [-1,1]: dot(x+k*int(w*0.5),y+j,13)
				for j in 5: box(x+13,y-5+j*2,5-j,1,9)
				box(x-6,y-6,5,2,12)
				for dx in [-6,6]: box(x+dx,y+4,1,7,1)
				box(x-8,y+10,17,2,0)
				box(x-5,y+12,11,2,3)
				for dx in [-3,0,3]: dot(x+dx,y+11,15)
		4:
			for x in range(0,320,24):
				if x in [144,168]: continue
				shelf(x,0,58)
			for x in [147,159,171]: box(x,0,2,57,1)
			disc(160,25,18,9)
			disc(160,25,17,6)
			for i in 12: star(160+roundi(21*cos(i*PI/6)),25+roundi(21*sin(i*PI/6)),11)
			for j in range(-14,15):
				var top := 20-int(sqrt(absi(j))*1.6)
				box(160+j,top,1,15,13)
				box(160+j,top,1,12,15 if j<0 else 12)
				if absi(j) in range(3,12):
					for k in [3,6,9]: dot(160+j,top+k,13)
			box(159,20,2,14,14)
		5:
			disc(160,23,21,9)
			disc(160,23,18,10)
			disc(160,23,16,11)
			disc(160,23,15,12)
			disc(160,22,14,0)
			for i in 18:
				var x: int = rng.randi_range(0,125)
				if i%2: x = 319-x
				var y := rng.randi_range(20,48)
				for j in 11: box(x-int(j/3),y+j,1+2*int(j/3),40,1)
				box(x,y+11,1,20,9)
			star(172,13,12)

func gear(x:int,y:int,r:int):
	for i in 12:
		var v := Vector2.RIGHT.rotated(i*PI/6)*r
		box(x+roundi(v.x)-3,y+roundi(v.y)-3,6,6,13)
	disc(x,y,r,14)
	disc(x,y,r-2,13)
	disc(x,y,r-5,1)
	for i in 8:
		var v := Vector2.RIGHT.rotated(i*PI/4)*(r-3)
		ray(x,y,roundi(v.x),roundi(v.y),14)
	disc(x,y,4,13)
	disc(x,y,2,0)

func shelf(x:int,y:int,h:int):
	box(x,y,24,h,0)
	for j in range(y+10,y+h,12):
		for k in 7:
			var height := rng.randi_range(5,9)
			var c: int = [3,4,9,13,6][rng.randi_range(0,4)]
			box(x+2+3*k,j-height,2,height,c)
			dot(x+2+3*k,j-2,14)
		box(x,j,24,2,3)
		box(x,j,24,1,13)

func floor_tiles():
	box(0,58,320,122,0)
	var w := 40 if zone==3 else 20
	for row in 10:
		var y := 60+row*13
		for x in range(-w+int(w/2)*(row%2),320,w):
			box(x,y,w-1,12,1)
			box(x+1,y,w-2,11,2)
			box(x+1,y,w-3,1,3)
			box(x,y+1,1,9,3)
			var a: int = x+rng.randi_range(2,w-7)
			var b: int = y+rng.randi_range(2,9)
			box(a,b,4 if zone!=3 else 11,1,3)
			if row%3==0: box(a+1,b+1,2,1,1)
			if zone==3: dot(x+2,y+3,4)
	for x in [27,289]:
		box(x,60,4,120,1)
		box(x+1,60,1,120,4)
		for y in range(69,180,14): star(x+1,y,13)
	for x in range(0,320,20):
		box(x,56,19,6,1)
		box(x,56,19,3,4)
		box(x+1,56,17,1,14)
		box(x+2,60,15,1,3)
	# A narrow woven runner defines the approach, leaving the side lanes open.
	box(137,62,46,118,1)
	box(139,62,42,118,5)
	for x in [139,178]:
		box(x,62,3,118,3)
		box(x+1,62,1,118,13)
		for y in range(64,180,8): dot(x+1,y,14)
	for y in range(70,180,10):
		for i in 5:
			dot(143+i,y+i,3)
			dot(176-i,y+i,3)

func frame():
	for side in [-1,1]:
		var x: int = 160+145*side
		for y in [64,133]:
			if zone==4: shelf(x-12,y,48)
			elif zone==1: gear(x,y+16,12)
			elif zone in [0,2]:
				for j in 18:
					var a: int = x+rng.randi_range(-12,10)
					var b: int = y+rng.randi_range(-6,32)
					disc(a,b,4,1)
					disc(a,b-2,3,9)
					box(a-2,b-4,3,1,10)
					if j%3==0: star(a,b-3,11)
		for a in [x,160+side*114]:
			var w := 5 if zone==3 else 7
			box(a-w,0,w*2+1,57,0)
			box(a-w+1,0,w*2-2,56,2)
			box(a-w+2,0,2,56,4)
			box(a+1,0,2,56,3)
			for y in [4,10,43,50,55]:
				box(a-w-2,y,w*2+5,4,0)
				box(a-w-1,y,w*2+3,2,13)
				box(a-w,y,w*2,1,14)
			if zone==3:
				ray(a,0,side*29,51,1)
				ray(a,0,-side*27,52,1)
			if zone==2:
				for j in 25:
					var u: int = a+rng.randi_range(-29,27)
					var v: int = rng.randi_range(-2,7)
					disc(u,v,4,9)
					disc(u,v-2,3,10)
					dot(u-1,v-4,11)
		if zone in [0,2,4]:
			for a in [x,160+side*114]:
				for k in range(-11,12,3):
					var length := rng.randi_range(4,20)
					box(a+k,0,1,length,9)
					for j in range(2,length,4):
						box(a+k-1,j,3,2,10)
						dot(a+k-1,j,11)
					if k%2: dot(a+k,length,11)
		for y in [60,122,174]:
			box(x-9,y-8,19,10,0)
			box(x-7,y-7,15,6,3)
			box(x-5,y-19,11,13,0)
			box(x-4,y-18,9,10,9)
			box(x-2,y-17,5,8,11)
			box(x-1,y-16,3,6,12)
			for h in [y-20,y-8]:
				box(x-7,h,15,2,13)
				box(x-6,h,13,1,14)
			star(x,y-24,11)

func pedestal():
	# 48 x 36 sprite. The floating spell occupies the space between the finials.
	for i in 3:
		var w: int = [21,17,14][i]
		var y := 30-i*4
		box(24-w,y,w*2,6,0)
		box(25-w,y+1,w*2-2,3,3)
		box(25-w,y+1,w*2-2,1,4)
		box(26-w,y+2,w*2-4,1,2)
	box(11,16,26,8,0)
	box(13,16,22,7,3)
	for x in range(14,35,4): box(x,16,2,7,1)
	box(7,13,34,5,0)
	box(8,14,32,2,13)
	box(9,14,30,1,15)
	for side in [-1,1]:
		var x: int = 24+side*15
		box(x-2,16,5,9,0)
		box(x-1,17,3,7,13)
		box(x,17,1,6,14)
		match zone:
			0:
				for j in range(-2,3):
					ray(x,14,j*2,-7+absi(j),10)
					disc(x+j*2,7+absi(j),1,11)
			1: gear(x,10,5)
			2:
				for j in range(-5,6):
					var w := 3-int(absi(j)*0.6)
					box(x-w,8+j,2*w+1,1,10)
					dot(x-w,8+j,12)
			3:
				box(x,2,1,13,14)
				for j in 6: box(x if side==1 else x-6+j,3+j,7-j,1,9)
			4:
				for j in 3:
					box(x-4+j%2,6+j*3,9,3,13)
					box(x-3+j%2,7+j*3,7,1,15)
			5:
				disc(x,9,5,9)
				disc(x,9,4,11)
				disc(x,9,3,0)
		for j in 4: dot(x+side*j,27,14)
	for j in range(-6,7):
		var w := 6-absi(j)
		box(24-w,21+j,2*w+1,1,0)
		if w>0: box(25-w,21+j,2*w-1,1,14)
		if w>1: box(26-w,21+j,2*w-3,1,9)
	star(24,21,12)
