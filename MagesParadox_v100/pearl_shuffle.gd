extends RefCounted



const SHOW: = 1.2
const SWAP: = 0.8
const REACH: = 63.0
const PITCH: = 146.0
const INK: = Color("201835")
const GOLD: = Color("ffce6c")
const SKY: = Color("9dedff")
const SHELL: = [
	"....p..p..p....",
	"..pllplllpllp..",
	".plwlllwlllwlp.",
	"pllwlllwlllwllp",
	"pvlvlllvlllvlvp",
	"pvlvlllvlllvlvp",
	".pvlvllvllvlvp.",
	".ppvlvlvlvlvpp.",
	"..ppvlvlvlvpp..",
	"...ppvvwvvpp...",
	"....ogwwggo....",
	"...ogggggggo..."]
const CUP: = [
	"ppppppppppppppp",
	".lvvvvvvvvvvvl.",
	"..plllllllvlp..",
	"...pvvvvvvvp...",
	"....ogwwggo...."]
var row: = Vector2.ZERO
var pearl: = 0
var swaps: Array[int] = []
var empty: = [false, false, false]
var contact: = [0.0, 0.0, 0.0]
var revealed: = false
var flash: = 0.0

func begin(g, c, hub: Vector2):
	row = hub + Vector2(0, -84 if c.count == 0 else 84)
	pearl = g.rng.randi_range(0, 2)
	swaps.clear()
	var first: int = g.rng.randi_range(0, 1) if pearl == 1 else (0 if pearl == 0 else 1)
	swaps.append(first)
	swaps.append(1 - first)
	if c.count > 0: swaps.append(g.rng.randi_range(0, 1))
	empty.fill(false)
	contact.fill(0.0)
	revealed = false
	flash = 0.0

func reveal_at() -> float:
	return SHOW + SWAP * swaps.size()

func position(id: int, elapsed: float) -> Vector2:
	var pos: = id
	var u: = maxf(0, (elapsed - SHOW) / SWAP)
	for left in swaps:
		if u <= 0: break
		if pos == left or pos == left + 1:
			var other: = 2 * left + 1 - pos
			if u < 1:
				var t: = smoothstep(0, 1, u)
				return row + Vector2((lerpf(pos, other, t) - 1) * PITCH, (other - pos) * 62 * sin(PI * t))
			pos = other
		u -= 1
	return row + Vector2((pos - 1) * PITCH, 0)

func active(elapsed: float) -> bool:
	return elapsed >= reveal_at() and not revealed

func tick(g, t, dt: float) -> bool:
	if revealed:
		flash += dt
		return flash >= 0.42
	if not active(t.elapsed): return false
	var goal: = position(pearl, t.elapsed)
	if g.pads.occupied(g, goal, REACH):
		revealed = true
		g.sfx("reward")
		g.burst(goal, 46, GOLD)
		return false

	for i in 3:
		if i == pearl or empty[i]: continue
		var p: = position(i, t.elapsed)
		var near: bool = g.pads.occupied(g, p, REACH)
		if not near:
			contact[i] = 0.0
			continue
		if t.elapsed - dt * t.pace < reveal_at() + 0.22: contact[i] = -1.0
		if contact[i] < 0: continue
		contact[i] += dt
		if contact[i] >= 0.3:
			empty[i] = true
			g.burst(p, 30, SKY)
			g.seal_pressure.miss(g)
	return false

func draw(g, elapsed: float):
	var d = g.draw_target
	var art = g.seal_art
	var choosing: = active(elapsed)
	for i in 3:
		var p: = position(i, elapsed)
		var open: bool = i == pearl and (elapsed < SHOW or revealed)
		var scale: = 4.6 if open else 3.9
		d.draw_rect(Rect2(p + Vector2(-22, 18), Vector2(44, 6)), Color(INK, 0.65))
		if empty[i]:
			art.tile(d, "empty_shell", CUP, p + Vector2(0, 10), 3.3, Color("9d91ae"))
			continue
		if choosing:
			for side: float in [-1, 1]:
				var end: = p + Vector2(side * REACH, 0)
				d.draw_line(end - Vector2(0, 7), end + Vector2(0, 7), INK, 7)
				d.draw_line(end - Vector2(0, 7), end + Vector2(0, 7), SKY, 3)
			if contact[i] > 0:
				art.progress(d, p + Vector2(0, 38), contact[i] / 0.3, Color("ff798a"))

			if i == pearl and fposmod(elapsed - reveal_at(), 2.25) > 1.9:
				g.MoonUI.glint(g, p - Vector2(0, 35), 10, GOLD)
		art.tile(d, "closed_shell", SHELL, p - Vector2(0, 24 if open else 0), scale)
		if open:
			art.glow(g, p, GOLD, 65)
			art.tile(d, "reef_sun_ball", g.island_seal.reef.SUN_PEARL, p, 3.65)
			art.tile(d, "empty_shell", CUP, p + Vector2(0, 19), 4.0)
			g.MoonUI.glint(g, p - Vector2(10, 9), 7, Color.WHITE)
