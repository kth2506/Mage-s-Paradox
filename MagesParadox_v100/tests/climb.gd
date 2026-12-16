extends SceneTree

# Run with a disposable XDG_DATA_HOME. These checks exercise real save/resume.
func _initialize():
	call_deferred("run")

func run():
	if OS.get_environment("MAGE_TEST_DATA") != OS.get_environment("XDG_DATA_HOME") or OS.get_environment("MAGE_TEST_DATA").is_empty():
		push_error("Use tests/run.sh for isolated save data")
		quit(1)
		return
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.rng.seed = 42
	for key in ["archipelago_unlocked", "spire_unlocked", "tower_crowned", "dream_crowned", "sky_crowned"]:
		g.meta[key] = true
	var first = g.title_menu.first_spell
	var previous := 0
	for route in 6:
		g.title_menu.selected = route
		g.title_menu.confirm_until = Time.get_ticks_msec() + 4000
		g.title_menu.new_run(g)
		assert(g.state == "first_spell")
		first.approach(route)
		first.open(g)
		for i in 120:
			first.tick(g, 0.05)
			if first.phase == first.WALK: first.open(g)
			if g.state != "first_spell": break
		assert(g.chest_ult == g.ACTIVE_ULTIMATES[route])
		assert(g.tower_floor() == 1 + route * 30)
		assert(g.difficulty_round() > previous)
		previous = g.difficulty_round()
		assert(g.clone_growth.pending == route)
		for i in route: g.clone_growth.claim(g, 0)
		assert(g.state == "play")
		for foe in g.enemies:
			assert(is_equal_approx(foe.max, g.crowd.mob_health(g.tower_floor(), foe.type, foe.elite)))
		for i in 90:
			if g.state != "play": break
			g.step(1.0 / 30, 1.0 / 30)
		assert(g.elapsed > 0)
		g.retry_result()
		assert(g.state == "first_spell" and first.route == route)
		first.start_climb(g)
		assert(g.tower_floor() == 1 + route * 30)
	g.restart(true)
	assert(g.crowd.mob_health(1, "Rat", false) == 28)
	assert(g.crowd.mob_health(1, "Rat", true) == 70)
	g.enemies.clear()
	g.spawn_enemy(false)
	var foe = g.enemies.back()
	foe.p = g.player
	g.enemies.append(foe.duplicate())
	g.enemies.back().elite = true
	var hp: float = g.hp
	g.tick_contact(0.01)
	assert(g.hp == hp - 8)
	g.tick_contact(0.5)
	assert(g.hp == hp - 8)
	g.enemies.back().freeze = 1
	g.tick_contact(0.2)
	assert(g.hp == hp - 12)
	foe.hp = 0
	g.tick_contact(1)
	assert(g.hp == hp - 12)
	for n in [3, 30, 60, 90, 120, 150, 180, 210]:
		g.endless_round = n
		g.enter_endless_round()
		g.exit_position = g.player
		g.exit_open = true
		g.queue_redraw()
		await process_frame
		await process_frame
		g.interact83()
		if n == 3:
			assert(g.tower_floor() == 4 and g.state == "play")
			continue
		var v = g.clone_growth.vault
		assert(v.climbing and g.tower_floor() == n)
		v.tick(g, 0.05)
		assert(v.pos == v.START)
		g.queue_redraw()
		await process_frame
		await process_frame
		g.climb_save.resume_run(g)
		assert(v.climbing and g.state == "clone_growth")
		if n == 60:
			var tap := InputEventScreenTouch.new()
			tap.pressed = true
			v.touch(g, tap, Vector2(640, 145))
			tap.pressed = false
			v.touch(g, tap, Vector2(640, 145))
		else:
			Input.action_press("ui_up")
		for i in 40:
			v.tick(g, 0.05)
			if not v.climbing: break
		Input.action_release("ui_up")
		assert(not v.climbing and g.tower_floor() == n + 1)
		assert(g.clone_growth.pending == 1 and g.clone_growth.offers.size() == 3)
		var offers: Array = g.clone_growth.offers.duplicate()
		g.climb_save.resume_run(g)
		assert(g.clone_growth.offers == offers and not v.climbing)
		g.queue_redraw()
		await process_frame
		await process_frame
		var event := InputEventKey.new()
		event.keycode = KEY_2
		event.pressed = true
		g.dispatch_input(event)
		for i in 30:
			v.tick(g, 0.05)
			if g.state == "play": break
		assert(g.state == "play" and g.clone_growth.pending == 0)
		assert(g.clone_growth.ranks.has(offers[1]))
		g.climb_save.resume_run(g)
		assert(g.state == "pause" and g.clone_growth.offers.is_empty())
	print("PASS climb")
	quit()
