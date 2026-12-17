extends RefCounted



const Mage: = preload("res://mage_stride.gd")
const SCALE: = 384.0 / 2172.0
const PALETTE: = {
	2366005: Color("1a2049"), 3744835: Color("23366b"),
	4993119: Color("314e8e"), 6503558: Color("4179bb"),
	8935335: Color("5babe1"), 11370686: Color("9ceeff"),
	9783673: Color("29b9bd"), 13724822: Color("72f9da"),
	6635069: Color("3d4f79"), 10644307: Color("6996bb"),
	14526334: Color("bbdfe4"), 16767665: Color("ecfffe"),
	14857436: Color("beffff"), 7430779: Color("769ed7"),
}
var atlas: Texture2D

func _init():
	var source: = Mage.SHEET.get_image()
	if not source or (source.is_compressed() and source.decompress() != OK): return
	source.resize(384, 128, Image.INTERPOLATE_NEAREST)
	var image: = Image.create_empty(384, 128, false, Image.FORMAT_RGBA8)
	for y in range(1, 127):
		for x in range(1, 383):
			var px: = source.get_pixel(x, y)
			if px.a > 0.5:
				image.set_pixel(x, y, PALETTE.get(px.to_rgba32() >> 8, px))
			elif source.get_pixel(x, y - 1).a > 0.5 or source.get_pixel(x, y + 1).a > 0.5 or source.get_pixel(x - 1, y).a > 0.5 or source.get_pixel(x + 1, y).a > 0.5:
				image.set_pixel(x, y, Color("aefff7"))
	atlas = ImageTexture.create_from_image(image)

func draw(canvas: CanvasItem, rect: Rect2, pose: = 0, tint: = Color.WHITE, costume: Texture2D = null):
	var source: Rect2 = Mage.REGIONS[pose]
	if not atlas:
		canvas.draw_texture_rect_region(Mage.SHEET, rect, source, tint)
		return
	canvas.draw_texture_rect_region(costume if costume else atlas, rect, Rect2(source.position * SCALE, source.size * SCALE), tint)
