extends RefCounted

const Day := preload("res://lab_memory.gd")
const Art := preload("res://thread_scene.gd")
const Stone := preload("res://moon_stone.gd")
# The fourth field selects the prop and the fifth marks the reply.
const MOMENTS := {
	4: [
		[0,"두 손 다 잡고 있으면, 대답은 어떻게 하실래요?", "Both hands busy. How will you answer me now?",4,false],
		[0,"풋. 또 발뒤꿈치로 쿵! 그날 아침처럼요.", "Ha! Your heel again! Just like that morning.",4,true]
	],
	7: [
		[1,"손 좀 이리 줘. 이번엔 내가 묶을게.", "Give me your hands. My turn to tie the knot.",7,false],
		[0,"한 번만 묶어요. 저도 고개는 돌려야죠.", "Just one knot. I need to turn my head too.",7,true]
	],
	10: [
		[1,"차는 연하게. 쓴 건 못 마시잖아.", "Weak tea. You never could stand it bitter.",10,false],
		[0,"그 말, 어제도 들었어요. …드디어 내일이 왔네요.", "You said that yesterday. …Tomorrow finally came.",10,true]
	]
}
const WHOLE := [
	[0,"아침부터 저녁까지… 다들 조금씩 기억해 주셨네요.", "Morning to night… Each of you kept a little piece.",-1,false],
	[1,"응. 다 같이 여기까지 왔어.", "Yes. We all came here together.",-1,true]
]

static func collect(g) -> Array:
	var found := []
	for n in MOMENTS:
		if g.meta.restored_days.has(str(n)): found.append(n)
	return found

static func draw(g,n: int,reply: bool,age: float):
	var fx: bool = g.options84.skill_fx
	var t := age if fx else 2.0
	var u := smoothstep(0.0,0.55,t)
	if n==-1:
		for i in 3:
			var p := Vector2(518+122*i,237-roundi(12*u))
			Art.sprite(g,[Art.KNOT,Art.SCARF,Day.CUP][i],p,5)
			if reply:
				Art.sprite(g,Art.MAGE,p+Vector2(0,60),4,i>0)
				g.MoonUI.glint(g,p+Vector2(26,-16),7,Art.GOLD)
		return
	var center := Vector2(640,222)
	Stone.panel(g,Rect2(488,154,304,136),Art.NIGHT,Art.GOLD if reply else Art.MINT)
	g.draw_set_transform(center,0,Vector2(2,2))
	Day.draw(g,Vector2.ZERO,n,t+(1.45 if reply else 0.0),false)
	g.draw_set_transform(Vector2.ZERO)
	match n:
		4:
			if reply:
				for side in [-1,1]:
					for i in 5:
						var x: int = 595+side*roundi(12+u*53+i*6)
						g.draw_rect(Rect2(x,429-3*i,6,4),Art.GOLD)
				g.MoonUI.glint(g,Vector2(595,427),14-roundi(u*8),Art.GOLD)
			else:
				for i in 2:
					if t>=i*0.38: g.MoonUI.glint(g,Vector2(688+i*23,325-i*10),8,Art.MINT)
		7:
			var pos := Vector2(608,392).lerp(Vector2(654,390),1.0 if reply else u)
			Art.sprite(g,Art.SCARF,pos,5)
			if reply: Art.sprite(g,Art.KNOT,pos-Vector2(0,5),2)
		10:
			var cup := Vector2(612+roundi(37*(1.0 if reply else u)),392)
			Art.sprite(g,Day.CUP,cup,4)
			for i in 5:
				var h := int(22*t+i*7)%35
				g.draw_rect(Rect2(cup+Vector2(roundi(4*sin(h*0.3)),-20-h),Vector2(4,5)),Color("fff2cfcc"))
