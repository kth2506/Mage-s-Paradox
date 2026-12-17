extends RefCounted

# Keys are stable journal IDs, not the currently visible card positions.
const FIRST := 10
const SPECIAL := 20
# Save IDs follow the creature, independent of chest order.
const ULTIMATES := [0,1,3,7,15,16,2,11,17,14]
const COST := [250, 600, 1200, 2400]
const UNITS := [1, 2, 3, 4, 6]
const STAT := [
	["경험치 흡수 거리", "XP pickup range",4.0],
	["교대 관통 피해", "Swap damage",1.0],
	["경험치 획득", "XP gain",1.0],
	["이동 속도", "Move speed",0.5],
	["주문 반경", "Spell radius",1.0],
	["방 입장 보호막", "Room shield",1.0],
	["궁극기 대기 시간", "Ultimate cooldown",-0.5],
	["투사체 주문 피해", "Bolt damage",1.0],
	["골드 획득", "Gold gain",1.0],
	["분신 주문 피해", "Clone damage",1.0]
]
var failed := false
var changed := -1
var started := -10.0

func normalize(g):
	var saved: Variant = g.meta.pal_levels
	g.meta.pal_levels = {}
	if not saved is Dictionary: return
	for id in range(FIRST,SPECIAL+ULTIMATES.size()):
		var value: Variant = saved.get(str(id),0)
		if typeof(value) in [TYPE_FLOAT,TYPE_INT] and int(value)>0:
			g.meta.pal_levels[str(id)] = mini(int(value),COST.size())

func rank(g,id: int) -> int:
	return int(g.meta.pal_levels.get(str(id),0))

func evolved(g,id: int) -> bool:
	return rank(g,id)==COST.size()

func buy(g,r,id: int) -> bool:
	failed = false
	if id<FIRST or not r.unlocked(g,id): return false
	var old := rank(g,id)
	if old>=COST.size() or g.meta.shards<COST[old]: return false
	g.meta.shards-=COST[old]
	g.meta.pal_levels[str(id)]=old+1
	g.save_meta()
	if g.climb_save.failed:
		g.meta.shards+=COST[old]
		if old==0: g.meta.pal_levels.erase(str(id))
		else: g.meta.pal_levels[str(id)]=old
		failed=true
		return false
	changed=id
	started=g.anim_time
	r.celebrate(g)
	g.sfx("evolve" if evolved(g,id) else "reward")
	return true

func value(id: int,level: int) -> float:
	return UNITS[level]*(2.0 if id>=SPECIAL else float(STAT[id-FIRST][2]))

func bonus(g,id: int) -> float:
	if not g.endless_mode or g.replay_id>=0 or not g.collection.rewards.unlocked(g,id): return 0.0
	return value(id,rank(g,id))

func specialist(u: int) -> int:
	var slot: int = ULTIMATES.find(u)
	return -1 if slot < 0 else SPECIAL + slot

func ultimate_bonus(g,u: int) -> float:
	var id := specialist(u)
	return 0.0 if id < 0 else bonus(g,id)

func pet_power(g,id: int,level := -1) -> float:
	return 0.40+0.04*(UNITS[rank(g,id) if level<0 else level]-1)

func stat_name(g,id: int) -> String:
	if id<SPECIAL: return STAT[id-FIRST][int(g.options84.english)]
	return g.ui_text(g.ULT_NAMES[ULTIMATES[id-SPECIAL]])

func amount(id: int,level: int) -> String:
	var n := value(id,level)
	return ("+" if n>0 else "")+str(n).trim_suffix(".0")+("" if id in [10,15] else "%")
