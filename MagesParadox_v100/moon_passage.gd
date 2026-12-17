extends RefCounted

# The screen is fully covered at the only point where the room may change.
const Region := preload("res://sanctuary_region.gd")
const CLOSE := 0.21
const REVEAL := 0.29
const GOLD := Color("ffdfa0")
const NIGHT := Color("110f31")
const Stars := preload("res://vault_ui.gd")
var elapsed := -1.0
var from_hall := false
var accent := GOLD
var reduced := false

func active() -> bool:
	return elapsed >= 0.0

func begin(g, hall: bool):
	if active(): return
	from_hall = hall
	reduced = not g.options84.skill_fx
	var destination := Region.hall(g) if hall else Region.field(g)
	if hall and g.clone_growth.pending > 0: destination = (destination+1)%6
	accent = Region.LIGHT[destination]
	elapsed = 0
	g.sfx("door", 1.12 if hall else 0.94)

func tick(g, dt: float):
	var old := elapsed
	elapsed += minf(dt,0.05) * (2.0 if reduced else 1.0)
	if old < CLOSE and elapsed >= CLOSE:
		elapsed = CLOSE
		if from_hall: g.clone_growth.finish_stairs(g)
		else: g.enter_exit()
	elif elapsed >= CLOSE + REVEAL:
		elapsed = -1.0

func draw(g):
	if not active(): return
	g.draw_set_transform(Vector2.ZERO)
	var opening := elapsed >= CLOSE
	var t := (elapsed - CLOSE) / REVEAL if opening else elapsed / CLOSE
	var cover := 1.0 - t if opening else t
	if reduced:
		g.draw_rect(Rect2(0,0,1280,720),Color(NIGHT,cover))
		return
	# A curved edge of layered clouds travels upward on both sides of the cut.
	var y := lerpf(844,-132,t)
	g.draw_rect(Rect2(0,0,1280,720),Color(NIGHT,0.55 * cover))
	for k in 4:
		var edge := PackedVector2Array()
		for j in 65:
			var x := j * 20.0
			var arc: float = 64 * pow((x-640)/640,2) + 9 * cos(j * 0.37 + elapsed * 9)
			var inset: int = [0,13,17,34][k]
			edge.append(Vector2(x, y + arc + (inset if not opening else -inset)))
		var end := -256 if opening else 1024
		edge.append(Vector2(1280,end))
		edge.append(Vector2(0,end))
		g.draw_colored_polygon(edge,[Color(accent,0.25),GOLD,accent.darkened(0.56),NIGHT][k])
	var alpha := smoothstep(0.30,0.94,cover)
	if g.options84.particles > 0:
		for j in 62:
			var p := Vector2(posmod(j*317+j*j*37,1280),fposmod(j*183+j*j*13 - elapsed*(90+j*4),720))
			Stars.glint(g,p,2+j%5,Color(accent,alpha * 0.75))
	var center := Vector2(640,360 - (elapsed-CLOSE)*186)
	if g.options84.glow:
		g.draw_texture_rect(g.GLOW_ART,Rect2(center-Vector2.ONE*220,Vector2.ONE*440),false,Color(accent,alpha*0.48))
	g.draw_arc(center,51,0,TAU,64,Color(accent,alpha),1.5,true)
	g.draw_arc(center,56,0,TAU,64,Color(accent,alpha*0.35),1,true)
	g.draw_circle(center,33,Color(GOLD,alpha))
	g.draw_circle(center+Vector2(12,-7),30,Color(NIGHT,alpha))
	Stars.glint(g,center+Vector2(16,-4),13,Color(accent,alpha))
	for side in [-1,1]:
		Stars.glint(g,center+Vector2(side*54,0),7,Color(GOLD,alpha))
