extends RefCounted

const FACE: = [
	"......k......",
	".....kwk.....",
	".....kwk.....",
	"....kwhhk....",
	".kkkwhhaaakk.",
	"kwwhhaaaaaabk",
	".khakaaakabk.",
	"..kakaaakbk..",
	"..kpaahaapk..",
	"..khaabbbbk..",
	".khabk.kabbk.",
	".kbkk...kkbk.",
	".kk.......kk."
]
const WING: = ["kkkk...", "kwwwkk.", ".khwwwk", ".kwhhhk", "..kwhhk", "...kbkk"]
const CROWN: = ["....k....", "k..kyk..k", "kykywykyk", "kgyyyyygk", ".kgggggk.", ".kkkkkkk."]
const PALETTES: = [
	["baffed", "60edca", "2aaca6"],
	["f7d5ff", "dba2ff", "9660e6"],
	["dafaff", "81dfff", "5284eb"]
]
var sprites: Array[Texture2D] = []


const PULSE_TIME: = 0.33
var pulse_left: = 0.0
var start_xp := 0.0

func collect(previous: float):
	if pulse_left > PULSE_TIME - 0.095: return
	start_xp = previous
	pulse_left = PULSE_TIME

func amount(value: float) -> String:
	# Never round 2.999 into 3 while the player still needs another pickup.
	var hundredths := floori(value * 100.0 + 0.000001)
	if hundredths == 0 and value > 0: return "<0.01"
	return str(hundredths / 100.0).trim_suffix(".0")

func progress(g) -> String:
	var need: int = g.needed()
	var total: float = g.xp_progress()
	var label := "%s/%d" % [amount(minf(total, need)), need]
	if total > need: label += " +" + amount(total - need)
	return label

func waiting(g) -> String:
	var en: bool = g.options84.english
	if g.state != "play": return "Next level" if en else "다음 강화"
	if g.first_climb.holding_for_seal(g): return "After seal" if en else "봉인 후 강화"
	if g.first_climb.holding_for_cast(g):
		return "After cast" if en else "궁극기 후 강화"
	var left: float = g.next_card_at - g.elapsed
	if left > 0: return ("Level in %ds" if en else "%d초 후 강화") % ceili(left)
	return "Level ready" if en else "레벨업 대기"

func paint(img: Image, rows: Array, origin: Vector2i, colors: Dictionary, flip: = false):
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] != ".":
				img.set_pixelv(origin + Vector2i(row.length() - 1 - x if flip else x, y), colors[row[x]])

func _init():
	for i in PALETTES.size():
		var palette: Array = PALETTES[i]
		var colors: = {"k": Color("201937"), "w": Color("fffef5"), "p": Color("ffa8b3"),
			"h": Color(palette[0]), "a": Color(palette[1]), "b": Color(palette[2]),
			"y": Color("ffeb85"), "g": Color("ef983e")}
		for lifted in [false, true]:
			var img: = Image.create_empty(23, 19, false, Image.FORMAT_RGBA8)
			if i > 0:
				var y: = 8 if lifted else 10
				paint(img, WING, Vector2i(0, y), colors)
				paint(img, WING, Vector2i(16, y), colors, true)
			paint(img, FACE, Vector2i(5, 6), colors)
			if i == 2: paint(img, CROWN, Vector2i(7, 1), colors)
			sprites.append(ImageTexture.create_from_image(img))

func draw(g, drop: Dictionary):
	var d = g.draw_target
	var p: Vector2 = drop.p
	var rank: = 2 if drop.tier >= 3 else (1 if drop.tier >= 2 else 0)
	var moving: bool = drop.speed > 0
	var phase: float = g.anim_time * 3.6 + p.x * 0.047 + p.y * 0.031
	var lift: = 0.0 if moving else sin(phase) * (1.5 + rank)
	var scale: float = [1.45, 1.85, 2.2][rank]
	var center: = p + Vector2(0, lift - 3 - rank * 2)
	var tint: = Color(PALETTES[rank][1])
	if moving and g.options84.particles > 0 and not g.seal_locked:
		var tail: = p.direction_to(g.player) * minf(44, drop.speed * 0.032)
		for j in range(1, 4):
			var size: = 6 - j
			d.draw_rect(Rect2((center - tail * (j / 3.0)).round(), Vector2(size, size)), Color(tint, 0.82 - 0.16 * j))
	if rank > 0 and g.options84.glow and not g.seal_locked:
		var spread: = Vector2.ONE * (30 + rank * 10)
		d.draw_texture_rect(g.GLOW_ART, Rect2(center - spread, spread * 2), false, Color(tint, 0.53))
	var frame: = int(rank > 0 and (moving or sin(phase * 2) > 0))
	var rect: = Rect2((center - Vector2(11.5, 12.5) * scale).round(), (Vector2(23, 19) * scale).round())
	d.draw_texture_rect(sprites[rank * 2 + frame], rect, false, Color(1, 1, 1, 0.5 if g.seal_locked else 1.0))
