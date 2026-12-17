extends SceneTree

# Fixed-seed combat probes. Use tests/balance.sh for an isolated player profile.
const DT := 1.0/30
const SECONDS := 24
var g

func _initialize():
	call_deferred("run")

func run():
	assert(not OS.get_environment("MAGE_TEST_DATA").is_empty() and OS.get_environment("MAGE_TEST_DATA")==OS.get_environment("XDG_DATA_HOME"))
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.options84.skill_fx = false
	g.options84.sfx = 0
	g.options84.tutorial = false
	var c = g.clone_growth
	print("case,shape,seed,build,damage,shield,healing,blocks,frozen,swaps,ults,procs")
	for mode in ["boss","pack","moving","spread","slow"]:
		for shape in ["Bolt","Field","Orbit"]:
			for seed_id in [31,59,73]:
				for row in [[]]+c.EVOLUTIONS+c.LINKS:
					probe(mode,shape,seed_id,row)
	print("PASS balance")
	quit()

func probe(mode: String, shape: String, seed_id: int, row: Array):
	g.rng.seed = seed_id
	g.restart(true,false,false,false,0,0)
	g.endless_round = 18
	g.enter_endless_round()
	g.state = "play"
	g.enemies.clear()
	g.shots.clear()
	g.boss_spawned = true
	g.journey_boss_reinforce = 999
	g.boss_clock = 999
	g.max_hp = 1000
	g.hp = 600
	g.shield_hp = 0
	var c = g.clone_growth
	if not row.is_empty():
		for id in [row[0], row[1]]:
			c.acquire(g,id)
			if row in c.LINKS: c.acquire(g,c.recipe(id)[1])
	for spell in g.spells:
		spell.shape = shape
		spell.power = 5
	var center: Vector2 = g.player
	var span := 68 if shape=="Orbit" else 120
	g.player = center - Vector2(span,0)
	g.double_position = center + Vector2(span,0)
	g.double_active = true
	g.double_recharge = 0
	var count := 8 if mode in ["pack","spread"] else 1
	for j in count:
		g.spawn_enemy(false)
		var e = g.enemies.back()
		e.hp = 1000000.0
		e.max = e.hp
		e.boss = count==1
		e.elite = false
		e.r = 26 if e.boss else 14
		e.clock = 999
		e.major_clock = 999
		e.speed = 0
		e.p = center + (Vector2((j%4-1.5)*39, (j/4-0.5)*56) if count>1 else Vector2.ZERO)
		e.attack_windup = 999 if not e.boss else 0
	assert(g.enemies.size()==count)
	var blocked := 0
	var frozen := 0.0
	var absorbed: float = g.total_absorbed
	var lost: float = g.damage_taken
	var swaps: int = g.swap_casts
	var ults: int = g.ult_uses
	g.rng.seed = seed_id
	for i in SECONDS*30:
		if mode=="moving": g.enemies[0].p = center+Vector2(sin(i*DT*1.6)*65, sin(i*DT*2.1)*105)
		# Keep formation and distance identical after knockbacks.
		if mode=="pack":
			for j in count: g.enemies[j].p = center+Vector2((j%4-1.5)*39,(j/4-0.5)*56)
		if mode=="spread":
			for j in count:
				g.enemies[j].p = center + Vector2((j%4-1.5)*45, 86*sin(i*DT*1.4+j*2.1))
		if i==75: g.use_ultimate()
		if g.double_recharge<=0 and (mode!="slow" or i%96==0): g.begin_time_double()
		if i%45==30:
			if count>1 and i%90==30 and c.absorb(g,{"p":center+Vector2.DOWN*15,"r":5},center+Vector2.UP*15):
				blocked += 1
			else: g.take_damage(12,-1,count==1,"probe",true)
		g.step(DT)
		for e in g.enemies:
			if e.freeze>0: frozen += DT/count
	assert(g.state=="play" and not g.seal_locked and g.enemies.size()==count)
	assert(g.ult_uses-ults==1 and g.swap_casts>swaps)
	var damage := 0.0
	for e in g.enemies: damage += e.max-e.hp
	var name: String = "Base" if row.is_empty() else row[3]
	var procs: int = 0 if row.is_empty() else c.activations.get(name if row in c.LINKS else row[0],0)
	print("%s,%s,%d,%s,%.1f,%.1f,%.1f,%d,%.1f,%d,%d,%d"%[mode,shape,seed_id,name,damage,g.total_absorbed-absorbed,g.hp-600+g.damage_taken-lost,blocked,frozen,g.swap_casts-swaps,g.ult_uses-ults,procs])
