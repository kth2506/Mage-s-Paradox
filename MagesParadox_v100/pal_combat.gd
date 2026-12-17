extends RefCounted

const Magic := preload("res://pal_magic.gd")
var struck := Vector2.ZERO
const PERIOD := 1.5
const POWER := 0.4
const REACH := 360.0
const WINDUP := 0.16
var equipped := -1
var guest := -1
var feet := Vector2.INF
var last_player := Vector2.INF
var cooldown := 0.45
var target: Dictionary = {}
var windup := 0.0
var start := Vector2.ZERO
var flight := 0.0
var duration := 0.0
var impact := Vector2.ZERO
var spark := 0.0

# Indexed in the same order as the journal's companions.
enum {BUNNY, KITTEN, WISP, FOX, PENGUIN, JELLY, OWL, DRAKE,
	RACCOON, BEETLE, CHICK, SEAL, SQUIRREL, SPORE, FAWN, BAT, KOI, CRAB, RAY, SNAIL}
const TRAITS := [
	["달빛 회복","Moon Balm","체력 2 회복","Restore 2 HP"],
	["거울 도약","Mirror Step","분신 교대 대기 시간 0.6초 단축","Reduce swap cooldown by 0.6s"],
	["별빛 전이","Star Chain","주변의 다른 적 2명에게 펫 공격력의 80%씩 피해","Hit up to 2 other nearby enemies for 80% pet damage each"],
	["단풍 사냥","Maple Hunt","추가 피해 50% · 적 체력이 40% 이하면 200% (펫 공격력 기준)","Deal 50% extra pet damage, or 200% if the target has 40% HP or less"],
	["얼음 발자국","Ice Tracks","일반·정예 0.8초 빙결 · 보스에게는 펫 공격력의 100% 추가 피해","Freeze non-bosses for 0.8s or deal 100% extra pet damage to bosses"],
	["새싹 방패","Leaf Guard","보호막 3 획득 · 이 효과로 최대 12까지 충전","Gain 3 shield, up to 12 from this effect"],
	["빠른 독서","Speed Read","궁극기 대기 시간 1초 단축","Reduce ultimate cooldown by 1s"],
	["별불 폭발","Starfire","대상과 반경 105 안의 적에게 펫 공격력의 70% 추가 피해","Deal 70% extra pet damage to the target and foes within 105"],
	["주머니 자석","Pouch Magnet","가까운 전리품을 끌어당겨요","Pull nearby drops toward you"],
	["수정 돌진","Gem Rush","분신이 있으면 대상에게 펫 공격력의 150% 추가 피해","With a clone, deal 150% extra pet damage"],
	["불씨 세례","Kindle","대상에게 2초간 화상을 입혀요","Burn the target for 2s"],
	["눈보라","Snowdrift","주변 일반·정예 적을 1.5초간 둔화","Slow nearby non-bosses for 1.5s"],
	["낙뢰","Sky Strike","주변 체력이 가장 높은 적에게 펫 공격력의 120% 피해","Strike the toughest nearby foe for 120% pet damage"],
	["포자 구름","Spore Cloud","주변 적을 1.5초간 중독시켜요","Poison nearby enemies for 1.5s"],
	["새벽 기도","Morning Prayer","보호막이 있으면 체력 3 회복, 없으면 보호막 2 획득","Heal 3 HP if shielded, otherwise gain 2 shield"],
	["밤의 손짓","Night Call","일반·정예 적을 대상 쪽으로 끌어당겨요","Pull nearby non-bosses toward the target"],
	["끓는 물결","Boiling Wave","본체 주변 적에게 펫 공격력의 100% 피해","Deal 100% pet damage around the mage"],
	["독 전류","Toxic Surge","대상에게 독 2중첩 · 이미 중독이면 펫 공격력의 100% 추가 피해","Add 2 venom stacks and deal 100% extra pet damage if poisoned"],
	["쌍별 파동","Twin Tide","분신 주변 적에게 펫 공격력의 120% 피해","Deal 120% pet damage around your clone"],
	["시간 접기","Time Fold","첫 주문 대기 시간을 0.5초 단축","Reduce the first spell's remaining cooldown by 0.5s"]
]
const TRIGGER := 3
const BLAST_RADIUS := 105.0
var hits := 0
var pulse := 0.0
var links: Array[Vector2] = []

func strike(g,foe: Dictionary,power: float) -> bool:
	var hp: float = foe.hp
	g.damage_with_leech(foe,power,0.0)
	var dealt := hp-maxf(0,foe.hp)
	if dealt<=0: return false
	if not foe.boss: foe.flash = 0.10
	g.feedback.number(g,foe,dealt,false)
	return true

func trigger(g,kind: int,damage: float):
	pulse = 0.36
	links.clear()
	match kind:
		BUNNY:
			if g.no_heal or g.hp>=g.max_hp: pulse=0
			else: g.heal(2)
		KITTEN:
			if g.double_recharge<=0: pulse=0
			g.double_recharge=maxf(0,g.double_recharge-0.6)
		WISP:
			var from: Vector2 = target.p
			var previous := target
			for jump in 2:
				var next: Dictionary = {}
				var best := 220.0*220.0
				for foe in g.enemies:
					if foe.hp<=0 or is_same(foe,target) or is_same(foe,previous): continue
					var dist := from.distance_squared_to(foe.p)
					if dist<best:
						best=dist
						next=foe
				if next.is_empty(): break
				strike(g,next,damage*0.8)
				links.append(next.p-Vector2(0,clampf(next.r,12,38)))
				previous=next
				from=next.p
		PENGUIN:
			if not target.boss and target.hp>0:
				target.freeze=maxf(target.get("freeze",0),0.8)
		JELLY:
			if g.shield_hp>=12: pulse=0
			g.shield_hp+=clampf(12-g.shield_hp,0,3)
		OWL:
			if g.ult_cooldown<=0: pulse=0
			g.ult_cooldown=maxf(0,g.ult_cooldown-1)
		RACCOON:
			for drop in g.gems:
				if drop.kind!="magnet" and g.player.distance_squared_to(drop.p)<=330*330: drop.magnetized=true
		CHICK:
			if target.hp>0: target.burn=maxf(target.burn,2.0)
		SQUIRREL:
			var chosen: Dictionary = g.ult_traits.storm_target(g)
			if not chosen.is_empty():
				strike(g,chosen,damage*1.2)
				links.append(chosen.p-Vector2(0,20))
		FAWN:
			if g.shield_hp>0: g.heal(3)
			else: g.shield_hp=2
		CRAB:
			if target.hp>0:
				target.poison=maxf(target.poison,1.0)
				target.venom=mini(10,int(target.get("venom",0))+2)
				target.poison_power=maxf(target.get("poison_power",0),damage*0.08)
		SNAIL:
			g.spells[0].clock=maxf(0,g.spells[0].clock-0.5)
		SEAL,SPORE,BAT,KOI,RAY:
			var center: Vector2=target.p
			if kind==KOI: center=g.player
			if kind==RAY:
				if not g.double_active: return
				center=g.double_position
			impact=center-Vector2(0,15)
			for foe in g.enemies:
				if foe.hp<=0 or center.distance_squared_to(foe.p)>145*145: continue
				match kind:
					SEAL:
						if not foe.boss: foe.slow=maxf(foe.slow,1.5)
					SPORE:
						foe.poison=maxf(foe.poison,1.5)
						foe.venom=mini(10,int(foe.get("venom",0))+1)
					BAT: g.traits.gather(g,foe,center,60,18)
					KOI,RAY: strike(g,foe,damage*(1.2 if kind==RAY else 1.0))
		DRAKE:
			for foe in g.enemies:
				if foe.hp>0 and not is_same(foe,target) and target.p.distance_squared_to(foe.p)<=BLAST_RADIUS*BLAST_RADIUS:
					strike(g,foe,damage*0.7)

func land(g,kind: int):
	var damage: float = g.spell_damage(g.spells[0])*g.collection.rewards.growth.pet_power(g,equipped)
	var power := damage
	if hits==TRIGGER-1:
		match kind:
			FOX: power*=3.0 if target.hp<=target.max*0.4 else 1.5
			PENGUIN:
				if target.boss: power*=2
			BEETLE:
				if g.double_active: power*=2.5
			CRAB:
				if target.poison>0: power*=2
			DRAKE: power*=1.7
	if not strike(g,target,power): return
	impact = aim()
	struck = impact
	spark = Magic.FLARE if g.collection.rewards.growth.evolved(g,equipped) else 0.16
	hits+=1
	if hits>=TRIGGER:
		hits=0
		trigger(g,kind,damage)

func draw_trait(g,r,kind: int,color: Color):
	var d=g.draw_target
	var t := 1.0-pulse/0.36
	var at := impact
	if kind in [BUNNY,KITTEN,JELLY,OWL,RACCOON,FAWN,SNAIL]: at=g.player+Vector2(30,-52-20*t)
	var tint := Color(color,1-t)
	match kind:
		WISP,SQUIRREL:
			var prev:=impact
			for p in links:
				d.draw_line(prev,p,tint,2)
				g.MoonUI.glint(g,p,7,tint)
				prev=p
		SEAL,SPORE,BAT,KOI,RAY:
			var radius := 145*sqrt(1-t if kind==BAT else t)
			for i in 10:
				var point := impact+Vector2.from_angle(i*TAU/10+t*0.45)*radius
				g.MoonUI.glint(g,point,5,tint)
		DRAKE:
			var radius := BLAST_RADIUS*sqrt(t)
			for i in 24:
				var ray := Vector2.from_angle(TAU*i/24)
				var tip := (impact+ray*radius).round()
				var base := (tip-ray*(1-t)*15).round()
				d.draw_line(base,tip,Color("ef603b",1-t),5)
				d.draw_rect(Rect2(tip-Vector2(2,2),Vector2(4,4)),Color("ffe398",1-t*t))
		FOX:
			for i in [-1,1]:
				var v := Vector2(18,12*i)*(0.5+t)
				d.draw_line(at-v,at+v,tint,3)
	if r.growth.evolved(g,kind+r.FIRST):
		Magic.glyph(g,kind,at-Vector2(0,15*t),2.5+sin(PI*t),1-t*t)
	else:
		g.seal_art.tile(d,"pal_token_%d"%kind,r.pals.MOTIFS[kind],at.round(),3,Color(Color.WHITE,1-t))

func reset(new_run := false):
	if new_run:
		equipped = -1
		hits = 0
	feet = Vector2.INF
	last_player = Vector2.INF
	cooldown = 0.45
	cancel()

func cancel():
	target = {}
	flight = 0
	windup = 0
	spark = 0
	pulse = 0
	links.clear()

func destination(g) -> Vector2:
	var side := 1 if g.facing_left else -1
	for offset in [Vector2(61*side,10),Vector2(-61*side,10),Vector2(0,41),Vector2(0,-48)]:
		var spot: Vector2 = g.player+offset
		if not g.on_floor(spot,9): continue
		if g.double_active and spot.distance_squared_to(g.double_position)<40*40: continue
		return spot
	return g.player+Vector2(0,32)

func current(g) -> int:
	return guest if guest>=0 else int(g.meta.climb_pal)

func active(g,r) -> bool:
	var id := current(g)
	return g.endless_mode and g.replay_id<0 and id>=r.FIRST and (r.unlocked(g,id) or id==r.growth.specialist(g.chest_ult) and guest==id)

func tick(g,r,dt: float):
	if not active(g,r):
		if equipped>=0: reset(true)
		return
	if equipped!=current(g):
		reset(true)
		equipped = current(g)
	var goal := destination(g)
	if not last_player.is_finite() or last_player.distance_squared_to(g.player)>48*48:
		feet = goal
	else:
		feet = feet.lerp(goal,1.0-exp(-12.0*dt))
	last_player = g.player
	cooldown = maxf(0,cooldown-dt)
	if g.seal_locked or g.room_clear or g.exit_open or g.spells.is_empty() or g.first_climb.holding_first_cast(g):
		cancel()
		return
	pulse = maxf(0,pulse-dt)
	spark = maxf(0,spark-dt)
	if target.is_empty():
		if cooldown>0: return
		var enemy: Dictionary = g.nearest(g.player)
		if enemy.is_empty() or enemy.p.distance_squared_to(g.player)>REACH*REACH: return
		target = enemy
		windup = WINDUP
		return
	if target.hp<=0 or g.enemies.find_custom(func(e): return is_same(e,target))<0:
		cancel()
		return
	if windup>0:
		windup = maxf(0,windup-dt)
		if windup>0: return
		start = feet+Vector2(0,-26)
		duration = clampf(start.distance_to(target.p)/740.0,0.15,0.48)
		flight = duration
		cooldown = PERIOD-WINDUP
		return
	flight = maxf(0,flight-dt)
	if flight>0: return
	land(g,equipped-r.FIRST)
	target = {}

func aim() -> Vector2:
	return target.p-Vector2(0,clampf(target.r,12,38))

func draw(g,r):
	if not active(g,r): return
	var id := current(g)
	var index: int = id-r.FIRST
	var ready := id==equipped and feet.is_finite()
	var pos := feet if ready else destination(g)
	var d = g.draw_target
	var fx: bool = ready and g.options84.skill_fx and not g.seal_locked
	var hop := -1.0
	if fx and windup>0: hop = (WINDUP-windup)*2
	elif fx and flight>0: hop = 2*WINDUP+(duration-flight)*2
	elif fx: hop = g.anim_time-r.cheer_at
	d.draw_texture_rect(g.SOFT81,Rect2(pos-Vector2(19,5),Vector2(38,10)),false,Color("120f32ae"))
	var center := pos-Vector2(0,16)
	r.pals.body(g,d,center,index,r.crowned(g,id),2,hop)
	if not fx: return
	r.pals.heart(g,d,center+Vector2(0,-32),r.cheer_at,2)
	if r.growth.evolved(g,id):
		if windup>0 and g.options84.particles>0:
			Magic.charge(g,index,center,1-windup/WINDUP)
		if flight>0 and not target.is_empty():
			Magic.shot(g,index,start,aim(),1-flight/duration,hits==TRIGGER-1)
		if spark>0: Magic.burst(g,index,struck,1-spark/Magic.FLARE,hits==0)
		return
	var color := Color(r.COLORS[id])
	if flight>0 and not target.is_empty():
		var u := 1.0-flight/duration
		for i in range(3,-1,-1):
			var t := maxf(0,u-i*0.045)
			var p := start.lerp(aim(),t)-Vector2(0,28*sin(PI*t))
			if i==0:
				g.seal_art.tile(d,"pal_token_%d"%index,r.pals.MOTIFS[index],p.round(),3 if hits==TRIGGER-1 else 2)
			elif g.options84.particles>0:
				d.draw_rect(Rect2(p.round(),Vector2.ONE*(5-i)),Color(color,1-i*0.21))
	if spark>0 and g.options84.particles>0:
		for i in 5:
			var ray := Vector2.from_angle(i*TAU/5-PI/2)
			d.draw_rect(Rect2((impact+ray*(20-80*spark)).round(),Vector2(4,4)),Color(color,spark/0.16))
