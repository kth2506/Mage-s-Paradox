extends Node3D

const STONE_ART = preload("res://art/reboot100/cellblock-walls.png")
const PAVING_ART = preload("res://art/reboot100/cellblock-paving.png")
const PAVING_NORMAL = preload("res://art/reboot100/cellblock-paving-normal.png")
const WALL_NORMAL = preload("res://art/reboot100/cellblock-walls-normal.png")
const MAGE_ART = preload("res://art/reboot100/mage-poses.png")
const MAGE_COMBAT_ART = preload("res://art/reboot100/mage-combat-poses.png")
const MAGE_COMBAT_REGIONS = [Rect2(18, 0, 494, 594), Rect2(569, 0, 685, 594), Rect2(17, 641, 539, 594), Rect2(617, 627, 521, 608)]
const ENEMY_ART = preload("res://art/reboot100/cellblock-enemies.png")
const TORCH_ART = preload("res://art/reboot100/cellblock-props.png")
const STORM_ART = preload("res://art/reboot100/storm-effects.png")

const Enemy = preload("res://cellblock_3d_enemy.gd")
const WALK_SPEED = 3.9
const SPELL_COOLDOWN = 1.23
const CAST_DURATION = 0.68
const CAST_RELEASE = 0.28
const CAST_RECOVERY = 0.54
const SPELL_RADIUS = 1.72
const LIGHTNING_SITES = [Vector3.ZERO, Vector3(-0.68, 0, 0.57), Vector3(0.74, 0, -0.54)]
const FLOOR_ARC_LIFETIME = 0.76
const LIGHTNING_WHITE = Color("f3d8ff")
const LIGHTNING_PURPLE = Color("9d58ff")
const WAVES = [
	[{"p": Vector3(1.7, 0, -1.5), "kind": Enemy.Style.SKELETON}, {"p": Vector3(4.5, 0, -2.5), "kind": Enemy.Style.SKELETON}, {"p": Vector3(3.5, 0, 2.2), "kind": Enemy.Style.HOUND}],
	[{"p": Vector3(1.9, 0, -3.8), "kind": Enemy.Style.KNIGHT}, {"p": Vector3(-4.0, 0, -2.9), "kind": Enemy.Style.SKELETON}, {"p": Vector3(4.0, 0, 2.7), "kind": Enemy.Style.HOUND}, {"p": Vector3(5.5, 0, -2.2), "kind": Enemy.Style.SKELETON}],
]
const CAMERA_OFFSET = Vector3(12.4, 14.0, 17.4)
const WIDTH = 14.6
const DEPTH = 10.4
const CELL_BAYS = [-2.64, 0.80]
const CELL_BAY_HALF_WIDTH = 1.08

var stone: StandardMaterial3D
var trim: StandardMaterial3D
var iron: StandardMaterial3D
var bronze: StandardMaterial3D
var stone_floor: StandardMaterial3D
var crystal_material: StandardMaterial3D
var spawn_point := Vector3(-1.5, 0, 1.75)
var mage: CharacterBody3D
var mage_art: Sprite3D
var camera: Camera3D
var torches: Array[Dictionary] = []
var enemies: Array[Enemy] = []
var wave := 0
var player_health := 100
var kills := 0
var cooldown := 0.0
var next_wave_in := -1.0
var hit_flash := 0.0
var cast_resolved := false
var finished := false
var health_meter: ProgressBar
var health_label: Label
var combat_font: SystemFont
var spell_meter: ProgressBar
var wave_label: Label
var result_label: Label
var spell_core: Sprite3D
var spell_ring: Sprite3D
var spell_bolt: Sprite3D
var trailing_bolts: Array[Sprite3D] = []
var lightning_lines: ImmediateMesh
var lightning_canvas: MeshInstance3D
var lightning_material: StandardMaterial3D
var floor_arc_left := 0.0
var spell_light: OmniLight3D
var staff_charge: MeshInstance3D
var staff_light: OmniLight3D
var clock := 0.0
var walking := 0.0
var stride_blend := 0.0
var cast_left := 0.0
var facing_left := false
var camera_focus := Vector3.ZERO

func _ready():
	make_materials()
	make_environment()
	make_room()
	make_mage()
	make_spell()
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10.9
	camera.far = 70.0
	add_child(camera)
	camera.current = true
	camera_focus = Vector3(0, 0.65, 0)
	update_camera(1.0)
	make_ui()
	start_wave()

func make_materials():
	stone = StandardMaterial3D.new()
	stone.albedo_texture = STONE_ART
	stone.albedo_color = Color(0.75, 0.76, 0.87)
	stone.uv1_scale = Vector3(0.48, 1, 1)
	stone.normal_enabled = true
	stone.normal_texture = WALL_NORMAL
	stone.normal_scale = 0.42
	stone.roughness = 0.83
	trim = stone.duplicate()
	trim.albedo_color = Color(0.59, 0.58, 0.73)
	iron = StandardMaterial3D.new()
	iron.albedo_color = Color("4d4654")
	iron.metallic = 0.64
	iron.roughness = 0.59
	bronze = iron.duplicate()
	bronze.albedo_color = Color("98724e")
	stone_floor = StandardMaterial3D.new()
	stone_floor.albedo_texture = PAVING_ART
	stone_floor.albedo_color = Color(0.69, 0.66, 0.81)
	stone_floor.uv1_scale = Vector3(4.0, 3.0, 1.0)
	stone_floor.normal_enabled = true
	stone_floor.normal_texture = PAVING_NORMAL
	stone_floor.normal_scale = 0.53
	stone_floor.roughness = 0.82
	crystal_material = StandardMaterial3D.new()
	crystal_material.albedo_color = Color("5d478f")
	crystal_material.metallic = 0.14
	crystal_material.roughness = 0.33
	crystal_material.emission_enabled = true
	crystal_material.emission = Color("8b5cec")
	crystal_material.emission_energy_multiplier = 0.36

func make_environment():
	var sky := WorldEnvironment.new()
	var setting := Environment.new()
	setting.background_mode = Environment.BG_COLOR
	setting.background_color = Color("171323")
	setting.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	setting.ambient_light_color = Color("9b9bb6")
	setting.ambient_light_energy = 0.73
	sky.environment = setting
	add_child(sky)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-58, -28, 0)
	moon.light_color = Color("a7afe7")
	moon.light_energy = 0.59
	moon.shadow_enabled = true
	add_child(moon)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-37, 147, 0)
	fill.light_color = Color("e2cfcb")
	fill.light_energy = 0.22
	add_child(fill)

func box(pos: Vector3, size: Vector3, material: Material, solid: bool = false, parent: Node3D = null) -> MeshInstance3D:
	var cube := BoxMesh.new()
	cube.size = size
	var part := MeshInstance3D.new()
	part.position = pos
	part.mesh = cube
	part.material_override = material
	(self if parent == null else parent).add_child(part)
	if solid:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var volume := BoxShape3D.new()
		volume.size = size
		collider.shape = volume
		body.add_child(collider)
		part.add_child(body)
	return part

func make_room():
	box(Vector3(0, -0.73, 0), Vector3(WIDTH, 1.35, DEPTH), trim, true)
	var slab := PlaneMesh.new()
	slab.size = Vector2(WIDTH, DEPTH)
	var surface := MeshInstance3D.new()
	surface.mesh = slab
	surface.material_override = stone_floor
	add_child(surface)
	var back := -DEPTH * 0.5
	var left := -WIDTH * 0.5
	make_cell_gallery(left, back)
	for section in [-1, 1]:
		var x := 4.46 * float(section)
		box(Vector3(x, 1.65, back), Vector3(5.66, 3.3, 0.48), stone, true)
	box(Vector3(0, 3.31, back), Vector3(3.38, 0.47, 0.48), trim, true)
	box(Vector3(left + 0.05, 3.38, 0), Vector3(0.62, 0.20, DEPTH), trim)
	box(Vector3(0, 3.53, back), Vector3(WIDTH, 0.20, 0.62), trim)
	box(Vector3(left + 0.19, 0.14, 0), Vector3(0.64, 0.28, DEPTH), trim)
	for x in [-7.0, -3.5, 3.5, 7.0]:
		make_pier(Vector3(x, 0, back + 0.13), 3.62, 0.62, true)
	for z in [-4.76, -0.88, 3.75]:
		make_pier(Vector3(left + 0.17, 0, z), 3.52, 0.57, true)
	make_arch(Vector3(0, 0, back + 0.27), 1.43, 1.64)
	make_rail(Vector3(-7.0, 0, 5.03), Vector3(7.05, 0, 5.03))
	make_rail(Vector3(7.05, 0, -4.82), Vector3(7.05, 0, 5.03))
	for pos in [Vector3(6.93, -1.5, 4.9), Vector3(-4.45, -1.5, 4.9), Vector3(1.86, -1.5, 4.9)]:
		make_pier(pos, 1.62, 0.78, false)

	make_brazier(Vector3(-5.52, 0, -3.52), 0.0)
	make_brazier(Vector3(4.34, 0, -3.9), 1.2)
	make_brazier(Vector3(-4.75, 0, 3.95), 2.7)
	make_brazier(Vector3(5.86, 0, 3.88), 4.5)
	make_wall_hanging(Vector3(-2.60, 2.08, back + 0.30), 0.0)
	make_wall_hanging(Vector3(5.68, 2.05, back + 0.30), 0.0)
	make_wall_hanging(Vector3(left + 0.32, 2.11, 2.78), PI * 0.5)
	make_crystal_cluster(Vector3(-5.83, 0, 4.35))
	make_crystal_cluster(Vector3(6.35, 0, 1.76))

func make_cell_gallery(left: float, back: float):
	var wall_start := back
	for center_value in CELL_BAYS:
		var center: float = center_value
		var edge := center - CELL_BAY_HALF_WIDTH
		make_gallery_partition(left, wall_start, edge)
		make_cell(left, center)
		wall_start = center + CELL_BAY_HALF_WIDTH
	make_gallery_partition(left, wall_start, DEPTH * 0.5)

func make_gallery_partition(left: float, start: float, end: float):
	box(Vector3(left, 1.65, (start + end) * 0.5), Vector3(0.48, 3.3, end - start), stone, true)

func make_cell(left: float, at_z: float):
	var width := CELL_BAY_HALF_WIDTH * 2.0
	var recess := 1.9
	var back_x := left - recess
	box(Vector3(back_x, 1.48, at_z), Vector3(0.40, 3.20, width + 0.42), trim, true)
	box(Vector3(left - recess * 0.5, -0.24, at_z), Vector3(recess, 0.38, width + 0.39), trim, true)
	for offset in [-CELL_BAY_HALF_WIDTH, CELL_BAY_HALF_WIDTH]:
		box(Vector3(left - recess * 0.5, 1.44, at_z + offset), Vector3(recess, 3.05, 0.36), stone, true)
	box(Vector3(left - 0.50, 2.90, at_z), Vector3(1.31, 0.65, width), stone)
	box(Vector3(back_x + 0.56, 0.26, at_z + 0.41), Vector3(0.82, 0.52, 0.41), trim)
	var lock := make_arch(Vector3(left + 0.21, 0, at_z), 0.92, 1.09, PI * 0.5)
	lock.name = "SideCellGate"
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(left - 1.21, 0.67, at_z + 0.17)
	lamp.light_color = Color("a784ff")
	lamp.light_energy = 0.74
	lamp.omni_range = 2.94
	lamp.shadow_enabled = true
	lamp.shadow_opacity = 0.72
	add_child(lamp)

func make_wall_hanging(at: Vector3, heading: float):
	var banner := make_atlas_sprite(TORCH_ART, Vector2i(1, 0), 2.07)
	banner.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	banner.rotation.y = heading
	banner.position = at
	banner.alpha_scissor_threshold = 0.35
	add_child(banner)

func make_crystal_cluster(at: Vector3):
	for i in range(4):
		var height := [0.49, 0.78, 0.36, 0.40][i] as float
		var fragment := CylinderMesh.new()
		fragment.top_radius = 0.018
		fragment.bottom_radius = 0.11 + height * 0.05
		fragment.height = height
		fragment.radial_segments = 5
		var piece := MeshInstance3D.new()
		piece.mesh = fragment
		piece.material_override = crystal_material
		piece.rotation = Vector3(0.12 * i, 1.3 * i, -0.21 + i * 0.15)
		piece.position = at + Vector3((i - 1.5) * 0.13, height * 0.5, sin(i * 2.1) * 0.16)
		add_child(piece)
	for offset in [Vector3(-0.21, 0.06, 0.19), Vector3(0.23, 0.055, -0.17)]:
		var chip := box(at + offset, Vector3(0.24, 0.15, 0.18), trim)
		chip.rotation.y = 0.3 + offset.x * 3.0

func make_pier(pos: Vector3, height: float, width: float, solid: bool, parent: Node3D = null):
	box(pos + Vector3.UP * height * 0.5, Vector3(width, height, width), stone, solid, parent)
	box(pos + Vector3.UP * 0.15, Vector3(width + 0.18, 0.30, width + 0.18), trim, false, parent)
	box(pos + Vector3.UP * (height - 0.16), Vector3(width + 0.13, 0.25, width + 0.13), trim, false, parent)
	box(pos + Vector3.UP * height, Vector3(width + 0.27, 0.13, width + 0.27), stone, false, parent)

func make_arch(center: Vector3, radius: float, spring: float, heading: float = 0.0) -> Node3D:
	var assembly := Node3D.new()
	assembly.position = center
	assembly.rotation.y = heading
	add_child(assembly)
	var end_width := 0.38
	for side in [-1, 1]:
		make_pier(Vector3(side * (radius + end_width * 0.5), 0, 0), spring, end_width, true, assembly)
	for i in range(16):
		var x1 := -cos(float(i) * PI / 16.0) * radius
		var x2 := -cos(float(i + 1) * PI / 16.0) * radius
		var a := Vector2(x1, arch_height(x1, radius, spring))
		var b := Vector2(x2, arch_height(x2, radius, spring))
		var centerline := a.lerp(b, 0.5)
		var wedge := box(Vector3(centerline.x, centerline.y, 0), Vector3(a.distance_to(b) + 0.12, 0.37, 0.63), stone, false, assembly)
		wedge.rotation.z = (b - a).angle()
	for i in range(-5, 6):
		var x := i * radius / 5.5
		var height := arch_height(x, radius, spring) - 0.11
		box(Vector3(x, height * 0.5, -0.16), Vector3(0.065, height, 0.07), iron, false, assembly)
	for y in [0.43, spring * 0.75, spring + 0.19]:
		box(Vector3(0, y, -0.16), Vector3(radius * 1.91, 0.11, 0.14), iron, false, assembly)
	box(Vector3(0, spring * 0.76, -0.04), Vector3(0.29, 0.32, 0.08), bronze, false, assembly)
	box(Vector3.UP * 1.4, Vector3(radius * 2, 2.8, 0.09), null, true, assembly).visible = false
	return assembly

func arch_height(x: float, radius: float, spring: float) -> float:
	return spring + sqrt(maxf(0.0, 1.0 - absf(x) / radius)) * 1.53

func make_rail(from: Vector3, to: Vector3):
	var length := from.distance_to(to)
	var along := (to - from).normalized()
	var angle := atan2(-along.z, along.x)
	var center := (from + to) * 0.5
	var base := box(center + Vector3.UP * 0.19, Vector3(length, 0.40, 0.37), trim, true)
	base.rotation.y = angle
	for y in [0.51, 1.03]:
		var rod := box(center + Vector3.UP * y, Vector3(length, 0.092, 0.07), iron)
		rod.rotation.y = angle
	for ii in range(floori(length / 0.38) + 1):
		var position := from + along * (ii * 0.38)
		box(position + Vector3.UP * 0.80, Vector3(0.07, 0.75, 0.07), iron)
		var point := box(position + Vector3.UP * 1.19, Vector3(0.093, 0.093, 0.07), bronze)
		point.rotation.z = PI / 4.0
	var pier_count := ceili(length / 2.9)
	for i in range(pier_count + 1):
		if from.x == to.x and i == pier_count:
			continue
		make_pier(from.lerp(to, float(i) / pier_count), 1.36, 0.46, true)

func make_atlas_sprite(texture: Texture2D, cell: Vector2i, world_size: float) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.region_enabled = true
	var unit := texture.get_size() * 0.5
	sprite.region_rect = Rect2(Vector2(cell) * unit, unit)
	sprite.pixel_size = world_size / unit.y
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold = 0.48
	sprite.shaded = true
	sprite.double_sided = true
	return sprite

func make_brazier(at: Vector3, phase: float):
	make_pier(at, 0.9, 0.45, true)
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.38
	bowl.bottom_radius = 0.22
	bowl.height = 0.23
	var cup := MeshInstance3D.new()
	cup.position = at + Vector3.UP * 1.04
	cup.mesh = bowl
	cup.material_override = bronze
	add_child(cup)
	var flame := make_atlas_sprite(TORCH_ART, Vector2i.ZERO, 0.83)
	flame.region_rect = Rect2(253, 1, 186, 200)
	flame.pixel_size = 0.83 / 200.0
	flame.position = at + Vector3.UP * 1.51
	flame.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.shaded = false
	add_child(flame)
	var light := OmniLight3D.new()
	light.position = at + Vector3.UP * 1.75
	light.light_color = Color("ff9855")
	light.light_energy = 2.55
	light.omni_range = 6.2
	light.omni_attenuation = 1.08
	light.shadow_enabled = true
	light.shadow_bias = 0.12
	light.shadow_opacity = 0.62
	add_child(light)
	torches.append({"light": light, "flame": flame, "phase": phase})

func make_mage():
	mage = CharacterBody3D.new()
	mage.position = spawn_point
	mage.floor_snap_length = 0.20
	add_child(mage)
	var bounds := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.58
	bounds.shape = capsule
	bounds.position.y = 0.80
	mage.add_child(bounds)
	mage_art = make_atlas_sprite(MAGE_ART, Vector2i.ZERO, 2.24)
	mage_art.position.y = 1.13
	mage.add_child(mage_art)

func start_wave():
	next_wave_in = -1.0
	for entry in WAVES[wave]:
		var kind: Enemy.Style = entry.kind
		var cell := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)][kind] as Vector2i
		var size: float = [1.75, 2.25, 1.59][kind]
		var sprite := make_atlas_sprite(ENEMY_ART, cell, size)
		sprite.position.y = size * 0.52
		var enemy := Enemy.new()
		enemy.position = entry.p
		enemy.configure(kind, sprite)
		add_child(enemy)
		enemies.append(enemy)

func reset_fight():
	for enemy in enemies:
		enemy.collision_layer = 0
		enemy.queue_free()
	enemies.clear()
	mage.position = spawn_point
	mage.velocity = Vector3.ZERO
	mage_art.modulate = Color.WHITE
	result_label.hide()
	wave = 0
	player_health = 100
	kills = 0
	cooldown = 0.0
	hit_flash = 0.0
	cast_left = 0.0
	finished = false
	spell_ring.hide()
	spell_core.hide()
	hide_lightning()
	spell_light.hide()
	staff_charge.hide()
	staff_light.hide()
	stride_blend = 0.0
	walking = 0.0
	start_wave()

func make_spell():
	spell_core = make_atlas_sprite(STORM_ART, Vector2i.ZERO, 1.77)
	spell_core.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spell_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spell_core.shaded = false
	spell_core.hide()
	add_child(spell_core)
	spell_ring = make_atlas_sprite(STORM_ART, Vector2i(0, 1), 2.95)
	spell_ring.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spell_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spell_ring.shaded = false
	spell_ring.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	spell_ring.rotation.x = -PI * 0.5
	spell_ring.hide()
	add_child(spell_ring)
	spell_bolt = make_atlas_sprite(STORM_ART, Vector2i(1, 0), 2.55)
	spell_bolt.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spell_bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spell_bolt.shaded = false
	spell_bolt.hide()
	add_child(spell_bolt)
	for echo in range(2):
		var bolt := spell_bolt.duplicate() as Sprite3D
		bolt.scale = Vector3.ONE * (0.71 + echo * 0.12)
		add_child(bolt)
		trailing_bolts.append(bolt)
	lightning_lines = ImmediateMesh.new()
	lightning_canvas = MeshInstance3D.new()
	lightning_canvas.mesh = lightning_lines
	lightning_canvas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lightning_canvas.extra_cull_margin = 8.0
	lightning_material = StandardMaterial3D.new()
	lightning_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lightning_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lightning_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	lightning_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	lightning_material.vertex_color_use_as_albedo = true
	add_child(lightning_canvas)
	spell_light = OmniLight3D.new()
	spell_light.light_color = Color("a55aff")
	spell_light.omni_range = 5.2
	spell_light.shadow_enabled = true
	spell_light.hide()
	add_child(spell_light)
	staff_charge = MeshInstance3D.new()
	var mote := SphereMesh.new()
	mote.radius = 0.083
	mote.height = 0.166
	staff_charge.mesh = mote
	var energy := StandardMaterial3D.new()
	energy.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	energy.albedo_color = Color("f9d7ff")
	staff_charge.material_override = energy
	staff_charge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	staff_charge.hide()
	add_child(staff_charge)
	staff_light = OmniLight3D.new()
	staff_light.light_color = Color("ac73ff")
	staff_light.omni_range = 2.45
	staff_light.hide()
	add_child(staff_light)

func launch_spell():
	if finished or cooldown > 0.0 or enemies.is_empty():
		return
	var target := enemies[0]
	for candidate in enemies:
		if mage.position.distance_squared_to(candidate.position) < mage.position.distance_squared_to(target.position):
			target = candidate
	facing_left = camera.unproject_position(target.position).x < camera.unproject_position(mage.position).x
	cast_left = CAST_DURATION
	cooldown = SPELL_COOLDOWN
	cast_resolved = false
	var spot := Vector3(target.position.x, 0.06, target.position.z)
	spell_ring.position = spot
	spell_core.position = spot + Vector3(0.28, 1.04, 0.42)
	spell_light.position = spot + Vector3.UP * 1.40
	spell_bolt.position = spot + Vector3(0.7, 2.5, 0.5)
	staff_charge.show()
	staff_light.show()
	spell_bolt.show()
	spell_ring.show()
	spell_core.show()
	spell_light.show()

func resolve_spell():
	cast_resolved = true
	floor_arc_left = FLOOR_ARC_LIFETIME
	for i in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[i]
		var distance := Vector2(enemy.position.x - spell_ring.position.x, enemy.position.z - spell_ring.position.z).length()
		if distance > SPELL_RADIUS:
			continue
		var amount := 45 if distance < 0.82 else 34
		add_damage_number(enemy.position + Vector3.UP * (enemy.base_height * 2.0 + 0.36), amount)
		if enemy.receive_damage(amount, mage.position):
			enemies.remove_at(i)
			kills += 1
			enemy.collision_layer = 0
			enemy.collision_mask = 0
			enemy.warning.hide()
			var dissolve := enemy.create_tween().set_parallel()
			dissolve.tween_property(enemy.visual, "scale", Vector3.ONE * 0.68, 0.19)
			dissolve.tween_property(enemy.visual, "modulate", Color(0.60, 0.35, 0.76, 0), 0.19)
			dissolve.chain().tween_callback(enemy.queue_free)
	if enemies.is_empty():
		next_wave_in = 1.30

func update_fight(dt: float):
	cooldown = maxf(0.0, cooldown - dt)
	hit_flash = maxf(0.0, hit_flash - dt)
	mage_art.modulate = Color.WHITE.lerp(Color("f9798e"), hit_flash / 0.20)
	if cast_left > 0.0:
		cast_left = maxf(0.0, cast_left - dt)
		var phase := 1.0 - cast_left / CAST_DURATION
		update_staff_charge(phase)
		if phase >= CAST_RELEASE + 0.06 and not cast_resolved:
			resolve_spell()
		update_storm(phase, dt)
		if cast_left <= 0.0:
			spell_core.hide()
			spell_ring.hide()
			spell_bolt.hide()
			for bolt in trailing_bolts: bolt.hide()
			spell_light.hide()
			staff_charge.hide()
			staff_light.hide()
	floor_arc_left = maxf(0.0, floor_arc_left - dt)
	draw_lightning()
	if next_wave_in >= 0.0:
		next_wave_in -= dt
		if next_wave_in <= 0.0:
			wave += 1
			if wave >= WAVES.size():
				end_fight(true)
			else:
				start_wave()
	var incoming := 0
	for enemy in enemies:
		incoming += enemy.advance(dt, mage, camera)
	if incoming > 0 and hit_flash <= 0.0:
		player_health = maxi(0, player_health - incoming)
		hit_flash = 0.20
		if player_health == 0:
			end_fight(false)

func hide_lightning():
	spell_bolt.hide()
	for bolt in trailing_bolts: bolt.hide()
	floor_arc_left = 0.0
	lightning_lines.clear_surfaces()

func update_storm(phase: float, dt: float):
	var impact := CAST_RELEASE + 0.06
	var spot := spell_ring.position
	var eye := smoothstep(CAST_RELEASE, 0.43, phase) * (1.0 - smoothstep(0.66, 1.0, phase))
	var pulse := exp(-pow((phase - impact) / 0.085, 2.0))
	spell_core.modulate.a = eye
	spell_ring.modulate.a = eye * 0.76
	spell_ring.rotate_object_local(Vector3(0, 0, 1), dt * 1.7)
	spell_ring.scale = Vector3.ONE * (0.57 + phase * 0.81)
	spell_core.scale = Vector3.ONE * (0.69 + phase * 0.50)
	spell_light.light_energy = eye * 2.25 + pulse * 3.65
	for i in range(LIGHTNING_SITES.size()):
		var bolt := spell_bolt if i == 0 else trailing_bolts[i - 1]
		var flight := clampf((phase - 0.13 - i * 0.08) / 0.26, 0.0, 1.0)
		bolt.visible = flight > 0.0 and flight < 1.0
		bolt.position = spot + LIGHTNING_SITES[i] + Vector3(0.80 + i * 0.19, 3.9 + i * 0.30, 0.73) * (1.0 - flight) + Vector3.UP * 0.63
		bolt.modulate = Color(LIGHTNING_WHITE, sin(flight * PI) * (1.0 if i == 0 else 0.65))

func draw_lightning():
	lightning_lines.clear_surfaces()
	var phase := 1.0 - cast_left / CAST_DURATION
	var link := smoothstep(0.24, 0.32, phase) * (1.0 - smoothstep(0.39, 0.54, phase)) if cast_left > 0.0 else 0.0
	if link <= 0.001 and floor_arc_left <= 0.0:
		return
	var spot := spell_ring.position
	lightning_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES, lightning_material)
	if link > 0.001:
		var start := staff_charge.position
		var finish := spot + Vector3.UP * 0.86
		var from := start
		for i in range(1, 10):
			var f := i / 9.0
			var shift := sin(f * PI) * (0.09 + link * 0.07)
			var to := start.lerp(finish, f) + Vector3(0, sin(f * 17.0 + clock * 35.0), cos(f * 24.0 - clock * 29.0)) * shift
			lightning_segment(from, to, 0.058, Color(LIGHTNING_PURPLE, link * 0.42))
			lightning_segment(from, to, 0.018, Color(LIGHTNING_WHITE, link * 0.85))
			from = to
	if floor_arc_left > 0.0:
		var age := 1.0 - floor_arc_left / FLOOR_ARC_LIFETIME
		var fade := pow(1.0 - age, 1.8)
		for i in range(7):
			var angle := i * TAU / 7.0 + 0.24
			var ray := Vector3(sin(angle), 0, cos(angle))
			var spur := Vector3(-ray.z, 0, ray.x)
			var root := spot + ray * 0.13
			var reach := (0.64 + 0.48 * absf(sin(i * 3.1 + 0.71))) * (0.73 + age * 0.37)
			var elbow := root + ray * reach * 0.46 + spur * (0.13 if i % 2 == 0 else -0.15)
			var tip := root + ray * reach
			lightning_segment(root, elbow, 0.050, Color(LIGHTNING_PURPLE, fade * 0.76))
			lightning_segment(root, elbow, 0.013, Color(LIGHTNING_WHITE, fade * 0.89))
			lightning_segment(elbow, tip, 0.018, Color(LIGHTNING_PURPLE, fade * 0.79))
			lightning_segment(elbow, elbow + (ray + spur * 0.68) * reach * 0.35, 0.011, Color(LIGHTNING_WHITE, fade * 0.62))
			if age < 0.70:
				var lift := sin(age / 0.70 * PI)
				var spark := spot + ray * (0.36 + age * reach) + Vector3.UP * (0.13 + lift * (0.38 + i % 3 * 0.21))
				lightning_segment(spark, spark - ray * 0.15 - Vector3.UP * 0.15, 0.014, Color(LIGHTNING_WHITE, fade * 0.76))
	lightning_lines.surface_end()

func lightning_segment(from: Vector3, to: Vector3, width: float, tint: Color):
	var across := (to - from).cross(camera.global_basis.z).normalized() * width
	var a := from - across
	var b := from + across
	var c := to + across
	var d := to - across
	for vertex in [a, b, c, a, c, d]:
		lightning_lines.surface_set_color(tint)
		lightning_lines.surface_add_vertex(vertex)
func end_fight(won: bool):
	finished = true
	next_wave_in = -1.0
	for enemy in enemies:
		enemy.warning.hide()
	spell_ring.hide()
	spell_core.hide()
	hide_lightning()
	spell_light.hide()
	staff_charge.hide()
	staff_light.hide()
	result_label.text = "전투 완료  ·  R 다시 시작" if won else "쓰러졌습니다  ·  R 다시 시작"
	result_label.show()

func update_camera(dt: float):
	var desired := mage.position * 0.19 + Vector3(0, 0.95, 0)
	camera_focus = camera_focus.lerp(desired, minf(1.0, dt * 5.0))
	camera.position = camera_focus + CAMERA_OFFSET
	camera.look_at(camera_focus)

func add_damage_number(where: Vector3, damage: int):
	var label := Label3D.new()
	label.text = str(damage)
	label.font = combat_font
	label.font_size = 45
	label.outline_size = 8
	label.pixel_size = 0.008
	label.modulate = Color("ffe2b5")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = where
	add_child(label)
	var rise := label.create_tween().set_parallel()
	rise.tween_property(label, "position", where + Vector3(0.16, 0.72, 0), 0.54).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	rise.tween_property(label, "modulate:a", 0.0, 0.33).set_delay(0.21)
	rise.chain().tween_callback(label.queue_free)

func update_staff_charge(phase: float):
	var intensity := smoothstep(0.00, CAST_RELEASE, phase) * (1.0 - smoothstep(CAST_RELEASE, CAST_RECOVERY, phase))
	var right := camera.global_basis.x * (-1.0 if facing_left else 1.0)
	var offset := -0.39 if phase < CAST_RELEASE else 1.04
	staff_charge.position = mage.position + right * offset + Vector3.UP * (2.02 if phase < CAST_RELEASE else 1.76)
	staff_charge.scale = Vector3.ONE * maxf(0.01, intensity)
	staff_charge.visible = intensity > 0.04
	staff_light.position = staff_charge.position
	staff_light.light_energy = intensity * 1.15

func update_mage_sprite(dt: float):
	var art := MAGE_ART
	var pose := Vector2i.ZERO
	var height := 1.13
	var tilt := 0.0
	var size := Vector3.ONE
	if stride_blend > 0.2:
		pose = Vector2i(1, 0) if sin(walking * 5.2) >= 0.0 else Vector2i(0, 1)
		height += absf(sin(walking * 5.2)) * 0.048 * stride_blend
		tilt = 0.05 * stride_blend
	if cast_left > 0.0:
		var phase := 1.0 - cast_left / CAST_DURATION
		if phase < 0.82:
			art = MAGE_COMBAT_ART
			pose = Vector2i(0, 0) if phase < CAST_RELEASE else (Vector2i(1, 0) if phase < CAST_RECOVERY else Vector2i(0, 1))
			tilt = lerpf(-0.065, 0.085, smoothstep(0.15, 0.36, phase)) * (1.0 - smoothstep(0.54, 0.86, phase))
			height = 1.10 + 0.033 * sin(phase * PI)
			size = Vector3.ONE.lerp(Vector3(1.035, 0.985, 1), sin(phase * PI))
	if hit_flash > 0.068:
		art = MAGE_COMBAT_ART
		pose = Vector2i.ONE
		tilt = -0.15 * hit_flash / 0.20
		height = 1.13
	var unit := art.get_size() * 0.5
	mage_art.texture = art
	mage_art.pixel_size = 2.24 / unit.y
	mage_art.region_rect = MAGE_COMBAT_REGIONS[pose.y * 2 + pose.x] if art == MAGE_COMBAT_ART else Rect2(Vector2(pose) * unit, unit)
	mage_art.flip_h = facing_left
	var blend := minf(1.0, dt * 17.0)
	mage_art.position.y = lerpf(mage_art.position.y, height, blend)
	mage_art.rotation.z = lerpf(mage_art.rotation.z, tilt * (-1.0 if facing_left else 1.0), blend)
	mage_art.scale = mage_art.scale.lerp(size, blend)

func _physics_process(dt: float):
	var movement := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_A): movement.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): movement.x += 1.0
	if Input.is_physical_key_pressed(KEY_W): movement.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): movement.y += 1.0
	if not finished:
		move_mage(movement.limit_length(), dt)
		update_fight(dt)
		update_mage_sprite(dt)
	health_meter.value = player_health
	health_label.text = "%d / 100" % player_health
	spell_meter.value = 1.0 - cooldown / SPELL_COOLDOWN
	wave_label.text = "웨이브 %d / %d   ·   남은 적 %d   ·   처치 %d" % [mini(wave + 1, WAVES.size()), WAVES.size(), enemies.size(), kills]

func move_mage(movement: Vector2, dt: float):
	var right := camera.global_basis.x
	right.y = 0.0
	var toward_viewer := camera.global_basis.z
	toward_viewer.y = 0.0
	var vector := right.normalized() * movement.x + toward_viewer.normalized() * movement.y
	mage.velocity.x = vector.x * WALK_SPEED
	mage.velocity.z = vector.z * WALK_SPEED
	mage.velocity.y = -2.0
	var before := mage.position
	mage.move_and_slide()
	var traveled := Vector2(mage.position.x - before.x, mage.position.z - before.z).length()
	walking += traveled
	stride_blend = move_toward(stride_blend, clampf(traveled / maxf(0.001, dt * WALK_SPEED), 0.0, 1.0), dt * 8.0)
	if absf(movement.x) > 0.1 and cast_left < CAST_DURATION * (1.0 - CAST_RECOVERY):
		facing_left = movement.x < 0
	update_camera(dt)

func _process(dt: float):
	clock += dt
	for fixture in torches:
		var light: OmniLight3D = fixture.light
		var flame: Sprite3D = fixture.flame
		var flicker := sin(clock * 8.0 + float(fixture.phase)) * 0.12 + sin(clock * 17.0 + float(fixture.phase)) * 0.09
		light.light_energy = 2.70 + flicker
		flame.scale.y = 1.0 + flicker * 0.65
func _unhandled_key_input(event: InputEvent):
	if not event.is_pressed() or event.is_echo(): return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://main.tscn")
	elif event.keycode == KEY_SPACE:
		launch_spell()
	elif event.keycode == KEY_R and finished:
		reset_fight()

func make_ui():
	var hud := CanvasLayer.new()
	add_child(hud)
	combat_font = SystemFont.new()
	combat_font.font_names = PackedStringArray(["Malgun Gothic", "맑은 고딕", "Noto Sans CJK KR"])
	var heading := make_hud_label(hud, combat_font, Vector2(27, 17), 18)
	heading.text = "지하감옥 · 3D 전투"
	var controls := make_hud_label(hud, combat_font, Vector2(27, 44), 14)
	controls.text = "WASD 이동    SPACE 번개    ESC 나가기"

	health_meter = make_meter(hud, Rect2(27, 72, 171, 11), 100, Color("bd4e67"))
	health_label = make_hud_label(hud, combat_font, Vector2(209, 67), 13)
	spell_meter = make_meter(hud, Rect2(27, 88, 171, 5), 1, Color("b88aff"))
	wave_label = make_hud_label(hud, combat_font, Vector2(916, 20), 17)
	result_label = make_hud_label(hud, combat_font, Vector2(425, 575), 28)
	result_label.hide()

func make_hud_label(hud: CanvasLayer, font: Font, point: Vector2, size: int) -> Label:
	var label := Label.new()
	label.position = point
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("eedfc3"))
	label.add_theme_color_override("font_outline_color", Color("171321"))
	label.add_theme_constant_override("outline_size", 5)
	hud.add_child(label)
	return label

func make_meter(hud: CanvasLayer, bounds: Rect2, maximum: float, filling: Color) -> ProgressBar:
	var meter := ProgressBar.new()
	meter.position = bounds.position
	meter.max_value = maximum
	meter.step = 0
	meter.value = maximum
	meter.show_percentage = false
	var base := StyleBoxFlat.new()
	base.bg_color = Color("211b30")
	base.border_color = Color("8f7660")
	base.set_border_width_all(1)
	var fill := StyleBoxFlat.new()
	fill.bg_color = filling
	meter.add_theme_stylebox_override("background", base)
	meter.add_theme_stylebox_override("fill", fill)
	hud.add_child(meter)
	meter.size = bounds.size
	return meter
