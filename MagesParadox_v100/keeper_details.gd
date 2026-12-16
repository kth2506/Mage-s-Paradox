extends "res://boss_pixels.gd"

# Back layer for the original hand-drawn sheets, baked once before outlining.
enum {WARDEN, ARCHIVIST, HIEROPHANT, CONSTRUCT, MIRROR,
	FROG, SHELL, MOTH, PONY, JELLY, HARE, NEWT, OWL, FOX, CUCKOO,
	OTTER, KNIGHT, OCTOPUS, ANGLER, FENNEC, MOLE, EAGLE, MANTIS}

func decorate(front: Image, kind: int, frame: int) -> Image:
	im = Image.create_empty(front.get_width(), front.get_height(), false, Image.FORMAT_RGBA8)
	var c := (front.get_width()-1)/2
	var sweep: int = [0, 1, 5, -5, -2][frame]
	var glow := WHITE if frame == 3 else GOLD
	var ice := Color("94e5fa")
	var lilac := Color("c295ff")
	if kind == WARDEN:
		for j in 32:
			var a := j*0.145
			oval(11+7*cos(a), 30+10*sin(a)-sweep*j/32, 2, 2, GOLD if j%8 < 4 else MILK)
	for s: int in [-1,1]:
		var edge := c+s*20
		var hip := c+s*10
		var y := 16-sweep
		match kind:
			ARCHIVIST:
				for j in 3:
					blade(hip,34,edge+s*j, y+j*6, 3, MILK)
					stroke(hip,34,edge+s*j,y+j*6,GOLD)
			HIEROPHANT:
				stroke(hip,29,edge,y,ROSE,1)
				for j in 3: blade(edge,y,edge+s*(4-j*5),32+j-sweep/2,4,Color("9949ac"))
				gem(edge,y,2,3,glow)
			CONSTRUCT:
				blade(hip,26,edge+s*5,7-sweep,5,ice)
				blade(hip,26,edge+s*5,19-sweep,3,MILK)
			MIRROR:
				for j in 28:
					var a := j*0.09-1.18
					oval(c+s*(19+sweep/2)*cos(a),26+18*sin(a),1,1,lilac if j<19 else GOLD)
			FROG:
				for j in 3: blade(hip,35,edge+s*(j-1),y+7+j*6,4,Color("5ed29e"))
			SHELL:
				stroke(edge,21,edge,35-sweep,GOLD)
				gem(edge,35-sweep,3,4,ice)
			MOTH:
				blade(hip,25,edge,38-sweep,3,lilac)
				blade(hip,20,c+s*13,9-sweep,2,glow)
			PONY:
				for j in 4: blade(hip,31,edge-s*j, y-6+j*6,3,ROSE if j%2 else GOLD)
			JELLY, OCTOPUS:
				for j in 22:
					var a := j*0.21
					var x := c+s*(16+5*sin(a+sweep*0.19))
					oval(x,18+j,1,1,ice if kind == JELLY else lilac)
					if j%5 == 1: dot(x-s,18+j,MILK)
			HARE, FENNEC:
				var h := 24-sweep if kind == HARE else 31-sweep
				stroke(hip,31,edge,h,GOLD,1)
				gem(edge,h,3,4,glow)
				oval(edge,h,1,2,BLUE)
			NEWT, MOLE:
				var base := 34 if kind == NEWT else 24
				for j in 3:
					blade(hip,base,edge-s*j*3,y+j*3-6,4,ROSE)
					blade(hip,base,edge-s*j*3,y+j*3,2,glow)
			OWL, EAGLE:
				for j in 4:
					blade(hip,31,edge+s*(2-j),y-6+j*7,3,ice if kind == OWL else GOLD)
			FOX:
				for j in 3:
					blade(hip,36,edge+s*(2-j),y-5+j*9,4,lilac)
					blade(edge-s*2,y+j*9,edge+s*(2-j),y-5+j*9,2,MILK)
			CUCKOO:
				blade(hip,26,edge+s*2,y-4,4,GOLD)
				blade(hip,26,edge+s*2,y+5,3,ROSE)
			OTTER:
				gem(edge,20-sweep,3,3,ice)
				gem(edge-s*4,10-sweep,2,2,MILK)
			KNIGHT:
				stroke(hip,29,edge,y,ROSE,1)
				stroke(edge,y,edge,7-sweep,ROSE,1)
				stroke(edge,y,edge-s*5,y-5,ROSE,1)
				oval(edge,7-sweep,1,1,glow)
			ANGLER:
				for j in 3: blade(hip,31,edge+s*2,y+j*8,3,Color("41c1cc"))
			MANTIS:
				blade(hip,33,edge,17-sweep,3,Color("6af1ac"))
				blade(edge,17-sweep,edge-s*7,6-sweep,2,glow)
	im.blend_rect(front, Rect2i(Vector2i.ZERO, front.get_size()), Vector2i.ZERO)
	return im
