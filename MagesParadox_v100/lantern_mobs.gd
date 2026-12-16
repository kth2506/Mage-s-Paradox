extends RefCounted


const INK: = Color("201732")
const COLORS: = {
	"x": "211731", "d": "392950", "v": "634887", "p": "9567bc", "l": "cb99f0", "L": "ffdbff",
	"w": "fffae4", "c": "ffe5b4", "b": "e1b388", "a": "986478", "m": "704962",
	"h": "ffb0ad", "r": "f66583", "R": "ac365e", "g": "ffcb58", "G": "c4793f",
	"s": "514874", "u": "73669f", "i": "a59ada", "j": "dedbff", "k": "3c345d",
	"t": "226186", "o": "358bb1", "f": "52d4da", "y": "b0fff3", "n": "32616c", "e": "519792", "z": "8dcead"
}
const KINDS: = ["Rat", "Skeleton", "Knight", "Tome", "Scribe", "Cultist", "Hound", "Golem", "Drone", "Echo"]
const FLOATERS: = ["Tome", "Drone", "Echo"]
var cache: = {}

func layer(im: Image, x: int, y: int, rows: Array):
	for row in rows:
		for j in row.length():
			var key: String = row[j]
			if key != ".": im.set_pixel(x + j, y, Color(COLORS[key]))
		y += 1

func outlined(im: Image) -> ImageTexture:
	var art: = im.duplicate() as Image
	for y in range(1, im.get_height() - 1):
		for x in range(1, im.get_width() - 1):
			if im.get_pixel(x, y).a == 0: continue
			for offset in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n: Vector2i = Vector2i(x, y) + offset
				if im.get_pixelv(n).a == 0: art.set_pixelv(n, INK)
	return preload("res://region_art.gd").finish(art, 0)

const Artist: = preload("res://keep_sprites.gd")
const CROWN: = [".....w", "....gwg", "g...ggg...g", "gg.ggggg.gg", "gggggrggggg", ".gggrhrggg.", ".GGGGGGGGG."]
var diadem: ImageTexture

func build(kind: String, frame: int, keep: = false) -> ImageTexture:
	return outlined(Artist.new().paint(kind, frame, keep))

func pitch(scale_factor: float) -> float:
	return minf(2.65, 1.62 * scale_factor)


func pose_texture(kind: String, frame: int, keep: bool) -> ImageTexture:
	var key: = kind + ("_keep" if keep else "")
	if not cache.has(key):
		var cells: = []
		cells.resize(Artist.COUNT)
		cache[key] = cells
	if cache[key][frame] == null: cache[key][frame] = build(kind, frame, keep)
	return cache[key][frame]

func draw(d, kind: String, scale_factor: float, phase: float, pose: int, tint: Color, keep: = false):
	var frame: = posmod(floori(phase * 2.0), 4)
	if pose == 1: frame = Artist.WINDUP
	if pose == 2: frame = Artist.STRIKE
	var unit: = pitch(scale_factor)
	var lift: = 5 + sin(phase * 0.6) * 3 if kind in FLOATERS else 0.0
	var box: = Rect2(Vector2(-20 * unit, -32 * unit - lift).round(), Vector2(40, 35) * unit)
	d.draw_texture_rect(pose_texture(kind, frame, keep), box, false, tint)

func bar_height(kind: String, scale_factor: float, elite: = false) -> float:
	var height: = 28 if kind == "Rat" else (24 if kind == "Hound" else 31)
	return height * pitch(scale_factor) + 12 + (8 if kind in FLOATERS else 0) + (12 if elite else 0)


func badge(d, bar: Rect2):
	if diadem == null:
		var im: = Image.create(13, 9, false, Image.FORMAT_RGBA8)
		layer(im, 1, 1, CROWN)
		diadem = outlined(im)
	d.draw_texture_rect(diadem, Rect2(-12, bar.end.y + 1, 24, 16), false)
