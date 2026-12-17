extends RefCounted

const PERIOD := 1.5
const POWER := 0.4
const REACH := 360.0
const WINDUP := 0.16
var equipped := -1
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

func reset():
	equipped = -1
	feet = Vector2.INF
	last_player = Vector2.INF
	cooldown = 0.45
	cancel()

func cancel():
	target = {}
	flight = 0
	windup = 0
	spark = 0

func destination(g) -> Vector2:
	var side := 1 if g.facing_left else -1
	for offset in [Vector2(61*side,10),Vector2(-61*side,10),Vector2(0,41),Vector2(0,-48)]:
		var spot: Vector2 = g.player+offset
		if not g.on_floor(spot,9): continue
		if g.double_active and spot.distance_squared_to(g.double_position)<40*40: continue
		return spot
	return g.player+Vector2(0,32)

func active(g,r) -> bool:
	var id := int(g.meta.climb_pal)
	return g.endless_mode and g.replay_id<0 and id>=r.FIRST and r.unlocked(g,id)

func tick(g,r,dt: float):
	if not active(g,r):
		if equipped>=0: reset()
		return
	if equipped!=int(g.meta.climb_pal):
		reset()
		equipped = int(g.meta.climb_pal)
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
	var damage: float = g.spell_damage(g.spells[0])*POWER
	var hp: float = target.hp
	g.damage_with_leech(target,damage,0.0)
	var dealt := hp-maxf(0,target.hp)
	if dealt>0:
		impact = aim()
		spark = 0.16
		if not target.boss: target.flash = 0.10
		g.feedback.number(g,target,dealt,false)
	target = {}

func aim() -> Vector2:
	return target.p-Vector2(0,clampf(target.r,12,38))

func draw(g,r):
	if not active(g,r): return
	var id := int(g.meta.climb_pal)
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
	var color := Color(r.COLORS[id])
	if flight>0 and not target.is_empty():
		var u := 1.0-flight/duration
		for i in range(3,-1,-1):
			var t := maxf(0,u-i*0.045)
			var p := start.lerp(aim(),t)-Vector2(0,28*sin(PI*t))
			if i==0:
				g.seal_art.tile(d,"pal_token_%d"%index,r.pals.MOTIFS[index],p.round(),2)
			elif g.options84.particles>0:
				d.draw_rect(Rect2(p.round(),Vector2.ONE*(5-i)),Color(color,1-i*0.21))
	if spark>0 and g.options84.particles>0:
		for i in 5:
			var ray := Vector2.from_angle(i*TAU/5-PI/2)
			d.draw_rect(Rect2((impact+ray*(20-80*spark)).round(),Vector2(4,4)),Color(color,spark/0.16))
