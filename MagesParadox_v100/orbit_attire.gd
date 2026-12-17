extends RefCounted

const HALF := 12
const EFFECTS := [
	["기본 복장 · 추가 효과 없음","Base outfit · No bonus"],
	["완충 교대 관통 시 체력 2 회복","Charged pierce · Heal 2 HP"],
	["관통한 일반 적을 1초간 둔화","Pierce · Slow non-boss foes for 1s"],
	["완충 교대의 관통 피해 +15%","Charged pierce · +15% damage"],
	["완충 교대 시 보호막 +3 (최대 15)","Charged swap · +3 shield up to 15"],
	["완충 교대 후 대기 시간 0.35초 단축","Charged swap · 0.35s faster recharge"],
	["완충 관통으로 일반 적 0.8초 빙결","Charged pierce · Freeze non-boss foes for 0.8s"],
	["교대 관통 반경 +6","Swap path · +6 piercing radius"],
	["체력 절반 이하에서 완충 교대 시 체력 4 회복","Charged swap below half HP · Heal 4 HP"],
	["완충 교대 시 궁극기 대기 시간 1초 단축","Charged swap · Ultimate cooldown −1s"],
	["3명 이상 관통 시 전리품을 끌어옴","Pierce 3+ foes · Gather loot"],
	["거리 180 이상 교대 시 관통 피해 +12%","Swap 180+ units · +12% piercing damage"],
	["완충 교대 시 출발점에도 관통 위력의 50%로 폭발","Charged swap · Origin bursts for 50% pierce power"]
]

static func power(id: int,charged: bool,distance: float) -> float:
	if id==3 and charged: return 1.15
	if id==11 and distance>=180: return 1.12
	return 1.0

static func pierce(id: int,foe: Dictionary,charged: bool):
	if foe.boss: return
	if id==2: foe.slow = maxf(foe.get("slow",0.0),1.0)
	if id==6 and charged: foe.freeze = maxf(foe.get("freeze",0.0),0.8)

static func swapped(g,origin: Vector2,charged: bool,hits: int,element: int,damage: float):
	var id: int = g.meta.skin
	if id==10 and hits>=3:
		for drop in g.gems:
			if drop.kind!="magnet": drop.magnetized = true
	if not charged: return
	match id:
		1:
			if hits>0: g.heal(2)
		4: g.shield_hp += clampf(15-g.shield_hp,0,3)
		5:
			g.double_recharge = maxf(0,g.double_recharge-0.35)
			g.tower_echo.cooldown_factor = g.double_recharge/g.SWAP_COOLDOWN
		8:
			if g.hp<=g.max_hp*0.5: g.heal(4)
		9: g.ult_cooldown = maxf(0,g.ult_cooldown-1)
		HALF:
			g.add_player_visual(origin,element,"field",110.0,0.42)
			for foe in g.enemies:
				if foe.hp>0 and origin.distance_squared_to(foe.p)<=110*110:
					g.damage_with_leech(foe,damage*0.5,0)

# Each row is a pair of pixel outlines behind the original robe. The inner
# edge faces the character. Leave the face, staff and aiming line clear.
const SHAPES := [
	[],
	["...ww.....","..wppw....","..pppp....","wppyyppw..","wppyyppp..",".pppppp...","..p..p....",".....ww...", "....wppw..","...wpyyp..","....ppppp.",".....pp..."],
	["......w...",".....ww...",".....wp...","....wwp...","..w.wpp...","..wwppp..w","..wpppp.wp","...pppdwpp","...wpppppd","..wpppdddd",".wppddd...","wppdd.....","pd........"],
	["w....w....","yw..wy....","yywwyy..w.",".ywwy..wy.",".yyyywyyy.","..ddyyyd..","....dyyd..","...w.dyy..","...yywdy..","....yyyyy.","......ddyy","........yy"],
	[".......y..","....yyy...", "..yy....w.",".y.....ww.",".y....wwww","y......ww.","y.......w.","y.........","y..w......",".y........",".yy.......","...yy.....",".....yyyy."],
	["......yyy.","....yy..yy","...yy....y","...y......","...y......","..ywyy....",".yyyyyy...",".ywpyyy...","yyppppyy..","yyyyyyyy..","...ww.....","....y....."],
	["...w......","...wp.....","w..wp...w.",".wpwp..wp.","..wwwpwp..","...wwpp...",".wwwppppw.","..wwpp....",".wpwppwp..","w..wp..wp.","...wp...w.","...w......"],
	["........yy",".....ypppp","...ypppddd","..yppdd...","..pdd.....","..pp..yyyp","...pppppdd","....ppdd..","...ppd....","..ppd.....",".ppd......","pd........"],
	["....y.....","...yyy....","..ypppy...",".yppdppy..","yppdddppy.",".yppdppy..","..ypppy...","...yyy....","....y.....","....y.....","...ppp....","...p.p....","..p...p..."],
	["....y..y..","...ywyywy.","...yyyyyy.","..yppppppy","..ypwwpppy","..ypwppppy","..yppppppy","...yyyyyy.","....yyyy..",".....yy...",".....y...."],
	["..pp..pp..",".pwwppwwp.","..ppyypp..","pppywwyppp","pwwyyyywwp",".pppyyppp.","...p..p...","....y.....","..wwy.....","...ppyppw.","....yypp..",".....y...."],
	["w.........","ww........","wwwp......",".wwwpp....","..wwwppp..","ww..wwpppp",".wwwwwwppp","..wpwwpppp","....ppppdd",".wwwppppdd","..wwppddd.","....ppdd..","...wwpd...",".....d...."]
]

static func draw(g,feet: Vector2,scale: float,id: int):
	if id==0: return
	var d = g.draw_target
	var c: Color = g.skins.COLORS[id]
	var t: float = g.anim_time if g.options84.skill_fx else 0.0
	var size := maxf(1.0,roundf(17*scale))
	var base := feet+Vector2(0,-185*scale)
	if id==HALF:
		# A broken astrolabe, gold on the light side, blue in shadow.
		for i in 64:
			var v := Vector2.UP.rotated(i*TAU/64)
			var at: Vector2 = (base+v*size*14).round()
			var col := Color("ffda79") if i<32 else Color("5972bd")
			d.draw_rect(Rect2(at-Vector2.ONE*size,Vector2.ONE*2*size),col)
			if i%4==0: d.draw_rect(Rect2(at-v*size*2,Vector2.ONE*size),Color.WHITE)
		for side in [-1,1]:
			var at: Vector2 = (base+Vector2.RIGHT.rotated(0.4*sin(t))*side*size*14).round()
			g.MoonUI.glint(g,at,int(size*3),Color("ffe79b") if side>0 else Color("9aeaff"))
		return
	var shape: Array = SHAPES[id]
	for side in [-1,1]:
		var pos := base+Vector2(0,roundf(2*sin(t*2+side)*scale*6))
		for y in shape.size():
			var row: String = shape[y]
			for x in row.length():
				if row[x]==".": continue
				var at: Vector2 = (pos+Vector2((15-x)*side, y-7)*size).round()
				var col := c
				match row[x]:
					"w": col = c.lerp(Color.WHITE,0.7)
					"y": col = Color("ffdc82")
					"d": col = c.darkened(0.53)
				d.draw_rect(Rect2(at,Vector2.ONE*size),col)
