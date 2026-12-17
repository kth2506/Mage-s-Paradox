extends RefCounted

const INK: = Color("1b162e")
const GOLD: = Color("ffdb88")
const MINT: = Color("8dffe1")
const SKY: = Color("92e8ff")
const PALETTE: = {
	"k": Color("271832"), "f": Color("ffffff"), "h": Color("ff91a0"),
	"d": Color("39294c"), "p": Color("6d5796"), "v": Color("ab92df"), "l": Color("d8c8fb"),
	"w": Color("fff9dd"), "o": Color("ad5539"), "a": Color("ef9755"), "g": GOLD,
	"t": Color("21929b"), "b": SKY, "m": MINT, "r": Color("e94b73"), "s": Color("884074")
}
const HAMMER: = [
	".......ogaao.......",
	".......oaaao.......",
	"........oaga.......",
	"........oaaa.......",
	"...gg.........gg...",
	"..awggggggggggggwa.",
	".gwgwwaaaaaaaaawgw.",
	".gggaoooooogoooggg.",
	".ggaoaooooowooaoagg",
	"ggaoggggwwwggggoagg",
	".ggaoaooooowooaoagg",
	".ggaoaaaooagoooagg.",
	".ooooaaaaaaaaaoooo.",
	"...oo.ooooooo.oo...",
	".....aaaaaaaaa....."]
const BOOK: = [
	"..gg...........gg..",
	".gwwww.......wwwwg.",
	"agwwwwwww.wwwwwwwga",
	"agwoooowwgwwwwoowga",
	"agwwwwwwwgwoowwwwga",
	"agwooowwwgwwwwwowga",
	"agwwwwwwwgwooowwwga",
	"aggggggwwgwwgggggga",
	"appppppggaggppppppa",
	".dddddprrarvdddddd.",
	"......drrrsd.......",
	".......rsr........."]
const SPARK: = [
	"......gw.",
	".....gwg.",
	"....gwg..",
	"...gwg...",
	"..gwwgggg",
	".gwwwwwg.",
	"ggggwwg..",
	"...gwg...",
	"..gwg....",
	".gwg.....",
	".gg......"]
const MIRROR: = [
	"......w......",
	".....wgg.....",
	"....wgllg....",
	"...wglwllg...",
	"...glwwvlg...",
	"..glwwvvlvg..",
	".glwwvvllvpg.",
	"gwvvvllvvvppg",
	"glvvllvvvpppg",
	".glvvvvlvppg.",
	"..glvvlvppg..",
	"...glvvppg...",
	"...agllpga...",
	"....agpga....",
	".....aga.....",
	"......a......"]
const CAUGHT: = [
	"......w......",
	".....wmm.....",
	"....wmbbm....",
	"...wmbwbbm...",
	"...mbwwtbm...",
	"..mbwwttbtm..",
	".mbwwttbbtdm.",
	"mwtttbbtttddm",
	"mbttbbtttdddm",
	".mbttttbtddm.",
	"..mbttbtddm..",
	"...mbttddm...",
	"...tmbbdmt...",
	"....tmdmt....",
	".....tmt.....",
	"......t......"]
const SUN: = [
	".......g.......",
	"......gwg......",
	"..g...aga...g..",
	"..wg.aaaaa.gw..",
	"...agwwggga....",
	"..agwwggggga...",
	".aagggdggdgaa..",
	"gwagggdggdgagwg",
	".aaggggggggaa..",
	"...aggggggaa...",
	"...gaaaaaag....",
	"..wg.aaaaa.gw..",
	"..g...aga...g..",
	"......gwg......",
	".......g......."]
var cache: Dictionary = {}

func tile(d, key: String, rows: Array, at: Vector2, scale: float, tint: = Color.WHITE):
	if not cache.has(key):
		var size: = Vector2i(rows[0].length() + 2, rows.size() + 2)
		var image: = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		for y in rows.size():
			var row: String = rows[y]
			assert (row.length() == size.x - 2)
			for x in row.length():
				if row[x] == ".": continue
				var px: = Vector2i(x + 1, y + 1)
				for dir in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					if image.get_pixelv(px + dir).a == 0: image.set_pixelv(px + dir, INK)
				image.set_pixelv(px, PALETTE[row[x]])
		image.resize(size.x * 4, size.y * 4, Image.INTERPOLATE_NEAREST)
		cache[key] = ImageTexture.create_from_image(image)
	var texture: Texture2D = cache[key]
	var span: Vector2 = (texture.get_size() * scale * 0.25).round()
	d.draw_texture_rect(texture, Rect2((at - span * 0.5).round(), span), false, tint)

func glow(g, p: Vector2, color: Color, size: float):
	if g.options84.glow:
		g.draw_target.draw_texture_rect(g.GLOW_ART, Rect2(p - Vector2.ONE * size, Vector2.ONE * size * 2), false, Color(color, 0.55))

func braced(g, mark: Dictionary) -> bool:
	return g.double_active and g.mirror.bait > mark.warning and g.mirror.inside(mark, g.double_position) and not g.mirror.inside(mark, g.player)



func anvil(g, mark: Dictionary):
	var d = g.draw_target
	var p: Vector2 = mark.pos
	var r: float = mark.radius
	var caught: = braced(g, mark)
	var hue: = MINT if caught else SKY
	var t: = clampf(1.0 - mark.warning / g.HAMMER_WINDUP, 0, 1)
	var base: = PackedVector2Array()
	for i in 8: base.append(p + Vector2.from_angle(i * TAU / 8) * r)
	d.draw_colored_polygon(base, Color(hue, 0.14 if caught else 0.08))
	for i in 4:
		var axis: = Vector2.from_angle(i * PI / 2)
		var side: = axis.orthogonal()
		var tip: = p + axis * r
		var corner: = PackedVector2Array([tip - axis * 9 + side * 21, tip, tip - axis * 9 - side * 21])
		d.draw_polyline(corner, INK, 8)
		d.draw_polyline(corner, hue, 4)
		var from: = p + axis * r * 0.707 + side * r * 0.707
		var to: = p + axis * r * 0.707 - side * r * 0.707
		var stop: = tip.lerp(from, t)
		var start: = tip.lerp(to, t)
		if t > 0:
			d.draw_polyline(PackedVector2Array([start, tip, stop]), Color(hue, 0.92), 3)
		if caught or g.options84.particles > 0:
			g.twin.star(d, stop, 6, hue)
			g.twin.star(d, start, 6, hue)
	if caught:
		glow(g, p, MINT, 88)
		for i in [-1, 1]:
			var pos: = p + Vector2(i * 44, -21)
			g.twin.star(d, pos, 7, MINT)

func hammer(g, mark: Dictionary):
	var d = g.draw_target
	var p: Vector2 = mark.pos
	var progress: = smoothstep(0.0, 0.34, mark.warning)
	var live: bool = mark.warning <= g.seal_prompt.SWAP_WINDOW
	var caught: bool = not mark.active and braced(g, mark)
	var tint: = MINT if caught else GOLD if live else Color("b496df")
	var lift: = 3.0 * sin(g.anim_time * 5.0) if g.options84.skill_fx else 0.0
	var head: = p + Vector2(0, -14 - (82 + lift) * progress)
	var lesson: bool = mark.get("lesson", false)
	if lesson and caught:
		var shield: Vector2 = g.double_position - Vector2(0, 52)
		var rim: = PackedVector2Array([shield + Vector2(-34, 11), shield + Vector2(-22, 0), shield + Vector2(0, -4), shield + Vector2(22, 0), shield + Vector2(34, 11)])
		d.draw_polyline(rim, INK, 9)
		d.draw_polyline(rim, MINT, 5)
		g.twin.star(d, shield - Vector2(0, 4), 9, Color.WHITE)
	for side in [-1, 1]:
		if not lesson:
			var tip: = p + Vector2(side * (22 + progress * 13), 0)
			var wing: = PackedVector2Array([tip + Vector2(side * 10, -8), tip, tip + Vector2(side * 10, 8)])
			d.draw_polyline(wing, INK, 8)
			d.draw_polyline(wing, tint, 4)
		if live and g.options84.skill_fx:
			var streak: = head + Vector2(side * 19, -16)
			d.draw_line(streak, streak + Vector2.UP * (10 + 22 * (1 - progress)), Color(tint, 0.75), 3)
	glow(g, head, tint, 65 if lesson else 48)
	tile(d, "hammer", HAMMER, head, 3.8 if lesson else 3.0, Color.WHITE if live or caught else Color("c1b1df"))
	if live: g.MoonUI.glint(g, head + Vector2(-19, -4), 6, Color.WHITE)

func return_hammer(g, origin: Vector2, lock: Vector2, t: float):
	var d = g.draw_target
	var a: = origin - Vector2(0, 20)
	var sign_x: = 1.0 if a.x < lock.x else -1.0

	var bend: = Vector2( - sign_x * maxf(0, 84 - absf(a.x - lock.x)), - minf(72, absf(a.x - lock.x) * 0.35))
	var arc: = PackedVector2Array()
	for i in range(8, -1, -1):
		var u: = maxf(0, t - i * 0.043)
		arc.append(a.lerp(lock, u) + bend * (4 * u * (1 - u)))
	if t > 0:
		d.draw_polyline(arc, Color(SKY, 0.28), 24)
		d.draw_polyline(arc, MINT, 7)
		d.draw_polyline(arc, Color.WHITE, 3)
		if g.options84.particles > 0:
			for i in [1, 3, 5]:
				g.twin.star(d, arc[i] + Vector2(0, 12 if i == 3 else -12), 4 + i, GOLD)
	var hit: = arc[8]
	glow(g, hit, GOLD, 63)
	g.transform83(hit, sign_x * TAU * t)
	tile(d, "hammer", HAMMER, Vector2.ZERO, 3.8)
	g.transform83(Vector2.ZERO)

const PAGE: = [
	".wwwwwgg.",
	"wwwwwwggg",
	"wwbbbtwww",
	"wwwwwwwww",
	"wwbbbbtww",
	"wwwwwwwwg",
	"gwwbbtwwg",
	"gwwwwwwgg",
	".ggggggg."]
const FLAME: = [
	".........s.....",
	"........sr.....",
	".......srr.....",
	"......srar...s.",
	"..s..sraars.sr.",
	".sr.sraaaarsrr.",
	".srraaggaaarrs.",
	"srraaggwggaarrs",
	"sraaggwwwggaars",
	"srawwwwwwwwwars",
	"sagwwdwwwdwwgas",
	".agwwdwwwdwwga.",
	".aagwwwwwwwgaa.",
	"..aagggggggaa..",
	"....aaaaaaa...."]
const CAPTURED: = [
	".........p.....",
	"........pb.....",
	".......pbb.....",
	"......pbmb...p.",
	"..p..pbmmbp.pb.",
	".pb.pbmmmmbpbb.",
	".pbbmmwwmmmbbp.",
	"pbbmmwwwwwmmmbp",
	"pbmmwwgggwwmmbp",
	"pbmwwgggggwwmbp",
	"pmwwwdwwwdwwwmp",
	".mwwwdwwwdwwwm.",
	".mmwggwwwggwmm.",
	"..mmwwwwwwwmm..",
	"....mmmmmmm...."]


func arrows(d, a: Vector2, b: Vector2, tint: Color, phase: float):
	var axis: = a.direction_to(b)
	var wing: = axis.orthogonal() * 6
	var n: = clampi(floori(a.distance_to(b) / 30), 1, 6)
	for i in n:
		var u: = (i + phase) / n
		var tip: = a.lerp(b, u)
		var base: = tip - axis * 7
		var points: = PackedVector2Array([base + wing, tip, base - wing])
		d.draw_polyline(points, INK, 6)
		d.draw_polyline(points, tint, 3)

func book(g, blocked: bool, guard_pos: Vector2):
	var d = g.draw_target
	var p: Vector2 = g.seal_spirit
	var axis: Vector2 = g.paper_direction
	var tint: = MINT if blocked else GOLD
	var flutter: = sin(g.anim_time * 14) if g.options84.skill_fx else 0.0
	var q: = p + Vector2.UP * (6 + roundf(flutter * 3))
	if blocked:
		var shield: = guard_pos - Vector2(0, 83)
		var pulse: float = 1.0 - g.seal_charge / g.book_windup()
		d.draw_circle(shield, 20, INK)
		if pulse > 0: d.draw_arc(shield, 20, - PI * 0.5, TAU * pulse - PI * 0.5, 24, MINT, 3)
		d.draw_texture_rect_region(g.UPGRADE_PIXEL_ICONS, Rect2(shield - Vector2(15, 15), Vector2(30, 30)), g.icon_cell(g.UPGRADE_ICON_KEYS.find("guard")))
		var tip: = guard_pos - axis * 28
		var wing: = axis.orthogonal() * 26
		var guard: = PackedVector2Array([tip + wing, tip - axis * 10, tip - wing])
		d.draw_polyline(guard, INK, 10)
		d.draw_polyline(guard, MINT, 6)
		d.draw_polyline(guard, Color.WHITE, 2)
	elif g.seal_charge > 0:
		arrows(d, p + axis * 35, p + axis * 131, GOLD, fposmod(g.anim_time * 2, 1) if g.options84.skill_fx else 0.5)
	if g.seal_charge <= 0 and g.options84.skill_fx:
		var ribbon: = MINT if not g.paper_hit and g.boss_link.can_cut_book(g) else Color("d89ee5")
		d.draw_line(p - axis * 46, p, ribbon, 5)
		for i in 3:
			var page: = q - axis * (26 + i * 13) + axis.orthogonal() * (11 * sin(i * 4 + g.anim_time * 18))
			tile(d, "torn_page", PAGE, page, 1.4 - 0.28 * i)
	glow(g, q, tint, 57)
	tile(d, "book", BOOK, q, 2.9, Color("ff929a") if g.paper_hit else Color.WHITE)


func return_pages(g, from: Vector2, lock: Vector2, t: float):
	var d = g.draw_target
	var normal: = from.direction_to(lock).orthogonal()
	for i in [-1, 1, 0]:
		var arc: Vector2 = normal * i * 60 + Vector2.UP * 25
		var strip: = PackedVector2Array()
		for k in range(5, -1, -1):
			var u: = maxf(0, t - k * 0.045)
			strip.append(from.lerp(lock, u) + arc * sin(PI * u))
		if t > 0:
			d.draw_polyline(strip, Color(MINT, 0.35), 9)
			d.draw_polyline(strip, MINT if i else GOLD, 3)
		var point: = strip[-1]
		g.transform83(point, i * (0.4 + PI * t))
		tile(d, "torn_page", PAGE, Vector2.ZERO, 2.4 if i == 0 else 1.9)
		g.transform83(Vector2.ZERO)
		if i == 0: glow(g, point, MINT, 48)
	if t < 0.36:
		tile(d, "book", BOOK, from, 2.9 * (1 - t / 0.36))

func wisp(g, pos: Vector2, caught: bool, scale: float):
	var tint: = MINT if caught else Color("ff9457")
	glow(g, pos, tint, 68)
	tile(g.draw_target, "captured" if caught else "flame", CAPTURED if caught else FLAME, pos, scale)
	if g.options84.particles <= 0 or not g.options84.skill_fx: return
	for i in 3:
		var u: = fposmod(g.anim_time * 1.9 + i / 3.0, 1)
		var p: = pos + Vector2(sin(g.anim_time * 5 + i * 2) * 14, -12 - u * 23)
		g.twin.star(g.draw_target, p, 4 - u * 2, Color(tint, 1 - u))

func ember(g, pos: Vector2):
	var d = g.draw_target
	var link = g.boss_link
	var motion: bool = g.options84.skill_fx
	var phase: = fposmod(g.anim_time * 2, 1) if motion else 0.5
	var bob: = roundf(sin(g.anim_time * 8) * 3) if motion else 0.0
	var center: Vector2 = g.seal_right
	if link.ember <= 0:
		var p: Vector2 = g.seal_spirit
		if link.lure > 0 and p.distance_to(g.double_position) > 65:
			var axis: = p.direction_to(g.double_position)
			arrows(d, p + axis * 30, g.double_position - axis * 26, MINT, phase)
		wisp(g, p + Vector2.UP * (5 + bob), false, 2.8)
		return
	var linked: bool = link.crosses(g.player, pos, center)
	var tint: Color = g.swap_path.seal_color(linked, GOLD)
	if not g.swap_path.aiming and g.swap_path.danger: tint = g.swap_path.DANGER
	thread(g, pos, g.player, tint)
	var pinned: Vector2 = pos + Vector2.UP * link.EMBER_HEIGHT
	var fraction: float = link.ember / link.ember_span
	progress(d, pinned + Vector2.UP * 31, fraction, Color("ff956e") if fraction < 0.25 else tint)
	wisp(g, pinned + Vector2.UP * bob, true, 2.6)
	if linked:
		if not g.swap_path.danger: check(d, center + Vector2.DOWN * 29, tint)
		return


	var exit: Vector2 = link.ember_exit(g, pos) if g.cues.teaching(g) else Vector2.INF
	if exit.is_finite() and not g.swap_path.aiming:
		var axis: = center.direction_to(exit)
		arrows(d, center + axis * minf(60, center.distance_to(exit) * 0.5), exit, GOLD, phase)
		link.draw_boot(g, exit + axis * 10 + Vector2.UP * bob, axis.x < 0)
	else:
		var axis: = pos.direction_to(center)
		for side in [-1, 1]:
			var point: Vector2 = center + axis * 110 * side
			if g.on_floor(point, 10): arrows(d, point + axis * side * 15, point, tint, phase)

func return_ember(g, from: Vector2, lock: Vector2, t: float):
	var d = g.draw_target
	var axis: = from.direction_to(lock)
	var bend: = axis.orthogonal() * minf(48, from.distance_to(lock) * 0.32)
	var trail: = PackedVector2Array()
	for i in range(9, -1, -1):
		var u: = maxf(0, t - i * 0.052)
		trail.append(from.lerp(lock, u) + bend * sin(PI * u))
	if t > 0:
		d.draw_polyline(trail, Color(MINT, 0.25), 24)
		d.draw_polyline(trail, SKY, 10)
		d.draw_polyline(trail, Color.WHITE, 4)
		for i in [2, 5, 7]:
			g.twin.star(d, trail[i] + axis.orthogonal() * (12 if i == 5 else -12), i, GOLD)
	wisp(g, trail[-1], true, 2.7)

func progress(d, p: Vector2, ratio: float, tint: Color):
	var fill: = roundf(64 * clampf(ratio, 0, 1))
	d.draw_rect(Rect2(p - Vector2(35, 6), Vector2(70, 12)), INK)
	d.draw_rect(Rect2(p - Vector2(32, 3), Vector2(64, 6)), Color("54435d"))
	d.draw_rect(Rect2(p - Vector2(32, 3), Vector2(fill, 6)), tint)
	if fill > 4: d.draw_rect(Rect2(p + Vector2(fill - 35, -3), Vector2(3, 6)), Color.WHITE)

func check(d, p: Vector2, tint: Color):
	var points: = PackedVector2Array([p + Vector2(-10, 0), p + Vector2(-3, 7), p + Vector2(10, -7)])
	d.draw_polyline(points, INK, 10)
	d.draw_polyline(points, tint, 5)

func shard(g, p: Vector2, index: int, caught: bool, cuttable: = false):
	var motion: bool = g.options84.skill_fx
	var center: = p + Vector2(0, roundf(3 * sin(g.anim_time * 3 + index))) if motion else p
	var color: Color = g.swap_path.seal_color(caught, GOLD)
	glow(g, center, color, 46 if caught else 32)
	tile(g.draw_target, "mirror_lit" if caught else "mirror", CAUGHT if caught else MIRROR, center, 3.4)
	if caught:
		if cuttable:
			g.draw_target.draw_circle(center, 15, INK)
			exchange(g.draw_target, center, color)
		else: check(g.draw_target, center, color)
		for side in [-1, 1]:
			var angle: float = g.anim_time * 4 + index if motion else 0.5
			g.MoonUI.glint(g, center + Vector2(side * (23 + 3 * sin(angle)), side * 14), 6, color)




func inset(g, p: Vector2, radius: float, lit: bool):
	var d = g.draw_target
	var color: Color = g.pads.tint(lit)
	if lit:
		glow(g, p, color, radius * 2.2)
		var rise: = 0.0
		if g.options84.skill_fx: rise = 3 * sin(g.anim_time * 5)
		for side in [-1, 1]:
			g.twin.star(d, p + Vector2(side * radius * 0.59, - radius * 0.29 + rise * side), 5, color)
		return
	var step: = clampf(roundf(radius / 20), 2, 3)
	for outline in [true, false]:
		for i in range(-4, 5):
			var w: float = step * [4.5, 2.5, 1.5, 0.5, 0.5][absi(i)]
			var mid: Vector2 = p.round() + Vector2(0, i * step)
			var row: = Rect2(mid - Vector2(w, step * 0.5), Vector2(w * 2, step))
			d.draw_rect(row.grow(2) if outline else row, INK if outline else color)
	d.draw_rect(Rect2(p.round() - Vector2.ONE * step, Vector2.ONE * 2 * step), Color.WHITE)

func socket(g, p: Vector2, lit: bool):
	var d = g.draw_target
	var color: Color = g.pads.tint(lit)
	d.draw_circle(p, 18, INK)
	d.draw_arc(p, 17, 0, TAU, 24, color, 2)
	g.twin.star(d, p, 11 if lit else 8, color)
	if lit: d.draw_circle(p, 3, Color.WHITE)

func exchange(d, p: Vector2, color: Color):
	for side in [-1, 1]:
		var tip: Vector2 = p + Vector2(11, -5) * side
		d.draw_line(tip, tip - Vector2(22 * side, 0), color, 3)
		d.draw_polyline(PackedVector2Array([tip - Vector2(5, 5) * side, tip, tip - Vector2(5, -5) * side]), color, 3)



func swap_signal(g, p: Vector2):
	if g.phase_guard > 0 or g.double_recharge > 0 or g.swap_path.aiming or g.swap_path.danger: return
	if g.seal_pressure.sweeps.risky_swap(g): return
	var d = g.draw_target
	d.draw_circle(p, 20, INK)
	d.draw_arc(p, 17, 0, TAU, 24, MINT, 2)
	exchange(d, p, MINT)

func electrodes(g, foreground: bool):
	var d = g.draw_target
	var linked: bool = g.relay_at(g.swap_path.seal_target(g))
	if not foreground and g.seal_relay == 1:
		var t: = clampf((g.anim_time - g.duels.energized_at) / 0.36, 0, 1) if g.options84.skill_fx else 1.0
		if t < 1: return_arc(g, g.seal_left, g.seal_right, t)
		elif not linked: d.draw_dashed_line(g.seal_left, g.seal_right, Color(GOLD, 0.72), 3, 9)
	for i in 2:
		var p: Vector2 = g.seal_left if i == 0 else g.seal_right
		var lit: bool = i <= g.seal_relay
		var done: bool = i < g.seal_relay
		var color: = Color("9887b7")
		if done: color = MINT
		elif lit: color = g.swap_path.seal_color(linked, GOLD)
		var rim: = PackedVector2Array([p + Vector2(-49, 0), p + Vector2(-26, -25), p + Vector2(26, -25),
			p + Vector2(49, 0), p + Vector2(26, 25), p + Vector2(-26, 25), p + Vector2(-49, 0)])
		if not foreground:
			if lit: glow(g, p, color, 78)
			d.draw_colored_polygon(rim.slice(0, 6), Color("332546").lerp(color, 0.18 if lit else 0.04))
			d.draw_polyline(rim, INK, 12)
			d.draw_polyline(rim, color, 4)
			tile(d, "bolt", SPARK, p, 3, Color.WHITE if lit else Color("9485be"))
			continue
		var lip: = rim.slice(3)
		d.draw_polyline(lip, INK, 9)
		d.draw_polyline(lip, color, 4)
		for sign_x in [-1, 1]:
			var jewel: = p + Vector2(sign_x * 46, 4)
			d.draw_rect(Rect2(jewel - Vector2(6, 6), Vector2(12, 12)), INK)
			d.draw_rect(Rect2(jewel - Vector2(4, 4), Vector2(8, 8)), color)
			if lit: g.MoonUI.glint(g, jewel, 6, Color.WHITE)
		if i == g.seal_relay and g.seal_charge > 0: progress(d, p + Vector2(0, 38), g.seal_charge / g.RELAY_HOLD, MINT)
		elif done: check(d, p + Vector2(0, 27), color)


func current(g, a: Vector2, b: Vector2, c: Color, t: float):
	var d = g.draw_target
	var axis: = a.direction_to(b).orthogonal()
	var points: = PackedVector2Array([a])
	for i in range(1, 7):
		var offset: = sin(i * 1.7 + floorf(t * 14)) * 10 + 5 * (1 if i % 2 else -1)
		points.append((a.lerp(b, i / 7.0) + axis * offset).round())
	points.append(b)
	d.draw_polyline(points, INK, 9)
	d.draw_polyline(points, c, 6)
	d.draw_polyline(points, Color.WHITE, 2)

func return_arc(g, a: Vector2, b: Vector2, t: float):
	var tip: = a.lerp(b, t) + Vector2.UP * 32 * sin(t * PI)
	current(g, a.lerp(b, t * t * 0.59), tip, MINT, t)
	glow(g, tip, GOLD, 60)
	tile(g.draw_target, "bolt", SPARK, tip, 3.4)

func fracture(g, p: Vector2, t: float, color: Color):
	var d = g.draw_target
	var spread: = 1 - pow(1 - t, 3)
	for i in 6:
		var v: = Vector2.from_angle(i * TAU / 6 + 0.2)
		var tip: = p + v * Vector2(94, 52) * spread
		var pivot: = p.lerp(tip, 0.56) + v.orthogonal() * 9
		var line: = PackedVector2Array([p.lerp(pivot, t), pivot, tip])
		d.draw_polyline(line, INK, 8)
		d.draw_polyline(line, Color(color, 1 - t * t), 4)
		if g.options84.particles:
			var chip: = tip + Vector2.UP * 32 * sin(t * PI)
			d.draw_rect(Rect2(chip - Vector2(5, 5), Vector2(10, 10)), INK)
			d.draw_rect(Rect2(chip - Vector2(4, 4), Vector2(7, 6)), color)


func mirror_axis(g, center: Vector2, point: Vector2, empty: bool):
	var d = g.draw_target
	var axis: = center.direction_to(point)
	var span: = maxf(0, center.distance_to(point) - 31)
	var c: = GOLD if empty else SKY
	var end: = center + axis * span
	if span > 25:
		d.draw_dashed_line(center, end, Color(c, 0.8), 3, 9)
		var beat: = fposmod(g.anim_time * 0.88, 1) if g.options84.skill_fx else 0.6
		g.MoonUI.glint(g, center.lerp(end, beat), 7, c)
	for side in [-1, 1]:
		var p: = point + Vector2(side * 42, 0)
		var bracket: = PackedVector2Array([p + Vector2( - side * 10, -11), p, p + Vector2( - side * 10, 11)])
		d.draw_polyline(bracket, INK, 9)
		d.draw_polyline(bracket, c, 4)
	if not empty or point.distance_to(g.player) < 34: return
	var socket: = PackedVector2Array([point + Vector2(0, -17), point + Vector2(30, 0), point + Vector2(0, 17), point + Vector2(-30, 0), point + Vector2(0, -17)])
	d.draw_colored_polygon(socket, Color("352752cc"))
	d.draw_polyline(socket, INK, 8)
	d.draw_polyline(socket, c, 3)
	glow(g, point, c, 47)
	g.twin.star(d, point, 10, c)

func splinters(g, p: Vector2, t: float):
	var d = g.draw_target
	for i in 4:
		var dir: = Vector2.from_angle(i * PI / 2 - 0.53)
		var cross: = dir.orthogonal() * 6 * (1 - t)
		var tip: = p + dir * (20 + 58 * t)
		var base: = tip - dir * (27 - 18 * t)
		var shard_color: = Color(SKY if i % 2 else MINT, 1 - t * t)
		d.draw_colored_polygon(PackedVector2Array([base - cross, tip, base + cross]), shard_color)
		d.draw_line(base, tip, Color(Color.WHITE, 1 - t), 2)

func return_glass(g, origin: Vector2, lock: Vector2, t: float):
	splinters(g, origin, t)
	var d = g.draw_target
	var arc: = Vector2(47 if origin.x >= lock.x else -47, -42)
	var path: = PackedVector2Array()
	for i in 7:
		var u: = maxf(0, t - 0.065 * (6 - i))
		path.append(origin.lerp(lock, u) + arc * sin(PI * u))
	d.draw_polyline(path, Color("654397b0"), 12)
	d.draw_polyline(path, SKY, 5)
	d.draw_polyline(path, Color.WHITE, 2)
	glow(g, path[-1], SKY, 44)
	tile(d, "mirror_lit", CAUGHT, path[-1], 2.3)


func thread(g, a: Vector2, b: Vector2, tint: Color):
	var dir: = a.direction_to(b)
	var start: Vector2 = a + dir * g.boss_link.thread_inset(dir)
	var end: Vector2 = b - dir * g.boss_link.thread_inset( - dir)
	if (end - start).dot(dir) < 8: return
	var d = g.draw_target
	d.draw_line(start, end, INK, 7)
	d.draw_line(start, end, tint, 3)
	if not g.options84.skill_fx: return
	for i in 3:
		var p: = start.lerp(end, fposmod(g.anim_time * 0.7 + i / 3.0, 1))
		g.MoonUI.glint(g, p, 4, Color.WHITE)

func sun(g, c):
	var p: Vector2 = c.moving()
	var dest: Vector2 = c.catch_point()
	var caught: bool = g.pads.occupied(g, p, c.SUN_RADIUS)
	var color: Color = g.pads.tint(caught)
	var d = g.draw_target
	for i in range(1, 6):
		var q: Vector2 = c.moving( - i * 0.078)
		d.draw_rect(Rect2(q - Vector2.ONE * (6 - i), Vector2.ONE * 2 * (6 - i)), Color(GOLD, 0.96 - i * 0.14))
	if not caught and g.options84.hints:
		d.draw_dashed_line(p, dest, SKY, 2, 5)
		g.MoonUI.glint(g, dest, 7, SKY)
	glow(g, p, color, 55)
	tile(d, "sun", SUN, p, 2.5)
	if c.charge > 0: progress(d, p + Vector2(0, 33), c.charge / c.hold_time(), MINT)
