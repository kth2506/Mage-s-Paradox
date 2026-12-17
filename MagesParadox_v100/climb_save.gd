extends RefCounted


const KEY: = "user://profile.key"
const LEGACY: = "user://paradox_meta_v1.json"
var secret: = PackedByteArray()
var blocked: = false
var failed: = false
var recovered: = false
var restoring: = false
var floor_no: = 0

func initialize():
	if FileAccess.file_exists(KEY):
		secret = FileAccess.get_file_as_bytes(KEY)

func profile_mac(payload: String) -> String:
	if secret.size() != 32: return ""
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256, secret, payload.to_utf8_buffer()).hex_encode()

func encode(data: Dictionary) -> String:
	if blocked: return ""
	if secret.is_empty() and not FileAccess.file_exists(KEY):
		var bytes: = Crypto.new().generate_random_bytes(32)
		var f: = FileAccess.open(KEY + ".tmp", FileAccess.WRITE)
		if not f or not f.store_buffer(bytes): return ""
		f.close()
		if FileAccess.get_file_as_bytes(KEY + ".tmp") != bytes: return ""
		if DirAccess.open("user://").rename(KEY + ".tmp", KEY) != OK: return ""
		secret = bytes
	var payload: = JSON.stringify(data)
	var tag: = profile_mac(payload)
	return "" if tag.is_empty() else JSON.stringify({"payload": payload, "mac": tag})

func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var parser: = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not parser.data is Dictionary: return {}
	if path in [LEGACY, LEGACY + ".bak"]:
		parser.data.erase("checkpoint")
		return parser.data
	var payload = parser.data.get("payload")
	if not payload is String or secret.size() != 32 or parser.data.get("mac") != profile_mac(payload): return {}
	if parser.parse(payload) != OK or not parser.data is Dictionary: return {}
	return parser.data


const FIELDS: = {
	"game": """high_start dream_start spire_start island_start endless_round run_difficulty player camera83 camera_y85 elapsed next_card_at
	hp max_hp armor crit_chance damage_mult haste speed_mult enemy_mult no_heal shield_hp revives rerolls damage_taken
	gold gold_fraction xp xp_fraction level kills elite_kills loot_count bosses_killed rooms_cleared
	spells active_perks active_legacy_ranks run_slot_cap slot_training general_slots support_training stat_upgrade_levels
	run_xp_bonus threat_stacks horde_stacks pickup_bonus relics contracts services reforge_count reforge_target
	shop_stock shop_purchases held_product bought_counts shop_rerolls shop_gold_bonus shop_leech_bonus shop_rune_stacks
	spell_hits_damage double_damage past_damage reaction_count pair_uses fastest_boss flawless_bosses total_gold total_healed total_absorbed
	swap_casts swap_hits echo_slot echo_charge echo_bursts echo_best_line ult_uses ult_cast_counts ult_peak_hits ult_cooldown
	ult_history equipped_ult fused_ults known_ults chest_ult chest_focus tracked_recipe double_active double_position double_recharge double_shot_clock
	wave wave_total wave_quota wave_spawned wave_batch_index rush_start room_kill_start room_spawns spawn_clock cast_clock
	boss_cycle_elapsed clear_bonus gimmick_used83 device_pulses device_clock status_slow status_burn status_poison
	enemies gems shots biome_marks82 biome_clock82 biome_turn82 recent_hit_time recovery_pressure leech_budget""",
	"training": "ranks swaps little_left little_clock duplicate_slot duplicate_delay thread_clock",
	"clone_growth": "in_vault pending cleared_floor overflow ranks offers spent stored cooldown grace trail_pos trail_left trail_delay twin_delay",
	"inheritance": "slots ranks cursor clock joining",
	"rhythm": "count peak remaining saved stars",
	"merchant": "receipts reroll_spent",
	"collection": "counts",
	"mirror": "count best_distance closest_timing clean_kills stages tools_owned",
	"atelier": "hits bonus_hits",
	"past_mage": "build floor_number harmonies casts remaining point cooldown next joined met reunion armed volley delay duel inherited hazard held legacy_casts legacy_damage legacy_kills",
	"altar": "vouchers used_vouchers extra_echo stored_seconds",
	"treats": "items",
	"helper": "id charge cooldown casts point",
	"device": "copies ward haste_left chain",
	"tower_echo": "casts cooldown_factor",
	"evolution_reward": "slots"
}



const LIVE: = {
	"collection.rewards.combat": "guest equipped hits feet last_player cooldown windup start flight duration",
	"game": """contact_cooldown exit_open exit_position portal_batches journey_boss_reinforce
	boss_spawned boss_phase boss_clock boss_start_time boss_start_damage boss_hit_grace
	boss_health_trail phase_guard boss_pending boss_counter_regions boss_pattern_hit
	boss_exposure guardian_volley_pending warden_charge_time warden_charge_hit
	endless_boss_cursor endless_variation_active finale_cast_count finale_last_target
	seal_locked seal_mob_grace seal_retry seal_left seal_right seal_spirit seal_charge seal_relay
	book_turn paper_direction paper_distance paper_hit charged_slot double_faces_left
	ult_last ult_fx ult_pulses ult_damage ult_elements ult_wave_hits hazard_clock
	echo_hazards echo_ult_timer echo_ult_warning echo_ult_kind echo_ult_pos
	active_encounter_index event_remaining challenge_wave essence83 reforge_cache
	choices held_choice chain_pick awakening levelup_fx facing_left""",
	"altar": "crossed time_left",
	"clone_growth": "explosions shards stone stone_age activations",
	"clone_growth.styles": "frost_ready boss_shatter line_left pulse line_a line_b anchor return_left drain_cd swaps guard_left guard_clock guard_pos",
	"clone_growth.rune": "active choosing uses",
	"clone_growth.vault.reunion": "phase line age hero child question memories pending_letter",
	"clone_growth.vault": "climbing shortcut pos selected reward",
	"rhythm": "pierced",
	"signal_mail": "point second returning completed reply hint knock",
	"past_mage": "damage_at_start flawless fallen teamed chosen skin best_count best_angle recalled_count recalled_axis",
	"past_mage.room": "origin hit page joined_day",
	"first_climb": "showcase_left showcase_slot showcase_power old_radius partner reading returning first_trail finish_left reveal_left trail_from trail_to trail_element beats prompt age rest retry_at hammer_tries show_result cheapest affordable",
	"pure_surge": "element power center flight wait_left",
	"ult_traits": "patches ages clock well past shade glint contact blocks exchanged",
	"twin": "left age start end color caught tallying combo_kills paired full targets",
	"star_lane": "left flight start finish pickup_radius prior_kills result_left total_kills",
	"star_loop": "anchor trail outline bounds captured ring center_point sparks flash last_count preview echo_bounds armed replayed pickups pulled",
	"star_loop.imprint": "waiting saved_power preview left shape source target",
	"boss_link": "cut lure ember ember_span opening strike_damage strike_time strike_origin strike_end strike_center strike_element strike_rank placed seal_mask last_cut split_at portal_return",
	"mirror": "bait distance element discharged boss_count pattern_cursor armed_cast cast_reflected last_bait_time loot_claimed",
	"pincer": "age element center start end arcs interceptions hit_times closing victory"
}
const BATTLE: = {
	"cues.lesson": "started completed remaining weight anchor zoom follow_up",
	"summit": "kind returning written_from written_to hub order elapsed timer charge last accepted retry",
	"duels": "left rest source impact energized_at",
	"seal_pressure": "clock beat region empowered misses elapsed best milestone warning_left impact_left flash start end cuts",
	"clock_echo": "start end left fired step_index force sealed",
	"island_seal": "anchors elapsed clock charge progress lamps charging aim committed linked",
	"island_seal.loom": "center wing phase",
	"island_seal.sky": "hub pace passage flash",
	"island_seal.reef": "origin hit reverse sent_from sent_to",
	"crown": "timer count goal start target echo_delay cast_origin turn",
	"crown.games": "hub last amount pace flight thrown hiding alarm awake_at caught catches",
	"crown.trace": "point other remaining duration step line leaf"
}
const KEEP: = {
	"sovereign": "strike_clock reward anchor pulse swap_seen escape_site gate_at_swap volley_no leap_start",
	"sovereign.keep": "upper_jaw broken_at missed_at origin",
	"sovereign.tide": "braced foam_left split outward",
	"sovereign.trial": "hub a b last aim path elapsed progress armed swapped tracing_echo locked blocked bearing pace",
	"sovereign.trial.moon": "landing bounce",
	"sovereign.trial.lasso": "trail anchor fires lit",
	"sovereign.trial.hunt": "angle turn caught recoil",
	"sovereign.trial.furnace": "landing travel",
	"sovereign.trial.needle": "start finish age caught return_age",
	"sovereign.trial.shells": "row pearl swaps empty contact revealed flash",
	"sovereign.trial.lava": "center angle spin age charge second"
}
const UPPER: = {
	"upper": "reward wave center direction charge armed passed ink_axis",
	"upper.archive": "orbit escape erased progress shuttle last_end crossed flight",
	"upper.sky": "progress flight sent_from cut pending flash slashes",
	"upper.badge": "hub"
}

func component(g, path: String):
	if path == "game": return g
	var obj = g
	for part in path.split("."): obj = obj[part]
	return obj

func sections(g, battle: bool) -> Array:
	var groups: = [LIVE]
	if battle:
		groups.append(BATTLE)
		if g.crown == g.upper: groups.append(UPPER)
		elif g.crown == g.sovereign: groups.append(KEEP)
	return groups

func copy_fields(g, fields: Dictionary, data: Dictionary, restore: bool):
	for path in fields:
		var obj = component(g, path)
		var values: Dictionary = data.get(path, {})
		for field in fields[path].replace("\n", " ").split(" ", false):
			var name: = String(field).strip_edges()
			if not restore: values[name] = obj[name]
			elif values.has(name): obj[name] = values[name]
		if not restore: data[path] = values

func can_suspend(g) -> bool:

	if not g.can_retire() or restoring: return false
	return g.state in ["clone_growth", "memory_room", "play", "upgrade", "awakening", "pause", "quit84", "abandon82"] or (g.state == "stats84" and g.stats_return == "pause") or (g.state == "settings84" and g.settings_return84 == "pause")

func capture(g) -> bool:
	if restoring or not g.can_retire() or g.hp <= 0: return false
	var data: = {"rng": g.rng.state, "version": 1, "floor": g.tower_floor(), "first_ascent": g.first_climb.inaugural}
	copy_fields(g, FIELDS, data, false)
	data.live = {}
	for group in sections(g, g.boss_spawned): copy_fields(g, group, data.live, false)
	data.screen = g.pause_return if g.state in ["pause", "quit84", "abandon82", "stats84", "settings84"] else g.state


	var pal = g.collection.rewards.combat
	data.pal_target = g.enemies.find_custom(func(e): return is_same(e,pal.target))
	data.hit_refs = {}
	for i in g.shots.size():
		if not g.shots[i].has("hit_targets"): continue
		var refs: = PackedInt32Array()
		for target in g.shots[i].hit_targets:
			var index: int = g.enemies.find_custom( func(e): return is_same(e, target))
			if index >= 0: refs.append(index)
		data.hit_refs[i] = refs
	data.mark_refs = {}
	for i in g.boss_counter_regions.size():
		var idx: int = g.biome_marks82.find_custom( func(m): return is_same(m, g.boss_counter_regions[i]))
		if idx >= 0: data.mark_refs[i] = idx
	var previous: String = g.meta.checkpoint
	g.meta.checkpoint = Marshalls.raw_to_base64(var_to_bytes(data))
	g.save_meta()
	if g.climb_save.failed:
		g.meta.checkpoint = previous
		return false
	floor_no = data.floor
	return true

func leave(g, quit_game: = false):
	if g.can_retire() and not capture(g):
		if g.state == "memory_room":
			g.past_mage.room.paused = g.past_mage.duel >= 0
			return
		g.state = "pause"
		return
	if quit_game:
		g.get_tree().quit()
		return
	g.swap_path.cancel_aim()
	g.title_more_open = false
	g.title_menu.confirm_until = 0
	g.state = "title"

func unpack(g) -> Dictionary:
	if not g.meta.checkpoint is String or g.meta.checkpoint.is_empty(): return {}
	var data = bytes_to_var(Marshalls.base64_to_raw(g.meta.checkpoint))
	if not data is Dictionary or data.get("version") != 1: return {}
	if not data.has("training"):
		data.training = {"ranks": {}, "swaps": 0, "little_left": 0.0, "little_clock": 0.0, "duplicate_slot": -1, "duplicate_delay": 0.0, "thread_clock": 0.0}
	if not data.has("clone_growth"):
		data.clone_growth = {"ranks": {}, "offers": [], "spent": false, "cooldown": 0.0, "grace": 0.0, "trail_pos": Vector2.ZERO, "trail_left": 0, "trail_delay": 0.0, "twin_delay": 0.0}
	if data.get("clone_growth") is Dictionary:
		var growth: Dictionary = data.clone_growth
		if not growth.has("pending") and data.training is Dictionary and growth.get("ranks") is Dictionary:

			for key in data.training.get("ranks", {}):
				var idx: int = g.training.KEYS.find(key)
				if idx >= 0: growth.ranks[g.clone_growth.LINK + idx] = 1
		growth.merge({"in_vault": false, "stored": 0, "pending": 0 if growth.get("offers", []).is_empty() else 1, "cleared_floor": int(data.get("floor", 1)) - 1, "overflow": 0})
	if data.get("rhythm") is Dictionary:
		data.rhythm.stars = clampi(int(data.rhythm.get("stars", 0)), 0, g.rhythm.STAR_CAP)
	if data.get("past_mage") is Dictionary:
		data.past_mage.merge({"met": false, "reunion": 0.0, "armed": false, "volley": -1, "delay": 0.0, "duel": -1, "inherited": -1, "hazard": {}, "held": 0.0, "legacy_casts": 0, "legacy_damage": 0.0, "legacy_kills": 0})
	if data.get("game") is Dictionary and not data.game.has("next_card_at"): data.game.next_card_at = 0.0
	if data.get("game") is Dictionary and not data.game.has("reforge_target"): data.game.reforge_target = -1
	if data.get("game") is Dictionary and not data.game.has("chest_ult"): data.game.chest_ult = -1
	if data.get("game") is Dictionary and not data.game.has("chest_focus"): data.game.chest_focus = -1
	if data.get("game") is Dictionary and not data.game.has("high_start"): data.game.high_start = 0
	if data.get("game") is Dictionary and not data.game.has("active_legacy_ranks"):
		data.game.active_legacy_ranks = {}
	for group in FIELDS:
		if not data.get(group) is Dictionary: return {}
		for field in FIELDS[group].replace("\n", " ").split(" ", false):
			if not data[group].has(field.strip_edges()): return {}
	return data

func resume_run(g):
	var data: = unpack(g)
	if data.is_empty(): return
	var run: Dictionary = data.game
	restoring = true
	g.replay_id = -1
	g.restart(true, run.island_start, run.spire_start, run.dream_start, run.high_start)
	g.endless_round = run.endless_round
	g.enter_endless_round()
	copy_fields(g, FIELDS, data, true)
	if data.has("live"):
		var battle: bool = data.live.game.get("boss_spawned", false)
		for group in sections(g, battle): copy_fields(g, group, data.live, true)
		var pal = g.collection.rewards.combat
		var pal_index := int(data.get("pal_target",-1))
		if pal_index>=0 and pal_index<g.enemies.size() and pal.equipped==pal.current(g):
			pal.target = g.enemies[pal_index]
		else: pal.cancel()
		for i in data.get("hit_refs", {}):
			g.shots[i].hit_targets.clear()
			for index in data.hit_refs[i]: g.shots[i].hit_targets.append(g.enemies[index])
		for i in data.get("mark_refs", {}):
			g.boss_counter_regions[i] = g.biome_marks82[data.mark_refs[i]]
		if battle and g.crown == g.upper and g.upper.final:
			g.region_music.select(49 + g.upper.k / 10)

	for key in g.collection.counts.keys():
		if str(key).begins_with("mirror"): g.collection.counts.erase(key)
	g.first_climb.inaugural = data.get("first_ascent", false)
	if g.reforge_count > 0:
		for i in g.spells.size(): g.reconcile_training(i)
	g.migrate_reforge_station()
	g.crowd.restore(g)
	# Pre-sanctuary saves stored stairs before a pick, without a reward ID.
	var c = g.clone_growth
	if c.vault.climbing and c.vault.reward < 0:
		c.vault.reset()
		if c.offers.is_empty() and g.exit_open:
			g.rng.state = data.rng
			c.milestone(g, g.tower_floor())
			data.rng = g.rng.state
	# Old paid starts marked the floor before the boss and granted one pick.
	if g.start_region() > 0 and g.endless_round == 0 and c.cleared_floor == g.tower_floor() - 1:
		if c.in_vault or c.ranks.size() >= g.start_region():
			c.cleared_floor = g.tower_floor()
			c.pending = maxi(0, g.start_region() - c.ranks.size())
	if c.pending > 0 and c.cleared_floor >= g.TOWER_SPAN and not c.rune.choosing: c.in_vault = true
	g.rng.state = data.rng
	g.floor_intro = 0
	g.update_combat_camera(2)
	g.pause_return = data.screen if data.get("screen") in ["upgrade", "awakening"] else "play"
	# Older checkpoints saved the delay but not the feedback or rounded carry.
	if g.pause_return == "awakening" and g.levelup_fx <= 0:
		g.levelup_fx = g.LevelRise.DURATION - maxf(0.0, g.LevelRise.lift_time(g) - g.awakening)
	g.settle_xp()
	g.state = "pause" if g.clone_growth.offers.is_empty() and not g.clone_growth.vault.climbing else "clone_growth"
	if data.get("screen") == "memory_room":
		var joined: int = g.past_mage.room.joined_day
		if joined in g.past_mage.room.Day.LINES: g.meta.restored_days[str(joined)] = true
		g.state = "memory_room"
		g.past_mage.room.paused = g.past_mage.duel >= 0
	restoring = false
