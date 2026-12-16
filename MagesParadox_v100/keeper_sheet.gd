extends "res://lantern_mobs.gd"



enum {IDLE, INHALE, WINDUP, STRIKE, STUN}
func texture(id: int, frame: int) -> ImageTexture:
	var key: = id * 5 + frame
	if not cache.has(key):
		var im: = Image.create_empty(50, 44, false, Image.FORMAT_RGBA8)
		paint(im, id, frame)
		for y in 43:
			for x in 24: im.set_pixel(48 - x, y, im.get_pixel(x, y))
		cache[key] = outlined(preload("res://keeper_details.gd").new().decorate(im, detail_kind(id), frame))
	return cache[key]


func half(im: Image, y: int, rows: Array):
	for row: String in rows:
		layer(im, 25 - row.length(), y, [row])
		y += 1

func eyes(im: Image, x: int, y: int, frame: int):
	if frame == STUN:
		layer(im, x, y + 1, ["x...x", ".x.x.", "..x..", ".x.x.", "x...x"])
	elif frame == WINDUP:
		layer(im, x, y + 1, ["xx...", "xxxx.", ".xxxx", ".xkxx", "..xx."])
	else:
		layer(im, x, y, [".xxx.", "xwwxx", "xwwxx", "xxxxx", "xkkkx", ".xxx."])

func paint(_image: Image, _id: int, _frame: int):
	pass

func detail_kind(id: int) -> int:
	return 5 + id if id < 10 else 9 + id
