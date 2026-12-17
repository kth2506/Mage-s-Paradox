extends RefCounted

# The reward is already saved when this brief scene starts. No replay on resume.
const LENGTH := 2.25
const CHORD := 0.64
const CENTER := Vector2(640, 337)
const GOLD := Color("ffdf96")
const IVORY := Color("fff6d9")
const UI := preload("res://vault_ui.gd")
var link := []
var before := ""

func begin(row: Array, previous: String):
	link = row
	before = previous

func clear():
	link = []
	before = ""

func active() -> bool:
	return not link.is_empty()

func draw(g, time: float):
	var c = g.clone_growth
	var key: String = link[3]
	var en: bool = g.options84.english
	var main := Color(c.attire.ART[key][0])
	var trim := Color(c.attire.ART[key][2])
	var arrive := smoothstep(0, CHORD, time)
	var burst := smoothstep(CHORD, 1.07, time)
	var pulse := 1.0-smoothstep(0, 0.26, absf(time-CHORD))
	var finish := smoothstep(1.97, LENGTH, time)
	var fade := 1.0-finish
	var fx: float = g.spell_alpha()
	g.draw_rect(Rect2(0, 0, 1280, 720), Color("0c0825", (0.56+0.2*arrive)*fade))
	if g.options84.glow:
		var r := 310+125*pulse
		g.draw_texture_rect(g.GLOW_ART, Rect2(CENTER-Vector2.ONE*r, Vector2.ONE*r*2), false, Color(main, fx*fade*0.72))
	var radius := 193-102*arrive+75*burst
	for i in 3:
		var ring: float = radius+[-12.0,0.0,5.0][i]
		g.draw_arc(CENTER, ring, 0, TAU, 108, Color(trim if i==1 else main, fx*fade*(0.4 if i==1 else 0.23)), 2)
	for j in 24:
		var angle := j*TAU/24+0.28*time+0.5*burst
		var v := Vector2.from_angle(angle)
		var p := CENTER + v*radius
		if j%3==0:
			g.draw_arc(CENTER, radius-24, angle+0.04, angle+0.73, 16, Color(main,0.58*fade*fx), 3)
			c.fx.glyph(g,key,p,v,12,Color(trim if j%2 else main,fade*fx),time*5)
		else:
			UI.glint(g,p,3,Color(IVORY,fade*fx))
	if g.options84.particles > 0:
		for j in 44:
			var axis := Vector2.from_angle(j*2.4)
			var dist := (1-arrive)*(230+j%6*28) + burst*(145+posmod(j*37,275))
			var p := CENTER + axis*dist
			var bright := (1.0-smoothstep(1.02,1.86,time))*fx
			g.draw_line(p,p+axis*(6+pulse*63),Color(main if j%2 else trim,bright),2+j%3)
			UI.glint(g,p,3+j%5,Color(IVORY,bright))
	var after := time >= CHORD
	var active_key := key if after else before
	if after:
		flourish(g, key, burst, time, fade*fx, main, trim)
	var scale := 1.48+0.78*burst+0.25*pulse
	for side in [-1,1]:
		var echo: bool = side > 0
		var color := trim if echo else main
		var dist := 325-288*arrive+123*burst
		var feet := CENTER+Vector2(side*dist, 88-60*sin(arrive*PI)-32*sin(burst*PI)+3*sin(time*5))
		if key == "Rift Reflux": feet.y += side*43*sin(PI*(arrive+burst))
		if key == "Frost Pursuit": feet.y -= 39*sin(PI*burst)
		var pose := 2 if time < 0.83 else (3 if time < 1.04 else 0)
		g.draw_set_transform(feet, 0, Vector2(1,0.19))
		for r in [93,101]:
			g.draw_arc(Vector2.ZERO,r,0,TAU,56,Color(color,0.7*fade*fx),4)
		g.draw_set_transform(feet,0,Vector2(-side,1)*scale)
		c.attire.behind(g,active_key,echo,Vector2.ZERO,1,fade)
		var tint := Color(Color.WHITE*(1+1.3*pulse*fx),fade)
		if echo:
			g.draw_echo_pose(pose,0,tint,active_key)
		else:
			g.draw_moon_mage(pose,0,tint*g.skins.tint(g),c.attire.fabric(g,active_key))
			if fade>0.5: g.skins.charm(g,Vector2.ZERO,g.MAGE_ART_SCALE,g.meta.skin)
		g.draw_set_transform(Vector2.ZERO)
	if pulse>0.01:
		for side in [-1,1]:
			var axis := Vector2(1,side*0.19)
			g.draw_line(CENTER-axis*495*pulse, CENTER+axis*495*pulse, Color(trim,pulse*fx),5)
		UI.glint(g,CENTER,179*pulse,Color(IVORY,pulse*fx))
	if after:
		c.fx.glyph(g,key,CENTER,Vector2.UP,26+12*pulse,Color(main,fade),time*5)
	var title: String = link[3 if en else 2]
	var alpha := fade*smoothstep(0.66,0.94,time)
	var idx := 3 if en else 2
	var pair: String = c.recipe(link[0])[idx]+"   ×   "+c.recipe(link[1])[idx]
	g.text_center_fit(Vector2(640,67),pair,580,25,Color(IVORY,fade))
	g.text_center_fit(Vector2(640,149-12*burst),title,720,52,Color(GOLD,alpha))
	for side in [-1,1]:
		var p := Vector2(640+side*178,117)
		g.draw_line(p,p+Vector2(side*78,0),Color(GOLD,alpha),2)
		UI.glint(g,p,8,Color(GOLD,alpha))
	g.text_center_fit(Vector2(640,553), "LINK COMPLETE" if en else "연 계   완 성", 500,24,Color(GOLD,alpha))
	g.text_center_fit(Vector2(640,599),link[5 if en else 4],820,23,Color(IVORY,alpha))
	var skip := ("Tap to skip" if en else "터치로 건너뛰기") if g.touch.enabled else ("Space · Skip" if en else "Space · 건너뛰기")
	g.text_center_fit(Vector2(640,676),skip,380,17,Color("d8cdee",fade))

func flourish(g, key: String, burst: float, time: float, alpha: float, main: Color, trim: Color):
	var c = g.clone_growth
	var spread := smoothstep(CHORD, 1.18, time)
	var lift := sin((time-CHORD)*PI)
	for side in [-1,1]:
		var axis := Vector2(side,0)
		var color := Color(main if side<0 else trim,alpha*spread)
		match key:
			"Rift Reflux":
				for i in 3:
					var p := CENTER+axis*(290+i*57)*spread
					g.draw_set_transform(p,side*0.24,Vector2(0.34,1))
					var a: float = time*side*5+i*0.4
					var size := 138.0-i*23+lift*10
					g.draw_arc(Vector2.ZERO,size,a,a+5.6,56,color,7)
					g.draw_arc(Vector2.ZERO,size-10,-a,-a+4.8,52,Color(IVORY,alpha*spread*0.65),3)
					g.draw_set_transform(Vector2.ZERO)
			"Frost Pursuit":
				for j in 7:
					var ray := axis.rotated(side*(-0.74+j*0.196))
					var root := CENTER+axis*221*burst
					var length := (206-j*15)*smoothstep(0.64+j*0.036,1.16+j*0.036,time)
					if length < 2: continue
					var tip := root+ray*length+Vector2.UP*(8*lift)
					c.fx.shard(g,root.lerp(tip,0.5),(tip-root)*0.5,10,Color(main.lerp(trim,j/7.0),alpha*0.83))
			"Vital Star":
				for j in 9:
					var a := j*PI/9 + time*0.34
					var p := CENTER+Vector2(side*358*sin(a),-122*cos(a))*spread
					var size: float = 7+4*sin(j*3+time*6)
					UI.glint(g,p,size*1.55,color)
					UI.glint(g,p,size*0.76,Color(IVORY,spread*alpha))
					if g.options84.glow:
						g.draw_texture_rect(g.GLOW_ART,Rect2(p-Vector2.ONE*34,Vector2.ONE*68),false,color)
			"Legion Choir":
				for j in 3:
					var u := smoothstep(0.68+j*0.09,1.06+j*0.09,time)
					var p := CENTER+axis*(314+j*86)*u+Vector2(0,60-j*39+6*sin(time*6+j))
					g.draw_set_transform(p,0,Vector2(-side,1)*(1.3-0.18*j))
					g.draw_echo_pose(2 if u<1 else 0,0,Color(Color.WHITE.lerp(color,0.3),alpha*u*(0.92-j*0.14)),key)
					g.draw_set_transform(Vector2.ZERO)
					UI.glint(g,p+Vector2.UP*(91-12*j),6,Color(GOLD,alpha*u))
