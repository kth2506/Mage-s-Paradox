extends RefCounted



const SIZE: = Vector2(36, 32)
const PIVOT: = Vector2(18.5, 29.7)
const PALETTE: = {
	"#": "241a35", "1": "392443", "2": "4c305f", "3": "633c86", "4": "8857a7",
	"r": "954979", "p": "d16c96", "w": "653e3d", "s": "a26b53", "t": "dda77e",
	"f": "ffdab1", "a": "ad80be", "b": "e2b4dc", "l": "fff1d0"
}
const BODY: = [
	".........234444442...........",
	".......2333333333442.........",
	"......1333333333333442.......",
	"......33333333333333442......",
	".....2332233333333333341.....",
	"....1321#22333rpppppprr2.....",
	"...131...#23rpprr33334442....",
	"....#.....1rp33444444444432..",
	"..........334444322111122331.",
	".........3444321##11#1###211#",
	"........24431#1121st1stt#11#.",
	".......133211#1sttffftft11#..",
	".......###11#12tf#fff#ff21#..",
	"...........#112tp#fff#pf1#...",
	"............12rppfffftpr2....",
	"............1rppppprrrrp1....",
	"............1rrrpppppppr1....",
	"...........12r112rrpr21131...",
	"..........12333213b31233421..",
	"..........13443213341234431..",
	"..........1r342213341123r1...",
	"..........#st1231334212st#...",
	"...........##2341334412##....",
	"...........1234r344443r31....",
	"...........##12233333321#....",
	".............##########......"
]
const STAFF: = ["..2rr..", ".3aa2p.", "2alba3r", "w4bb4wr", "w3443s1", ".1wsr1.", "..ww1#.", ".ww#...", "..ww...", "..ww...", ".ww....", ".w1....", ".ww....", "11.....", "1......", "1......", "1......", "1......", "1......", "1......", "1......", "1......", "1......", "1......"]
const SCARF: = [".rpppppr......", "rrppppprr213r1", ".rrr.22rrrpr2#", ".r..rpppprr...", "...rpppw......", "..2rrr........", "....r........."]
static var atlas: CanvasTexture

static func stamp(img: Image, rows: Array, x: int, y: int):
	for j in rows.size():
		for i in rows[j].length():
			var key: String = rows[j][i]
			if key != ".": img.set_pixel(x + i, y + j, Color(PALETTE[key]))

static func sheet() -> CanvasTexture:
	if atlas: return atlas
	var img: = Image.create(int(SIZE.x) * 9, int(SIZE.y), false, Image.FORMAT_RGBA8)
	for step in 9:
		var x: = step * int(SIZE.x)
		var beat: = step % 4
		var lift: int = [0, 1, 2, 1][beat]
		var y: = 2 - (1 if beat == 2 else 0)
		stamp(img, ["#1#.", "#12#", "####"], x + 14, 27 - (lift if step < 4 else 0))
		stamp(img, [".#1#", "#21#", "####"], x + 19, 27 - (lift if step >= 4 else 0))
		stamp(img, SCARF, x + 1, y + 16 + (1 if step in [1, 2, 3] else 0))
		stamp(img, STAFF, x + 26, y + 4 + (1 if step in [5, 6, 7] else 0))
		stamp(img, BODY, x, y)
		stamp(img, ["23r1", "1wtw", ".##."], x + 23, y + 19)
	atlas = CanvasTexture.new()
	atlas.diffuse_texture = ImageTexture.create_from_image(img)
	atlas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return atlas

static func draw(canvas: CanvasItem, feet: Vector2, scale: float, tint: Color, step: int, costume: Texture2D = null):
	var unit: = scale * 12.0
	canvas.draw_texture_rect_region(costume if costume else sheet(), Rect2(feet - PIVOT * unit, SIZE * unit), Rect2(Vector2(step * SIZE.x, 0), SIZE), tint)
