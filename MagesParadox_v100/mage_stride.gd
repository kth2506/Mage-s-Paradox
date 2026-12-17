extends RefCounted

const Front: = preload("res://moon_front.gd")
const SHEET: = preload("res://art/reboot100/moon-mage-pixel.png")
const REGIONS: = [Rect2(32, 184, 440, 369), Rect2(552, 184, 440, 369), Rect2(1060, 157, 405, 396), Rect2(1578, 184, 572, 369)]
const FEET: = [Vector2(277, 539), Vector2(800, 539), Vector2(1305, 539), Vector2(1827, 539)]
const IDLE: = 8
enum {SIDE, FRONT, BACK}
var row: = SIDE
var left: = false
var distance: = 0.0
var frame: = IDLE

func reset():
	row = SIDE
	left = false
	stop()

func stop():
	frame = IDLE
	distance = 0.0

func flipped() -> bool:
	return left and row != FRONT

func advance(delta: Vector2):
	if delta.length_squared() < 0.0001:
		stop()
		return
	if absf(delta.y) > absf(delta.x) * 1.2:
		row = BACK if delta.y < 0 else FRONT
	else:
		row = SIDE
		left = delta.x < 0
	distance = fmod(distance + delta.length(), 104.0)
	frame = int(distance / 13.0)

func part(canvas: CanvasItem, feet: Vector2, scale: float, tint: Color, region: Rect2, pivot: Vector2, mirror: bool, fabric: Dictionary):
	var offset: Vector2 = region.position - pivot
	var size: = region.size * scale
	if mirror: offset.x = - offset.x - region.size.x
	var rect: = Rect2(feet + offset * scale, size)
	if mirror: rect.size.x *= -1
	var k: float = fabric.get("scale", 1.0)
	canvas.draw_texture_rect_region(fabric.get("sheet", SHEET), rect, Rect2(region.position * k, region.size * k), tint)

func draw(canvas: CanvasItem, feet: Vector2, scale: float, tint: Color, step: = frame, mirror: = false, facing: = row, fabric := {}):
	if facing == FRONT:
		Front.draw(canvas, feet, scale, tint, step, fabric.get("front"))
		return
	if step == IDLE:
		part(canvas, feet, scale, tint, REGIONS[0], FEET[0], mirror, fabric)
		return


	var beat: = step % 4
	var shift: float = [0, 24, 48, 24][beat]
	var rise: float = [0, 0, 12, 12][beat]
	var lift: float = [0, 12, 24, 12][beat]
	var pivot: Vector2 = FEET[1]
	part(canvas, feet, scale, tint, Rect2(708, 495, 60, 48), pivot + Vector2( - shift, lift if step < 4 else 0.0), mirror, fabric)
	part(canvas, feet, scale, tint, Rect2(816, 495, 72, 48), pivot + Vector2(shift, lift if step >= 4 else 0.0), mirror, fabric)

	if rise > 0:
		part(canvas, feet, scale, tint, Rect2(720, 483, 156, 12), pivot, mirror, fabric)
	part(canvas, feet, scale, tint, Rect2(552, 184, 440, 311), pivot + Vector2(0, rise), mirror, fabric)
