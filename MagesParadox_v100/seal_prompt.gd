extends RefCounted


enum {NONE, WAIT, STEP, SWAP, PLACE, OK, LEAVE, LINK, CLOSER, APART}
const BLUE: = Color("92edff")
const GOLD: = Color("ffda8b")
const MINT: = Color("88ffd4")
const INK: = Color("181831")
const SWAP_WINDOW: = 1.25
var point: = Vector2.ZERO
var action: = NONE
var over_hammer: = false
var preview_ready: = false

func pad(g, p: Vector2, radius: float) -> int:
	point = p
	if g.pads.occupied(g, p, radius): return NONE
	if g.player.distance_to(p) > g.swap_path.RANGE: return CLOSER
	return PLACE

func hammer(g) -> int:
	for mark in g.boss_counter_regions:
		if not mark.get("seal", false) or mark.active: continue
		point = mark.pos
		over_hammer = true
		var inside: bool = g.mirror.inside(mark, g.player)
		var clone: bool = g.mirror.inside(mark, g.double_position)
		if clone and g.mirror.bait > mark.warning: return LEAVE if inside else OK
		if mark.get("lesson", false) and ( not inside or clone):
			return CLOSER if g.player.distance_to(point) > g.swap_path.RANGE else PLACE
		if not inside: return NONE
		if clone: return LEAVE if g.mirror.bait > 0 else NONE
		# The teaching hammer holds bait through its whole windup.
		return SWAP if mark.get("lesson", false) or mark.warning <= SWAP_WINDOW else WAIT
	return NONE



func shard_landing(g) -> Vector2:
	var best: = Vector2.INF
	var cost: = INF
	for i in 2:
		if g.boss_link.cut & (1 << i): continue
		var shard: Vector2 = g.seal_left if i == 0 else g.seal_right
		var dir: Vector2 = g.player.direction_to(shard)
		if dir.is_zero_approx(): dir = Vector2.LEFT if i == 0 else Vector2.RIGHT
		for extra in [96, 68, 42, 0]:
			var spot: Vector2 = shard + dir * extra
			if not g.on_floor(spot, 13) or not g.boss_link.crosses(g.player, spot, shard): continue
			var distance: float = g.player.distance_to(spot)
			var score: float = distance - extra * 1.5
			if distance > g.swap_path.RANGE: score += 1000
			if spot.distance_to(g.seal_spirit) < 90: score += 220
			if score < cost:
				cost = score
				best = spot
	return best

func tower(g) -> int:
	match g.stage:
		0: return hammer(g)
		1:
			if g.book_guarded(): return NONE
			if g.boss_link.can_cut_book(g):
				point = g.seal_spirit
				return SWAP
			var intercept: Vector2 = g.book_guard_point()
			if not intercept.is_finite(): return NONE
			point = intercept
			return PLACE
		2:
			if g.boss_link.lure > 0: return NONE
			point = g.seal_right
			if g.boss_link.ember > 0:
				if g.boss_link.crosses(g.player, g.double_position, point):

					point = g.player
					return SWAP
				if g.cues.teaching(g):
					var exit: Vector2 = g.boss_link.ember_exit(g, g.double_position)
					if exit.is_finite():
						point = exit
						return STEP
				return LINK
			if g.cues.teaching(g):
				point = g.seal_spirit
				return SWAP
			return NONE
		3:
			point = g.relay_position()
			if g.boss_phase == 2:
				if g.duels.left > 0:
					if g.duels.can_swap_out(g): return SWAP
					if g.player.distance_to(point) <= g.duels.DANGER: return LEAVE
					if g.duels.grounded(g): return OK
					return PLACE if g.player.distance_to(point) <= g.swap_path.RANGE else CLOSER
				return NONE if g.duels.rest > 0 or g.duels.baited(g) else STEP
			if g.relay_connected(): return NONE
			if g.seal_relay > 0:
				point = g.seal_left if g.player.distance_to(g.seal_right) <= 48 else g.seal_right
				if g.player.distance_to(g.seal_left) <= 48 or g.player.distance_to(g.seal_right) <= 48: return PLACE
			return STEP
		4:
			if g.boss_phase == 2:
				if g.duels.matched(g): return NONE
				point = g.duels.image_at(g, g.double_position)
				if point.is_finite(): return STEP
				point = g.duels.fallback_clone(g)
				return PLACE if g.player.distance_to(point) <= g.swap_path.RANGE else CLOSER
			for i in 2:
				if g.boss_link.cut & (1 << i): continue
				point = g.seal_left if i == 0 else g.seal_right
				if g.boss_link.crosses(g.player, g.double_position, point): return SWAP
			if g.cues.teaching(g):
				var spot: = shard_landing(g)
				if spot.is_finite():
					point = spot
					return PLACE if g.player.distance_to(point) <= g.swap_path.RANGE else CLOSER
			return LINK
	return NONE

func island(g) -> int:
	var s = g.island_seal
	if s.anchors.size() < 4: return NONE
	match g.island_region:
		0:
			if s.linked:
				point = s.reef.hit
				return SWAP
			if not s.committed or s.clock <= 0: return NONE
			point = s.aim
			if s.reef.blocks(point, g.player, g.double_position): return OK
			if s.reef.blocks(point, g.double_position, g.player): return SWAP
			point = s.reef.intercept(g, s)
			if point.is_finite(): return PLACE
			point = s.aim
			return CLOSER if g.player.distance_to(point) > g.swap_path.RANGE else LINK
		1:
			var wave: Dictionary = s.current_wave(g)
			if wave.is_empty() or (wave.surge == 2 and s.progress == 0): return NONE
			point = wave.pos
			if s.surge_paired(g, wave): return OK
			var partner: Vector2 = s.wave_target(g, wave)
			if not partner.is_finite(): return CLOSER
			point = partner
			return PLACE
		2:
			point = s.anchors[1]
			if g.swap_path.aiming:
				if s.threads(g.player, g.swap_path.target): return OK
				return APART if g.player.distance_to(g.swap_path.target) < s.THREAD_LENGTH else LINK
			if s.threads(g.player, g.double_position):
				return SWAP if g.boss_link.spans(g.player, g.double_position, point, s.STAR_REACH) else OK
			if g.boss_phase > 1 and g.player.distance_to(g.double_position) >= s.THREAD_LENGTH and Geometry2D.get_closest_point_to_segment(s.loom.center, g.player, g.double_position).distance_to(s.loom.center) <= s.STAR_REACH:
				return WAIT
			var dest: Vector2 = s.loom.far_end(g, s)
			if not dest.is_finite(): return CLOSER
			point = dest
			return PLACE
		3:
			point = g.player.lerp(g.double_position, 0.5)
			if g.player.distance_to(g.double_position) < s.reef.MIN_LINK:
				var dest: Vector2 = s.reef.spread(g)
				if not dest.is_finite(): return APART
				point = dest
				return PLACE
			return SWAP if s.reef.ready(g, s) else WAIT
		4:
			var endpoint: int = s.lamp_at(g.player)
			var twin: int = s.lamp_at(g.double_position)
			if s.receiver(g.player, g.double_position) >= 0: return WAIT
			for i in 3:
				if endpoint >= 0 and s.lamps[endpoint] != s.lamps[i]:
					point = s.anchors[i + 1]
					return PLACE if g.player.distance_to(point) <= g.swap_path.RANGE else CLOSER
				if endpoint < 0 and (twin < 0 and s.lamps[i] or twin >= 0 and s.lamps[i] != s.lamps[twin]):
					point = s.anchors[i + 1]
					return STEP
		6: return s.fold.guide(g, s, self)
		9:
			point = s.sky.hub
			if s.committed: return NONE
			if g.player.distance_to(g.double_position) < 60: return APART
			return SWAP if s.sky.spans_wave(s, g.player, g.double_position) else NONE
	return NONE

func trial(g, c) -> int:
	var t = c.trial
	match c.key:
		2:
			var other: Vector2 = t.lava.partner(g)
			if other.is_finite(): return pad(g, other, t.lava.RADIUS)
		3:
			point = t.needle.tip()
			if t.needle.caught.is_finite(): return NONE
			if g.player.distance_to(g.double_position) < t.needle.MIN_SPAN: return APART
			return OK if t.needle.reaches(g.player, g.double_position, point, t.needle.finish) else LINK
		7:
			point = g.player.lerp(g.double_position, 0.5)
			if not t.armed:
				var end: Vector2 = g.island_seal.reef.spread(g)
				if end.is_finite() and g.player.distance_to(end) >= t.WIRE:
					point = end
					return PLACE
				return APART
			return SWAP if t.charged() and not t.swapped else WAIT
		8:
			point = t.aim
			if t.locked and not t.swapped and g.player.distance_to(point) < 70 and g.double_position.distance_to(point) > 105: return SWAP
		11:
			point = t.hub
			if not t.swapped and t.furnace.scores(t, g.player, g.double_position): return SWAP
		13:
			point = t.moving(c)
			if not t.swapped and t.crossing(g.player, g.double_position, point, 48): return SWAP
		16:
			if c.trace.active(c): return NONE
			point = t.lasso.goal(g)
			if t.lasso.lit != 3: return STEP
			return SWAP if t.lasso.fits(g.player, g.double_position) else APART
		19:
			point = t.moon.landing
			if c.trace.active(c): return NONE
			if t.moon.ready(t, g.player, g.double_position): return SWAP
			if g.player.distance_to(g.double_position) < 100: return APART
			return WAIT if t.moon.spans(g.player, g.double_position) else LINK
	return NONE

func objective(g) -> int:
	if g.summit.live(g): return g.summit.objective(g, self)
	var c = g.crown
	if c == g.upper:
		if c.k == 16 and not c.passed:
			point = c.clone_pad(g)
			if c.ready(g): return SWAP
			if not c.clone_on_pad(g):
				return PLACE if point.distance_to(g.player) <= g.swap_path.RANGE else CLOSER
			point = c.archive.rune(c, 0) if point == c.center else c.center
			return WAIT if g.player.distance_to(point) <= c.pad_radius() else STEP
		if c.ready(g):
			point = c.target if c.k == 2 else c.start if c.k == 7 else c.center
			return SWAP
		if c.k == 1 and c.armed and g.double_position.distance_to(c.start) <= c.sky.VANE:
			point = c.target
			return OK if c.sky.grips(c, g.player, g.double_position) else STEP
		if c.k == 6 and not g.pads.occupied(g, c.center, c.SUN_RADIUS) and not g.pads.occupied(g, c.moving(), c.SUN_RADIUS):
			point = c.center
			return STEP
		var dest: Vector2 = c.clone_pad(g)
		if not dest.is_finite() or c.clone_on_pad(g): return NONE
		point = dest
		return PLACE if point.distance_to(g.player) <= g.swap_path.RANGE else CLOSER
	if c == g.sovereign:
		if c.key in c.trial.GOALS: return trial(g, c)
		if c.key == 4:
			if c.swap_seen:
				point = c.escape_site
				return LEAVE if c.turn < 0 else NONE
			point = c.keep.gate(c)
			if c.keep.crosses(c, g.player, g.double_position, c.keep.swing_delay(g, g.double_recharge)): return SWAP
			var across: Vector2 = c.keep.far_side(g, c)
			if not across.is_finite(): return LINK
			point = across
			return PLACE
		if c.key == 1:
			point = g.player
			return OK if c.keep.tension(c, g.player, g.double_position) >= 1 else APART
		if c.key == 0:
			point = c.anchor
			if c.keep.swap_baits(g, c): return SWAP
			if c.lit(g, point, true): return OK if c.keep.caught(g, c) else LEAVE
			return PLACE if g.player.distance_to(point) <= g.swap_path.RANGE else CLOSER
		if c.key == 9:
			point = g.player
			return OK if c.tide.aligned(c, g.player, g.double_position) else APART
		return NONE
	if c.id >= 0:
		match c.id:
			0:
				if c.hard and c.count == c.goal - 1: return pad(g, c.target, 68)
			2:
				if c.trace.active(c):
					point = c.trace.other
					return OK if c.moon_clear(g.player) else LEAVE
				var stag: Dictionary = g.mirror.boss(g)
				if stag.is_empty(): return NONE
				point = stag.p
				if c.moon_line(g, stag.p, g.player, g.double_position): return SWAP
				var far: Vector2 = stag.p + g.player.direction_to(stag.p) * 106
				if far.distance_to(g.player) <= g.swap_path.RANGE and g.on_floor(far, 15) and c.moon_line(g, stag.p, g.player, far):
					point = far
					return PLACE
				return LINK
			3:
				if c.games.amount >= c.games.ROLL and c.games.flight <= 0:
					point = g.player
					return SWAP if g.double_position.distance_to(g.player) >= 60 else APART
		return NONE
	if g.island_region >= 0: return island(g)
	return tower(g)



func entering(g) -> bool:
	if g.phase_guard <= 0 or g.sovereign.keep.gate_active(g): return false
	if g.crown.id >= 0 or g.island_region >= 0: return true
	return not (g.stage == 1 or (g.stage == 2 and g.cues.teaching(g)))

func refresh(g):
	action = NONE
	preview_ready = false
	over_hammer = false
	if not g.seal_locked or g.state != "play" or not g.double_active or g.replay_id >= 0 or g.room_clear: return
	if not g.options84.hints and not g.cues.teaching(g): return
	action = objective(g)
	if action == SWAP and g.boss_link.can_buffer(g):
		if g.swap_path.danger: action = NONE
		elif g.boss_link.queued: action = OK
	elif action in [SWAP, PLACE] and (g.double_recharge > 0 or entering(g)):
		action = WAIT

	if action == SWAP and g.swap_path.danger:
		if g.sovereign.keep.gate_active(g) or g.seal_pressure.sweeps.risky_swap(g) or (g.stage in [1, 2, 4] and g.cues.teaching(g)): action = NONE
	if not g.swap_path.aiming or entering(g): return

	var dest: Vector2 = g.swap_path.target
	if g.summit.live(g):
		preview_ready = action == PLACE and dest.distance_to(point) < 32
		return
	if g.crown.id < 0 and g.island_region < 0:
		match g.stage:
			0:
				if over_hammer and g.teaching_seal():
					preview_ready = g.mirror.hammer_target(g, dest)
					action = PLACE
			1:
				preview_ready = g.book_block_at(dest) <= 304 - g.paper_distance
			2:
				if g.boss_link.ember > 0:
					point = g.seal_right
					preview_ready = g.boss_link.crosses(g.player, dest, point)
					action = LINK
			3:
				if g.boss_phase == 1 and (g.seal_relay > 0 or g.player.distance_to(g.relay_position()) > 48):
					preview_ready = g.relay_at(dest)
				elif g.boss_phase == 2 and g.duels.left > 0:
					point = g.relay_position()
					preview_ready = g.player.distance_to(point) > g.duels.DANGER and dest.distance_to(point) <= g.duels.RANGE
					action = PLACE if preview_ready and g.cues.teaching(g) else NONE
			4:
				if g.boss_phase == 1:
					var mask: int = g.boss_link.shards(g, g.player, dest)
					preview_ready = mask != 0
					point = g.seal_left if (mask & 1 or (mask == 0 and not (g.boss_link.cut & 1))) else g.seal_right
					action = PLACE if preview_ready and g.cues.teaching(g) else LINK
				else:
					preview_ready = g.duels.matched_at(g, dest)
					point = g.duels.image_at(g, dest)
					action = STEP if point.is_finite() else NONE
	if g.crown == g.upper and g.upper.k >= 10:
		var book = g.upper
		preview_ready = book.archive.preview(g, book, g.player, dest)
		if preview_ready: action = PLACE
	if g.crown == g.upper and g.upper.k < 10:
		var u = g.upper
		match u.k:
			0: preview_ready = u.sky.herd(u, g.player, dest)
			1: preview_ready = u.sky.grips(u, g.player, dest) or (u.armed and dest.distance_to(u.start) <= u.sky.VANE)
			2: preview_ready = u.sky.fits(u, g.player, dest) or ( not u.armed and dest.distance_to(u.start) <= 55)
			3: preview_ready = u.sky.roof(u, g.player, dest)
			4: preview_ready = u.sky.gauge(u, g.player, dest)
			5: preview_ready = u.sky.near_line(g.player, dest, u.moving(), 56) if u.armed else dest.distance_to(u.start) <= 55
			7, 9: preview_ready = u.sky.fits(u, g.player, dest)
			8: preview_ready = u.sky.prism(u, g.player, dest)
	if g.crown == g.dream_boss and g.crown.id == 2:
		var stag: Dictionary = g.mirror.boss(g)
		preview_ready = not stag.is_empty() and g.crown.moon_line(g, stag.p, g.player, dest)
	if g.crown == g.dream_boss and g.crown.id == 1:
		preview_ready = g.crown.games.netting(g.crown, g.player, dest)
	if g.crown.id < 0 and g.island_region == 6:
		preview_ready = not g.island_seal.committed and g.island_seal.fold.ready(g.island_seal, g.player, dest)
		action = NONE
	if g.crown.id < 0 and g.island_region == 4:
		preview_ready = g.island_seal.receiver(g.player, dest) >= 0
		action = NONE
	if g.crown.id < 0 and g.island_region == 3:
		preview_ready = g.player.distance_to(dest) >= g.island_seal.reef.MIN_LINK
		action = NONE
	if g.crown.id < 0 and g.island_region in [0, 1]:
		var s = g.island_seal
		action = NONE
		if g.island_region == 0:
			preview_ready = s.committed and s.clock > 0 and s.reef.blocks(s.aim, g.player, dest)
		else:
			var wave: Dictionary = s.current_wave(g)
			preview_ready = not wave.is_empty() and s.catches_wave(g, wave, g.player, dest)
	if g.crown == g.sovereign:
		var c = g.sovereign
		if c.key == 11: preview_ready = c.trial.furnace.scores(c.trial, g.player, dest)
		if c.key == 19: preview_ready = c.trial.moon.spans(g.player, dest)
		if c.key == 14: preview_ready = c.trial.hunt.trapped(c.trial.hub, g.player, dest)
		if c.key == 9: preview_ready = c.tide.aligned(c, g.player, dest)
		if c.key == 0:
			point = c.anchor
			action = NONE
			preview_ready = dest.distance_to(point) <= c.PAD_RADIUS
		if c.key == 1: preview_ready = c.keep.tension(c, g.player, dest) >= 1
		if c.key == 2:
			action = NONE
			preview_ready = c.trial.lava.would_link(g, dest)
		if c.key == 3:
			var needle = c.trial.needle
			action = NONE
			preview_ready = not needle.caught.is_finite() and needle.reaches(g.player, dest, needle.tip(), needle.finish)
		if c.key == 4 and not c.swap_seen:
			action = NONE
			preview_ready = c.keep.crosses(c, g.player, dest, c.keep.swing_delay(g, g.swap_path.arrival_delay(g)))
	if preview_ready:
		action = PLACE
		point = dest
	elif action == SWAP:
		action = NONE
	if g.swap_path.danger: action = NONE



func tap_target(g) -> Vector2:
	if not g.touch.enabled or g.touch.finger >= 0 or g.double_recharge > 0 or g.swap_path.directing or g.swap_path.aiming: return Vector2.INF
	if not g.seal_locked or not g.double_active or entering(g) or g.state != "play": return Vector2.INF
	if not g.options84.hints and not g.cues.teaching(g): return Vector2.INF
	if action != PLACE or not g.on_floor(point, 13) or g.player.distance_to(point) > g.swap_path.RANGE: return Vector2.INF
	if point.distance_squared_to(g.double_position) < 9 and not over_hammer: return Vector2.INF
	return point

func highlight_swap(g) -> bool:
	if action != SWAP or not g.seal_locked or g.double_recharge > 0 or g.swap_path.danger or g.swap_path.aiming: return false
	return g.summit.live(g) or (g.crown == g.upper and g.upper.k in [2, 7, 9, 11, 13, 16, 17, 18, 19]) or (g.crown == g.dream_boss and g.crown.id in [2, 3]) or (g.crown.id < 0 and g.island_region in [0, 2, 3, 6, 9]) or (g.crown == g.sovereign and g.sovereign.key in [0, 4, 7, 11, 16, 19])

func release_ready(g) -> bool:
	if not g.swap_path.aiming or g.swap_path.danger: return false
	if action == OK: return g.crown.id < 0 and g.island_region == 2
	if action != PLACE: return false
	if g.stage == 1 and g.crown.id < 0 and g.island_region < 0: return preview_ready
	return preview_ready or g.swap_path.target.distance_to(point) < 12

func label(g) -> String:
	var touch: bool = g.touch.enabled
	if release_ready(g):
		if g.options84.english: return "Release" if touch else "Release Q"
		return "손 떼기" if touch else "Q  놓기"
	if over_hammer and g.teaching_seal():
		if action == WAIT and g.double_recharge <= 0:
			if g.options84.english: return "Tap" if touch else "R  Swap"
			return "분신 탭" if touch else "R  교대"
		if action == SWAP:
			if g.options84.english: return "Tap now" if touch else "R  Now!"
			return "지금 탭!" if touch else "R  지금!"
	if g.options84.english:
		match action:
			SWAP: return "Tap" if touch else "R  Swap"
			PLACE: return ("Drag here" if g.touch.finger >= 0 else "Place") if touch else "Q  Place"
		return ["", "Wait", "Step here", "", "", "Ready", "Move out", "Link", "Closer", "Spread out"][action]
	match action:
		SWAP: return "분신 탭" if touch else "R  교대"
		PLACE: return ("여기로 드래그" if g.touch.finger >= 0 else "분신 배치") if touch else "Q  배치"
	return ["", "잠깐!", "여기로", "", "", "준비 끝", "피해!", "선 잇기", "가까이", "더 멀리"][action]


func bubble_center(g, aim: Vector2, half: Vector2) -> Vector2:
	var avoid: Array[Rect2] = []
	var bodies: Array[Vector2] = [g.player, g.double_position]
	if g.swap_path.aiming: bodies.append(g.swap_path.target)
	for pos in bodies:
		avoid.append(Rect2(g.cues.screen(g, pos) - Vector2(39, 76), Vector2(78, 88)))
	var boss: Dictionary = g.mirror.boss(g)
	if not boss.is_empty(): avoid.append(Rect2(g.cues.screen(g, boss.p) - Vector2(70, 121), Vector2(140, 139)))
	if g.crown == g.upper:
		avoid.append(Rect2(g.cues.screen(g, g.upper.center) - Vector2(47, 47), Vector2(94, 94)))


	var priest: bool = g.tower_floor() == 9
	if priest and g.boss_link.ember > 0:
		var flame: Vector2 = g.cues.screen(g, g.double_position - Vector2(0, g.boss_link.EMBER_HEIGHT))
		avoid.append(Rect2(flame - Vector2(39, 43), Vector2(78, 72)))

	for m in g.biome_marks82:
		if priest and m.get("seal_pressure", false) and not m.has("sweep"):
			var radius: Vector2 = g.dungeon_view.scale * m.radius
			avoid.append(Rect2(g.cues.screen(g, m.pos) - radius, radius * 2))
		if not m.has("sweep") or m.has("blocked"): continue
		var span: Vector2 = g.dungeon_view.scale * (m.radius + 9)
		for i in 13:
			var sample: Vector2 = g.seal_pressure.sweeps.sample(m, m.art_span * i / 12.0)
			avoid.append(Rect2(g.cues.screen(g, sample) - span, span * 2))
	var above: = -201 if over_hammer and g.dungeon_view.scale.x > 1.04 else -151 if over_hammer else -105
	var across: = half.x + 78
	for offset in [Vector2(0, above), Vector2(0, 82), Vector2( - across, 0), Vector2(across, 0),
			Vector2(-49, above), Vector2(49, above), Vector2(-49, 82), Vector2(49, 82), Vector2(0, 123)]:
		var p: Vector2 = aim + offset
		var x: = clampf(p.x, half.x + 9, g.W - half.x - 9)
		if offset.y == 0:
			if x != p.x: continue
		elif absf(x - aim.x) > half.x: continue
		p.x = x
		if p.y < 157 or p.y > 583: continue
		var box: = Rect2(p - half, half * 2).grow(4)
		if g.compass.under_control(g.touch, p): continue
		if g.touch.enabled and (g.compass.under_control(g.touch, p - Vector2(half.x, 0)) or g.compass.under_control(g.touch, p + Vector2(half.x, 0))): continue
		var clear: = true
		for mask in g.compass.MASKS:
			if box.intersects(mask): clear = false
		for body in avoid:
			if box.intersects(body): clear = false
		if clear: return p.round()
	return Vector2.INF



func reminder(g) -> bool:
	if not g.options84.hints or not g.seal_locked or g.tower_floor() <= 9: return false
	if g.swap_path.aiming or g.swap_path.danger or g.double_recharge > 0 or g.phase_guard > 0: return false
	var pressure = g.seal_pressure
	if pressure.warning_left > 0 or pressure.impact_left > 0 or (pressure.misses == 0 and pressure.elapsed < 6.0): return false
	if action == SWAP: return true
	if action != PLACE or not point.is_finite() or not g.on_floor(point, 13): return false
	if g.player.distance_to(point) > g.swap_path.RANGE or point.distance_squared_to(g.double_position) < 9: return false
	return not g.touch.enabled or tap_target(g).is_finite()

func draw_reminder(g):
	var pulse: = 0.5 + 0.5 * sin(g.anim_time * 5)
	if g.touch.enabled:
		var place: = action == PLACE
		var button: Vector2 = g.touch.FLANK if place else g.touch.CLONE
		g.draw_arc(button, (54 if place else 74) + 3 * pulse, 0, TAU, 48, MINT, 4)
		return
	var aim: Vector2 = g.cues.screen(g, point if action == PLACE else g.double_position)
	if g.compass.covered(aim): return
	var half: = Vector2(34, 17)
	var center: = bubble_center(g, aim, half)
	if not center.is_finite(): return
	var tint: = BLUE if action == PLACE else MINT
	var dir: = center.direction_to(aim)
	var tip: = center + dir * (1.0 / maxf(absf(dir.x) / half.x, absf(dir.y) / half.y) + 10 + 3 * pulse)
	var base: = tip - dir * 15
	var wing: = dir.orthogonal() * 8
	g.draw_colored_polygon(PackedVector2Array([base - wing, base + wing, tip]), tint)
	g.cute_panel(Rect2(center - half, half * 2), INK, tint, 12, 2)
	g.echo_art.draw(g, Rect2(center - Vector2(34, 16), Vector2(37, 32)))
	g.text_center_fit(center + Vector2(14, 7), "Q" if action == PLACE else "R", 24, 20, tint)

func draw(g):
	if action == NONE: return
	if not g.cues.teaching(g):
		if reminder(g): draw_reminder(g)
		return
	var aim: Vector2 = g.cues.screen(g, point)
	if g.compass.covered(aim): return
	var live: bool = action in [SWAP, PLACE] or (over_hammer and action == WAIT and g.teaching_seal() and g.double_recharge <= 0)
	var tint: = MINT if live or action == OK else GOLD if action in [STEP, WAIT, LEAVE, CLOSER] else BLUE
	var pulse: = 0.5 + 0.5 * sin(g.anim_time * 7)
	if live:
		if g.touch.enabled:
			var quick: = action == PLACE and tap_target(g).is_finite()
			var button: Vector2 = g.touch.FLANK if quick else g.touch.CLONE
			g.draw_arc(button, (54 if quick else 74) + 3 * pulse, 0, TAU, 48, Color(tint, 0.7 + 0.3 * pulse), 4)
		elif action in [SWAP, WAIT]:
			g.cute_panel(g.HUD_SWAP.grow(3), Color.TRANSPARENT, Color(tint, 0.65 + 0.35 * pulse), 16, 3)

	if action == PLACE and not release_ready(g):
		for side in [-1, 1]:
			var corner: = aim + Vector2(side * (16 + 3 * pulse), 0)
			var shape: = PackedVector2Array([corner + Vector2( - side * 7, -8), corner, corner + Vector2( - side * 7, 8)])
			g.draw_polyline(shape, INK, 7)
			g.draw_polyline(shape, tint, 3)
	var wide: bool = action == PLACE and ((g.touch.enabled and g.touch.finger >= 0 and not release_ready(g)) or g.options84.english)
	var half: = Vector2(91 if wide else 69, 23)
	var center: = bubble_center(g, aim, half)
	if not center.is_finite(): return
	var horizontal: = absf(center.y - aim.y) < 1
	var normal: = Vector2(signf(aim.x - center.x), 0) if horizontal else Vector2(0, signf(aim.y - center.y))
	var wing: = normal.orthogonal() * 11
	var base: = center + normal * (half - Vector2.ONE * 3)
	var tip: = base + normal * 16
	if not horizontal:
		base.x += clampf(aim.x - center.x, 27 - half.x, half.x - 27)
		tip.x = aim.x
	g.draw_colored_polygon(PackedVector2Array([base - wing, base + wing, tip]), tint)
	g.cute_panel(Rect2(center - half, half * 2), INK, tint, 17, 2)
	var icon: = center - Vector2(half.x - 25, 0)
	var rect: = Rect2(icon - Vector2(22, 19), Vector2(44, 38))
	if action in [STEP, LEAVE, CLOSER]: g.draw_texture_rect_region(g.MOON_MAGE, rect, g.MAGE_REGIONS[0])
	else: g.echo_art.draw(g, rect)
	if action == OK:
		var p: = center + Vector2(20, 0)
		g.draw_polyline(PackedVector2Array([p + Vector2(-11, 0), p + Vector2(-3, 8), p + Vector2(12, -9)]), MINT, 5)
	else:
		g.text_center_fit(center + Vector2(21, 7), label(g), half.x * 2 - 54, 19, tint)
