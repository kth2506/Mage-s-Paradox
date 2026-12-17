extends RefCounted

const HALF := 12
const EFFECTS := [
	["기본 보석 · 추가 효과 없음","Base crystal · No bonus"],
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
