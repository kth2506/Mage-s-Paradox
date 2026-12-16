extends RefCounted

const INK: = Color("17172d")
const MINT: = Color("74ffdf")
const RED: = Color("ff6a76")
const GOLD: = Color("ffe592")
const FISH: = [
	"......rrr........",
	".....raaar.......",
	"....rrraarrr.....",
	"r..rawwwwgaarr...",
	"raraagwgaaaaar...",
	"raaawgaawrrdaaar.",
	".rragaaawddddaar.",
	"raaagaaawwdwgaaar",
	"rrraagggwwwwraagr",
	"r..rawwwgwwwwwar.",
	"....rrgwwwwwwrr..",
	".....rrraarr.....",
	".......rrr......."]
const BUOY: = [
	".....www.....",
	"....wgggw....",
	".....ogo.....",
	"....rrrrr....",
	"...rwwraar...",
	"..rwwrraaar..",
	"..wwwwwwwww..",
	"..ggwwwwwgg..",
	"...rraaaor...",
	".ttttrrrtttt.",
	"mmmmbbbbbmmmm"]
var tiles: = {}

func fish(g, p: Vector2, dir: Vector2, size: float, friend: bool):
	var key: = (1 if friend else 0) + (2 if dir.x < 0 else 0)
	if not tiles.has(key):
		var rows: = []
		for row in FISH:
			if friend: row = row.replace("r", "t").replace("a", "m").replace("g", "b")
			rows.append(row.reverse() if dir.x < 0 else row)
		tiles[key] = rows
	g.seal_art.tile(g.draw_target, "shoal%d" % key, tiles[key], p, size)

func perch(g, lane: Dictionary) -> Vector2:
	if not g.double_active: return lane.pos
	return g.player.lerp(g.double_position, 0.33 + 0.22 * lane.slot) - Vector2(0, 21 + 5 * sin(g.anim_time * 6 + lane.slot))

func rope(g):
	if not g.double_active: return
	var a: Vector2 = g.player
	var b: Vector2 = g.double_position
	var axis: = a.direction_to(b)
	var length: = a.distance_to(b)
	if length < g.reef_net.MIN_GAP: return
	var up: = axis.orthogonal()
	var d = g.draw_target
	a += axis * 43
	var n: = clampi(roundi((length - 43) / 20), 3, 30)
	for h in [-1, 1]:
		var offset: Vector2 = up * 13 * h
		d.draw_line(a + offset, b + offset, INK, 6)
		d.draw_line(a + offset, b + offset, MINT, 2.5)
		for i in n:
			var p: = a.lerp(b, float(i) / n)
			var q: = a.lerp(b, float(i + 1) / n)
			d.draw_line(p + offset, q - offset, Color(MINT, 0.65), 2)
			if i % 2 == 0 and h < 0:
				d.draw_rect(Rect2((p + offset).round() - Vector2(5, 5), Vector2(10, 10)), INK)
				d.draw_rect(Rect2((p + offset).round() - Vector2(3, 3), Vector2(6, 6)), GOLD)

func trail(g, m: Dictionary):
	if m.has("returning"): return
	var s = g.seal_pressure.sweeps
	var t: = maxf(0, s.age(m))
	var d = g.draw_target
	for lane in m.lanes:
		if lane.has("done") or absf(lane.arrival - t) > 1.32: continue
		var points: = PackedVector2Array([lane.pos])
		var end: float = minf(lane.arrival + 1.32, t + (0.48 if m.active else 0.9))
		for j in range(1, 8): points.append(s.sample(lane, lerpf(t, end, j / 7.0)))
		d.draw_polyline(points, Color(INK, 0.85), 6)
		d.draw_polyline(points, RED, 2.5)
		var direction: = points[5].direction_to(points[6])
		var tip: = points[6]
		var wing: = direction.orthogonal() * 8
		d.draw_polyline(PackedVector2Array([tip - direction * 12 + wing, tip, tip - direction * 12 - wing]), RED, 3)
	rope(g)

func foreground(g):
	var m: Dictionary = g.boss_counter_regions[0]
	var s = g.seal_pressure.sweeps
	var t: = maxf(0, s.age(m))
	var d = g.draw_target
	for lane in m.lanes:
		if lane.has("slot"):
			if m.has("returning"):
				var u: float = 1 - m.returning / g.reef_net.BACK
				var p: Vector2 = lane.launch.lerp(m.finish, u)
				p.y -= sin(u * PI) * (26 + lane.slot * 84)
				var dir: Vector2 = p.direction_to(m.finish)
				d.draw_line(p - dir * 48, p, MINT, 7)
				g.seal_art.glow(g, p, MINT, 65)
				fish(g, p, dir, 3.7, true)
			else:
				var p: Vector2 = lane.pos.lerp(perch(g, lane), smoothstep(0, 0.22, t - lane.done))
				fish(g, p, Vector2.RIGHT, 2.3, true)
		elif not lane.has("done") and not m.has("returning") and absf(lane.arrival - t) <= 1.32:
			var head: Vector2 = lane.pos
			var dir: Vector2 = head.direction_to(s.sample(lane, t + 0.08))
			if dir.length_squared() < 0.01: dir = s.sample(lane, t - 0.08).direction_to(head)
			if m.active:
				d.draw_line(head - dir * 39, head, Color(RED, 0.48), 10)
				var bubble: Vector2 = head - dir * 38 + dir.orthogonal() * sin(t * 14 + lane.arrival) * 7
				d.draw_rect(Rect2(bubble.round(), Vector2(5, 5)), GOLD)
				g.seal_art.glow(g, head, RED, 51)
			fish(g, head, dir, 3.1 if m.active else 2.6, false)
	if not g.options84.hints or g.swap_path.aiming or not g.reef_net.offer(g): return
	var p: Vector2 = m.buoy - Vector2(0, 5 + 3 * sin(g.anim_time * 6))
	g.seal_art.glow(g, p, MINT, 56)
	g.seal_art.tile(d, "reef_buoy", BUOY, p, 3)
	if not g.touch.enabled:
		g.seal_art.tile(d, "net_key", [".www.", "w...w", "w...w", "w...w", "w.w.w", "www..", "...ww"], p - Vector2(0, 35), 3.5)
