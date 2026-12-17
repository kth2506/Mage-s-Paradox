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
	check_first_entry(g)
	g.rng.seed = 42
	for id in g.ACTIVE_ULTIMATES:
		g.meta.lessons.clear()
		g.restart(true, false, false, false, 0, id)
		assert(g.first_climb.partner and g.double_active)
		for i in 120: g._process(1.0 / 30.0)
		assert(g.first_climb.prompt == "swap" and g.kills == 0)
		g.begin_time_double()
		assert(g.swap_hits == 3 and g.twin.full and g.first_climb.returning)
		assert(g.rhythm.pierced == 2)
	g.meta.lessons.clear()
	g.restart(true)
	for i in 180: g._process(1.0 / 30.0)
	assert(not g.first_climb.holding_first_cast(g) and g.kills > 0)
	g.meta.lessons.clear()
	g.restart(true)
	Input.action_press("ui_right")
	var speed: float = g.first_climb.speed(g, 0.03)
	Input.action_release("ui_right")
	assert(speed == 1.0 and g.first_climb.speed(g, 0.03) == 1.0)
	for opt in ["tutorial", "hitstop", "hints"]:
		g.meta.lessons.clear()
		g.options84[opt] = false
		g.restart(true)
		assert(g.first_climb.speed(g, 0.03) == 1.0)
		g.options84[opt] = true
	for key in ["archipelago_unlocked", "spire_unlocked", "tower_crowned", "dream_crowned", "sky_crowned"]:
		g.meta[key] = true
	var first = g.title_menu.first_spell
	var previous := 0
	var menu = g.title_menu
	assert(menu.ENTRY_COSTS == [0, 50, 125, 225, 350, 500])
	for route in 6:
		var price: int = menu.ENTRY_COSTS[route]
		g.meta.shards = 2 * price
		g.state = "title"
		g.title_menu.selected = route
		g.title_menu.confirm_until = Time.get_ticks_msec() + 4000
		g.title_menu.new_run(g)
		assert(g.meta.shards == 2 * price)
		if route > 0:
			assert(g.state == "shortcut_fee")
			for tip in menu.SEAL_TIPS[route - 1]:
				assert(g.font.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x <= 470)
			g.queue_redraw()
			await process_frame
			await process_frame
			click_box(g, menu.PAY)
			assert(g.meta.shards == price)
		if route == 0:
			assert(g.state == "first_spell")
			first.approach(0)
			first.open(g)
			for i in 120:
				first.tick(g, 0.05)
				if first.phase == first.WALK: first.open(g)
				if g.state != "first_spell": break
		else:
			assert(g.state == "clone_growth" and g.clone_growth.vault.shortcut)
			for i in route: press_key(g, KEY_TAB)
			press_key(g, KEY_Q)
			assert(g.chest_focus >= 0)
			if route == 5:
				var old_save: Dictionary = g.climb_save.unpack(g)
				old_save.clone_growth.cleared_floor = 149
				old_save.clone_growth.pending = 1
				g.meta.checkpoint = Marshalls.raw_to_base64(var_to_bytes(old_save))
				g.climb_save.resume_run(g)
			for pick in route:
				assert(g.clone_growth.pending == route - pick)
				assert(g.clone_growth.vault.Region.hall(g) == pick)
				await check_sanctuary(g, 0)
				assert(g.clone_growth.ranks.size() == pick + 1)
				assert(g.meta.shards == price)
		assert(g.chest_ult == g.ACTIVE_ULTIMATES[route])
		assert(g.tower_floor() == maxi(1, route * 30))
		assert(g.difficulty_round() > previous)
		previous = g.difficulty_round()
		assert(g.state == "play")
		for foe in g.enemies:
			assert(is_equal_approx(foe.max, g.crowd.mob_health(g.tower_floor(), foe.type, foe.elite)))
		for i in 90:
			if g.state != "play": break
			g.step(1.0 / 30, 1.0 / 30)
		assert(g.elapsed > 0)
		if route > 0:
			var scout = menu.summit(g, route)
			g.boss_cycle_elapsed = 60
			g.update_room_spawns(0.03)
			assert(g.tower_floor() == route * 30 and g.boss_spawned and g.enemies.back().boss)
			assert(scout.title == g.crown.title() and scout.art != null)
		if route == 1:
			g.climb_save.capture(g)
			var old_boss: Dictionary = g.climb_save.unpack(g)
			old_boss.clone_growth.cleared_floor = 29
			g.meta.checkpoint = Marshalls.raw_to_base64(var_to_bytes(old_boss))
			g.climb_save.resume_run(g)
			assert(not g.portal_guide.vault(g) and g.clone_growth.pending == 0)
			g.state = "play"
		if route in [1,2,5]:
			g.enemies.clear()
			g.boss_spawned = false
			g.open_exit(g.player)
			assert(not g.portal_guide.vault(g))
			await walk_stairs(g)
			assert(g.tower_floor() == route * 30 + 1 and g.clone_growth.ranks.size() == route)
			assert(g.meta.apprentice_pages >= route)
		assert(g.meta.shards == price)
		g.state = "dead"
		g.retry_result()
		if route > 0:
			assert(g.state == "shortcut_fee" and menu.pending_route == route and g.meta.shards == price)
			click_box(g, menu.PAY)
			assert(g.meta.shards == 0)
			menu.start(g)
			assert(g.tower_floor() == route * 30 and g.meta.shards == 0)
		assert(first.route == route)
		if route > 0:
			assert(g.clone_growth.pending == route)
			assert(g.state == "clone_growth" and g.chest_ult == g.ACTIVE_ULTIMATES[route])
		else: assert(g.state == "play" and g.chest_ult == g.ACTIVE_ULTIMATES[0])
	await check_entry_cost(g)
	await check_swaps(g)
	check_swap_chain(g)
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
	g.meta.apprentice_pages = 0
	for n in [3, 30, 60, 90, 120, 150, 180, 210]:
		g.endless_round = n
		g.enter_endless_round()
		if n == 3:
			var c = g.clone_growth
			g.open_exit(g.player)
			assert(c.stone.is_finite() and g.state == "play")
			g.climb_save.capture(g)
			g.climb_save.resume_run(g)
			g.state = "play"
			assert(c.stone.is_finite() and not c.collect_stone(g, 1))
			g.queue_redraw()
			await process_frame
			await process_frame
			g.player = c.stone
			g.step(0.03, 0.03)
			assert(g.state == "clone_growth" and g.tower_floor() == 3)
			g.climb_save.resume_run(g)
			assert(c.offers == [c.TRAIL, c.COLLAPSE, c.FREEZE])
			press_key(g, KEY_2)
			assert(g.state == "play" and c.ranks.has(c.COLLAPSE) and not c.stone.is_finite())
			g.player = g.exit_position + Vector2.DOWN * 48
			g.interact83()
			assert(g.tower_floor() == 3 and g.portal_guide.walking)
			for i in 25:
				g.step(0.02)
				if g.passage.active(): break
			check_passage(g)
			assert(g.state == "play" and g.tower_floor() == 4 and c.pending == 0)
			g.restart(true)
			g.endless_round = 3
			g.enter_endless_round()
			g.open_exit(g.player)
			g.player = g.exit_position
			g.options84.skill_fx = false
			g.interact83()
			assert(g.passage.reduced)
			check_passage(g)
			g.options84.skill_fx = true
			assert(g.state == "play" and g.tower_floor() == 4 and c.ranks.is_empty() and not c.stone.is_finite())
			continue
		g.open_exit(g.player)
		await walk_stairs(g)
		await check_sanctuary(g, 1)
		assert(g.tower_floor() == n + 1)
		assert(g.meta.apprentice_pages == int(n/30))
	# A saved staircase from before the altar-first update has no choice yet.
	g.restart(true)
	g.endless_round = 30
	g.enter_endless_round()
	g.exit_open = true
	g.exit_position = g.player
	g.clone_growth.in_vault = true
	g.clone_growth.vault.climbing = true
	g.climb_save.capture(g)
	var legacy: Dictionary = g.climb_save.unpack(g)
	legacy.live["clone_growth.vault"].erase("reward")
	g.meta.checkpoint = Marshalls.raw_to_base64(var_to_bytes(legacy))
	g.climb_save.resume_run(g)
	assert(g.clone_growth.pending == 1 and not g.clone_growth.vault.climbing and g.clone_growth.offers.size() == 3)
	await check_golem(g)
	await check_evolutions(g)
	await check_clone_styles(g)
	await check_evolution_links(g)
	check_evolution_attire(g)
	check_evolution_fx(g)
	await check_link_ceremony(g)
	await check_runes(g)
	await check_sequences(g)
	await check_summits(g)
	check_boss_logic(g)
	check_region_art(g)
	check_upper_poses(g)
	check_lower_poses(g)
	await check_duel(g)
	await check_shared_day(g)
	check_memory_replay(g)
	await check_skins(g)
	await check_lessons(g)
	await check_retry(g)
	check_memory_lord(g)
	await check_clone_stats(g)
	await check_goal_hud(g)
	await check_trigger_guidance(g)
	await check_opening_pace(g)
	await check_opening_story(g)
	await check_letters(g)
	await check_signals(g)
	await check_reunion(g)
	await check_ending_gallery(g)
	await check_secret_climb(g)
	await check_half_reward(g)
	check_pet(g)
	check_pet_traits(g)
	check_pal_growth(g)
	await check_pet_meeting(g)
	await check_pet_art(g)
	await check_level_progress(g)
	print("PASS climb")
	quit()

# Include keyboard focus handling, which dispatch_input alone skips.
func tap(g, code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	g._unhandled_input(event)
	event.pressed = false
	g._unhandled_input(event)

func check_first_entry(g):
	var first = g.title_menu.first_spell
	assert(g.state == "title" and g.meta.runs == 0)
	tap(g, KEY_ENTER)
	assert(g.state == "first_spell")
	tap(g, KEY_1)
	tap(g, KEY_ENTER)
	for frame in 300:
		if first.phase == first.WALK: tap(g, KEY_ENTER)
		g._process(1.0 / 60)
		if g.state != "first_spell": break
	assert(g.state == "play" and g.chest_ult == 17)
	assert(g.collection.rewards.combat.guest==28 and g.collection.rewards.combat.active(g,g.collection.rewards))
	for frame in 90: g._process(1.0 / 60)
	var left: float = g.first_climb.reading
	assert(left > 0 and left < g.first_climb.READ_TIME)
	var saved: bool = g.climb_save.capture(g)
	assert(saved)
	g.climb_save.resume_run(g)
	assert(g.state == "pause" and is_equal_approx(left, g.first_climb.reading))
	assert(g.collection.rewards.combat.guest==28 and not g.collection.rewards.unlocked(g,28))
	tap(g, KEY_ESCAPE)
	assert(g.state == "play")
	for frame in 150: g._process(1.0 / 60)
	assert(g.first_climb.prompt == "swap" and g.kills == 0)
	tap(g, KEY_R)
	assert(g.swap_hits == 3 and g.first_climb.speed(g, 0.01) == 1.0)
	for frame in 42: g._process(1.0 / 60)
	tap(g, KEY_R)
	for frame in 24: g._process(1.0 / 60)
	assert(g.swap_casts == 2 and g.twin.paired and g.echo_bursts == 1)

func check_swap_feedback(g):
	var hero := Vector2(640, 190)
	var clone := Vector2(640, 540)
	for pair in [[hero, clone], [clone, hero], [hero, Vector2(820, 190)], [clone, Vector2(400, 540)],
			[Vector2(160, 180), Vector2(340, 180)], [Vector2(980, 530), Vector2(820, 530)]]:
		var center: Vector2 = g.first_climb.tip_position(pair[0], pair[1])
		var box := Rect2(center - Vector2(93, 24), Vector2(186, 48))
		for actor in pair:
			assert(not box.intersects(Rect2(actor - Vector2(36, 66), Vector2(72, 78))))
	var direction: Vector2 = g.twin.start.direction_to(g.twin.end)
	var offset: Vector2 = g.twin.rush.recoil(g.twin)
	assert(direction.dot(offset) > 0 and offset.length() < 5)
	g.options84.shake = false
	var still: Vector2 = g.dungeon_camera_offset()
	g.options84.shake = true
	assert((g.dungeon_camera_offset() - still).is_equal_approx(offset))
	g.twin.age = g.twin.rush.KICK_TIME * 0.4
	assert(g.twin.rush.recoil(g.twin).dot(direction) < 0)
	g.twin.age = g.twin.rush.KICK_TIME
	assert(g.twin.rush.recoil(g.twin).is_zero_approx())
	g.twin.age = 0
	for cue in ["twin", "star_lane", "swap_ready"]:
		var samples: PackedByteArray = g.audio_tracks[cue].stream.data
		var peak := 0
		for i in range(0, samples.size(), 2):
			peak = maxi(peak, absi(samples.decode_s16(i)))
		assert(peak > 5000 and peak < 32000)
		assert(samples.decode_s16(0) == 0 and samples.decode_s16(samples.size() - 2) == 0)

func check_swaps(g):
	g.restart(true, false, false, false, 0, 0)
	assert(g.enemies.size() == 3)
	g.double_active = true
	g.double_position = g.double_landing()
	for foe in g.enemies:
		assert(g.swap_path.crosses(foe, g.player, g.double_position, false))
	var before: Array = g.mastery(g.spells)
	g.begin_time_double()
	assert(g.swap_hits == 3 and g.twin.full and g.twin.rush.active)
	assert(g.hit_pause81 > 0.04 and g.impact_pulse > 0)
	check_swap_feedback(g)
	assert(g.rhythm.pierced == 2 and g.rhythm.prize_left > 0)
	var el: int = g.spells[0].element
	assert(g.mastery(g.spells)[el] == before[el] + 1)
	g.queue_redraw()
	await process_frame
	await process_frame
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(g.rhythm.pierced == 2 and not g.rhythm.pierce(g, 3))
	assert(g.mastery(g.spells)[el] == before[el] + 1)
	g.restart(true)
	g.enemies.clear()
	g.double_active = true
	g.double_position = g.player + Vector2.RIGHT * 140
	g.begin_time_double()
	assert(g.rhythm.pierced == 0 and g.hit_pause81 == 0)
	g.options84.hitstop = false
	g.options84.shake = false
	g.options84.glow = false
	g.double_recharge = 0
	g.spawn_enemy(false)
	g.enemies.back().p = g.player.lerp(g.double_position, 0.5)
	g.begin_time_double()
	assert(g.rhythm.pierced == 1 and g.hit_pause81 == 0 and g.impact_pulse == 0)
	g.options84.hitstop = true
	g.options84.shake = true
	g.options84.glow = true
	assert(g.rhythm.pierce(g, 1) and g.shield_hp == 8)
	assert(not g.rhythm.pierce(g, 5) and g.shield_hp == 8)
	for n in [4, 7, 10, 13, 31]:
		g.endless_round = n
		g.enter_endless_round()
		assert(g.rhythm.pierced == 0)
		assert(g.rhythm.goal(g) == {4:4, 7:6, 10:8, 13:0, 31:0}[n])

func check_golem(g):
	g.restart(true)
	g.endless_round = 171
	g.enter_endless_round()
	g.enemies.clear()
	g.boss_cycle_elapsed = 60
	g.update_room_spawns(0.01)
	var boss = g.enemies[0]
	var c = g.upper
	assert(g.crown == c and c.k == 16 and boss.boss)
	g.shield_hp = 50000
	for threshold in g.boss_thresholds():
		g.phase_guard = 0
		boss.hp = boss.max * threshold - 1
		g.step(0.03, 0.03)
		assert(g.seal_locked)
		for i in 3:
			g.phase_guard = 0
			var correct: Vector2 = c.archive.rune(c, 0)
			var wrong: Vector2 = c.archive.rune(c, 1)
			var beyond: Vector2 = correct + c.direction * 95
			assert(not c.swap_fits(g, c.center, beyond))
			assert(not c.swap_fits(g, c.center, wrong))
			assert(not c.swap_fits(g, wrong, correct))
			assert(c.swap_fits(g, correct, c.center))
			g.player = c.center
			g.double_position = wrong
			g.double_recharge = 0
			g.begin_time_double()
			g.step(0.03, 0.03)
			assert(c.count == i and g.seal_locked)
			g.player = c.center
			g.double_position = beyond
			g.double_recharge = 0
			g.begin_time_double()
			g.step(0.03, 0.03)
			assert(c.count == i and g.seal_locked)
			g.player = c.center
			g.double_recharge = 0
			assert(c.clone_pad(g).is_equal_approx(correct))
			var key := InputEventKey.new()
			key.keycode = KEY_Q
			key.pressed = true
			assert(g.swap_path.keyboard(g, key))
			key.pressed = false
			assert(g.swap_path.keyboard(g, key))
			g.double_recharge = 0
			assert(c.ready(g) and g.seal_prompt.objective(g) == g.seal_prompt.SWAP)
			g.queue_redraw()
			await process_frame
			await process_frame
			g.begin_time_double()
			g.step(0.03, 0.03)
			assert(c.count == i + 1)
		assert(not g.seal_locked)
	boss.hp = 0
	g.step(0.03, 0.03)
	assert(g.exit_open)

func check_evolutions(g):
	g.restart(true)
	var c = g.clone_growth
	for pair in c.EVOLUTIONS:
		c.reset()
		for id in [pair[0], pair[1]]:
			assert(c.recipe(id) == pair)
			assert(c.route_hint(g, id).contains(c.name_for(g, c.partner_id(pair, id))))
			assert(c.evolution(id).is_empty())
		c.acquire(g, pair[0])
		c.deal(g)
		assert(c.offers[0] == pair[1])
		c.acquire(g, pair[1])
		assert(c.evolution(pair[0]) == pair)
		assert(c.route_hint(g, pair[0]).contains(pair[3 if g.options84.english else 2]))
	c.reset()
	c.acquire(g, c.TRAIL)
	c.acquire(g, c.FEED)
	c.deal(g)
	assert(c.offers.size() == 3 and c.offers.has(c.TWIN) and c.offers.has(c.SHIELD))
	assert(c.offers[0] != c.offers[1] and c.offers.find(c.offers[2]) == 2)
	g.state = "play"
	g.double_active = true
	g.double_position = g.player + Vector2.RIGHT * 150
	g.enemies.clear()
	g.spawn_enemy(false)
	var foe = g.enemies[0]
	foe.p = g.player + Vector2.RIGHT * 30
	foe.hp = 10000
	c.reset()
	c.acquire(g, c.FEED)
	c.acquire(g, c.SHIELD)
	g.shield_hp = 0
	c.on_swap(g, g.double_position, g.player)
	assert(g.shield_hp == 4)
	c.stored = 1
	c.on_swap(g, g.double_position, g.player)
	assert(g.shield_hp == 8)
	g.shield_hp = 0
	c.stored = 3
	c.on_swap(g, g.double_position, g.player)
	assert(c.stored == 0 and g.shield_hp == 24)
	assert(c.activations[c.FEED] == 2)
	c.stored = 1
	c.on_swap(g, g.double_position, g.player)
	assert(c.activations[c.FEED] == 2)
	c.reset()
	c.acquire(g, c.FREEZE)
	c.acquire(g, c.COLLAPSE)
	c.on_swap(g, g.double_position, g.player)
	assert(foe.freeze > 0)
	for i in 10: c.tick(g, 0.03)
	assert(foe.freeze == 0 and foe.hp < 10000)
	assert(c.activations[c.COLLAPSE] == 1)
	c.reset()
	for id in [c.FREEZE, c.COLLAPSE, c.TRAIL, c.TWIN]: c.acquire(g,id)
	foe.boss = true
	foe.max = foe.hp
	c.swapped(g.double_position)
	c.on_swap(g,g.double_position,g.player)
	assert(foe.freeze == 0 and c.styles.boss_shatter)
	assert(c.explosions.size() == 12 and is_equal_approx(c.explosions[0][2], 0.60) and is_equal_approx(c.explosions[4][2], 0.32))
	for i in 12: c.tick(g,0.03)
	assert(not c.styles.boss_shatter and foe.freeze == 0)
	assert(c.activations[c.COLLAPSE] == 1 and c.activations["Frost Pursuit"] == 1)
	g.seal_locked = true
	c.swapped(g.double_position)
	c.on_swap(g,g.double_position,g.player)
	for i in 12: c.tick(g,0.03)
	assert(c.activations[c.COLLAPSE] == 1 and c.activations["Frost Pursuit"] == 1)
	g.seal_locked = false
	foe.boss = false
	c.reset()
	c.acquire(g, c.TRAIL)
	c.acquire(g, c.TWIN)
	for spell in g.spells: spell.shape = "Orbit"
	foe.p = g.player.lerp(g.double_position, 0.5)
	assert(c.fire(g, c.twin_pos(g), 0.4))
	assert(not c.fire(g, foe.p + Vector2.RIGHT * 350, 0.4))
	foe.p = g.player + Vector2.RIGHT * 30
	g.spells[0].shape = "Bolt"
	g.shots.clear()
	c.swapped(g.double_position)
	c.tick(g, 0.03)
	assert(c.activations[c.TRAIL] == 1)
	if g.options84.skill_fx:
		assert(c.cues.has(c.TRAIL))
		g.queue_redraw()
		await process_frame
		await process_frame
	assert(c.trail_left == 9 and c.twin_delay > 0 and g.shots.size() >= 2)
	for i in 38: c.tick(g, 0.03)
	assert(c.activations[c.TRAIL] == 3 and c.cues.is_empty())
	c.reset()
	c.acquire(g, c.MIRROR)
	c.acquire(g, c.COPY)
	g.shots.clear()
	g.ult_fx = 1.0
	c.on_swap(g, g.double_position, g.player)
	assert(not g.shots.is_empty())
	g.shots.clear()
	g.ult_fx = 0.0
	c.on_swap(g, g.double_position, g.player)
	assert(g.shots.is_empty() and c.activations[c.MIRROR] == 1)
	g.enemies.clear()
	g.ult_fx = 1
	c.on_swap(g, g.double_position, g.player)
	assert(c.activations[c.MIRROR] == 1)
	g.climb_save.capture(g)
	g.climb_save.resume_run(g)
	assert(c.activations[c.MIRROR] == 1 and c.cues.is_empty())
	c.reset()
	assert(c.activations.is_empty())

func check_duel(g):
	for perfect in [true, false]:
		g.restart(true)
		var past = g.past_mage
		past.fallen = true
		past.floor_number = 1
		past.build.assign([{"element": 0, "shape": "Bolt", "power": 5, "past": true}])
		var start: Vector2 = g.player
		var hp: float = g.hp
		var time: float = g.elapsed
		g._process(0.03)
		assert(g.state == "memory_room" and past.offered(g))
		g._process(14.0)
		assert(past.reunion == past.REUNION and g.elapsed == time)
		await process_frame
		await process_frame
		press_key(g, KEY_F)
		assert(past.duel == 0 and past.remaining == past.LIMIT)
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.1)
		assert(g.tower_floor() == 1)
		press_key(g, KEY_R)
		assert(past.duel == 1 and not past.hazard.is_empty())
		assert(past.room.connected and past.room.trace_time > 0)
		g.queue_redraw()
		await process_frame
		await process_frame
		g.climb_save.capture(g)
		g.climb_save.resume_run(g)
		assert(g.state == "memory_room" and past.room.paused)
		click_box(g, past.room.LEAVE)
		assert(not past.room.paused)
		assert(past.duel == 1 and not past.hazard.is_empty())
		g.queue_redraw()
		await process_frame
		await process_frame
		assert(past.hazard.counter and past.in_field(g.player))
		assert(past.in_field(past.hazard.center + Vector2(38, 40)))
		assert(not past.in_field(past.hazard.center + Vector2(39, 40)))
		g.options84.hints = false
		assert(not past.guide_goal(g).is_finite())
		g.options84.hints = true
		var goal: Vector2 = past.guide_goal(g)
		assert(goal.is_finite() and not past.in_field(goal) and past.aligned(goal, g.double_position))
		if perfect: click_box(g, Rect2(goal, Vector2.ZERO))
		for i in 20: g._process(0.05)
		assert(is_equal_approx(hp, g.hp) and g.elapsed == time)
		assert(past.room.hit != perfect)
		assert(past.hazard.is_empty())
		if not perfect:
			click_box(g, Rect2(goal, Vector2.ZERO))
			for i in 15: g._process(0.05)
		assert(past.aligned(g.player, g.double_position))
		press_key(g, KEY_R)
		assert(past.duel == -1 and past.inherited == 0 and past.flawless == perfect)
		assert(past.hazard.is_empty())
		g.queue_redraw()
		await process_frame
		await process_frame
		click_box(g, past.room.LEAVE)
		assert(g.state == "play" and g.player == start and g.elapsed == time)
		g.climb_save.capture(g)
		g.climb_save.resume_run(g)
		assert(past.inherited == 0 and past.flawless == perfect)
		assert(past.report().strength == (100 if perfect else 65))
	g.restart(true)
	g.past_mage.fallen = true
	g.past_mage.floor_number = 1
	g.past_mage.build.assign([{"element": 1, "shape": "Field", "power": 2}])
	g.past_mage.meet(g)
	g.past_mage.challenge(g)
	g.player = Vector2(730, 300)
	var room = g.past_mage.room
	press_key(g, KEY_R)
	assert(g.past_mage.duel == 0 and not room.connected and room.trace_time > 0)
	press_key(g, KEY_R)
	assert(g.player == room.trace_end)
	click_box(g, Rect2(room.FIELD.position, Vector2.ZERO))
	assert(room.target == room.FIELD.position + Vector2.ONE * 16)
	g.queue_redraw()
	await process_frame
	await process_frame
	for i in 205: g._process(0.05)
	assert(g.past_mage.duel == -1 and g.past_mage.inherited < 0)

	click_box(g, g.past_mage.room.LEAVE)
	assert(g.state == "play")
	g.restart(true)
	var past = g.past_mage
	past.fallen = true
	past.floor_number = 2
	past.build.assign([{"element": 1, "shape": "Field", "power": 2}])
	assert(not past.meet(g))
	g.endless_round = 2
	g.enter_endless_round()
	g._process(0.03)
	assert(g.state == "memory_room")
	click_box(g, past.room.TEAM)
	assert(g.state == "play" and past.armed and not past.offered(g))
	past.relay(g)
	assert(past.volley == 0 and not past.meet(g))
	g.climb_save.capture(g)
	g.climb_save.resume_run(g)
	g.state = "play"
	assert(not past.meet(g) and not past.offered(g))

func click_box(g, box: Rect2):
	var click := InputEventMouseButton.new()
	click.position = g.get_global_transform_with_canvas() * box.get_center()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	g.dispatch_input(click)

func check_skins(g):
	g.meta.viewed_homecomings=[]
	g.skins.normalize(g)
	g.skins.selected=4
	var balance: int = g.meta.shards
	g.skins.equip(g)
	assert(g.meta.skin==0 and g.meta.shards==balance and 4 not in g.meta.skins)
	g.state = "meta"
	var shop = g.skins
	g.meta.shards = shop.PRICES[1]
	click_box(g, shop.OPEN)
	assert(g.state == "skins")
	click_box(g, shop.card(3))
	click_box(g, shop.ACTION)
	assert(g.meta.skin == 0 and g.meta.shards == shop.PRICES[1])
	click_box(g, shop.card(1))
	assert(g.meta.skin == 0 and g.meta.shards == shop.PRICES[1])
	g.queue_redraw()
	await process_frame
	await process_frame
	click_box(g, shop.ACTION)
	assert(g.meta.skin == 1 and g.meta.shards == 0)
	for id in [0, 1, 1]:
		click_box(g, shop.card(id))
		click_box(g, shop.ACTION)
		assert(g.meta.skin == id and g.meta.shards == 0)
	click_box(g, g.sanctuary.BACK)
	assert(g.state == "meta")
	g.meta.skin = 0
	g.meta.skins = [0]
	g.load_meta()
	assert(g.meta.skin == 1 and g.meta.skins == [0, 1, shop.Orbit.HALF] and g.meta.shards == 0)
	# Ownership from a lower price tier remains valid, even at zero balance.
	g.meta.skins = [0, 1, 2]
	g.save_meta()
	g.load_meta()
	shop.selected = 2
	shop.equip(g)
	assert(g.meta.skin == 2 and g.meta.shards == 0)
	shop.selected = 1
	shop.equip(g)
	g.meta.shards = shop.PRICES[3]
	g.climb_save.blocked = true
	shop.selected = 3
	shop.equip(g)
	assert(shop.failed and g.meta.skin == 1 and not g.meta.skins.has(3) and g.meta.shards == shop.PRICES[3])
	g.climb_save.blocked = false

func press_key(g, code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	g.dispatch_input(event)
	event.pressed = false
	g.dispatch_input(event)

func start_guardian_lesson(g, floor_no: int):
	g.restart(true)
	assert(not g.first_climb.inaugural)
	g.endless_round = floor_no
	g.enter_endless_round()
	g.enemies.clear()
	g.boss_cycle_elapsed = 60
	g.update_room_spawns(0.01)
	var boss = g.enemies[0]
	boss.hp = boss.max * g.boss_thresholds()[0] - 1
	g.step(0.03, 0.03)
	assert(g.seal_locked and g.cues.teaching(g))

func check_lessons(g):
	g.meta.runs = 4
	g.meta.lessons = {"started": true}
	g.meta.seal_lesson_complete = false
	for floor_no in [3, 6, 9]:
		start_guardian_lesson(g, floor_no)
		g.options84.tutorial = false
		assert(not g.cues.teaching(g))
		g.options84.tutorial = true
		for i in 45:
			g._process(0.03)
			if g.phase_guard <= 0 and g.cues.lesson.remaining > 0: break
		g.seal_prompt.refresh(g)
		assert(g.cues.lesson.remaining > 0 and not g.cues.lesson.line(g).is_empty())
		g.queue_redraw()
		await process_frame
		await process_frame
		match floor_no:
			3:
				assert(g.boss_counter_regions[0].lesson)
				assert(g.seal_prompt.action == g.seal_prompt.SWAP)
				press_key(g, KEY_R)
				for i in 75:
					g.step(0.03, 0.03)
					if not g.seal_locked: break
				assert(g.meta.seal_lesson_complete)
			6:
				var guard: Vector2 = g.book_guard_point()
				assert(guard.is_finite())
				if not g.book_guarded(): press_key(g, KEY_Q)
				assert(g.book_guarded())
				for i in 50:
					g.step(0.03, 0.03)
					if not g.seal_locked: break
				assert(g.meta.lessons.has("book_block"))
			9:
				press_key(g, KEY_R)
				assert(g.boss_link.lure > 0)
				for i in 70:
					g.step(0.03, 0.03)
					if g.boss_link.ember > 0: break
				assert(g.boss_link.ember > 0)
				for i in 16: g._process(0.03)
				assert(g.cues.lesson.follow_up and g.cues.lesson.remaining > 0)
				assert(g.dungeon_view.scale.x > g.TOP_DOWN_ZOOM)
				g.player = g.boss_link.ember_exit(g, g.double_position)
				assert(g.player.is_finite())
				press_key(g, KEY_R)
				assert(g.meta.lessons.has("ember_swap"))
		assert(not g.seal_locked)
		g.seal_locked = true
		assert(not g.cues.teaching(g))
		g.seal_locked = false
		g.save_meta()
		g.load_meta()

	# Returning players still get the slow zoom, even with combat hints and hitstop off.
	var hints: bool = g.options84.hints
	var hitstop: bool = g.options84.hitstop
	g.options84.hints = false
	g.options84.hitstop = false
	assert(g.meta.seal_lesson_complete and g.meta.lessons.book_block and g.meta.lessons.ember_swap)
	for floor_no in [3, 6, 9]:
		start_guardian_lesson(g, floor_no)
		g.receive_xp(g.needed())
		for i in 56: g._process(0.03)
		g.seal_prompt.refresh(g)
		assert(g.seal_prompt.action in [g.seal_prompt.SWAP, g.seal_prompt.PLACE])
		assert(g.state == "play" and g.xp_stars.waiting(g) == "봉인 후 강화")
		assert(g.dungeon_view.scale.x > 1 and g.cues.lesson.weight == 1)
		var left: float = g.cues.lesson.remaining
		assert(g.climb_save.capture(g))
		var checkpoint: Dictionary = g.climb_save.unpack(g)
		g.climb_save.resume_run(g)
		assert(g.cues.lesson.remaining == left and g.cues.lesson.weight == 1)
		g.state = g.pause_return
		var before: float = g.elapsed
		g._process(0.03)
		assert(is_equal_approx(g.elapsed - before, 0.03 * g.cues.lesson.RATE))
		assert(g.dungeon_view.scale.x > 1 and g.cues.lesson.remaining < left)
		checkpoint.live.erase("cues.lesson")
		g.meta.checkpoint = Marshalls.raw_to_base64(var_to_bytes(checkpoint))
		g.climb_save.resume_run(g)
		g.state = g.pause_return
		g._process(0.03)
		assert(g.cues.lesson.started and g.cues.lesson.remaining > 0)
		g.options84.tutorial = false
		before = g.elapsed
		g._process(0.03)
		assert(is_equal_approx(g.elapsed - before, 0.03))
		assert(is_equal_approx(g.dungeon_view.scale.x, g.TOP_DOWN_ZOOM))
		g.options84.tutorial = true
	g.options84.hints = hints
	g.options84.hitstop = hitstop

func check_passage(g):
	var floor_no: int = g.tower_floor()
	var old_state: String = g.state
	assert(g.passage.active())
	g._process(0.05)
	assert(g.state == old_state and g.tower_floor() == floor_no)
	for i in 14:
		g._process(0.05)
		if g.passage.elapsed >= g.passage.CLOSE: press_key(g, KEY_1)
		if not g.passage.active(): break
	assert(not g.passage.active() and not g.clone_growth.vault.committed)

func walk_stairs(g):
	var floor_no: int = g.tower_floor()
	g.player = g.exit_position + Vector2.DOWN * 42
	g.queue_redraw()
	await process_frame
	await process_frame
	g.step(0.02)
	assert(g.state == "play" and g.tower_floor() == floor_no)
	Input.action_press("ui_up")
	for i in 25:
		g.step(0.02)
		if g.passage.active(): break
	Input.action_release("ui_up")
	check_passage(g)
	assert(g.state == "clone_growth" or g.tower_floor() == floor_no + 1)

func check_sanctuary(g, index: int):
	var c = g.clone_growth
	var v = c.vault
	var floor_no: int = g.tower_floor()
	var next: int = floor_no + int(g.exit_open)
	var pages: int = g.meta.apprentice_pages
	var offers: Array = c.offers.duplicate()
	var remaining: int = c.pending - 1
	var zone: int = v.Region.hall(g)
	if g.exit_open:
		assert(zone == posmod(int(floor_no/30)-1,6) and v.Region.field(g) == zone)
	assert(c.in_vault and remaining >= 0 and not v.climbing and offers.size() == 3)
	g.climb_save.resume_run(g)
	assert(g.state == "clone_growth" and offers == c.offers)
	g.queue_redraw()
	await process_frame
	await process_frame
	press_key(g, [KEY_1, KEY_2, KEY_3][index])
	for i in 42: v.tick(g, 0.05)
	if v.ceremony.active(): press_key(g, KEY_SPACE)
	assert(v.climbing and g.state == "clone_growth" and c.pending == remaining)
	assert(v.Region.hall(g) == zone)
	var rank: int = c.ranks[offers[index]]
	press_key(g, KEY_3)
	assert(g.tower_floor() == floor_no and v.pos.y == v.BASE)
	Input.action_press("ui_up")
	for i in 9: v.tick(g, 0.05)
	Input.action_release("ui_up")
	var at: Vector2 = v.pos
	assert(at.y < v.BASE and at.y > v.TOP)
	g.climb_save.capture(g)
	g.climb_save.resume_run(g)
	assert(v.climbing and v.pos == at and v.selected == index)
	assert(v.Region.hall(g) == zone)
	if next == floor_no:
		assert(g.apprentice.chapter(g) == -1 and g.meta.apprentice_pages == pages)
	else:
		assert(g.apprentice.chapter(g) == int(floor_no/30)-1)
		assert(g.read_meta_snapshot(g.META_SAVE).apprentice_pages == maxi(pages,int(floor_no/30)))
	g.queue_redraw()
	await process_frame
	await process_frame
	if floor_no == 60:
		var tap := InputEventScreenTouch.new()
		tap.pressed = true
		v.touch(g, tap, Vector2(640, 145))
		tap.pressed = false
		v.touch(g, tap, Vector2(640, 145))
	else: Input.action_press("ui_up")
	for i in 40:
		v.tick(g, 0.05)
		if g.passage.active(): break
	Input.action_release("ui_up")
	check_passage(g)
	assert(g.tower_floor() == next and not v.climbing and c.pending == remaining)
	if remaining:
		assert(g.state == "clone_growth" and c.in_vault and v.shortcut and c.offers.size() == 3)
		assert(v.Region.hall(g) == (zone+1)%6 and g.passage.accent == v.Region.LIGHT[(zone+1)%6])
	else:
		assert(g.state == "play" and not c.in_vault)
	assert(c.ranks[offers[index]] == rank)

func check_entry_cost(g):
	var menu = g.title_menu
	var checkpoint: String = g.meta.checkpoint
	var history: Array = g.meta.endless_journal
	g.meta.endless_journal = [{"floor": 0, "spire_start": true, "build": [[1, "Bolt", 1]]}]
	assert(menu.memory_hint(g, 2).contains("60") and menu.memory_hint(g, 2) != menu.memory_hint(g, 3))
	g.meta.endless_journal[0].retired = true
	assert(menu.memory_hint(g, 1).is_empty())
	g.meta.endless_journal = history
	g.state = "title"
	g.load_meta()
	assert(g.meta.shards == 0 and checkpoint == g.meta.checkpoint)
	menu.start(g)
	assert(g.state == "clone_growth" and g.tower_floor() == 150 and g.meta.shards == 0)
	g.state = "dead"
	g.retry_climb()
	click_box(g, menu.PAY)
	assert(g.state == "shortcut_fee" and g.meta.shards == 0)
	press_key(g, KEY_ESCAPE)
	assert(g.state == "dead" and g.meta.checkpoint == checkpoint)
	g.state = "title"
	g.meta.shards = menu.ENTRY_COSTS[5]
	g.climb_save.blocked = true
	menu.new_run(g)
	click_box(g, menu.CANCEL)
	assert(g.state == "title" and g.meta.shards == menu.ENTRY_COSTS[5] and g.meta.checkpoint == checkpoint)
	menu.new_run(g)
	click_box(g, menu.PAY)
	assert(g.state == "title" and g.climb_save.failed and g.meta.shards == menu.ENTRY_COSTS[5])
	assert(g.meta.checkpoint == checkpoint)
	g.climb_save.blocked = false
	g.meta.shards = menu.ENTRY_COSTS[1]
	menu.new_run(g)
	click_box(g, menu.PAY)
	assert(g.state == "shortcut_fee" and g.meta.checkpoint == checkpoint)
	g.meta.spire_unlocked = false
	click_box(g, menu.fee_box(2))
	assert(menu.pending_route == 5)
	g.meta.spire_unlocked = true
	click_box(g, menu.fee_box(1))
	assert(menu.pending_route == 1 and g.meta.shards == menu.ENTRY_COSTS[1])
	click_box(g, menu.PAY)
	assert(g.state == "clone_growth" and g.tower_floor() == 30 and g.meta.shards == 0)
	g.state = "title"
	g.queue_redraw()
	await process_frame
	await process_frame
	click_box(g, menu.LEGACIES)
	assert(g.state == "loadout" and g.sanctuary.expanded)
	g.queue_redraw()
	await process_frame
	await process_frame
	press_key(g, KEY_ESCAPE)
	assert(g.state == "title")
	press_key(g, KEY_L)
	assert(g.state == "loadout" and g.sanctuary.expanded)
	click_box(g, g.sanctuary.FOLD)
	assert(g.state == "title")
	click_box(g, menu.BUILD)
	click_box(g, g.sanctuary.LEGACIES)
	assert(g.sanctuary.expanded)
	press_key(g, KEY_ESCAPE)
	assert(g.state == "loadout" and not g.sanctuary.expanded)

func check_runes(g):
	g.restart(true)
	var c = g.clone_growth
	var rune = c.rune
	for n in [15, 45, 75, 105, 135, 165, 195]:
		g.endless_round = n
		g.enter_endless_round()
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.03)
		assert(g.boss_spawned and g.enemies.back().boss)
		g.boss_phase = g.boss_thresholds().size()
		g.enemies.back().hp = 0
		g.step(0.03, 0.03)
		assert(g.exit_open and c.stone.is_finite() and g.state == "play")
		assert(g.on_floor(c.stone, 14) and c.stone.distance_to(g.exit_position) > 112)
		var previous: int = rune.active
		if n != 105:
			g.player = c.stone
			assert(not c.collect_stone(g, 0.1))
			assert(c.collect_stone(g, 0.8))
			g.climb_save.resume_run(g)
			assert(g.state == "clone_growth" and rune.choosing and not c.in_vault)
			g.queue_redraw()
			await process_frame
			await process_frame
			var id := (previous + 1) % 3
			press_key(g, [KEY_1, KEY_2, KEY_3][id])
			assert(g.state == "play" and rune.active == id and not rune.choosing)
			assert(c.ranks.is_empty() and c.pending == 0)
		g.player = g.exit_position
		g.enter_exit()
		assert(g.tower_floor() == n + 1 and not c.stone.is_finite())
		if n == 105: assert(rune.active == previous)
	for id in [rune.LANCE, rune.WARD, rune.RELAY]:
		g.restart(true)
		assert(rune.active == -1)
		g.endless_round = 16
		g.enter_endless_round()
		g.double_active = true
		g.double_position = g.player + Vector2.RIGHT * (150 if id == rune.WARD else 220)
		g.enemies.clear()
		g.shield_hp = 0
		rune.equip(id)
		g.seal_locked = true
		assert(not rune.ready(g, g.player, g.double_position, 2))
		g.seal_locked = false
		assert(not rune.ready(g, g.player, g.double_position, 0))
		if id == rune.LANCE: assert(not rune.ready(g, g.player, g.player + Vector2(219, 0), 1))
		if id == rune.WARD: assert(not rune.ready(g, g.player, g.player + Vector2(151, 0), 1))
		if id == rune.RELAY: assert(not rune.ready(g, g.player, g.double_position, 1))
		for i in (2 if id == rune.RELAY else 1):
			g.spawn_enemy(false)
			g.enemies.back().p = g.player.lerp(g.double_position, 0.4 + 0.2 * i)
			g.enemies.back().hp = 10000
		var power: float = g.spell_damage(g.swap_spell()) * 1.65
		g.begin_time_double()
		assert(rune.uses == 1)
		if id == rune.LANCE: assert(is_equal_approx(10000 - g.enemies[0].hp, power * 1.5))
		if id == rune.WARD: assert(g.shield_hp == 6)
		if id == rune.RELAY: assert(g.double_recharge <= 0.6)
		g.queue_redraw()
		await process_frame
		await process_frame
		assert(g.climb_save.capture(g))
		g.climb_save.resume_run(g)
		assert(rune.active == id and rune.uses == 1)
		if id == rune.WARD:
			g.shield_hp = 22
			rune.trigger(g, g.player, g.double_position, 1)
			assert(g.shield_hp == 24)
			g.shield_hp = 30
			rune.trigger(g, g.player, g.double_position, 1)
			assert(g.shield_hp == 30 and rune.uses == 2)

# Find a reachable spot that is clear for the entire beat, including moving sweeps.
func dodge_spot(g) -> Vector2:
	for radius in [96, 135, 168, 200]:
		for i in 24:
			var offset := Vector2.from_angle(i * TAU / 24) * float(radius)
			var p: Vector2 = g.player + offset
			var clear := true
			for m in g.boss_counter_regions:
				if m.has("sweep"):
					if g.seal_pressure.sweeps.contact(g, m, p, 0, m.art_span) < INF: clear = false
				elif g.mirror.inside(m, p): clear = false
			if not clear: continue
			for j in range(1, 13):
				if not g.on_floor(g.player + offset * j / 12.0, 14): clear = false
			if clear: return p
	return Vector2.INF

func check_sequences(g):
	var seq = g.sequences
	var seen := {}
	g.restart(true)
	for n in range(3, 361, 3):
		var steps: Array = seq.plan(n, 0)
		if n < 12:
			assert(steps.is_empty())
			continue
		assert(not seen.has(str(steps)), "Duplicate sequence on F%d" % n)
		seen[str(steps)] = n
		assert(steps != seq.plan(n, 1))
		for i in steps.size(): assert(steps.find(steps[i]) == i)
		g.endless_round = n
		g.enter_endless_round()
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.03)
		var boss = g.enemies.back()
		assert(boss.boss)
		boss.major_clock = 0
		g.phase_guard = 0
		g.double_active = false
		g.step(0.03, 0.03)
		assert(seq.live(g), "Missing pattern on F%d" % n)
		assert(g.boss_counter_regions[0].sequence == steps)
		g.double_active = false
		g.mirror.bait = 0
		for i in steps.size():
			assert(seq.live(g) and g.boss_counter_regions[0].beat == i, "Interrupted F%d step %d" % [n, i])
			var mark = g.boss_counter_regions[0]
			assert(mark.warning >= 1.0 and not seq.caption(g).is_empty())
			if n == 171 and i == 1:
				g.update_biome82(0.21)
				assert(g.climb_save.capture(g))
				g.climb_save.resume_run(g)
				g.state = "play"
				boss = g.mirror.boss(g)
				assert(seq.live(g) and g.boss_counter_regions[0].beat == i)
				assert(is_equal_approx(g.boss_counter_regions[0].warning, mark.warning))
			if n in [30, 63, 171, 183]:
				g.queue_redraw()
				await process_frame
				await process_frame
			var destination := dodge_spot(g)
			assert(destination.is_finite(), "No escape on F%d step %d" % [n, i])
			var timeout := 0.0
			for m in g.boss_counter_regions: timeout = maxf(timeout, m.warning + m.duration)
			for frame in ceili(timeout / 0.04) + 3:
				g.player = g.player.move_toward(destination, 245 * 0.04)
				g.update_biome82(0.04)
				if not seq.live(g) or g.boss_counter_regions[0].beat != i: break
		assert(not seq.live(g) and g.boss_exposure > 0, "No opening on F%d" % n)
		assert(not seq.due(g, boss))
		assert(seq.due(g, boss))
		g.boss_phase = 1
		assert(not seq.due(g, boss))
		g.seal_locked = true
		assert(not seq.due(g, boss))
		g.seal_locked = false
	# Intercept both fork branches with the clone before they reach the player.
	g.restart(true)
	g.endless_round = 42
	g.enter_endless_round()
	g.boss_cycle_elapsed = 60
	g.update_room_spawns(0.03)
	var enemy = g.enemies.back()
	seq.cast(g, enemy)
	g.double_active = true
	g.double_position = g.boss_counter_regions[0].sweep[1]
	for frame in 80: g.update_biome82(0.04)
	assert(not seq.live(g) and g.boss_exposure > 0 and not g.boss_pattern_hit)
	# Standing on the cross must hurt and deny the opening.
	g.restart(true)
	g.endless_round = 12
	g.enter_endless_round()
	g.boss_cycle_elapsed = 60
	g.update_room_spawns(0.03)
	g.double_active = false
	g.shield_hp = 0
	g.boss_hit_grace = 0
	var hp: float = g.hp
	seq.cast(g, g.enemies.back())
	for frame in 55: g.update_biome82(0.04)
	assert(g.hp < hp and g.boss_pattern_hit and g.boss_exposure <= 0)
	# Reaching the golem seal mid-sequence removes all pending attacks.
	g.restart(true)
	g.endless_round = 171
	g.enter_endless_round()
	g.boss_cycle_elapsed = 60
	g.update_room_spawns(0.03)
	var golem = g.enemies.back()
	seq.cast(g, golem)
	golem.hp = golem.max * g.boss_thresholds()[0] - 1
	g.step(0.03, 0.03)
	assert(g.seal_locked and not seq.live(g) and not seq.advance(g))
	assert(not g.biome_marks82.any(func(m): return m.get("signature", false)))

func check_boss_logic(g):
	var seq = g.sequences
	var memory = seq.memory
	var pressure = g.seal_pressure
	assert(g.SealClues.CLUES.size() == 60)
	assert(memory.answer(memory.MIDDLE, [30, 10, 20]) == 2)
	assert(memory.answer(memory.SKIP_NEAR, [10, 30, 20]) == 1)
	assert(memory.answer(memory.SKIP_FAR, [10, 20, 30]) == 1)
	assert(memory.answer(memory.FROM_FIRST, [0, 190, 110]) == 1)
	assert(memory.answer(memory.FROM_LAST, [180, 115, 0]) == 0)
	var phases := 0
	var rules := {}
	g.restart(true)
	for n in range(3, 361, 3):
		g.endless_round = n
		g.enter_endless_round()
		g.enemies.clear()
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.03)
		var boss: Dictionary = g.mirror.boss(g)
		assert(not boss.is_empty() and not g.boss_title().is_empty())
		if n >= 18:
			var route: Array = seq.plan(n, 0)
			var p: Vector2 = g.player
			var previous := [p + Vector2(-165, 35), p + Vector2(105, -89)].slice(0, route.size() - 2)
			boss.sequence_turn = 1
			g.phase_guard = 0
			g.double_active = true
			seq.beat(g, route, route.size() - 2, boss.p, 1, previous)
			var lead: Dictionary = g.boss_counter_regions[0]
			assert(memory.active(g) and lead.read_time > 2)
			rules[lead.recall] = true
			var correct: Vector2 = lead.prints[lead.solution]
			assert(correct.distance_to(p) <= g.swap_path.RANGE and g.on_floor(correct, 13))
			g.double_position = correct
			g.player = correct
			assert(not memory.counter(g, lead, boss))
			g.player = p + Vector2(0, 100)
			if lead.prints.size() > 1:
				g.double_position = lead.prints[(lead.solution + 1) % lead.prints.size()]
				assert(not memory.counter(g, lead, boss))
			if n == 18:
				g.double_active = false
				g.double_recharge = 0
				press_key(g, KEY_Q)
				assert(g.double_active and g.double_position.is_equal_approx(correct))
			if n == 306:
				g.update_biome82(0.28)
				assert(g.climb_save.capture(g))
				g.climb_save.resume_run(g)
				g.state = "play"
				boss = g.mirror.boss(g)
				var restored: Dictionary = g.boss_counter_regions[0]
				assert(restored.prints == lead.prints and restored.solution == lead.solution)
				assert(restored.read_left == lead.read_left)
			g.double_position = correct
			g.biome_marks82.clear()
			g.update_biome82(0.03)
			assert(not seq.live(g) and g.boss_exposure > g.BOSS_EXPOSURE_DURATION)
			assert(g.double_recharge == 0)
		# Enter every native seal, including both phases on the second circuit.
		# Clear each after checking its live state so the next threshold is reachable.
		for threshold in g.boss_thresholds():
			g.phase_guard = 0
			boss.hp = boss.max * threshold - 1
			g.step(0.03, 0.03)
			assert(g.seal_locked and not memory.active(g), "Missing seal on F%d" % n)
			g.phase_guard = 0
			g.seal_prompt.refresh(g)
			assert(not g.seal_caption().is_empty())
			for lang in [true, false]:
				g.options84.english = lang
				assert(not g.SealClues.line(g).is_empty())
			pressure.watch(g, 35.0)
			assert(pressure.misses == 0 and pressure.impact_left == 0)
			if n == 171:
				pressure.miss(g)
				assert(pressure.misses == 1)
				g.crown.count = 1
				pressure.watch(g, 0.1)
				assert(pressure.misses == 0 and pressure.elapsed == 0)
			g.update_biome82(0.04)
			g.complete_clone_seal()
			phases += 1
	assert(phases == 191 and rules.size() == memory.RULES.size())
	print("PASS boss logic: 120 fights, %d phases, %d memory rules" % [phases, rules.size()])

func check_summits(g):
	var s = g.summit
	var routes := {}
	for n in range(30, 361, 30):
		g.restart(true)
		g.endless_round = n
		g.enter_endless_round()
		g.enemies.clear()
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.03)
		var boss = g.enemies.back()
		g.shield_hp = 5000
		g.phase_guard = 0
		boss.hp = boss.max * 0.64
		g.step(0.03, 0.03)
		assert(g.seal_locked and not s.live(g) and g.boss_phase == 1)
		g.complete_clone_seal()
		g.phase_guard = 0
		boss.hp = boss.max * 0.29
		g.step(0.03, 0.03)
		assert(s.live(g) and g.boss_phase == 2 and g.crown.count == 0)
		assert(s.kind == (n / 30 - 1) % 6)
		assert(s.returning == (n > 180))
		g.phase_guard = 0
		g.journey_boss_reinforce = 100
		var route := []
		for i in g.crown.goal:
			var mode: int = s.rule(g)
			route.append(mode)
			assert(g.cues.retry_tip(g).size() == 2)
			g.player = s.hub
			g.double_position = s.hub
			assert(not s.update(g, boss, 0.05))
			assert(g.crown.count == i)
			if mode != s.MOON:
				if s.blind_return(g) or (mode == s.FLEET and s.returning):
					assert(s.objective(g, g.seal_prompt) == g.seal_prompt.NONE)
				else:
					assert(s.objective(g, g.seal_prompt) in [g.seal_prompt.PLACE, g.seal_prompt.STEP])
				assert(g.on_floor(s.hero_goal(g), 14) and g.on_floor(s.copy_goal(g), 14))
				g.player = s.hero_goal(g)
				g.double_position = s.copy_goal(g)
			match mode:
				s.FORGE:
					assert(not s.update(g, boss, 0.03))
					assert(s.timer > 0 and not s.accepted)
					assert(not s.update(g, boss, s.HAMMER + 0.05) and g.crown.count == i)
					assert(not s.update(g, boss, 0.03))
					g.double_recharge = 0
					g.begin_time_double()
					assert(s.accepted and g.crown.count == i)
					s.timer = 0.02
				s.TIDE:
					g.player = s.hub - s.axis(g) * 145
					assert(not s.update(g, boss, s.PERIOD) and g.crown.count == i)
					g.player = s.hero_goal(g)
					assert(s.protected(g))
					s.elapsed = s.PERIOD - 0.02
				s.CLOCK:
					g.double_recharge = 0
					g.begin_time_double()
					assert(not s.accepted)
					g.player = s.hero_goal(g) + Vector2(13, 7)
					g.double_position = s.copy_goal(g) + Vector2(7, 9)
					s.elapsed = 2.1
					g.double_recharge = 0
					g.begin_time_double()
					assert(s.accepted)
				s.REWRITE:
					assert(s.written_from.distance_to(s.written_to) > 160)
					var spin: int = {270:1, 300:-1, 360:[0, 1, -1][s.order[0]]}.get(n, 0)
					var angle := spin * PI / 2
					g.player = s.hub + (s.written_from - s.hub).rotated(angle)
					g.double_position = s.hub + (s.written_to - s.hub).rotated(angle)
					g.double_recharge = 0
					g.begin_time_double()
					assert(not s.accepted)
					if s.returning:
						assert(s.retry > 0)
						assert(s.opposite_pad(g.player).is_equal_approx(g.double_position))
					g.double_recharge = 0
					g.begin_time_double()
					assert(s.accepted)
				s.MOON:
					if i == 0:
						g.player = s.moon(s.order[1])
						assert(not s.update(g, boss, 3) and s.elapsed == 0)
						g.player = s.hub
						assert(not s.update(g, boss, 0.1))
						s.elapsed = 3
					var order_index: int = 2 - i if n in [300, 330] else i
					g.player = s.moon(s.order[order_index])
					assert(g.on_floor(g.player, 14))
				s.FLEET:
					if s.returning:
						var index: int = i - 3 if n == 330 else 5 - i
						assert(s.ship(g).is_equal_approx(s.moon(s.order[index])))
						g.player = s.moon(s.order[(index + 1) % 3])
						assert(not s.update(g, boss, 0.65) and s.charge == 0)
					g.player = s.hub * 2 - s.hero_goal(g)
					assert(not s.update(g, boss, 0.6) and s.charge == 0)
					g.player = s.hero_goal(g)
					assert(not s.update(g, boss, 0.54))
					g.player = s.hero_goal(g)
			assert(g.climb_save.capture(g))
			var clock: float = s.elapsed
			var order: Array = s.order.duplicate()
			g.climb_save.resume_run(g)
			g.state = "play"
			boss = g.mirror.boss(g)
			assert(s.live(g) and s.elapsed == clock and s.order == order and s.rule(g) == mode)
			g.queue_redraw()
			await process_frame
			await process_frame
			g.step(0.03, 0.03)
			assert(g.crown.count == i + 1, "F%d step %d" % [n, i])
		assert(not g.seal_locked and g.boss_exposure > 0)
		assert(not routes.has(str(route)), "Repeated summit on F%d" % n)
		routes[str(route)] = n

func check_retry(g):
	var first = g.title_menu.first_spell
	for i in 3:
		first.begin(g)
		assert(first.preview_index() < 0)
		g.queue_redraw()
		await process_frame
		await process_frame
		press_key(g, KEY_1 + i)
		assert(g.ACTIVE_ULTIMATES[first.preview_index()] == first.Page.PICKS[i])
		first.begin(g)
		click_box(g, first.Page.pick_box(i))
		assert(first.preview_index() >= 0 and g.ACTIVE_ULTIMATES[first.preview_index()] == first.Page.PICKS[i])
	g.restart(true, false, false, false, 0, 17, 2)
	var spells = g.spells.duplicate(true)
	g.finish(false)
	assert(g.state == "dead")
	g.queue_redraw()
	await process_frame
	await process_frame
	click_box(g, g.RESULT_RETRY)
	assert(g.state == "play" and g.tower_floor() == 1 and g.past_mage.fallen)
	assert(g.chest_ult == 17 and g.chest_focus == 2 and g.spells == spells)
	g._process(0.03)
	assert(g.state == "memory_room" and g.past_mage.offered(g))
	tap(g, KEY_E)
	assert(g.state == "play" and g.past_mage.teamed)
	g.finish(false)
	tap(g, KEY_ENTER)
	assert(g.state == "play" and g.chest_ult == 17 and g.chest_focus == 2)
	g.finish(false)
	click_box(g, g.RESULT_CHEST)
	assert(g.state == "first_spell" and first.preview_index() < 0)

func check_region_art(g):
	var art = g.region_art
	for zone in 6:
		assert(art.route(zone * 30 + 1) == zone and art.route(zone * 30 + 30) == zone)
		assert(art.route(181 + zone * 30) == zone)
		assert(art.stamp(zone, true) == art.stamp(zone, true))
		assert(art.stamp(zone, false) != art.stamp(zone, false, true))
	for i in 80:
		assert(g.familiars.texture(i).get_width() > 0)
	for n in range(3, 184, 3):
		g.restart(true)
		g.endless_round = n
		g.enter_endless_round()
		g.enemies.clear()
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.01)
		assert(art.entering(g))
		var boss = g.enemies.back()
		var origin: Vector2 = boss.p
		var focus: Vector2 = art.frame(g, g.player, g.TOP_DOWN_FRAME_CENTER, g.TOP_DOWN_ZOOM)
		var screen: Vector2 = g.TOP_DOWN_FRAME_CENTER + (boss.p - focus) * g.TOP_DOWN_ZOOM
		assert(screen.y >= 220 and boss.p == origin)
		if n in [30, 60, 90, 120]:
			g.boss_start_time -= 3
			var settled: Vector2 = art.frame(g, g.player, g.TOP_DOWN_FRAME_CENTER, g.TOP_DOWN_ZOOM)
			var feet: Vector2 = g.TOP_DOWN_FRAME_CENTER + (origin - settled) * g.TOP_DOWN_ZOOM
			assert(feet.y - 222 * g.TOP_DOWN_ZOOM >= 90 and boss.p == origin)
			g.boss_start_time += 3
		var clock: float = g.boss_clock
		g.boss_clock = 0.4
		assert(not art.entering(g))
		g.boss_clock = clock
		g.seal_locked = true
		assert(not art.entering(g))
		g.seal_locked = false
		g.elapsed += art.DURATION + 0.01
		assert(not art.entering(g))

func check_upper_poses(g):
	var upper = g.upper
	var portraits := {}
	for k in 20:
		for frame in 6:
			var tex: Texture2D = upper.art.sprite(k, 0, frame)
			assert(tex.get_size() == Vector2(48, 48) and tex == upper.art.sprite(k, 0, frame))
			var pixels := tex.get_image().get_data()
			if frame == upper.Pose.REST:
				assert(not portraits.has(hash(pixels)))
				portraits[hash(pixels)] = true
			if frame == upper.Pose.STRIKE:
				assert(pixels != upper.art.sprite(k, 0, upper.Pose.HOLD).get_image().get_data())
		g.restart(true)
		g.endless_round = 123 + 3*k
		g.enter_endless_round()
		g.enemies.clear()
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.01)
		var e: Dictionary = g.enemies.back()
		assert(g.crown == upper and upper.k == k)
		g.phase_guard = 0
		g.shield_hp = 5000
		e.major_clock = 10
		g.boss_clock = 0.4
		assert(upper.attack_pose(g, e) == upper.Pose.PREPARE)
		g.boss_clock = 0.01
		assert(upper.attack_pose(g, e) == upper.Pose.HOLD)
		g.step(0.02, 0.02)
		assert(upper.attack_pose(g, e) == upper.Pose.STRIKE)
		assert(g.shots.any(func(shot): return shot.hostile))
		e.attack_release = 0.06
		assert(upper.attack_pose(g, e) == upper.Pose.RETURN)
		upper.signature(g, e)
		var mark: Dictionary = g.boss_counter_regions[0]
		mark.warning = 0.14
		assert(upper.attack_pose(g, e) == upper.Pose.HOLD)
		mark.active = true
		assert(upper.attack_pose(g, e) == upper.Pose.STRIKE)
		g.seal_locked = true
		assert(upper.attack_pose(g, e) == upper.Pose.REST)

func lower_frame(g, n: int, hit: bool) -> Texture2D:
	var frame := 3 if hit else 2
	var pose: int = g.crown.Pose.STRIKE if hit else g.crown.Pose.HOLD
	if n <= 15: return g.moon_guardians.texture(g.stage, frame)
	if g.crown.id < 0: return g.archipelago.keepers.texture(g.island_region, frame)
	if g.crown == g.dream_boss: return g.crown.texture(g.crown.id, pose)
	var k: int = g.sovereign.key
	if k in [5, 6, 7, 8]: return g.sovereign.reef.texture(k, frame)
	if k in [10, 11, 12, 13]: return g.sovereign.clocks.texture(k, frame)
	return g.sovereign.portrait(0, k, false, pose)

func check_lower_poses(g):
	var seen := {}
	for n in range(3, 121, 3):
		g.restart(true)
		g.endless_round = n
		g.enter_endless_round()
		g.enemies.clear()
		g.boss_cycle_elapsed = 60
		g.update_room_spawns(0.01)
		var e: Dictionary = g.enemies.back()
		var hold := lower_frame(g, n, false)
		var hit := lower_frame(g, n, true)
		assert(hit == lower_frame(g, n, true))
		var pixels := hit.get_image().get_data()
		assert(pixels != hold.get_image().get_data() and not seen.has(hash(pixels)), str(n))
		seen[hash(pixels)] = true
		g.phase_guard = 0
		g.shield_hp = 5000
		e.major_clock = 10
		g.boss_clock = 0.01
		assert(g.crown.sheet_pose(g, e, 0) == 2)
		g.step(0.02, 0.02)
		if n == 3:
			assert(e.attack_windup > 0)
			for i in 80:
				if e.attack_windup <= 0: break
				g.step(0.02, 0.02)
		assert(e.attack_release > 0 and g.crown.sheet_pose(g, e, 0) == 3, str(n))
		e.attack_release = 0.06
		assert(g.crown.sheet_pose(g, e, 0) == 1)
		g.seal_locked = true
		assert(g.crown.sheet_pose(g, e, 4) == 4)

func check_swap_chain(g):
	g.restart(true, false, false, false, 0, 17)
	g.first_climb.inaugural = false
	g.double_active = true
	g.double_position = g.double_landing()
	for e in g.enemies: e.hp = 1
	tap(g, KEY_R)
	assert(g.twin.full and g.twin.combo_kills == 3 and g.twin.can_queue(g))
	g.boss_spawned = true
	assert(not g.twin.can_queue(g))
	g.boss_spawned = false
	tap(g, KEY_R)
	tap(g, KEY_R)
	assert(g.twin.queued and g.swap_casts == 1)
	g.audio_next.erase("swap_ready")
	g.update_time_double(g.twin.RESET)
	assert(g.swap_casts == 2 and g.twin.paired and g.star_lane.armed(g))
	assert(not g.audio_next.has("swap_ready") and not g.twin.queued)
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	tap(g, KEY_ESCAPE)
	assert(g.star_lane.prior_kills == 3 and g.twin.can_queue(g))
	g.spawn_enemy(false)
	g.enemies.back().p = g.player.lerp(g.double_position, 0.5)
	g.enemies.back().hp = 1
	var press := InputEventScreenTouch.new()
	press.position = g.get_global_transform_with_canvas() * g.touch.CLONE
	press.pressed = true
	g.touch.handle(g, press)
	press.pressed = false
	g.touch.handle(g, press)
	assert(g.twin.queued)
	g.update_time_double(g.twin.RESET)
	assert(g.swap_casts == 3 and g.star_lane.total_kills == 4 and g.star_lane.result_left > 0)
	assert(g.twin.combo_kills == 1 and not g.twin.queued)
	g.restart(true)
	g.double_active = true
	g.double_position = g.double_landing()
	g.begin_time_double()
	g.audio_next.erase("swap_ready")
	g.update_time_double(g.twin.RESET)
	assert(g.twin.ready(g) and g.audio_next.has("swap_ready"))
	g.audio_next.erase("swap_ready")
	g.update_time_double(0.02)
	assert(not g.audio_next.has("swap_ready"))
	g.update_time_double(g.twin.WINDOW)
	assert(not g.twin.ready(g) and not g.twin.queued)

func check_memory_replay(g):
	var journal: Array = g.meta.endless_journal.duplicate(true)
	var skin: int = g.meta.skin
	g.meta.endless_journal.clear()
	g.restart(true)
	var past = g.past_mage
	g.meta.skin = 3
	g.double_active = true
	g.double_position = g.double_landing()
	var first: Vector2 = g.player.direction_to(g.double_position)
	g.begin_time_double()
	assert(past.best_count == 3)
	g.save_endless_summary()
	g.meta.skin = skin
	g.restart(true)
	assert(past.skin == 3 and past.recalled_count == 3 and past.best_count == 0)
	assert(past.recalled_axis.is_equal_approx(first))
	var record: Dictionary = g.meta.endless_journal[0]
	record.build = [[0, "Bolt", 2], [1, "Orbit", 3], [2, "Field", 5], [4, "Bolt", 1]]
	for index in 3:
		for step in 24:
			record.cross_angle = TAU * step / 24
			past.begin_run(g)
			g.state = "play"
			assert(past.meet(g) and past.prize() == 2)
			if step == 0:
				click_box(g, past.room.slot(index, 4))
			else:
				tap(g, KEY_1 + index)
			assert(past.prize() == index)
			tap(g, KEY_F)
			assert(g.player.direction_to(g.double_position).is_equal_approx(past.recalled_axis))
			tap(g, KEY_R)
			assert(past.duel == 1 and past.in_field(g.player))
			if index == 0:
				var wing: Vector2 = past.recalled_axis.orthogonal()
				assert(not past.in_field(g.player + wing * 34))
				assert(past.in_field(g.player + past.recalled_axis * 80))
			if index == 1:
				for orb in past.counter_orbs(): assert(past.in_field(orb))
			var goal: Vector2 = past.guide_goal(g)
			assert(goal.is_finite() and not past.in_field(goal) and past.aligned(goal, g.double_position), str([index,step]))
			assert(g.player.distance_to(goal) < 305 * past.FIELD_TIME)
			past.room.target = goal
			for i in 19: past.room.tick(g, 0.05)
			tap(g, KEY_R)
			assert(past.flawless and past.inherited == index and past.report().shape == record.build[index][1])
			past.room.leave(g)
	g.restart(true)
	assert(past.meet(g))
	tap(g, KEY_2)
	tap(g, KEY_F)
	tap(g, KEY_R)
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(past.room.paused and past.hazard.shape == "Orbit" and past.prize() == 1)
	tap(g, KEY_ESCAPE)
	for i in 20: past.room.tick(g, 0.05)
	assert(past.room.hit)
	past.room.target = past.guide_goal(g)
	for i in 16: past.room.tick(g, 0.05)
	tap(g, KEY_R)
	assert(past.inherited == 1 and past.report().strength == 65)
	past.room.leave(g)
	record.erase("skin")
	record.erase("cross_count")
	record.erase("cross_angle")
	g.restart(true)
	assert(past.skin == 0 and past.recalled_axis == Vector2.RIGHT and past.prize() == 2)
	g.meta.endless_journal = journal
	g.restart(true)
	g.double_active = true
	g.double_position = g.player + Vector2(36, -24)
	g.enemies.clear()
	g.spawn_enemy(false)
	g.enemies.back().p = g.player.lerp(g.double_position, 0.5)
	g.begin_time_double()
	assert(past.best_count == 1 and is_equal_approx(past.best_angle, Vector2(36, -24).angle()))
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(past.best_count == 1 and is_equal_approx(past.best_angle, Vector2(36, -24).angle()))
	g.restart(true)

func check_memory_lord(g):
	var m = g.memory_lord
	g.meta.lord = {}
	g.meta.lord_paid = false
	g.meta.endless_journal = [{"score": 9999, "floor": 70, "build": [[0, "Bolt", 8]]},
		{"score": 400, "floor": 23, "skin": 2, "cross_angle": 0.64,
		"build": [[0, "Bolt", 4], [2, "Field", 7], [4, "Orbit", 8], [5, "Bolt", 10]]}]
	m.restore(g)
	assert(g.meta.lord.total == 29 and g.meta.lord.skin == 2)
	g.restart(true)
	for i in 13: g.save_endless_summary()
	assert(g.meta.endless_journal.size() == 12 and g.meta.lord.floor == 23)
	assert(g.climb_save.capture(g))
	var checkpoint: String = g.meta.checkpoint
	var hp: float = g.hp
	var shards: int = g.meta.shards
	g.state = "title"
	tap(g, KEY_M)
	assert(g.state == "memory_lord" and m.mode == m.PREVIEW)
	tap(g, KEY_ENTER)
	assert(m.mode == m.CAST and m.danger(m.hero))
	tap(g, KEY_ESCAPE)
	g._process(0.05)
	assert(m.paused and m.left == m.LIMIT)
	click_box(g, m.START)
	for i in 3:
		while m.mode == m.CAST: m.tick(g, 0.05)
		if m.mode == m.OPEN:
			while m.mode == m.OPEN: m.tick(g, 0.05)
	assert(m.mode == m.LOST and m.life == 0 and g.meta.shards == shards)
	for run in 2:
		click_box(g, m.START)
		var old_axis := Vector2.ZERO
		for step in 6:
			assert(m.broken == step and m.active())
			if step in [2, 5]:
				assert(m.mode == m.SEAL)
				if step == 5: assert(absf(old_axis.normalized().dot(m.axis.normalized())) < 0.001)
				old_axis = m.axis
				click_box(g, Rect2(m.CENTER - m.axis, Vector2.ZERO))
				for i in 43: m.tick(g, 0.05)
				click_box(g, m.PLACE)
				click_box(g, Rect2(m.CENTER + m.axis, Vector2.ZERO))
				for i in 21: m.tick(g, 0.05)
			else:
				assert(m.mode == m.CAST and m.attack.spell == g.meta.lord.build[m.turn-1])
				assert(m.attack.areas.size() == m.attack.primary * (2 if step >= 3 else 1))
				assert(m.danger(m.hero))
				var safe := Vector2.INF
				for j in 24:
					var p: Vector2 = m.hero + Vector2.from_angle(j*TAU/24)*180
					if m.FIELD.grow(-17).has_point(p) and not m.danger(p):
						safe = p
						break
				assert(safe.is_finite())
				click_box(g, Rect2(safe, Vector2.ZERO))
				while m.mode == m.CAST: m.tick(g, 0.05)
				assert(m.mode == m.OPEN and m.life == 3)
				var aim: Vector2 = m.boss + m.clone.direction_to(m.boss)*100
				click_box(g, Rect2(aim, Vector2.ZERO))
				for i in 31: m.tick(g, 0.05)
			assert(m.aligned())
			tap(g, KEY_R)
		assert(m.mode == m.WON and g.meta.lord.best_ms > 0)
		assert(m.reward == (m.PRIZE if run == 0 else 0))
		assert(g.meta.shards == shards + m.PRIZE and g.hp == hp and g.meta.checkpoint == checkpoint)
	click_box(g, m.EXIT)
	assert(g.state == "title")
	var loaded: Dictionary = g.read_meta_snapshot(g.META_SAVE)
	assert(loaded.lord_paid and loaded.lord.total == 29 and loaded.checkpoint == checkpoint)
	click_box(g, m.ENTRY)
	tap(g, KEY_ENTER)
	m.left = 0.01
	m.tick(g, 0.03)
	assert(m.mode == m.LOST and m.life == 3)
	tap(g, KEY_ESCAPE)
	g.climb_save.resume_run(g)
	assert(g.state == "pause" and g.hp == hp)

func check_clone_styles(g):
	var c = g.clone_growth
	for page in c.PATHS.size():
		for index in 3:
			g.restart(true)
			g.endless_round = 3
			g.enter_endless_round()
			g.open_exit(g.player)
			g.player = c.stone
			assert(c.collect_stone(g, 1))
			if page == 1: tap(g, KEY_TAB)
			if page == 2: click_box(g, c.tab_box(2))
			assert(c.offers == c.PATHS[page])
			var start: int = c.offers[index]
			tap(g, KEY_1 + index)
			assert(c.ranks.has(start))
			g.endless_round = 9
			g.enter_endless_round()
			g.open_exit(g.player)
			assert(c.stone.is_finite())
			g.player = c.stone
			assert(c.collect_stone(g, 1))
			g.climb_save.resume_run(g)
			assert(not c.rune.choosing and c.offers[0] == c.partner_id(c.recipe(start), start))
			tap(g, KEY_1)
			assert(g.state == "play" and c.active(start))

	g.restart(true)
	g.state = "play"
	g.double_active = true
	g.enemies.clear()
	g.spawn_enemy(false)
	var foe = g.enemies[0]
	var a: Vector2 = g.player
	var b := a + Vector2.RIGHT * 180
	g.double_position = b
	foe.p = a.lerp(b, 0.5)
	foe.hp = 10000
	c.acquire(g, c.FEED)
	var shot := {"r": 4, "p": foe.p + Vector2.DOWN * 10}
	var origin: Vector2 = foe.p - Vector2.DOWN * 10
	assert(not c.absorb(g, shot, origin))
	c.acquire(g, c.SHIELD)
	shot.boss_shot = true
	assert(not c.absorb(g, shot, origin))
	shot.boss_shot = false
	assert(c.absorb(g, shot, origin) and c.stored == 1)
	assert(not c.absorb(g, shot, origin))
	c.cooldown = 0
	c.stored = c.BANK_CAP
	assert(not c.absorb(g, shot, origin))
	var s = c.styles
	for id in [c.LINK, c.BLINK, c.SPAWN, c.SAVE]:
		c.acquire(g, id)
		c.acquire(g, c.partner_id(c.recipe(id), id))
	s.swap(g, a, b)
	assert(s.return_left > 0 and s.swaps == 1)
	g.player += Vector2.DOWN * 180
	g.double_position += Vector2.DOWN * 180
	s.tick(g, 0.05)
	assert(foe.hp < 10000 and foe.slow > 0)
	s.tick(g, 3)
	assert(s.line_left == 0 and s.return_left == 0)
	var hp: float = foe.hp
	s.swap(g, b, a)
	assert(foe.hp == hp and s.swaps == 2 and s.guard_left == 0)
	s.swap(g, a, b)
	assert(foe.hp < hp and s.return_left == 0 and s.guard_left == 7 and s.guard_pos == b)
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(s.guard_left == 7 and s.guard_pos == b and s.line_a == a and s.line_left == 2)
	g.state = "play"
	foe = g.enemies[0]
	g.spells[0].shape = "Bolt"
	g.shots.clear()
	s.tick(g, 0.01)
	assert(not g.shots.is_empty())
	g.hp = g.max_hp - 10
	hp = g.hp
	c.resonate(g, foe, {})
	c.resonate(g, foe, {"double": true})
	assert(g.hp == hp)
	g.player = a
	for i in 2:
		c.resonate(g, foe, {})
		c.resonate(g, foe, {"double": true})
	assert(g.hp == hp + 6)
	g.seal_locked = true
	s.tick(g, 0.1)
	assert(s.guard_left == 0 and s.line_left == 0)
	g.restart(true)

func check_evolution_links(g):
	var c = g.clone_growth
	for pair in c.EVOLUTIONS:
		g.restart(true)
		c.acquire(g, pair[0])
		c.acquire(g, pair[1])
		var other: int = c.companion(pair[1])
		assert(c.companion(other) == pair[0])
		for floor_no in [30, 60]:
			g.endless_round = floor_no
			g.enter_endless_round()
			c.milestone(g, floor_no)
			var id: int = c.offers[0]
			assert(c.advances_link(id) and c.recipe(id)[0] == other)
			assert(c.offers.find(c.offers[1]) == 1 and c.offers.find(c.offers[2]) == 2)
			c.claim(g, 0)
			assert(c.active(other) == (floor_no == 60))
		g.climb_save.resume_run(g)
		assert(c.active(other) and c.active(pair[0]))

	g.restart(true)
	g.state = "play"
	g.double_active = true
	g.enemies.clear()
	g.spawn_enemy(false)
	var foe = g.enemies[0]
	var a: Vector2 = g.player
	var b := a + Vector2.RIGHT * 300
	g.double_position = b
	foe.hp = 10000
	foe.p = b
	var s = c.styles
	for id in [c.LINK, c.BLINK, c.TRAIL, c.COLLAPSE, c.SAVE, c.FEED, c.MIRROR, c.SPAWN]:
		c.acquire(g, id)
		c.acquire(g, c.recipe(id)[1])
	# A late return still explodes locally, but cannot hit the far end.
	s.swap(g, a, b)
	s.tick(g, 2.1)
	s.swap(g, b, a)
	assert(foe.hp == 10000 and not c.activations.has("Rift Reflux"))
	s.swap(g, a, b)
	s.swap(g, b, a)
	assert(foe.hp < 10000 and c.activations["Rift Reflux"] == 1)
	foe.p = a + Vector2.RIGHT * 30
	g.hp = g.max_hp - 10
	s.drain(g, foe)
	assert(c.stored == 1 and c.activations["Vital Star"] == 1)
	s.drain(g, foe)
	assert(c.stored == 1)
	g.spells[0].shape = "Bolt"
	g.ult_fx = 1
	s.swaps = 2
	c.swapped(b)
	c.on_swap(g, b, a)
	assert(c.activations["Legion Choir"] == 1)
	for i in 10: c.tick(g, 0.03)
	assert(c.activations["Frost Pursuit"] == 1 and not s.frost_ready)
	g.queue_redraw()
	await process_frame
	await process_frame
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	for link in c.LINKS: assert(c.activations[link[3]] == 1)
	g.seal_locked = true
	c.on_swap(g, a, b)
	for link in c.LINKS: assert(c.activations[link[3]] == 1)
	g.seal_locked = false
	g.hp = g.max_hp
	c.stored = 0
	s.drain_cd = 0
	s.drain(g,g.enemies[0])
	assert(c.stored == 1 and g.hp == g.max_hp and s.drain_cd == 2)
	s.drain_cd = 0
	c.stored = c.BANK_CAP
	s.drain(g,g.enemies[0])
	assert(c.stored == c.BANK_CAP and s.drain_cd == 0)
	g.restart(true)

func check_evolution_attire(g):
	g.restart(true)
	var c = g.clone_growth
	var art = c.attire
	var skin: int = g.meta.skin
	assert(art.current(c).is_empty())
	var keys := {}
	for row in c.EVOLUTIONS + c.LINKS:
		c.reset()
		for id in [row[0], row[1]]:
			c.acquire(g, id)
			if row in c.LINKS:
				var partner: int = c.recipe(id)[1]
				if id == row[1]:
					assert(art.current(c, partner) == row[3])
					assert(not c.ranks.has(partner))
				c.acquire(g, partner)
			elif id == row[0]:
				assert(art.current(c).is_empty() and art.current(c, row[1]) == row[3])
		var key: String = art.current(c)
		assert(key == row[3] and not keys.has(key) and art.ART.has(key))
		keys[key] = true
		assert(art.CRESTS.has(key) == (row in c.LINKS))
		for echo in [false, true]:
			assert(art.texture(key, echo) == art.texture(key, echo))
			if row in c.LINKS: assert(art.texture(key, echo, true) != null)
		assert(g.meta.skin == skin)
	assert(keys.size() == 12)
	for id in [c.FEED, c.SHIELD]:
		c.acquire(g, id)
	assert(art.current(c) == "Legion Choir")
	c.acquire(g, c.SAVE)
	c.acquire(g, c.RESONANCE)
	assert(art.current(c) == "Vital Star")
	g.state = "play"
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(art.current(c) == "Vital Star")
	g.restart(true)
	assert(art.current(c).is_empty() and g.meta.skin == skin)

func check_evolution_fx(g):
	g.restart(true)
	g.state = "play"
	g.double_active = true
	var c = g.clone_growth
	var fx = c.fx
	var options: Dictionary = g.options84.duplicate()
	g.options84.skill_fx = true
	g.options84.spell_opacity = 100
	g.twin.start = g.player
	g.twin.end = g.player + Vector2.RIGHT*300
	var rush = g.twin.rush
	rush.begin(g, g.twin, true)
	assert(not rush.styled)
	var paths := []
	for row in c.EVOLUTIONS + c.LINKS:
		c.reset()
		for id in [row[0], row[1]]:
			c.acquire(g, id)
			if row in c.LINKS: c.acquire(g, c.recipe(id)[1])
		var rng_before = g.rng.state
		fx.begin_pass(g)
		assert(fx.form == row[3])
		rush.begin(g, g.twin, true)
		assert(rush.styled and g.rng.state == rng_before)
		var path := []
		for i in 17:
			var pos: Vector2 = fx.track(row[3], i/16.0, 1)
			assert(pos.is_finite() and pos.x >= 0 and pos.x <= 1)
			path.append(pos)
		assert(path.front().is_equal_approx(Vector2.ZERO) and path.back().is_equal_approx(Vector2.RIGHT))
		assert(not paths.has(path))
		paths.append(path)
	rush.begin(g, g.twin, false)
	assert(not rush.styled)
	g.seal_locked = true
	fx.begin_pass(g)
	rush.begin(g, g.twin, true)
	assert(fx.form.is_empty() and not rush.styled)
	g.seal_locked = false
	g.options84.spell_opacity = 0
	fx.begin_pass(g)
	assert(fx.form.is_empty())
	g.options84.spell_opacity = 100
	g.options84.skill_fx = false
	fx.begin_pass(g)
	assert(fx.form.is_empty())
	g.options84 = options
	g.restart(true)

func check_link_ceremony(g):
	var c = g.clone_growth
	var v = c.vault
	var options: Dictionary = g.options84.duplicate()
	g.restart(true)
	g.state = "play"
	g.options84.skill_fx = false
	g.options84.sfx = 100
	g.options84.repeat_sfx = 100
	var sounds := []
	for pair in c.EVOLUTIONS:
		var key: String = "echo_" + pair[3]
		var sample = g.audio_tracks[key].stream
		assert(sample is AudioStreamWAV and sample.get_length() > 0.75)
		assert(not sounds.has(sample) and g.audio_tracks["learn_" + pair[3]].stream == sample)
		sounds.append(sample)
		g.audio_next.clear()
		c.signal_evolution(g, pair[0], g.player)
		assert(c.pending_sound == key)
		g.audio_next.quiet_until = Time.get_ticks_msec() + 500
		c.tick(g, 0.02)
		assert(not g.audio_next.has(key))
		g.audio_next.erase("quiet_until")
		c.tick(g, 0.02)
		assert(g.audio_next.has(key) and c.pending_sound.is_empty())
		assert(not g.sfx(key))
		g.audio_tracks[key].stop()
	g.options84.repeat_sfx = 0
	assert(g.cue_muted("echo_Backdraft") and not g.cue_muted("learn_Backdraft"))
	g.options84.skill_fx = true
	for i in 5:
		g.restart(true)
		g.endless_round = 60
		g.enter_endless_round()
		var row: Array = c.LINKS[i%4]
		var key: String = "ascend_" + row[3]
		if i == 4: g.options84.skill_fx = false
		c.acquire(g, row[0])
		c.acquire(g, c.recipe(row[0])[1])
		c.acquire(g, row[1])
		c.milestone(g,60)
		v.pos = v.altar(0) + Vector2(0,92)
		g.audio_next.clear()
		press_key(g, KEY_1)
		for step in 15: v.tick(g,0.05)
		assert(v.climbing and c.active(row[1]) and g.audio_next.has(key))
		assert(g.audio_tracks[key].stream.get_length() >= v.ceremony.LENGTH)
		if i == 4:
			assert(not v.ceremony.active())
			break
		assert(v.ceremony.active() and v.ceremony.link == row)
		assert(v.ceremony.before == c.recipe(row[0])[3])
		for step in 19: v.tick(g,0.05)
		g.queue_redraw()
		await process_frame
		await process_frame
		match i:
			0: tap(g, KEY_SPACE)
			1: click_box(g, Rect2(0,0,1280,720))
			2:
				var touch := InputEventScreenTouch.new()
				touch.pressed = true
				v.touch(g,touch,Vector2(640,420))
			3:
				for step in 28: v.tick(g,0.05)
		assert(not v.ceremony.active() and v.climbing and c.pending == 0)
		g.climb_save.resume_run(g)
		assert(not v.ceremony.active() and v.climbing and c.active(row[1]))
		g.audio_tracks[key].stop()
	g.options84.sfx = 0
	assert(g.cue_muted("ascend_Rift Reflux"))
	g.options84 = options
	g.audio_next.clear()
	g.restart(true)

func check_clone_stats(g):
	g.meta.clone_stats = {}
	g.meta.endless_journal.clear()
	g.replay_id = -1
	g.restart(true,false,false,false,0,0)
	g.state = "play"
	g.revives = 1
	g.hp = 1
	g.take_damage(20,-1,false,"바닥 함정",true)
	g.step(0.01)
	assert(g.hp > 0 and g.meta.clone_stats.is_empty())
	var c = g.clone_growth
	for id in [c.TRAIL,c.TWIN,c.COLLAPSE,c.FREEZE]: c.acquire(g,id)
	c.signal_evolution(g,c.TRAIL,g.player)
	c.signal_link(g,c.TRAIL,g.player)
	c.signal_link(g,c.TRAIL,g.player)
	g.endless_round = 23
	g.take_damage(g.hp + 50,-1,true,"봉인 붕괴",true)
	g.take_damage(20,-1,false,"접촉 피해",true)
	g.step(0.01)
	g.finish(false)
	var all: Dictionary = g.meta.clone_stats.all
	assert(all.runs.count == 1 and all.runs.deaths == {"봉인 붕괴":1})
	assert(all["Frost Pursuit"].best == 23 and all["Twin Shades"].count == 1)
	assert(g.meta.endless_journal[0].clone_builds.size() == 3)
	assert(all["Frost Pursuit"].triggers == 2 and all["Frost Pursuit"].unused == 0)
	assert(all["Glacial Rift"].unused == 1 and all["Twin Shades"].triggers == 1)
	assert(g.meta.endless_journal[0].clone_triggers["Frost Pursuit"] == 2)
	var old := {"test":{"count":5,"best":37,"deaths":{}}}
	g.clone_stats.add(old,"test",20,"",0)
	assert(old.test.count == 6 and old.test.samples == 1 and old.test.unused == 1)
	g.restart(true)
	g.island_start = true
	g.endless_round = 4
	g.retired = true
	c.acquire(g,c.TRAIL)
	for i in 13: g.save_endless_summary()
	assert(g.meta.endless_journal.size() == 12 and all.runs.count == 14)
	assert(all.runs.best == 34 and all["Twin Shades"].count == 1)
	assert(g.meta.clone_stats["1"].runs.deaths.is_empty())
	g.replay_id = 2
	g.save_endless_summary()
	assert(all.runs.count == 14)
	g.replay_id = -1
	g.save_meta()
	g.meta.clone_stats = {}
	g.load_meta()
	assert(g.meta.clone_stats.all.runs.count == 14)
	g.open_journal("title")
	tap(g,KEY_B)
	assert(g.clone_stats.visible)
	tap(g,KEY_TAB)
	assert(g.clone_stats.route == 0)
	for i in 3: tap(g,KEY_UP)
	assert(g.clone_stats.selected == 9)
	tap(g,KEY_P)
	assert(g.meta.clone_goal == "Frost Pursuit")
	assert(not g.clone_stats.needed(g,c.TRAIL) and not g.clone_stats.needed(g,c.FEED))
	for id in [c.TWIN,c.COLLAPSE,c.FREEZE]: assert(g.clone_stats.needed(g,id))
	g.meta.clone_goal = ""
	g.load_meta()
	assert(g.meta.clone_goal == "Frost Pursuit")
	g.queue_redraw()
	await process_frame
	await process_frame
	tap(g,KEY_E)
	var csv := FileAccess.open(g.clone_stats.FILE,FileAccess.READ)
	assert(csv and csv.get_csv_line().size() == 19)
	var total := csv.get_csv_line()
	assert(total[0] == "all" and total[2] == "14" and total[4] == "34" and total[7] == "1")
	var twin := csv.get_csv_line()
	assert(twin[16] == "1" and twin[17] == "1" and twin[18] == "0")
	tap(g,KEY_P)
	assert(g.meta.clone_goal == "")
	tap(g,KEY_DOWN)
	tap(g,KEY_DOWN)
	tap(g,KEY_DOWN)
	assert(g.clone_stats.selected == -1)
	tap(g,KEY_ESCAPE)
	assert(not g.clone_stats.visible and g.state == "journal")

func check_goal_hud(g):
	var c = g.clone_growth
	var stats = g.clone_stats
	g.restart(true,false,false,false,0,0)
	assert(stats.progress(g).is_empty())
	for row in c.EVOLUTIONS + c.LINKS:
		c.reset()
		g.meta.clone_goal = row[3]
		var initial: Dictionary = stats.progress(g)
		var size := 4 if row in c.LINKS else 2
		assert(initial.ids.size() == size and initial.count == 0)
		for i in size:
			var id: int = initial.ids[size-i-1]
			assert(stats.needed(g,id) and c.icon(g,id) >= 0)
			c.acquire(g,id)
			c.acquire(g,id)
			var current: Dictionary = stats.progress(g)
			assert(current.count == i+1 and current.missing.size() == size-i-1)
			assert(not stats.needed(g,id))
		assert(stats.progress(g).missing.is_empty())
	g.meta.clone_goal = "Frost Pursuit"
	g.restart(true,false,false,false,0,0)
	g.state = "play"
	assert(stats.progress(g).count == 0)
	c.acquire(g,c.TRAIL)
	c.acquire(g,c.TWIN)
	assert(g.climb_save.capture(g))
	c.reset()
	g.climb_save.resume_run(g)
	var restored: Dictionary = stats.progress(g)
	assert(restored.count == 2 and restored.missing == [c.COLLAPSE,c.FREEZE])
	for screen in ["pause","play"]:
		g.state = screen
		g.queue_redraw()
		await process_frame
		await process_frame
	g.replay_id = 2
	assert(stats.progress(g).is_empty())
	g.replay_id = -1
	g.meta.clone_goal = ""
	assert(stats.progress(g).is_empty())

func check_trigger_guidance(g):
	var c = g.clone_growth
	var stats = g.clone_stats
	g.restart(true,false,false,false,0,0)
	g.state = "play"
	g.options84.hints = true
	g.double_active = true
	g.double_recharge = 0
	g.enemies.clear()
	g.spawn_enemy(false)
	for row in c.EVOLUTIONS + c.LINKS:
		c.reset()
		g.meta.clone_goal = row[3]
		assert(stats.goal_hint(g,stats.progress(g)).is_empty())
		for id in stats.progress(g).ids: c.acquire(g,id)
		for english in [true,false]:
			g.options84.english = english
			var hint: String = stats.goal_hint(g,stats.progress(g))
			assert(not hint.is_empty() and g.fit_text(hint,311,15) == g.ui_text(hint))
		if row in c.LINKS:
			c.signal_evolution(g,row[0],g.player)
			assert(stats.progress(g).triggers == 0)
			c.signal_link(g,row[0],g.player)
		else: c.signal_evolution(g,row[0],g.player)
		assert(stats.progress(g).triggers == 1 and stats.progress(g).celebrate)
		g.elapsed += 2.1
		assert(stats.goal_hint(g,stats.progress(g)).is_empty())
	c.reset()
	g.meta.clone_goal = "Rift Reflux"
	for id in stats.progress(g).ids: c.acquire(g,id)
	var a: Vector2 = g.player
	var b := a + Vector2.RIGHT * 160
	g.double_position = a
	g.player = b
	c.styles.swap(g,a,b)
	c.styles.tick(g,0.5)
	assert("1.5" in stats.goal_hint(g,stats.progress(g)))
	g.seal_locked = true
	assert(stats.goal_hint(g,stats.progress(g)).is_empty())
	g.seal_locked = false
	g.options84.hints = false
	assert(stats.goal_hint(g,stats.progress(g)).is_empty())
	g.options84.hints = true
	g.queue_redraw()
	await process_frame
	await process_frame
	c.styles.swap(g,b,a)
	assert(stats.goal_hint(g,stats.progress(g)) == "첫 발동 성공!")
	g.queue_redraw()
	await process_frame
	await process_frame
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(stats.progress(g).triggers == 1 and not stats.progress(g).celebrate)

func check_opening_pace(g):
	var intro = g.first_climb
	g.options84.tutorial = true
	g.options84.hints = true
	g.meta.runs = 0
	g.meta.lessons.clear()
	g.restart(true,false,false,false,0,17)
	for tick in 270:
		g._process(1.0/30)
		if g.state == "upgrade": break
	assert(g.state == "upgrade" and g.level == 2)
	for id in g.ACTIVE_ULTIMATES:
		g.meta.lessons.clear()
		g.restart(true,false,false,false,0,id)
		assert(intro.inaugural and not intro.borrowed(g))
		g.endless_round = 2
		g.state = "play"
		g.enemies.clear()
		assert(intro.borrowed(g) and g.combat_ultimate() == id)
		if id != 15:
			g.use_ultimate()
			assert(g.ult_uses == 0 and intro.borrowed(g))
		g.spawn_enemy(false)
		g.enemies[0].p = g.player + Vector2.RIGHT * 48
		g.enemies[0].hp = 5000
		assert(intro.candidate(g) == "borrow")
		if id == 17:
			assert(g.combat_click(g.HUD_MAGIC.get_center(),false))
		else: g.press_magic()
		assert(g.ult_uses == 1 and g.ult_last == id and g.ult_fx > 0)
		assert(not intro.borrowed(g) and g.fused_ults.is_empty() and g.tracked_recipe == id)
		assert(intro.opening_step(g,0.01))
		g.queue_redraw()
		await process_frame
		await process_frame
		for frame in 210:
			g._process(1.0/30)
			if g.ult_fx <= 0: break
		assert(g.ult_fx <= 0 and g.combat_ultimate() < 0)
		g.use_ultimate()
		assert(g.ult_uses == 1 and g.ult_cooldown == 0)
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(g.ult_uses == 1 and not intro.borrowed(g))
	g.endless_round = 3
	g.seal_locked = true
	assert(intro.opening_step(g,0.03))
	g.seal_locked = false
	for floor_no in [3,6,9]:
		g.endless_round = floor_no
		g.notice_time83 = 0
		intro.preview_reward(g)
		assert(g.notice_time83 > 0)
	g.state = "play"
	g.boss_spawned = true
	g.exit_open = false
	g.xp = g.needed()+100
	g.next_card_at = 0
	g.process_level_gain(true)
	assert(g.state == "upgrade")
	g.select_upgrade(0)
	assert(g.state == "play" and g.next_card_at > g.elapsed)
	g.process_level_gain(true)
	assert(g.state == "play")
	g.elapsed += g.OPENING_PICK_GAP
	g.process_level_gain(true)
	assert(g.state == "upgrade")
	g.restart(true,false,false,false,0,17)
	g.endless_round = 2
	assert(not intro.borrowed(g))

func check_opening_story(g):
	var first = g.title_menu.first_spell
	g.meta.lessons.clear()
	g.meta.endless_journal.clear()
	g.meta.starter_kit_unlocked = false
	g.meta.runs = 0
	g.meta.start = 0
	g.meta.solo_attack_type = ""
	for en in [false,true]:
		g.options84.english = en
		var lang := int(en)
		first.begin(g)
		assert(first.first_visit(g) and not first.has_build(g))
		for pair in [[first.NIGHT,602,18],[first.LETTER,354,16],[first.CLUE,364,17],[first.PROMISE,364,17]]:
			var line: String = pair[0][lang]
			assert(g.fit_text(line,pair[1],pair[2]) == g.ui_text(line))
		g.queue_redraw()
		await process_frame
		await process_frame
		first.approach(0)
		first.open(g)
		for tick in 120:
			g._process(1.0/30)
			if first.phase == first.WALK: break
		assert(first.phase == first.WALK)
		g.queue_redraw()
		await process_frame
		await process_frame
		first.open(g)
		for tick in 120:
			g._process(1.0/30)
			if g.state == "play": break
		assert(g.state == "play" and not first.first_visit(g))
		if not en:
			assert(g.first_climb.partner)
			g.begin_time_double()
			g._process(0.05)
			g.queue_redraw()
			await process_frame
			await process_frame
		g.finish(false)
		assert("1" in first.inscription(g))
		g.meta.endless_journal[0].retired = true
		assert(first.inscription(g).is_empty())
		g.meta.endless_journal[0].retired = false
		g.queue_redraw()
		await process_frame
		await process_frame
		g.restart(true)
		assert(g.past_mage.meet(g))
		var room = g.past_mage.room
		for count in [0,12]:
			g.past_mage.recalled_count = count
			var words: String = room.voice(g,en)
			assert(g.fit_text(words,954,19) == g.ui_text(words))
			assert(("12" in words) == (count == 12))
		g.past_mage.challenge(g)
		room.paused = true
		assert(room.voice(g,en).is_empty())
		room.paused = false
		g.past_mage.end_duel(g)
		var loss: String = room.voice(g,en)
		g.past_mage.inherited = 0
		assert(loss != room.voice(g,en))
		g.queue_redraw()
		await process_frame
		await process_frame
		g.meta.lessons.clear()
		g.meta.endless_journal.clear()

func check_letters(g):
	var book = g.apprentice
	g.restart(true)
	g.meta.apprentice_pages = 0
	g.open_journal("title")
	press_key(g, KEY_N)
	assert(book.visible and book.count_pages(g) == 0)
	g.queue_redraw()
	await process_frame
	await process_frame
	press_key(g, KEY_ESCAPE)
	assert(g.state == "journal" and not book.visible)
	g.exit_open = true
	for n in [30, 180, 210, 240, 270, 300, 330, 360, 390, 540]:
		g.endless_round = n
		book.remember(g)
		assert(book.count_pages(g) == mini(12,int(n/30)))
		assert(book.chapter(g) % 6 == (int(n/30)-1) % 6)
		press_key(g, KEY_N)
		press_key(g, KEY_DOWN)
		assert(book.index == book.count_pages(g)-1)
		g.options84.english = n >= 210
		g.queue_redraw()
		await process_frame
		await process_frame
		press_key(g, KEY_LEFT)
		assert(book.index == maxi(0,book.count_pages(g)-2))
		press_key(g, KEY_ESCAPE)
	g.options84.english = false
	press_key(g, KEY_B)
	press_key(g, KEY_N)
	assert(g.clone_stats.visible and not book.visible)

func check_signals(g):
	var mail = g.signal_mail
	for n in [1,4,7,10,13,16,19,25,31,37,43,49,55,61,67,73,79,85,88,94,178,181,193]+range(91,176,6)+[187,199,205,217,229,235,247,259,265,277,289,295,307,319,325,337,349,355]:
		g.restart(true)
		g.endless_round = n
		g.enter_endless_round()
		g.update_combat_camera(1)
		g.boss_cycle_elapsed = 5
		var seed_before: int = g.rng.state
		mail.tick(g,0.02)
		assert(g.rng.state == seed_before)
		var shield: float = g.shield_hp
		if n in [1,16,88,94,178,181,193]:
			assert(not mail.point.is_finite() and mail.encounter(g) == 0)
			continue
		if n < 13:
			assert(not mail.point.is_finite())
			mail.swapped(g,g.player,g.player+Vector2.RIGHT*150,false)
			assert(not mail.completed)
			mail.swapped(g,g.player,g.player+Vector2.RIGHT*150,true)
			assert(mail.completed and mail.reply>0 and g.shield_hp == shield)
			assert(g.meta.heard_signals.has(str(n)) and mail.Memory.REPLIES.has(n))
			var duration: float = mail.reply
			g.notice_time83 = 1
			mail.tick(g,0.1)
			assert(mail.reply==duration)
			g.notice_time83 = 0
			g.floor_intro = 0
			g.cues.key = ""
			mail.tick(g,0.1)
			assert(mail.reply < duration)
			g.queue_redraw()
			await process_frame
			assert(g.climb_save.capture(g))
			g.climb_save.resume_run(g)
			assert(mail.completed and mail.reply > 0 and g.shield_hp == shield)
			continue
		assert(mail.point.is_finite() and g.on_floor(mail.point,13))
		var a: Vector2 = g.player
		var b: Vector2 = a+a.direction_to(mail.point)*226
		assert(mail.aligned(a,b) and not mail.aligned(a,a))
		assert(mail.second.is_finite() == ((n>=31 and n<61) or n>=91))
		if mail.second.is_finite(): assert(not mail.aligned(a,mail.point))
		if n>=91:
			if mail.pattern(n)<121:
				assert(not mail.matches(n,mail.second,b+Vector2.ONE))
				assert(mail.matches(n,a,mail.point))
			else:
				assert(not mail.matches(n,a,mail.point))
			assert(not g.meta.heard_signals.has(str(n)))
		g.boss_spawned = true
		mail.swapped(g,a,b,false)
		assert(not mail.completed and not mail.returning)
		g.boss_spawned = false
		g.enemies.clear()
		g.gems = [{"kind":"xp","p":a},{"kind":"magnet","p":b}]
		g.double_active = true
		g.double_position = b
		g.double_recharge = 0
		g.queue_redraw()
		await process_frame
		await process_frame
		g.begin_time_double()
		if n>=61 and (mail.pattern(n)<121 or mail.pattern(n)>=151):
			assert(not mail.completed and mail.returning and g.shield_hp == shield)
			var pos: Vector2 = mail.point
			assert(g.climb_save.capture(g))
			g.climb_save.resume_run(g)
			g.state = "play"
			assert(mail.point == pos and mail.returning)
			if n>=91: assert(mail.matches(n,b,mail.second+Vector2.ONE) and not mail.matches(n,a,mail.point))
			g.double_recharge = 0
			g.begin_time_double()
		assert(mail.completed and g.shield_hp == shield+8)
		assert(g.gems[0].magnetized and not g.gems[1].has("magnetized"))
		assert(g.climb_save.capture(g))
		g.climb_save.resume_run(g)
		g.state = "play"
		mail.swapped(g,a,b,false)
		assert(mail.completed and g.shield_hp == shield+8)
		assert(g.meta.heard_signals.has(str(n)))
		g.endless_round = n+1
		assert(mail.encounter(g) == n)

	assert(g.read_meta_snapshot(g.META_SAVE).heard_signals.has("175"))
	g.open_journal("title")
	press_key(g,KEY_N)
	press_key(g,KEY_TAB)
	assert(g.apprentice.signals and g.apprentice.region==11)
	for i in 12:
		assert(g.apprentice.region==11-i)
		g.queue_redraw()
		await process_frame
		await process_frame
		press_key(g,KEY_LEFT)
	press_key(g,KEY_TAB)
	assert(not g.apprentice.signals and g.apprentice.visible)

func check_reunion(g):
	g.meta.viewed_homecomings = []
	g.meta.restored_days = {}
	for n in [240,360,240]:
		if not g.options84.english: g.meta.restored_days = {"4":true,"7":true,"10":true}
		g.restart(true)
		g.endless_round = n
		g.enter_endless_round()
		g.open_exit(g.player)
		g.player = g.exit_position
		g.enter_exit()
		var c = g.clone_growth
		var v = c.vault
		c.claim(g,1)
		var ranks: Dictionary = c.ranks.duplicate()
		v.pos.y = v.TOP
		v.tick(g,0.05)
		check_passage(g)
		assert(v.reunion.phase == v.Reunion.APPROACH and g.state=="clone_growth")
		g.climb_save.resume_run(g)
		assert(v.reunion.phase == v.Reunion.APPROACH and g.tower_floor()==n)
		if g.options84.english:
			press_key(g,KEY_ESCAPE)
		else:
			var elapsed: float = g.elapsed
			Input.action_press("ui_up")
			for j in 32: g._process(0.05)
			Input.action_release("ui_up")
			assert(v.reunion.phase == v.Reunion.TALK and v.reunion.line==0)
			press_key(g,KEY_SPACE)
			g.climb_save.resume_run(g)
			assert(v.reunion.phase==v.Reunion.TALK and v.reunion.line==1)
			if n==240:
				for j in 5: g._process(0.05)
				press_key(g,KEY_ENTER)
				for i in 8:
					assert(not v.reunion.moment(g).is_empty())
					if i==3:
						g.climb_save.resume_run(g)
						assert(v.reunion.memories==[4,7,10] and v.reunion.line==5)
					for j in 15: g._process(0.05)
					press_key(g,KEY_SPACE)
				assert(v.reunion.asking(g))
				for j in 5: g._process(0.05)
				press_key(g,KEY_2)
				g.climb_save.resume_run(g)
				assert(v.reunion.question==1 and v.reunion.line==11)
			while v.reunion.phase==v.Reunion.TALK:
				for j in 5: g._process(0.05)
				if n==360 and v.reunion.line==v.Reunion.KNOCK:
					press_key(g,KEY_ENTER)
					assert(v.reunion.line==v.Reunion.KNOCK)
					for j in 10: g._process(0.05)
				await process_frame
				press_key(g,KEY_ENTER)
			assert(v.reunion.phase==v.Reunion.LEAVE and g.elapsed==elapsed)
			var tap := InputEventScreenTouch.new()
			tap.pressed = true
			v.touch(g,tap,Vector2(640,180))
			for j in 30:
				g._process(0.05)
				if g.passage.active(): break
		check_passage(g)
		assert(g.state=="play" and g.tower_floor()==n+1 and c.ranks==ranks)
		g.meta.restored_days = {}
		if n==360: g.options84.english=true
	g.options84.english=false
	var checkpoint: String = g.meta.checkpoint
	g.open_journal("title")
	press_key(g,KEY_N)
	for n in [360,240]:
		press_key(g,KEY_ENTER)
		var replay = g.apprentice.replay
		assert(replay != null and replay.replay_floor == n)
		press_key(g,KEY_SPACE)
		for j in 32: g._process(0.05)
		assert(replay.phase == replay.TALK)
		if n==240:
			for j in 2:
				press_key(g,KEY_SPACE)
				for k in 5: g._process(0.05)
			assert(replay.asking(g))
			replay.tap(g,Vector2.ZERO)
			assert(replay.asking(g))
			replay.tap(g,replay.button(0).get_center())
			assert(replay.question==0 and replay.line==3)
		await process_frame
		press_key(g,KEY_ESCAPE)
		assert(g.apprentice.replay == null and g.state == "journal" and g.meta.checkpoint == checkpoint)
		for j in 4: press_key(g,KEY_UP)

func check_shared_day(g):
	var saved: Dictionary = g.meta.heard_signals
	g.meta.heard_signals = {}
	g.restart(true)
	var past = g.past_mage
	var room = past.room
	past.fallen = true
	past.floor_number = 1
	past.build.assign([{"element":0,"shape":"Bolt","power":3,"past":true}])
	assert(past.meet(g))
	press_key(g,KEY_M)
	assert(room.page==0)
	g.meta.heard_signals = {"4":true,"10":true}
	click_box(g,room.Day.OPEN)
	assert(room.page==10)
	press_key(g,KEY_LEFT)
	assert(room.page==4)
	click_box(g,room.Day.JOIN)
	assert(room.joined_day==4 and past.duel<0)
	g.climb_save.resume_run(g)
	assert(room.page==4 and room.joined_day==4)
	assert(g.read_meta_snapshot(g.META_SAVE).restored_days == {"4":true})
	g.meta.heard_signals["7"]=true
	for en in [false,true]:
		g.options84.english=en
		for n in room.Day.LINES:
			for pair in room.Day.LINES[n]:
				var words: String = pair[int(en)]
				assert(g.fit_text(words,412 if pair!=room.Day.LINES[n][4] else 954,18)==g.ui_text(words),words)
			press_key(g,KEY_RIGHT)
			press_key(g,KEY_R)
			assert(room.page!=0 and room.joined_day==room.page)
			g.queue_redraw()
			await process_frame
	g.options84.english=false
	press_key(g,KEY_ESCAPE)
	assert(room.page==0 and past.offered(g))
	press_key(g,KEY_F)
	assert(past.duel==0)
	press_key(g,KEY_R)
	assert(past.duel==1)
	past.end_duel(g)
	past.inherited=0
	assert(room.voice(g,false)==room.Day.LINES[room.joined_day][4][0])
	g.meta.heard_signals=saved
	g.restart(true)
	assert(room.page==0 and room.joined_day==0)
	assert(g.meta.restored_days.size()==3)
	var scene = g.clone_growth.vault.Reunion
	for mask in 8:
		g.meta.restored_days = {}
		var expected := []
		for i in 3:
			if mask & (1<<i):
				expected.append(4+3*i)
				g.meta.restored_days[str(4+3*i)] = true
		var r = scene.new()
		r.replay_floor = 240
		r.begin(g)
		assert(r.memories == expected)
		r.phase = scene.TALK
		for j in 2:
			r.question = j
			r.line = 2
			var seen := []
			while not r.asking(g):
				var beat: Array = r.moment(g)
				assert(not beat.is_empty())
				if not beat[4]: seen.append(beat[3])
				for lang in [1,2]:
					assert(g.fit_text(beat[lang],784,26)==beat[lang],beat[lang])
				r.age = 1
				r.next(g)
			assert(seen==expected+([-1] if mask==7 else []))
			r.age = 1
			r.choose(g,j)
			assert(r.script_for(g)[r.line]==scene.ANSWERS[j][0])
		var home = scene.new()
		home.replay_floor = 360
		var checkpoint: String = g.meta.checkpoint
		home.begin(g)
		assert(home.Ending.variant(home.memories)==mask)
		home.phase = scene.TALK
		home.line = scene.KNOCK
		var script: Array = home.script_for(g)
		if mask==0: assert(script==scene.HOME)
		else: assert(script.slice(scene.INSIDE)==home.Ending.ENDINGS[mask])
		for i in range(scene.KNOCK,script.size()):
			assert(home.line==i)
			if i>=scene.INSIDE:
				for lang in [1,2]:
					var words: String = script[i][lang]
					assert(g.fit_text(words,784,26)==words,words)
			home.age = 1
			home.next(g)
		if mask==7:
			assert(home.phase==scene.SECRET)
			for entry in home.Letter.LINES:
				for lang in [1,2]: assert(g.fit_text(entry[lang],784,24)==entry[lang])
				home.age=1
				home.next(g)
			assert(home.finished and g.meta.checkpoint==checkpoint)
			continue
		assert(home.phase==scene.LEAVE)
		home.next(g)
		for j in 25: home.tick(g,0.05)
		assert(home.finished and g.meta.checkpoint==checkpoint)

func check_ending_gallery(g):
	assert(g.meta.viewed_homecomings==[7])
	assert(g.saved_ids(g.read_meta_snapshot(g.META_SAVE).viewed_homecomings,8)==[7])
	g.open_journal("title")
	var book = g.apprentice
	var gallery = book.gallery
	var checkpoint: String = g.meta.checkpoint
	g.meta.viewed_homecomings=[]
	g.meta.apprentice_pages=11
	g.meta.restored_days={"4":true,"10":true}
	press_key(g,KEY_G)
	assert(gallery.visible and not book.visible)
	press_key(g,KEY_ENTER)
	assert(book.replay==null)
	g.meta.apprentice_pages=12
	for i in 8: assert(gallery.available(g,i)==(i in [0,1,4,5]))
	click_box(g,gallery.card(2))
	press_key(g,KEY_ENTER)
	assert(book.replay==null)
	press_key(g,KEY_UP)
	click_box(g,gallery.PLAY)
	assert(book.replay!=null and book.replay.memories.is_empty())
	press_key(g,KEY_ESCAPE)
	assert(book.replay==null and gallery.visible and g.meta.viewed_homecomings.is_empty())
	g.meta.restored_days["7"]=true
	for cycle in 2:
		for id in 8:
			if gallery.selected!=id: click_box(g,gallery.card(id))
			press_key(g,KEY_ENTER)
			var r = book.replay
			assert(r!=null and r.replay_floor==360 and r.Ending.variant(r.memories)==id)
			r.phase=r.TALK
			r.line=r.script_for(g).size()-2
			r.age=1
			press_key(g,KEY_SPACE)
			assert(id in g.meta.viewed_homecomings)
			assert(g.skins.FIRST_REWARD+id in g.meta.skins)
			assert(r.pending_letter==(cycle==0 and id==7))
			if r.pending_letter:
				r.age=1
				press_key(g,KEY_ENTER)
				assert(r.phase==r.SECRET)
				await process_frame
			press_key(g,KEY_ESCAPE)
			assert(book.replay==null and gallery.selected==id and gallery.visible)
			assert(g.meta.checkpoint==checkpoint and g.meta.restored_days.size()==3)
	assert(g.meta.viewed_homecomings==range(8))
	press_key(g,KEY_H)
	assert(book.replay.phase==book.replay.SECRET)
	press_key(g,KEY_ESCAPE)
	assert(book.replay==null and g.meta.checkpoint==checkpoint)
	var old: int = g.meta.shards
	g.meta.skins=[0]
	g.skins.normalize(g)
	for i in 8:
		g.skins.selected=4+i
		g.skins.equip(g)
		assert(g.meta.skin==4+i and g.meta.shards==old)
	g.load_meta()
	assert(g.meta.skin==11 and g.meta.skins.size()==10 and 12 in g.meta.skins)
	assert(g.saved_ids(g.read_meta_snapshot(g.META_SAVE).viewed_homecomings,8)==range(8))
	for en in [false,true]:
		g.options84.english=en
		for i in 8:
			var title: String = "%02d   "%(i+1)+gallery.Ending.TITLES[i][int(en)]
			assert(g.fit_text(title,290,18 if en else 22)==title,title)
		g.queue_redraw()
		await process_frame
	g.options84.english=false
	press_key(g,KEY_ESCAPE)
	assert(not gallery.visible and g.state=="journal")
	click_box(g,gallery.OPEN)
	assert(gallery.visible)
	click_box(g,g.JOURNAL_BACK)
	assert(not gallery.visible and g.state=="journal")

func check_secret_climb(g):
	# The last ending can be the base one. Resume on both sides of the handoff.
	g.meta.restored_days={}
	g.meta.viewed_homecomings=range(1,8)
	g.meta.skin=0
	g.skins.normalize(g)
	g.restart(true)
	g.endless_round=360
	g.enter_endless_round()
	g.open_exit(g.player)
	g.player=g.exit_position
	g.enter_exit()
	var v = g.clone_growth.vault
	g.clone_growth.claim(g,1)
	v.pos.y=v.TOP
	v.tick(g,0.05)
	check_passage(g)
	var r = v.reunion
	r.phase=r.TALK
	r.line=r.HOME.size()-2
	r.hero=Vector2(608,430)
	r.child=Vector2(672,430)
	r.age=1
	press_key(g,KEY_SPACE)
	assert(r.pending_letter and 4 in g.meta.skins and g.meta.skin==0)
	g.climb_save.resume_run(g)
	assert(v.reunion.pending_letter)
	for j in 5: g._process(0.05)
	press_key(g,KEY_ENTER)
	assert(v.reunion.phase==r.SECRET)
	for i in r.Letter.LINES.size():
		for j in 5: g._process(0.05)
		if i==4:
			g.climb_save.resume_run(g)
			assert(v.reunion.phase==r.SECRET and v.reunion.line==4)
			for j in 5: g._process(0.05)
		await process_frame
		press_key(g,KEY_ENTER)
	assert(v.reunion.phase==r.LEAVE)
	press_key(g,KEY_ENTER)
	for i in 30:
		g._process(0.05)
		if g.passage.active(): break
	check_passage(g)
	assert(g.state=="play" and g.tower_floor()==361)

func check_staff(g):
	var staff = g.skins.staff
	var data: Dictionary = g.meta.duplicate(true)
	for flag in staff.FLAGS: data[flag]=false
	data.erase("staff_rank")
	data.viewed_homecomings=[]
	data.apprentice_pages=0
	data.endless_best_floor=30
	staff.restore(data)
	assert(data.staff_rank==0)
	data.endless_best_floor=151
	staff.restore(data)
	assert(data.staff_rank==5)
	data.viewed_homecomings=[0]
	staff.restore(data)
	assert(data.staff_rank==12)
	var old = g.meta.staff_rank
	g.meta.staff_rank=0
	var spell={"power":1,"element":0}
	var base: float = g.spell_damage(spell)
	assert(not staff.award(g,29))
	g.replay_id=0
	assert(not staff.award(g,30))
	g.replay_id=-1
	for rank in range(1,13):
		assert(staff.award(g,rank*30))
		assert(not staff.award(g,rank*30))
		assert(is_equal_approx(g.spell_damage(spell),base*(1.0+rank*0.01)))
		for angle in [0,43]:
			assert(staff.head(rank,0,g.skins.COLORS[0],angle).get_width()==21)
	assert(not staff.award(g,390))
	g.meta.staff_rank=old

func check_half_reward(g):
	var shop=g.skins
	var outfit=shop.Orbit
	g.meta.skin=0
	g.meta.ink_crowned=false
	g.meta.skins=[0]
	g.meta.shards=99999
	shop.selected=outfit.HALF
	shop.equip(g)
	assert(g.meta.skin==0 and g.meta.shards==99999)
	g.restart(true)
	check_staff(g)
	g.meta.staff_rank=0
	g.endless_round=180
	g.enter_endless_round()
	assert(g.meta.staff_rank==0)
	g.open_exit(g.player)
	assert(g.meta.staff_rank==6)
	assert(outfit.HALF in g.meta.skins and g.meta.skin==0)
	g.player=g.exit_position
	g.enter_exit()
	g.clone_growth.claim(g,1)
	var v=g.clone_growth.vault
	assert(v.half_reward(g))
	press_key(g,KEY_E)
	assert(g.meta.skin==outfit.HALF and g.meta.shards==99999)
	g.climb_save.resume_run(g)
	assert(v.half_reward(g) and g.meta.skin==outfit.HALF)
	v.pos.y=v.TOP
	v.tick(g,0.05)
	check_passage(g)
	assert(g.tower_floor()==181)
	g.enemies.clear()
	g.spawn_enemy(false)
	var foe=g.enemies.back()
	foe.p=g.player
	foe.hp=1000.0
	outfit.swapped(g,g.player,false,1,0,100)
	assert(foe.hp==1000)
	outfit.swapped(g,g.player,true,1,0,100)
	assert(foe.hp==950)
	g.meta.skin=1
	g.hp=g.max_hp*0.3
	var hp: float=g.hp
	outfit.swapped(g,g.player,true,1,0,100)
	assert(is_equal_approx(g.hp,hp+2))
	outfit.pierce(2,foe,false)
	outfit.pierce(6,foe,true)
	assert(foe.slow==1 and is_equal_approx(foe.freeze,0.8))
	assert(outfit.power(3,true,50)==1.15 and outfit.power(11,false,180)==1.12)
	g.shield_hp=14
	g.double_recharge=1
	g.ult_cooldown=5
	g.gems.assign([{"kind":"gold","magnetized":false}])
	for id in [4,5,8,9,10]:
		g.meta.skin=id
		outfit.swapped(g,g.player,true,3,0,100)
	assert(g.shield_hp==15 and is_equal_approx(g.double_recharge,0.65))
	assert(g.ult_cooldown==4 and g.gems[0].magnetized and is_equal_approx(g.hp,hp+6))
	g.gems.clear()
	g.double_active=true
	var base: float=g.swap_path.attack_width(g)
	g.meta.skin=7
	assert(g.swap_path.attack_width(g)==base+6)
	g.seal_locked=true
	assert(g.swap_path.attack_width(g)==base)
	g.state="skins"
	for i in shop.PRICES.size():
		shop.selected=i
		g.queue_redraw()
		await process_frame

func check_pet(g):
	g.restart(true)
	g.endless_round=4
	g.enter_endless_round()
	g.state="play"
	g.elapsed=8
	g.double_active=false
	g.enemies.clear()
	g.spawn_enemy(false)
	var foe=g.enemies.back()
	foe.p=g.player+Vector2(-200,0)
	foe.hp=500.0
	foe.max=500.0
	var r=g.collection.rewards
	var pet=r.combat
	g.meta.climb_pal=11
	g.meta.twin_strikes=0
	pet.tick(g,r,1.0)
	assert(pet.equipped==-1)
	for key in g.collection.goals: g.meta.climb_stamps[key]=true
	g.meta.twin_strikes=20
	g.options84.skill_fx=false
	for id in range(10,18):
		g.meta.climb_pal=id
		var hp: float=foe.hp
		var damage: float=g.spell_damage(g.spells[0])*pet.POWER
		for i in 72: pet.tick(g,r,1.0/60)
		assert(pet.equipped==id and is_equal_approx(foe.hp,hp-damage))
		assert(pet.feet.distance_to(g.player)<80)
	g.meta.climb_pal=10
	for i in 41: pet.tick(g,r,1.0/60)
	assert(pet.flight>0)
	var before: float=foe.hp
	g.seal_locked=true
	for i in 100: pet.tick(g,r,1.0/60)
	assert(foe.hp==before and pet.target.is_empty())
	g.seal_locked=false
	g.double_active=true
	g.double_position=g.player
	g.player+=Vector2(-220,0)
	pet.tick(g,r,0.01)
	assert(pet.feet.distance_to(g.player)<80)
	for i in 12: pet.tick(g,r,1.0/60)
	assert(pet.flight>0)
	pet.hits=2
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(pet.hits==2)
	assert(pet.flight>0 and is_same(pet.target,g.enemies.back()))
	g.meta.climb_pal=-1
	for i in 90: pet.tick(g,r,1.0/60)
	assert(pet.target.is_empty() and g.enemies.back().hp==before)
	g.meta.climb_pal=10
	for i in 41: pet.tick(g,r,1.0/60)
	assert(pet.flight>0)
	var replacement=g.enemies.back().duplicate(true)
	g.enemies.clear()
	g.enemies.append(replacement)
	pet.tick(g,r,0.4)
	assert(pet.target.is_empty() and replacement.hp==before)
	g.exit_open=true
	for i in 120: pet.tick(g,r,1.0/60)
	assert(pet.target.is_empty() and replacement.hp==before)

func check_pet_traits(g):
	var r=g.collection.rewards
	var pet=r.combat
	g.exit_open=false
	g.seal_locked=false
	g.boss_exposure=0
	g.no_heal=false
	g.hp=g.max_hp*0.6
	var foe=g.enemies.front()
	var near=foe.duplicate(true)
	var far=foe.duplicate(true)
	var spare=foe.duplicate(true)
	near.p=foe.p+Vector2(70,0)
	far.p=foe.p+Vector2(240,0)
	spare.p=foe.p+Vector2(310,0)
	g.enemies.append_array([near,far,spare])
	var power: float=g.spell_damage(g.spells[0])*pet.POWER
	for kind in 8:
		g.meta.climb_pal=r.FIRST+kind
		pet.reset(true)
		pet.equipped=g.meta.climb_pal
		g.ult_cooldown=3.0
		g.double_recharge=1.0
		g.shield_hp=10.0
		for e in g.enemies:
			e.hp=10000.0
			e.max=10000.0
			e.freeze=0.0
		var hp: float=g.hp
		for i in 2:
			pet.target=foe
			pet.land(g,kind)
		assert(pet.hits==2 and g.hp==hp and is_equal_approx(foe.hp,10000-power*2))
		pet.reset()
		assert(pet.hits==2)
		pet.target=foe
		if kind==pet.FOX: foe.hp=4000.0
		pet.land(g,kind)
		assert(pet.hits==0)
		match kind:
			pet.BUNNY:
				assert(g.hp==hp+2)
				g.no_heal=true
				pet.trigger(g,kind,power)
				assert(g.hp==hp+2)
				g.no_heal=false
			pet.KITTEN: assert(is_equal_approx(g.double_recharge,0.4))
			pet.WISP:
				assert(pet.links.size()==2 and is_equal_approx(near.hp,10000-power*0.8))
				assert(is_equal_approx(far.hp,near.hp) and spare.hp==10000)
			pet.FOX: assert(is_equal_approx(foe.hp,4000-power*3))
			pet.PENGUIN:
				assert(is_equal_approx(foe.freeze,0.8))
				foe.boss=true
				foe.freeze=0
				pet.hits=2
				pet.land(g,kind)
				assert(foe.freeze==0 and is_equal_approx(foe.hp,10000-power*5))
				foe.boss=false
			pet.JELLY:
				assert(g.shield_hp==12)
				g.shield_hp=20
				pet.trigger(g,kind,power)
				assert(g.shield_hp==20)
			pet.OWL: assert(g.ult_cooldown==2)
			pet.DRAKE:
				assert(is_equal_approx(foe.hp,10000-power*3.7))
				assert(is_equal_approx(near.hp,10000-power*0.7) and far.hp==10000)

func check_pal_growth(g):
	g.restart(true)
	g.endless_round=4
	g.enter_endless_round()
	g.state="play"
	var book=g.collection
	var r=book.rewards
	var growth=r.growth
	var pet=r.combat
	g.meta.climb_pal=-1
	g.meta.pal_levels={}
	g.meta.climb_stamps={}
	g.meta.retired_stamps=0
	g.meta.twin_strikes=0
	r.normalize(g)
	g.meta.shards=10000
	assert(r.NAMES.size()==30 and r.pals.ART.size()==20 and pet.TRAITS.size()==20)
	var bits:=0
	for id in range(10,30):
		for crown in [false,true]:
			var bit: int=r.badge(id,crown)
			assert((bit&bits)==0)
			if id<18: assert(bit==1<<(id if crown else id-10))
			bits|=bit
		assert(not r.unlocked(g,id) and not growth.buy(g,r,id))
		for frame in 3:
			var art: Array=r.pals.face(id-10,frame)
			for line in art: assert(line.length()==art[0].length())
	assert(g.meta.shards==10000)
	var speed: float=g.walk_speed()
	var gain: float=g.xp_gain_multiplier()
	var gold: float=g.gold_reward(100)
	var reach: float=g.xp_pickup_range()
	var cd: float=g.ultimate_cooldown_duration(0)
	assert(g.ACTIVE_ULTIMATES.size()==growth.ULTIMATES.size())
	for u in g.ACTIVE_ULTIMATES:
		var id: int=growth.SPECIAL+growth.ULTIMATES.find(u)
		assert(id>=20 and growth.ultimate_bonus(g,u)==0)
		g.meta.climb_pin="finish%d"%u
		assert(r.next_goal(g,book,id)=="ult%d"%u)
		g.meta.climb_stamps["ult%d"%u]=true
		assert(r.unlocked(g,id) and growth.ultimate_bonus(g,u)==2)
		assert(not r.crowned(g,id) and r.next_goal(g,book,id)=="finish%d"%u)
		g.meta.climb_stamps["finish%d"%u]=true
		assert(r.crowned(g,id))
	for key in book.goals: g.meta.climb_stamps[key]=true
	g.meta.twin_strikes=20
	assert(r.badges(g)==bits)
	assert(g.meta.climb_pal==-1 and g.xp_pickup_range()==reach+4)
	assert(is_equal_approx(g.walk_speed(),speed*1.005) and is_equal_approx(g.gold_reward(100),gold*1.01))
	assert(is_equal_approx(g.xp_gain_multiplier(),gain*1.01) and is_equal_approx(g.ultimate_cooldown_duration(0),cd*0.995))
	g.replay_id=0
	assert(g.xp_pickup_range()==reach and growth.ultimate_bonus(g,0)==0)
	g.replay_id=-1
	g.meta.shards=249
	assert(not growth.buy(g,r,10) and g.meta.shards==249)
	g.meta.shards=10000
	g.climb_save.blocked=true
	assert(not growth.buy(g,r,10) and g.meta.shards==10000 and growth.rank(g,10)==0)
	g.climb_save.blocked=false
	g.keyboard.active=false
	g.meta.seen_pals=0
	book.open_friends(g)
	assert(not (r.pending(g)&r.badge(10,false)) and (r.pending(g)&r.badge(20,false)))
	click_box(g,r.toggle_box(1))
	assert(r.first_index()==20 and r.pending(g)==0)
	click_box(g,r.card(28))
	assert(r.focus==28 and g.meta.climb_pal==-1)
	for step in 4:
		click_box(g,r.UPGRADE)
		assert(growth.rank(g,28)==step+1)
	assert(g.meta.shards==5550 and growth.evolved(g,28) and not growth.buy(g,r,28))
	assert(growth.ultimate_bonus(g,17)==12 and growth.ultimate_bonus(g,2)==2)
	assert(is_equal_approx(growth.pet_power(g,28),0.60))
	click_box(g,r.EQUIP)
	assert(g.meta.climb_pal==28)
	click_box(g,r.toggle_box(0))
	click_box(g,r.card(10))
	click_box(g,r.UPGRADE)
	assert(g.meta.climb_pal==28 and g.xp_pickup_range()==reach+8)
	g.meta.pal_levels.clear()
	g.load_meta()
	assert(g.meta.shards==5300 and growth.rank(g,10)==1 and growth.evolved(g,28))
	assert(g.meta.climb_pal==28 and g.xp_pickup_range()==reach+8)
	g.state="play"
	g.enemies.clear()
	g.spawn_enemy(false)
	var e=g.enemies.back()
	e.p=g.player+Vector2(60,0)
	e.hp=100000
	e.max=100000
	g.double_active=true
	g.double_position=g.player
	g.gems=[{"kind":"xp","p":e.p}]
	for kind in range(8,20):
		pet.equipped=r.FIRST+kind
		pet.target=e
		pet.hits=2
		g.spells[0].clock=1.0
		g.shield_hp=0.0
		var old: float=e.hp
		pet.land(g,kind)
		assert(pet.hits==0 and e.hp<old)
		match kind:
			pet.RACCOON: assert(g.gems[0].magnetized)
			pet.CHICK: assert(e.burn==2)
			pet.SEAL: assert(e.slow==1.5)
			pet.SPORE: assert(e.poison==1.5)
			pet.FAWN: assert(g.shield_hp==2)
			pet.CRAB: assert(e.venom>=2)
			pet.SNAIL: assert(g.spells[0].clock==0.5)

	# The equipped companion and the matching ultimate bonus are independent.
	g.meta.climb_pal=10
	g.fused_ults.assign([17])
	g.equipped_ult=17
	g.spells.resize(1)
	g.spells[0].power=4
	g.spells[0].element=4
	for el in [4,5,5]:
		var spell: Dictionary=g.spells[0].duplicate()
		spell.element=el
		g.spells.append(spell)
	g.meta.climb_stamps.erase("ult17")
	g.ult_fx=0
	g.ult_cooldown=0
	g.use_ultimate()
	assert(g.ult_last==17 and g.ult_fx>0)
	var base: float=g.ult_damage
	g.ultimate_finisher(17,base,g.ultimate_radius(17))
	assert(r.unlocked(g,28))
	g.ult_fx=0
	g.ult_cooldown=0
	g.use_ultimate()
	assert(g.ult_last==17 and is_equal_approx(g.ult_damage,base*1.12))

func check_pet_meeting(g):
	var r=g.collection.rewards
	var v=g.title_menu.first_spell
	var room=r.garden
	var pet=r.combat
	g.meta.climb_stamps={}
	g.meta.retired_stamps=0
	g.meta.twin_strikes=0
	g.meta.climb_pal=-1
	g.meta.pal_levels={}
	g.meta.lessons={}
	g.meta.runs=0
	g.options84.hints=true
	g.options84.tutorial=true
	g.options84.skill_fx=true
	g.keyboard.active=false
	r.normalize(g)
	for rows in [room.SNACK,room.HOUSE]:
		for row in rows: assert(row.length()==rows[0].length())
	for i in g.ACTIVE_ULTIMATES.size():
		v.begin(g)
		v.approach(i)
		v.open(g)
		for frame in 90:
			v.tick(g,0.04)
			if v.phase==v.WALK: break
		assert(v.phase==v.WALK)
		var match_id: int = r.growth.specialist(g.ACTIVE_ULTIMATES[i])
		assert(v.meeting.selected==match_id and not r.unlocked(g,match_id))
		tap(g,KEY_TAB)
		assert(v.meeting.selected==-1)
		click_box(g,v.Page.browse_box(-1))
		assert(v.meeting.selected==match_id)
		tap(g,KEY_ESCAPE)
		assert(g.state=="title" and g.meta.climb_pal==-1 and not g.meta.lessons.has("pet_intro"))
	v.begin(g)
	v.approach(g.ACTIVE_ULTIMATES.find(17))
	v.open(g)
	for i in 80: v.tick(g,0.04)
	tap(g,KEY_SPACE)
	for frame in 100:
		v.tick(g,0.04)
		if g.state!="first_spell": break
	assert(g.state=="play" and pet.guest==28 and g.meta.climb_pal==-1)
	assert(pet.active(g,r) and r.growth.ultimate_bonus(g,17)==0)
	g.endless_round=2
	g.enter_endless_round()
	g.state="play"
	g.enemies.clear()
	g.spawn_enemy(false)
	var e=g.enemies[0]
	e.p=g.player+Vector2(52,0)
	e.hp=100000
	e.max=100000
	for i in 60: pet.tick(g,r,1.0/60)
	assert(e.hp<100000 and pet.hits==1 and g.first_climb.borrowed(g))
	g.use_ultimate()
	for frame in 180:
		g._process(1.0/30)
		if r.unlocked(g,28): break
	assert(r.unlocked(g,28) and pet.guest==-1 and g.meta.climb_pal==28)
	assert(r.growth.ultimate_bonus(g,17)==2 and g.notice83.contains(r.name_for(g,28)))
	assert(g.climb_save.capture(g))
	g.climb_save.resume_run(g)
	assert(pet.guest==-1 and pet.current(g)==28)
	v.begin(g)
	v.near=0
	v.meeting.prepare(g,v)
	assert(v.meeting.selected==28)
	g.meta.twin_strikes=15
	for key in g.collection.goals: g.meta.climb_stamps[key]=true
	g.state="title"
	tap(g,KEY_P)
	tap(g,KEY_G)
	assert(room.active and room.friends.size()==20)
	var old=room.focus
	tap(g,KEY_RIGHT)
	assert(room.focus!=old and room.slots[room.focus]==0)
	tap(g,KEY_SPACE)
	tap(g,KEY_F)
	assert(room.wave_at==g.anim_time)
	g.anim_time+=0.25
	g.queue_redraw()
	await process_frame
	await process_frame
	click_box(g,room.EQUIP)
	assert(g.meta.climb_pal==room.focus)
	tap(g,KEY_ESCAPE)
	assert(not room.active and r.focus==g.meta.climb_pal)

func check_pet_art(g):
	var r=g.collection.rewards
	var fx=r.combat.Magic
	var unique:={}
	assert(r.pals.Grown.ART.size()==20 and fx.GLYPHS.size()==20)
	for kind in 20:
		var bolt: Array=fx.GLYPHS[kind]
		assert(not unique.has(str(bolt)))
		unique[str(bolt)]=true
		assert(fx.path(kind,Vector2.ZERO,Vector2(184,95),0)==Vector2.ZERO)
		assert(fx.path(kind,Vector2.ZERO,Vector2(184,95),1)==Vector2(184,95))
		for row in bolt: assert(row.length()==bolt[0].length())
		assert(r.pals.face(kind,0,true)!=r.pals.face(kind,0,false))
		for evolved in [false,true]:
			for frame in 3:
				for beat in [false,true]:
					var sprite: Array=r.pals.face(kind,frame,evolved,beat)
					assert(sprite.size()>=12)
					for row in sprite:
						assert(row.length()==sprite[0].length())
						for pixel in row: assert(pixel=="." or g.seal_art.PALETTE.has(pixel))
	# Inspecting a locked or untrained form cannot grant it, equip it or spend shards.
	g.state="title"
	g.meta.climb_stamps={}
	g.meta.twin_strikes=0
	r.normalize(g)
	g.collection.open_friends(g)
	var balance: int=g.meta.shards
	var id: int=g.meta.climb_pal
	var levels: Dictionary=g.meta.pal_levels.duplicate()
	tap(g,KEY_V)
	assert(r.previewing)
	for i in 20:
		r.focus=r.FIRST+i
		g.anim_time=r.preview_start+0.75
		g.queue_redraw()
		await process_frame
		g.anim_time=r.preview_start+1.22
		g.queue_redraw()
		await process_frame
	assert(g.meta.shards==balance and g.meta.climb_pal==id and g.meta.pal_levels==levels)
	tap(g,KEY_ESCAPE)
	assert(not r.previewing and g.state=="climb_collection")
	click_box(g,r.SKY)
	assert(r.previewing)
	click_box(g,r.SKY)
	assert(not r.previewing)
	# Changing the drawing options never changes the upgraded hit or the third-hit counter.
	g.restart(true)
	g.endless_round=4
	g.enter_endless_round()
	g.state="play"
	for key in g.collection.goals: g.meta.climb_stamps[key]=true
	g.meta.climb_pal=10
	g.meta.pal_levels["10"]=4
	g.enemies.clear()
	g.spawn_enemy(false)
	var e=g.enemies[0]
	e.p=g.player+Vector2(110,0)
	var pet=r.combat
	for enabled in [true,false]:
		g.options84.skill_fx=enabled
		e.hp=5000.0
		pet.reset(true)
		pet.equipped=10
		pet.hits=2
		pet.target=e
		pet.land(g,0)
		assert(pet.hits==0 and pet.spark==fx.FLARE)
		assert(is_equal_approx(e.hp,5000.0-g.spell_damage(g.spells[0])*0.60))
		g.queue_redraw()
		await process_frame
		g.seal_locked=true
		pet.tick(g,r,0.02)
		assert(pet.spark==0 and pet.flight==0 and pet.pulse==0)
		g.seal_locked=false

func check_level_progress(g):
	g.meta.equipped46 = []
	g.meta.ranks.fill(0)
	g.meta.climb_stamps = {}
	g.meta.climb_pal = -1
	g.meta.pal_levels = {}
	g.meta.runs = 2
	g.meta.climb_percent = 75
	g.options84.skill_fx = true
	g.options84.english = false
	g.replay_id = -1
	g.restart(true)
	var stars = g.xp_stars
	assert(g.level == 1 and g.needed() == 3 and g.xp_gain_multiplier() == 0.75)
	# Four stars, one already moving, are enough. Invoking the guide twice
	# must not pull the fifth, and even a fractional pickup must show up.
	for i in 5:
		g.gems.append({"p":g.player, "kind":"xp", "tier":0, "speed":150.0 if i == 1 else 0.0, "value":1})
	for i in 2: g.first_climb.gather_choice(g)
	assert(g.gems[3].speed > 0 and g.gems[4].speed == 0)
	g.take_drop(g.gems[0])
	g.gems.clear()
	assert(stars.start_xp == 0 and stars.pulse_left > 0 and stars.progress(g) == "0.75/3")
	assert(g.projected_xp(3) == 3)
	assert(stars.amount(2.99999) == "2.99")
	g.receive_xp(3)
	g.audio_next.erase("rise")
	g.process_level_gain(false)
	assert(g.state == "awakening" and g.level == 2 and g.xp_progress() == 0.0)
	assert(g.audio_tracks.rise.stream.get_length() > 0.6 and g.audio_next.has("rise"))
	assert(g.audio_next.focus_until >= g.audio_next.rise)
	assert(g.levelup_fx == g.LevelRise.DURATION and g.awakening == g.LevelRise.LIFT)
	var health: float = g.max_hp
	var ground: Vector2 = g.player
	g._process(0.63)
	assert(g.LevelRise.offset(g).y < 0 and g.player == ground)
	var lift: Vector2 = g.LevelRise.offset(g)
	assert(g.state == "awakening" and g.levelup_fx > 0)
	var remaining: float = g.levelup_fx
	assert(g.climb_save.capture(g))
	var checkpoint: Dictionary = g.climb_save.unpack(g)
	g.climb_save.resume_run(g)
	assert(g.pause_return == "awakening" and g.levelup_fx == remaining)
	g._process(0.1)
	assert(g.levelup_fx == remaining and g.LevelRise.offset(g) == lift)
	# Legacy saves can have nearly one whole XP stranded in the remainder.
	checkpoint.live.game.erase("levelup_fx")
	checkpoint.game.xp_fraction = 0.9999999999999998
	g.meta.checkpoint = Marshalls.raw_to_base64(var_to_bytes(checkpoint))
	g.climb_save.resume_run(g)
	assert(g.levelup_fx > 0 and g.xp == 1 and g.xp_fraction == 0.0)
	g.state = g.pause_return
	for i in 12:
		g._process(0.05)
		if g.state == "upgrade": break
	assert(g.state == "upgrade" and g.levelup_fx > 0 and g.max_hp == health)
	assert(g.LevelRise.offset(g) == Vector2.ZERO)
	await process_frame
	g.select_upgrade(0)
	assert(g.state == "play" and g.levelup_fx == 0 and g.next_card_at > g.elapsed)
	g.settle_xp(8)
	g.process_level_gain(false)
	assert(g.level == 2 and stars.progress(g) == "6/6 +3" and stars.waiting(g) == "4초 후 강화")
	g.first_climb.inaugural = true
	g.seal_locked = true
	assert(g.first_climb.opening_step(g, 0.03) and stars.waiting(g) == "봉인 후 강화")
	g.seal_locked = false
	g.ult_fx = 1.0
	assert(g.first_climb.opening_step(g, 0.03) and stars.waiting(g) == "궁극기 후 강화")
	g.ult_fx = 0
	g.elapsed = g.next_card_at
	g.process_level_gain(false)
	assert(g.level == 3 and g.xp == 3 and stars.progress(g) == "3/14")
	g.meta.climb_percent = 100
	g.restart(true)
	assert(g.awakening == 0 and g.levelup_fx == 0 and g.xp == 0 and stars.pulse_left == 0)
	for bonus in [0.15, 0.2, 0.35]:
		g.run_xp_bonus = bonus
		g.shop_gold_bonus = bonus
		g.xp = 0
		var before: int = g.gold
		var goal := roundi(20 * (1 + bonus))
		assert(g.projected_xp(20) == goal and g.projected_gold(20) == goal)
		for n in 20:
			g.receive_xp(1)
			g.gain_gold(1)
		assert(g.xp == goal and g.gold == before + goal and g.gold_fraction == 0 and g.xp_fraction == 0)
	# An immediate second card needs its own feedback even after reading the first.
	g.restart(true)
	g.endless_round = 4
	g.enter_endless_round()
	g.receive_xp(11)
	g.process_level_gain(false)
	for i in 36: g._process(1.0 / 30)
	assert(g.state == "upgrade" and g.levelup_fx == 0 and g.level == 2 and g.xp == 8)
	g.select_upgrade(0)
	assert(g.level == 3 and g.xp == 2 and g.state == "upgrade" and g.levelup_fx == g.LevelRise.DURATION)
	assert(not g.chain_pick.is_empty())
	await process_frame
	g.select_upgrade(0)
	assert(g.state == "play" and g.levelup_fx == 0)
	for key in g.collection.goals: g.meta.climb_stamps[key] = true
	g.meta.pal_levels = {"12":4,"13":4,"18":4}
	g.restart(true)
	assert(g.combat_notes.general(g, "study") == "경험치 획득  106 → 121.9%")
	assert(g.combat_notes.general(g, "fortune") == "골드 획득  106 → 112.36%")
	assert(g.combat_notes.general(g, "wind") == "기본 이동  252.35 → 259.92/초")
	g.options84.skill_fx = false
	g.run_difficulty = 1.75
	g.run_xp_bonus = 0.35
	assert(g.projected_xp(2000) == 5008)
	for i in 2000: g.receive_xp(1)
	assert(g.xp == 5008 and is_equal_approx(g.xp_fraction, 0.5))
	g.settle_xp(10)
	assert(g.xp_progress() == 5018.5)
	g.process_level_gain(false)
	g._process(0.05)
	assert(g.LevelRise.offset(g).y < 0 and g.LevelRise.beat(g) > 0)
	for i in 5: g._process(0.05)
	assert(g.state == "upgrade" and g.level == 2 and g.xp_progress() == 5015.5)
