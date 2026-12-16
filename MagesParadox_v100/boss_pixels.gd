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
	if x > 0 and y > 0 and x < im.get_width()-1 and y < im.get_height()-1: im.set_pixel(x, y, c)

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
	compose(k)
	var result := im.duplicate() as Image
	for y in range(1,47):
		for x in range(1,47):
			if im.get_pixel(x,y).a == 0: continue
			for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var p: Vector2i = Vector2i(x,y)+dir
				if im.get_pixelv(p).a == 0: result.set_pixelv(p,INK)
	return ImageTexture.create_from_image(result)

func compose(_k: int):
	pass
