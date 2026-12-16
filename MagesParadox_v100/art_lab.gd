extends Node2D
const FLOOR = preload("res://art/reboot100/floor.jpg")
const ARCH = preload("res://art/reboot100/arch.jpg")
const GATE = preload("res://art/reboot100/gate.jpg")
const CURB = preload("res://art/reboot100/curb.jpg")
const MAGE = preload("res://art/reboot91/mage.png")
const SKEL = preload("res://art/reboot91/Skeleton.png")
const BRAZIER = preload("res://art/reboot95/brazier.png")
const LIGHT = preload("res://art/reboot100/light.png")
const PILLAR = preload("res://art/reboot96/banner.png")
var hero: Vector2 = Vector2(420, 260)
var foes: Array[Vector2] = [Vector2(180, 150), Vector2(640, 150), Vector2(690, 380), Vector2(220, 420)]
var clock: float = 0.0
var attack: float = 0.0
var torch_nodes: Array[PointLight2D] = []
var hero_light: PointLight2D
var target: Vector2 = Vector2(640, 150)
var flip: bool = false
func iso(p: Vector2) -> Vector2:
	return Vector2(640, 100) + Vector2((p.x - p.y) * 0.88, (p.x + p.y) * 0.46)
func _ready():
	var ambient: = CanvasModulate.new()
	ambient.color = Color(0.38, 0.39, 0.52)
	add_child(ambient)
	for p in [Vector2(60, 90), Vector2(60, 360), Vector2(300, 40), Vector2(650, 40)]:
		var l: = make_light(iso(p) - Vector2(0, 42), Color("ffb66f"), 2.0, 1.4)
		torch_nodes.append(l)
	hero_light = make_light(iso(hero) - Vector2(0, 25), Color("b47aff"), 1.1, 1.15)
	for p in [Vector2(60, 210), Vector2(60, 420), Vector2(370, 40), Vector2(650, 40)]:
		var o: = LightOccluder2D.new()
		var poly: = OccluderPolygon2D.new()
		poly.polygon = PackedVector2Array([Vector2(-18, -12), Vector2(20, -12), Vector2(22, 10), Vector2(-20, 10)])
		o.occluder = poly
		o.position = iso(p)
		add_child(o)
	var ui: = CanvasLayer.new()
	add_child(ui)
	var info: = Label.new()
	info.text = "MAGE'S PARADOX  /  ART LAB 10.0\nWASD · 이동     SPACE · 마법     ESC · 본편 메뉴"
	info.position = Vector2(22, 18)
	info.add_theme_font_size_override("font_size", 20)
	ui.add_child(info)
func make_light(p: Vector2, c: Color, energy: float, scale_factor: float) -> PointLight2D:
	var l: = PointLight2D.new()
	l.texture = LIGHT
	l.position = p
	l.color = c
	l.energy = energy
	l.texture_scale = scale_factor
	l.shadow_enabled = true
	l.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	add_child(l)
	return l
func _process(dt: float):
	clock += dt
	var d: = Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if d.length_squared() > 0:
		if absf(d.x) > 0.1: flip = d.x < 0
		var v: = Vector2(d.x / 1.76 + d.y / 0.92, - d.x / 1.76 + d.y / 0.92).normalized()
		hero += v * 155.0 * dt
		hero = hero.clamp(Vector2(95, 80), Vector2(710, 470))
	if Input.is_physical_key_pressed(KEY_SPACE) and attack <= 0.0:
		attack = 0.65
		var best: float = INF
		for p in foes:
			if p.distance_squared_to(hero) < best:
				best = p.distance_squared_to(hero)
				target = p
	attack = maxf(0.0, attack - dt)
	hero_light.position = iso(hero) - Vector2(0, 25)
	hero_light.energy = 1.1 + attack * 1.8
	for i in range(torch_nodes.size()): torch_nodes[i].energy = 2.0 + 0.18 * sin(clock * 8.0 + i * 2.0)
	if Input.is_physical_key_pressed(KEY_ESCAPE): get_tree().change_scene_to_file("res://main.tscn")
	queue_redraw()
func quad(tex: Texture2D, points: PackedVector2Array):
	draw_polygon(points, PackedColorArray([Color.WHITE]), PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), tex)
func wall(a: Vector2, b: Vector2, tex: Texture2D):
	var p: = iso(a)
	var q: = iso(b)
	quad(tex, PackedVector2Array([p - Vector2(0, 150), q - Vector2(0, 150), q, p]))
func sprite_at(tex: Texture2D, p: Vector2, h: float, mirror: bool = false):
	var s: = tex.get_size() * h / float(tex.get_height())
	draw_set_transform(iso(p), 0, Vector2(-1, 1) if mirror else Vector2.ONE)
	draw_texture_rect(tex, Rect2(Vector2( - s.x / 2, - s.y), s), false)
	draw_set_transform(Vector2.ZERO)
func _draw():
	draw_rect(Rect2(0, 0, 1280, 720), Color("101018"))
	for y in range(0, 5):
		for x in range(0, 8):
			var p: = Vector2(x * 95, y * 100)
			quad(FLOOR, PackedVector2Array([iso(p), iso(p + Vector2(95, 0)), iso(p + Vector2(95, 100)), iso(p + Vector2(0, 100))]))
	for x in range(4): wall(Vector2(x * 190, 0), Vector2((x + 1) * 190, 0), ARCH if x != 1 else GATE)
	for y in range(3): wall(Vector2(0, y * 166), Vector2(0, (y + 1) * 166), GATE if y == 1 else ARCH)
	var items: Array = [{"p": hero, "tex": MAGE, "h": 88.0, "flip": flip}]
	for p in foes: items.append({"p": p, "tex": SKEL, "h": 68.0, "flip": hero.x < p.x})
	for p in [Vector2(60, 90), Vector2(60, 360), Vector2(300, 40), Vector2(650, 40)]: items.append({"p": p, "tex": BRAZIER, "h": 70.0, "flip": false})
	for p in [Vector2(60, 210), Vector2(60, 420), Vector2(370, 40)]: items.append({"p": p, "tex": PILLAR, "h": 125.0, "flip": false})
	items.sort_custom( func(a, b): return iso(a.p).y < iso(b.p).y)
	for item in items: sprite_at(item.tex, item.p, item.h, item.flip)
	if attack > 0.0:
		var a: = iso(hero) - Vector2(0, 40)
		var b: = iso(target) - Vector2(0, 30)
		for i in range(3):
			var line: = PackedVector2Array()
			for j in range(18):
				var t: = float(j) / 17.0
				line.append(a.lerp(b, t) + Vector2(0, sin(t * TAU * 2.0 + clock * 18.0 + i * 2.0) * 12.0 * sin(t * PI)))
			draw_polyline(line, Color(0.65, 0.25, 1.0, attack), 8.0 - i * 2.0, true)
		draw_circle(b, 16.0 + attack * 25.0, Color(0.8, 0.5, 1.0, attack * 0.5))
