extends RefCounted


const INTERVAL: = 4
const NAMES: = ["불꽃 나비", "눈꽃 송이", "꼬리 번개", "버섯 정원", "새벽 광선", "먼 별의 밤"]
const EFFECTS: = ["주변에 화상 전파", "주변 적 빙결", "네 적을 잇고 회귀", "독안개 4회 맥동", "일직선 관통", "멀수록 강한 폭발"]
const INK: = ["ff9956", "8beaff", "c1a0ff", "b9f582", "ffe899", "bba2ff"]
var effects: Array[Dictionary] = []

func summary(g, element: int) -> String:
	var frequency: = ("Every %d casts" if g.options84.english else "%d회마다") % INTERVAL
	return frequency + " · " + g.ui_text(EFFECTS[element])

func preview(spell: Dictionary, card: Dictionary, cap: int) -> bool:
	if spell.power >= cap or card.kind not in ["power", "geometry"]: return false
	return spell.power + (int(card.value) if card.kind == "power" else 1) >= cap

func valid(game, foe: Dictionary) -> bool:
	return foe.hp > 0 and not (foe.boss and (game.seal_locked or game.phase_guard > 0))

func on_cast(game, spell: Dictionary, target: Dictionary, damage: float):
	if spell.power < game.SPELL_POWER_CAP: return
	var el: = int(spell.element)
	if spell.shape == "Orbit":
		target = game.nearest(game.player)
		if target.is_empty() or game.player.distance_to(target.p) > game.spell_radius(spell): return
	if target.is_empty() or not valid(game, target): return
	spell["petals"] = int(spell.get("petals", 0)) + 1
	if spell.petals < INTERVAL: return
	spell.petals = 0
	spell["bloom_flash_until"] = game.elapsed + 0.22
	spell["blooms"] = int(spell.get("blooms", 0)) + 1
	var origin: Vector2 = game.player
	if el == 5:
		var distant: Dictionary = game.farthest_shadow_target(origin, INF)
		if not distant.is_empty() and valid(game, distant): target = distant
	var center: Vector2 = target.p
	var fx: = {"el": el, "p": center, "origin": origin, "age": 0.0, "duration": 0.62, "power": damage, "r": 110.0, "points": []}
	match el:
		0:
			fx.r = 135.0
			for foe in game.enemies:
				if not valid(game, foe) or center.distance_squared_to(foe.p) > fx.r * fx.r: continue
				foe.burn = maxf(foe.burn, 4.0)
				strike(game, foe, damage * 0.82)
		1:
			fx.r = 148.0
			for foe in game.enemies:
				if not valid(game, foe) or center.distance_squared_to(foe.p) > fx.r * fx.r: continue
				if not foe.boss: foe["freeze"] = maxf(foe.get("freeze", 0.0), 0.85)
				strike(game, foe, damage * (1.35 if foe.boss else 0.6))
		2:
			var visited: Array[Dictionary] = []
			var current: = target
			for i in range(4):
				fx.points.append(current.p)
				visited.append(current)
				strike(game, current, damage * 0.66)
				if i == 3: break
				var best: = 220.0 * 220.0
				var candidate: = {}
				for foe in game.enemies:
					var d: float = current.p.distance_squared_to(foe.p)
					if d >= best or not valid(game, foe): continue
					if not visited.any( func(other): return is_same(other, foe)):
						best = d
						candidate = foe
				if candidate.is_empty(): break
				current = candidate
			fx.points.append(center)
			if valid(game, target): strike(game, target, damage * 0.75)
		3:
			fx.r = 120.0
			fx.duration = 1.6
			fx["pulses"] = 1
			pulse(game, fx)
		4:
			var dir: = origin.direction_to(center)
			if dir.is_zero_approx(): dir = Vector2.RIGHT
			fx.p = origin + dir * maxf(550, origin.distance_to(center) + 90)
			for foe in game.enemies:
				if not valid(game, foe): continue
				var near: = Geometry2D.get_closest_point_to_segment(foe.p, origin, fx.p)
				if near.distance_to(foe.p) <= 24 + foe.r: strike(game, foe, damage * 1.2)
		5:
			var distance: = minf(1.0, origin.distance_to(center) / 500.0)
			fx.r = 90.0 + 50 * distance
			for foe in game.enemies:
				if valid(game, foe) and center.distance_squared_to(foe.p) <= fx.r * fx.r:
					strike(game, foe, damage * (0.75 + distance))
	effects.append(fx)

func strike(game, foe: Dictionary, amount: float):
	game.damage_with_leech(foe, amount, 0.0)
	foe.flash = 0.12

func pulse(game, fx: Dictionary):
	for foe in game.enemies:
		if not valid(game, foe) or fx.p.distance_squared_to(foe.p) > fx.r * fx.r: continue
		foe.poison = maxf(foe.poison, 1.5)
		foe["venom"] = mini(10, int(foe.get("venom", 0)) + 1)
		strike(game, foe, fx.power * 0.28)

func update(game, dt: float):
	for i in range(effects.size() - 1, -1, -1):
		var fx: = effects[i]
		fx.age += dt
		if fx.el == 3:
			while fx.pulses < 4 and fx.age >= fx.pulses * 0.4:
				fx.pulses += 1
				pulse(game, fx)
		if fx.age >= fx.duration: effects.remove_at(i)

func draw(game):
	var canvas = game.draw_target
	for fx in effects:
		var el: int = fx.el
		var tint: = Color(INK[el])
		var t: float = fx.age / fx.duration
		var alpha: = (1 - smoothstep(0.48, 1, t)) * (0.26 if game.seal_locked else 1.0)
		var p: Vector2 = fx.p
		var r: float = fx.r
		if el == 4:
			canvas.draw_line(fx.origin, p, Color(tint, 0.23 * alpha), 48)
			canvas.draw_line(fx.origin, p, Color("fffbdc", 0.84 * alpha), 8 * (1 - t))
			for i in range(5):
				game.draw_spell_spirit(fx.origin.lerp(p, fposmod(i * 0.2 + t, 1)), 4, 34, 2, alpha)
			continue
		if el == 2:
			var previous: Vector2 = fx.origin
			for pos in fx.points:
				if previous != pos: game.draw_bolt_branch(previous, pos, tint, alpha, 3)
				game.draw_spell_spirit(pos - Vector2(0, 18 * t), 2, 34, 2, alpha)
				previous = pos
			continue
		var progress: = fposmod(t * 4, 1) if el == 3 else t
		var reach: = r * (1.0 - pow(1 - progress, 3))
		if game.options84.glow:
			canvas.draw_texture_rect(game.SOFT81, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(tint, 0.36 * alpha))
		var count: = 8 if game.options84.particles > 0 else 4
		for j in range(count):
			var angle: = TAU * j / count + (t * 1.8 if el in [0, 5] else 0.0)
			var axis: = Vector2.from_angle(angle)
			var pos: = p + axis * (r - reach if el == 5 else reach)
			if el == 1:
				var side: = axis.orthogonal() * 7
				canvas.draw_colored_polygon(PackedVector2Array([pos + axis * 17, pos + side, pos - axis * 17, pos - side]), Color(tint, alpha))
				canvas.draw_line(pos - axis * 10, pos + axis * 10, Color(Color.WHITE, alpha), 2)
			else:
				game.draw_spell_spirit(pos, el, 29 if j % 2 else 39, 0 if j % 2 else 2, alpha)
		game.draw_spell_spirit(p - Vector2(0, 8), el, 44 + 8 * sin(progress * PI), 1, alpha)
