extends RefCounted

const Art := preload("res://thread_scene.gd")
const CUP := ["..#####..","..#www#..","..#www###","..#tyw#w#","..#ttt###","...###...","#########",".#yyyyy#.","..#####.."]
const REPLIES := {
	4: ["나  “똑. 이제 깼다.”", "Me  “Knock. I am now.”"],
	7: ["나  “응. 고개가 안 돌아가.”", "Me  “Yes. I can’t turn my head.”"],
	10: ["나  “그래. 내일은 내가 끓일게.”", "Me  “I promise. Tomorrow, my turn.”"]
}
const CAPTIONS := {
	4: ["그날 아침 · 실험실", "That morning · Lab"],
	7: ["그날 낮 · 첫눈", "Noon · First snow"],
	10: ["그날 저녁 · 찻잔 두 개", "Evening · Tea for two"]
}

# The same 144 x 60 strip fits both the combat header and a recovered signal.
static func draw(g,p: Vector2,n: int,elapsed: float, missing := false):
	var t := fposmod(elapsed,5.4) if g.options84.skill_fx else 2.5
	var area := Rect2(p-Vector2(72,30),Vector2(144,60))
	var zone := 1 if n==4 else (0 if n==7 else 4)
	g.draw_texture_rect_region(Art.SKY.ATLAS,area,Rect2((zone%2)*1280+390,int(zone/2)*720,288,120))
	g.draw_rect(area,Color("16143166"))
	g.draw_rect(Rect2(p+Vector2(-72,23),Vector2(144,7)),Art.NIGHT)
	g.draw_rect(Rect2(p+Vector2(-72,23),Vector2(144,2)),Art.GOLD)
	var child := p+Vector2(-34,7)
	var mage := p+Vector2(34,7)
	if n==4:
		g.draw_rect(Rect2(p+Vector2(-9,-25),Vector2(18,48)),Art.NIGHT)
		g.draw_rect(Rect2(p+Vector2(-6,-23),Vector2(12,46)),Color("874443"))
		g.draw_rect(Rect2(p+Vector2(-6,2),Vector2(4,4)),Art.GOLD)
		for j in (2 if missing else 3):
			var beat: float = [0.12,0.54,1.45][j]
			if t>=beat and (t<beat+0.36 or not g.options84.skill_fx):
				var side := 1 if j==2 else -1
				g.MoonUI.glint(g,p+Vector2(17*side,-12-j%2*9),5,Art.GOLD)
				if j==2: mage.x-=4
				else: child.x+=4
	elif n==7:
		for i in 12:
			var y := int(t*(10+i%3*5)+i*17)%47
			g.draw_rect(Rect2(p+Vector2(i*12-68,y-29),Vector2(2,2)),Color("fff8da"))
		var step := roundi(20*smoothstep(0.2,1.3,t))
		if missing: step = 0
		child.x+=step
		mage.x-=step
	if not missing: Art.sprite(g,Art.CHILD,child,2)
	Art.sprite(g,Art.MAGE,mage,2,true)
	if n==7:
		var knot := child.lerp(mage, smoothstep(0.7,1.65,t))
		if missing: knot = Vector2(4,8)+p
		Art.sprite(g,Art.SCARF,knot+Vector2(-4,6),2)
	elif n==10:
		g.draw_rect(Rect2(p+Vector2(-20,12),Vector2(40,11)),Color("783b42"))
		g.draw_rect(Rect2(p+Vector2(-22,11),Vector2(44,3)),Art.GOLD)
		for side in [-1,1]:
			if missing and side<0: continue
			var cup := p+Vector2(11*side,6)
			Art.sprite(g,CUP,cup,1,side<0)
			for j in 3:
				var h := int(t*8+j*5)%15
				g.draw_rect(Rect2(cup+Vector2(roundi(sin(h*0.6))*2,-7-h),Vector2(2,3)),Color("ffeccbba"))
