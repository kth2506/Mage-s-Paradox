extends RefCounted

# Each pose is painted once on the same 48px grid. Positions are local to the
# sprite, never used for collision, projectile origins or seal targets.
enum {REST, BREATHE, PREPARE, HOLD, STRIKE, RETURN}
const INK := Color("201633")
const SHADE := Color("453456")
const MILK := Color("fff1ce")
const GOLD := Color("ffc24c")
const ROSE := Color("f35876")
const CYAN := Color("74f9ff")
const BLUE := Color("37558f")
const WHITE := Color("fffef0")
var im: Image
var body: Color
var trim: Color
var dark: Color
var action: int
var lift: int
var lit: Color

func dot(x: int, y: int, c: Color):
	if x > 0 and y > 0 and x < 47 and y < 47: im.set_pixel(x, y, c)

func oval(x: int, y: int, w: int, h: int, c: Color):
	for j in range(-h, h + 1):
		var r := floori((w + 0.42) * sqrt(1.0 - pow(float(j) / (h + 0.45), 2)))
		for i in range(-r, r + 1): dot(x+i, y+j, c)

func gem(x: int, y: int, w: int, h: int, c: Color):
	oval(x, y, w, h, INK)
	oval(x, y-1, w-1, h-1, c.lerp(SHADE, 0.38))
	oval(x, y-2, w-1, maxi(1, h-2), c)
	oval(x-1, y-h+1, maxi(0, w/3), 0, c.lightened(0.55))

func stroke(x: int, y: int, u: int, v: int, c: Color, r := 0):
	var count := maxi(1, maxi(absi(u-x), absi(v-y)))
	for i in count + 1:
		oval(x + roundi(float(u-x)*i/count), y + roundi(float(v-y)*i/count), r, r, c)

func blade(x: int, y: int, u: int, v: int, width: int, c: Color):
	var a := Vector2(x,y)
	var b := Vector2(u,v)
	var n := a.direction_to(b).orthogonal()
	if n.y < 0: n = -n
	var steps := maxi(1, ceili(a.distance_to(b)*2))
	for i in steps + 1:
		var t := float(i) / steps
		var p := a.lerp(b, t)
		var w := roundi(width * (1.0 - absf(t*2-1)))
		for j in range(-w, w+1):
			var q := (p + n*j).round()
			dot(q.x, q.y, c if j <= 0 else c.lerp(SHADE, 0.46))
	stroke(x,y,u,v,c.lightened(0.42))

func eyes(x: int, y: int, gap: int, c := INK):
	for s in [-1,1]:
		var a: int = x+s*gap
		stroke(a-1,y,a+1,y,c,1)
		if action != PREPARE:
			oval(a,y,1,2,c)
			dot(a-1,y-1,WHITE)
		if action in [HOLD,STRIKE]: stroke(a-s*2,y-1,a+s*2,y-3,INK)

func crown(y: int):
	for s in [-1,1]:
		stroke(24,y,24+s*6,y-4,GOLD,1)
		stroke(24,y,24+s*5,y,GOLD,1)
		oval(24+s*6,y-5,1,1,WHITE)
	blade(24,y+1,24,y-8,3,GOLD)
	oval(24,y-1,1,1,lit)

func paint(k: int, phase: int, base: Color, accent: Color) -> ImageTexture:
	im = Image.create_empty(48,48,false,Image.FORMAT_RGBA8)
	body = base
	trim = accent
	dark = base.lerp(INK,0.55)
	action = phase
	lift = [0,1,3,5,-4,-1][phase]
	lit = WHITE if phase in [HOLD,STRIKE] else accent
	if k < 10: harbour(k)
	else: archive(k)
	var result := im.duplicate() as Image
	for y in range(1,47):
		for x in range(1,47):
			if im.get_pixel(x,y).a == 0: continue
			for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var p: Vector2i = Vector2i(x,y)+dir
				if im.get_pixelv(p).a == 0: result.set_pixelv(p,INK)
	return ImageTexture.create_from_image(result)

func harbour(k: int):
	var y := 25-lift/2
	match k:
		0: # Shepherd and crook
			stroke(38,40,41,13-lift,GOLD,1)
			gem(39,12-lift,5,5,GOLD)
			oval(39,12-lift,2,2,BLUE)
			for s in [-1,1]:
				gem(21+s*7,39,4,4,dark)
				blade(21,24,21+s*17,39+lift,8,BLUE)
			gem(21,31,11,9,body)
			for i in 8:
				gem(9+i*3,17+absi(4-i)*2-lift/2,6,7,MILK)
			gem(21,y,10,9,SHADE)
			eyes(21,y-2,4,lit)
			for s in [-1,1]:
				gem(21+s*13,y-7,5,6,GOLD)
				oval(21+s*13,y-7,2,3,dark)
				gem(21+s*5,y-13,5,5,MILK)
			gem(21,y-14,5,5,WHITE)
			gem(21,34,5,4,GOLD)
			dot(21,33,INK)
		1: # Rotor and digging claws
			var w: int = [20,13,6,17,21,8][action]
			stroke(24,7,24,18,SHADE,2)
			for s in [-1,1]:
				blade(24,8,24+s*w,8-s*lift,3,trim)
				gem(24+s*14,32-lift,6,7,body)
				for j in 3: blade(21+s*14+j*3,32-lift,20+s*15+j*3,40-lift,2,MILK)
			gem(24,8,3,4,GOLD)
			gem(24,28,13,14,body)
			gem(24,19,13,7,trim)
			stroke(11,21,37,21,dark,1)
			for s in [-1,1]:
				gem(24+s*6,24,5,5,SHADE)
				oval(24+s*6,23,3,2,CYAN)
			gem(24,33-lift,8,6,MILK)
			gem(24,29-lift,4,3,ROSE)
		2: # Pelican with a hinged bill and post satchel
			gem(28,32,12,10,MILK)
			for i in 4: blade(29,31,45,18+i*5-lift,4,body)
			stroke(23,30,25,15,MILK,5)
			gem(25,15,9,10,MILK)
			var jaw := maxi(0, -lift*3)
			blade(25,20,4,18+jaw,4,dark)
			blade(26,25,3,19+jaw,5,body)
			if action == STRIKE:
				stroke(5,23,11,24,MILK,2)
				dot(8,24,ROSE)
			stroke(4,18,27,18,GOLD,2)
			oval(22,13,2,3,INK)
			dot(22,12,WHITE)
			stroke(14,9,35,9,BLUE,2)
			gem(26,6,7,4,BLUE)
			oval(24,6,2,1,GOLD)
			stroke(15,32,31,32,trim,6)
			for s in [-1,1]: stroke(23+s*9,28,23,34,MILK,1)
		3: # Rain alpaca
			for s in [-1,1]:
				gem(24+s*7,40,3,4,dark)
				gem(24+s*12,31,7,7,body)
				blade(24+s*16,32,24+s*16,41-lift,2,CYAN)
				blade(24+s*6,12,24+s*10,2,3,body)
			gem(24,33,12,8,body)
			for j in 4: gem(24,31-4*j,7,6,MILK)
			gem(24,15-lift/2,10,8,MILK)
			eyes(24,14-lift/2,5)
			oval(24,17-lift/2,2,1,dark)
			for i in 3: gem(18+i*6,9-lift/2,5,4,body)
			blade(18,25,5,21-lift,4,trim)
			stroke(18,25,30,25,trim,1)
		4: # Brass spiral shell
			for s in [-1,1]:
				for i in 2: blade(22,24,24+s*21,12+13*i-lift,6,CYAN)
			gem(20,24,14,15,body)
			for i in 40:
				var p := Vector2.from_angle(i*0.31)*(11-i*0.24)
				oval(20+p.x,23+p.y,1,1,dark)
			for i in 3:
				gem(17+i*8,37,5,5,trim)
				oval(17+i*8,36,2,2,dark)
			for i in 2:
				stroke(32+i*5,30,30+i*10,18-lift,SHADE,1)
				gem(30+i*10,18-lift,3,4,lit)
			gem(34,31,9,7,body)
			eyes(34,29,4)
		5: # Coiled tail, reaching tongue
			for i in 52:
				var p := Vector2.from_angle(i*0.23)*(9-i*0.16)
				oval(14+p.x,30+p.y,2,2,body)
			for i in 5: blade(14+i*4,25,15+i*4,13-i,4,trim)
			gem(25,26,11,13,body)
			gem(31,20,12,10,body)
			gem(32,16,6,7,MILK)
			oval(34,16,3,3,INK)
			dot(35,15,WHITE)
			stroke(33,24,43,24,INK)
			stroke(38,25,42,29-lift,ROSE,1)
			if lift < 0:
				stroke(42,29-lift,32,42,ROSE,1)
				stroke(32,42,18,43,ROSE,1)
				oval(17,43,3,2,trim)
			for i in 2: gem(21+i*12,38,5,4,body)
		6: # Sunflower mane
			for i in 14:
				var p := Vector2.from_angle(i*TAU/14+lift*0.06)
				blade(24,23,24+p.x*21,23+p.y*21,6,trim if i%2 else body)
			gem(24,24,13,13,body)
			for s in [-1,1]:
				gem(24+s*9,15,4,4,GOLD)
				gem(24+s*8,38-lift,5,5,body)
				oval(24+s*3,28,4,3,MILK)
			eyes(24,21,5)
			oval(24,26,2,1,dark)
			crown(12)
		7: # Storm ray
			stroke(24,27,18,38,trim,1)
			stroke(18,38,32,36,trim,1)
			stroke(32,36,24,45,trim,1)
			for s in [-1,1]:
				for i in 20:
					var top := 11+roundi(sin(i*0.18)*7)-lift*i/10
					stroke(24+s*i,top,24+s*i,32-i/2-lift*i/10,body,1)
					dot(24+s*i,top,trim)
				blade(24,29,24+s*20,21-lift*2,4,dark)
				blade(24+s*3,23,24+s*9,6,3,trim)
			gem(24,24,8,9,dark)
			eyes(24,22,4,lit)
		8: # Peacock fan
			for i in range(-4,5):
				var v := Vector2.from_angle(-PI/2+i*(0.41-lift*0.019))
				var p := Vector2(24,27)+v*19
				blade(24,32,p.x,p.y,5,body)
				gem(p.x,p.y,3,4,trim)
				dot(p.x,p.y-1,INK)
			gem(24,34,9,9,BLUE)
			gem(24,24,6,8,body)
			eyes(24,22,3)
			blade(21,25,27,25,3,GOLD)
			crown(16)
		9: # Griffin
			for s in [-1,1]:
				for i in 5:
					blade(24+s*5,30,24+s*(19-i),8+i*5-lift,6,body if i%2 else MILK)
				gem(24+s*7,39-lift,5,4,GOLD)
			gem(24,31,10,10,body)
			gem(24,21,11,11,MILK)
			eyes(24,19,5,BLUE)
			blade(24,20,24,31-lift/2,5,GOLD)
			crown(12)

func archive(k: int):
	var y := 25-lift/2
	match k:
		10: # Ink admiral
			for s in [-1,1]:
				for j in 4:
					for i in 14:
						var x: int = 24+s*(3+j*3+i/2)
						var h := 26+i+roundi(5*sin(i*0.35+j+lift*0.32))-j*3
						oval(x,h,3-i/5,3-i/5,body if j%2 else dark)
						if i%4 == 1: dot(x,h+1,trim)
			gem(24,21,13,13,body)
			eyes(24,21,6,lit)
			gem(24,27,3,4,dark)
			blade(7,7,41,7,7,BLUE)
			stroke(10,13,38,13,GOLD,1)
			gem(24,10,4,4,GOLD)
		11: # Origami crane
			for s in [-1,1]:
				blade(24,31,24+s*21,10-lift,9,MILK)
				blade(24,31,24+s*20,21-lift,6,body)
				blade(24,32,24+s*13,42,5,trim)
			blade(18,37,28,10,6,WHITE)
			blade(28,11,42,18,4,trim)
			oval(28,10,4,3,MILK)
			dot(29,10,INK)
			blade(21,29,31,38,4,GOLD)
		12: # Living candle
			for s in [-1,1]:
				blade(24+s*8,21,24+s*16,10-lift,4,GOLD)
				gem(24+s*15,y+5,4,6,body)
			gem(24,34,12,9,body)
			stroke(24,16,24,29,MILK,10)
			for i in 5:
				stroke(16+i*4,19,16+i*4,25+i%2*5,MILK,2)
			eyes(24,23,5)
			stroke(24,29,24,31,dark,2)
			blade(24,18,24+lift,2,7,ROSE)
			blade(24,18,23-lift,5,5,GOLD)
			oval(24,13,2,4,lit)
		13: # Raven and quill
			for i in 5: blade(22,23,3+i*3,37+i-lift,5,BLUE)
			gem(22,30,10,12,dark)
			gem(21,18,10,10,SHADE)
			blade(20,17,38,23,4,body)
			oval(24,15,2,2,ROSE)
			dot(25,14,WHITE)
			blade(17,28,5,16-lift,4,trim)
			stroke(14,26,30,26,ROSE,2)
			var x := 40-lift
			stroke(26,39,x,12-lift,MILK,1)
			blade(34,24,x,4-lift,4,trim)
			gem(31,30,4,4,GOLD)
		14: # Crystal seahorse
			for i in 50:
				var p := Vector2.from_angle(i*0.19)*(10-0.18*i)
				oval(22+p.x,34+p.y,2,2,trim)
			for j in 5: blade(23,14+j*4,7,7+j*5-lift,5,trim)
			gem(22,25,8,11,body)
			for j in 3: stroke(23,25+j*3,28,26+j*3,MILK)
			gem(26,16,10,8,body)
			stroke(32,18,41,21-lift/2,body,3)
			oval(41,21-lift/2,1,2,dark)
			gem(28,15,3,4,BLUE)
			crown(10)
		15: # Wax spider
			for s in [-1,1]:
				for i in 4:
					var tip: int = 24+s*(19-i%2*3)
					var h := 9+i*8-lift
					stroke(24,25,tip,h,dark,2)
					stroke(tip,h,tip+s*2,h+7,body,1)
					oval(tip,h,2,2,GOLD)
			gem(24,15,10,12,body)
			blade(24,6,24,22,7,trim)
			gem(24,28,11,9,INK)
			eyes(24,26,5,ROSE)
			eyes(24,31,3,lit)
			for s in [-1,1]: blade(24+s*7,32,24+s*4,41-lift,3,MILK)
		16: # Movable type
			for s in [-1,1]:
				stroke(24+s*6,32,24+s*7,41,dark,3)
				stroke(24+s*7,40,24+s*10,40,body,2)
			for i in 13:
				var w := 13-i/2
				stroke(24-w,20+i,24+w,20+i,body if i<9 else dark)
			for s in [-1,1]:
				stroke(24+s*5,22,24+s*9,22,dark)
				dot(24+s*7,24,trim)
				stroke(24+s*4,7,24+s*7,4,body,1)
			blade(24,21,24,35,6,INK)
			blade(24,23,24,32,3,lit)
			for j in 12: stroke(15,7+j,33,7+j,body if j<8 else dark)
			stroke(16,12,32,12,INK,2)
			eyes(24,12,5,lit)
			for s in [-1,1]:
				var x: int = 24+16*s
				var h: int = 26-lift*2+s*2
				for j in 14:
					var radius := 4 if j in [0,13] else 5
					stroke(x-radius,h+j-6,x+radius,h+j-6,body if j<2 else dark,1)
				stroke(x-5,h-4,x-5,h+4,body)
				stroke(x-3,h,x+3,h,lit,1)
				stroke(x,h-3,x,h+3,lit)
				if s > 0: stroke(x-3,h+3,x+3,h+3,lit)
		17: # Forbidden volume
			for s in [-1,1]:
				blade(24,34,24+s*10,45,3,ROSE)
				for i in 19:
					var h := 13+roundi(3*cos(i*0.22))-i*lift/10
					var x: int = 24+i*s
					stroke(x,h,x,h+20,body,1)
					stroke(x,h+1,x,h+16,MILK)
					if i in [2,3,4,6,7,10,11,12,13,15]:
						for j in 3: dot(x,h+3+4*j,dark)
				stroke(24+s*18,12-lift*2,24+s*18,32-lift*2,GOLD,1)
			gem(24,23,10,8,INK)
			oval(24,22,8,clampi(5-lift,1,7),lit)
			oval(24,22,2,clampi(5-lift,1,7),INK)
			dot(25,20,WHITE)
		18: # Sands of time
			for s in [-1,1]:
				for i in 4: blade(24+s*7,27,24+s*21,8+i*6-lift,5,trim)
				stroke(24+s*10,17,24+s*10,39,body,1)
				blade(24+s*5,13,24+s*12,2,3,GOLD)
			var sand: int = [5,6,2,0,10,8][action]
			for i in 22:
				var w := absi(i-11)*3/4
				stroke(24-w,17+i,24+w,17+i,BLUE,1)
				if i >= 21-sand or (i < 11 and i >= sand):
					stroke(24-w,17+i,24+w,17+i,GOLD)
					if w >= 2: dot(23-w/2,17+i,MILK)
				if i >= 11 and i%3 == action%3: dot(24,17+i,WHITE)
			stroke(13,40,35,40,body,2)
			gem(24,12,11,8,body)
			eyes(24,11,5,INK)
			for s in [-1,1]:
				blade(24+s*8,13,24+s*14,16+lift,3,body)
				blade(24+s*4,8,24+s*6,2,2,trim)
			stroke(21,16,27,16,dark,1)
		19: # Recumbent sphinx
			for s in [-1,1]:
				for i in 4: blade(24+s*8,32,24+s*21,13+i*5-lift,5,GOLD if i%2 else body)
				blade(24+s*8,17,24+s*12,3,5,body)
				blade(24+s*8,17,24+s*12,6,3,ROSE)
			gem(24,32,14,10,body)
			gem(24,21,13,12,INK)
			for s in [-1,1]:
				for j in 8:
					var x: int = 24+s*(10+j/2)
					stroke(x-2,14+j*2,x+2,14+j*2,GOLD if j%2 else BLUE,1)
				gem(24+s*9,39-lift,6,4,trim)
				for j in [-2,0,2]: stroke(24+s*9+j,39-lift,24+s*9+j,41-lift,MILK)
				oval(24+s*3,25,3,2,MILK)
			eyes(24,19,5,lit)
			oval(24,23,2,1,ROSE)
			blade(24,26,24,36,3,GOLD)
			crown(11)
