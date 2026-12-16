extends Node3D

@export var hall_variant: = false
var wasd_controls: = true
var auto_cast: = true
var automatic_windup: = false

const STONE_ART = preload("res://art/reboot100/cellblock-walls.png")
const PAVING_ART = preload("res://art/reboot100/cellblock-paving.png")
const PAVING_NORMAL = preload("res://art/reboot100/cellblock-paving-normal.png")
const WALL_NORMAL = preload("res://art/reboot100/cellblock-walls-normal.png")
const MAGE_ART = preload("res://art/reboot100/mage-poses.png")
const MAGE_COMBAT_ART = preload("res://art/reboot100/mage-combat-poses.png")
const MAGE_COMBAT_REGIONS = [Rect2(18, 0, 494, 594), Rect2(569, 0, 685, 594), Rect2(17, 641, 539, 594), Rect2(617, 627, 521, 608)]
const ENEMY_ART = preload("res://art/reboot100/cellblock-enemies.png")
const TORCH_ART = preload("res://art/reboot100/cellblock-props.png")
const MAGE_PORTRAIT = preload("res://art/reboot90/portrait.jpg")
const HUD_FRAMES = preload("res://art/reboot100/combat-hud-frames.png")
const STORM_ART = preload("res://art/reboot100/storm-effects.png")

const Enemy = preload("res://cellblock_3d_enemy.gd")
const WALK_SPEED = 3.9
const DASH_DURATION: = 0.22
const DASH_COOLDOWN: = 1.1
const DASH_SPEED: = 10.8
enum Spell{ARCANE, FROST, STORM, VOID}
enum Boon{VITALITY, FOCUS, POWER}

const BASE_HEALTH: = 100
const BOONS: = [
	{"name": "생명의 인장", "effect": "최대 생명력 +25\n생명력 45 회복", "tint": Color("f69aa4")},
	{"name": "집중의 인장", "effect": """마나 35 회복
마나 재생 +50%""", "tint": Color("94ccff")},
	{"name": "파괴의 인장", "effect": "모든 주문 피해 +20%", "tint": Color("d4aaff")},
]

const MAX_MANA: = 100.0
const MANUAL_CAST_RANGE: = 8.5
const ARCANE_LOCK_RADIUS: = 1.35
const SHATTER_DAMAGE: = 24
const SURGE_DAMAGE: = 18
const VOID_MARK_DURATION: = 2.8
const MANA_REGEN: = 18.0
const SPELLS: = [
	{"name": "비전 화살", "icon": preload("res://art/ui/bolt.png"), "tint": Color("f3a1ff"), "mana": 16.0, "cooldown": 0.95, "radius": 0.76, "damage": 60},
	{"name": "서리 폭발", "icon": preload("res://art/ui/frost.png"), "tint": Color("75dfff"), "mana": 22.0, "cooldown": 2.0, "radius": 2.1, "damage": 24},
	{"name": "번개", "icon": preload("res://art/ui/storm.png"), "tint": Color("b477ff"), "mana": 20.0, "cooldown": 1.23, "radius": 1.72, "damage": 34},
	{"name": "공허 소용돌이", "icon": preload("res://art/ui/orbit.png"), "tint": Color("9653ff"), "mana": 34.0, "cooldown": 3.5, "radius": 3.05, "damage": 29},
]
const CAST_DURATION = 0.68
const CAST_RELEASE = 0.28
const CAST_RECOVERY = 0.54
const LIGHTNING_SITES = [Vector3.ZERO, Vector3(-0.68, 0, 0.57), Vector3(0.74, 0, -0.54)]
const FLOOR_ARC_LIFETIME = 0.76
const LIGHTNING_WHITE = Color("f3d8ff")
const LIGHTNING_PURPLE = Color("9d58ff")
const WAVES = [
	[{"p": Vector3(1.7, 0, -1.5), "kind": Enemy.Style.SKELETON}, {"p": Vector3(4.5, 0, -2.5), "kind": Enemy.Style.SKELETON}, {"p": Vector3(3.5, 0, 2.2), "kind": Enemy.Style.HOUND}],
	[{"p": Vector3(1.9, 0, -3.8), "kind": Enemy.Style.WARDEN}, {"p": Vector3(-4.0, 0, -2.9), "kind": Enemy.Style.SKELETON}, {"p": Vector3(4.0, 0, 2.7), "kind": Enemy.Style.HOUND}, {"p": Vector3(5.5, 0, -2.2), "kind": Enemy.Style.SKELETON}],
]
const HALL_WAVES = [
	[
		{"p": Vector3(-7.2, 0, -2.7), "kind": Enemy.Style.SKELETON},
		{"p": Vector3(7.4, 0, -1.5), "kind": Enemy.Style.SKELETON},
		{"p": Vector3(-5.5, 0, 3.1), "kind": Enemy.Style.HOUND},
		{"p": Vector3(6.8, 0, 4.5), "kind": Enemy.Style.KNIGHT},
	],
	[
		{"p": Vector3(0.9, 0, -5.7), "kind": Enemy.Style.WARDEN},
		{"p": Vector3(-7.8, 0, -4.3), "kind": Enemy.Style.KNIGHT},
		{"p": Vector3(-7.3, 0, 3.4), "kind": Enemy.Style.SKELETON},
		{"p": Vector3(7.1, 0, -3.2), "kind": Enemy.Style.SKELETON},
		{"p": Vector3(8.3, 0, 4.2), "kind": Enemy.Style.HOUND},
	],
]
const CAMERA_OFFSET = Vector3(11.7, 12.6, 18.0)
const WIDTH = 14.6
const DEPTH = 10.4
const EXIT_ARCH: = Vector3(0, 0, - DEPTH * 0.5 + 0.27)
const EXIT_THRESHOLD: = - DEPTH * 0.5 - 0.75
const CHEST_POSITION: = Vector3(-3.65, 0, -2.75)
const REWARD_GOLD: = 60
const CELL_BAYS = [-2.64, 0.8]
const CELL_BAY_HALF_WIDTH = 1.08

var stone: StandardMaterial3D
var trim: StandardMaterial3D
var iron: StandardMaterial3D
var bronze: StandardMaterial3D
var stone_floor: StandardMaterial3D
var crystal_material: StandardMaterial3D
var spawn_point: = Vector3(-1.5, 0, 1.75)
var arena_size: = Vector2(WIDTH, DEPTH)
var exit_arch_position: = EXIT_ARCH
var exit_threshold: = EXIT_THRESHOLD
var chest_position: = CHEST_POSITION
var reward_gold: = REWARD_GOLD
var encounter_waves: = WAVES
const HALL_PIERS: = [Vector3(-4.15, 0, -0.85), Vector3(4.15, 0, -0.85)]
var mage: CharacterBody3D
var mage_art: Sprite3D
var camera: Camera3D
var torches: Array[Dictionary] = []
var enemies: Array[Enemy] = []
var warden: Enemy
var warden_panel: Panel
var warden_meter: ProgressBar
var warden_label: Label
var dash_orb: Control
var dash_label: Label
var dash_requested: = false
var dash_left: = 0.0
var dash_wait: = 0.0
var dash_direction: = Vector2.DOWN
var last_direction: = Vector2.DOWN
var wave: = 0
var player_health: = BASE_HEALTH
var max_health: = BASE_HEALTH
var mana_regeneration: = MANA_REGEN
var spell_damage_multiplier: = 1.0
var choosing_boon: = false
var boon_panel: Panel
var first_boon_button: Button
var boon_label: Label
var kills: = 0
var spell_cooldowns: Array[float] = [0.0, 0.0, 0.0, 0.0]
var active_spell: = Spell.STORM
var arcane_target: Enemy
var aim_marker: MeshInstance3D
var aim_material: StandardMaterial3D
var aim_label: Label
var movement_label: Label
var cast_mode_label: Label
var spell_key_labels: Array[Label] = []
var combo_label: Label
var combo_notice_left: = 0.0
var aim_pointer: = Vector2.ZERO
var aim_notice: = ""
var aim_notice_left: = 0.0
var mana: = MAX_MANA
var next_wave_in: = -1.0
var hit_flash: = 0.0
var cast_resolved: = false
var finished: = false
var health_meter: ProgressBar
var health_label: Label
var combat_font: SystemFont
var wave_label: Label
var objective_label: Label
var mana_meter: ProgressBar
var mana_label: Label
var spell_labels: Array[Label] = []
var spell_icons: Array[TextureRect] = []
var minimap: Panel
var map_markers: Array[ColorRect] = []
var result_label: Label
var spell_core: Sprite3D
var spell_ring: Sprite3D
var spell_bolt: Sprite3D
var trailing_bolts: Array[Sprite3D] = []
var lightning_lines: ImmediateMesh
var lightning_canvas: MeshInstance3D
var lightning_material: StandardMaterial3D
var arena_cleared: = false
var reward_collected: = false
var exit_gate: Node3D
var gate_animation: Tween
var reward_chest: Node3D
var chest_lid: Node3D
var objective_marker: ColorRect
var gold_label: Label
var interaction_label: Label
var floor_arc_left: = 0.0
var spell_light: OmniLight3D
var staff_charge: MeshInstance3D
var staff_light: OmniLight3D
var clock: = 0.0
var walking: = 0.0
var stride_blend: = 0.0
var cast_left: = 0.0
var facing_left: = false
var camera_focus: = Vector3.ZERO

func _ready():
	if hall_variant:
		arena_size = Vector2(23.4, 16.8)
		exit_arch_position.z = - arena_size.y * 0.5 + 0.27
		exit_threshold = - arena_size.y * 0.5 - 0.75
		chest_position = Vector3(7.5, 0, -4.5)
		spawn_point = Vector3(-1.1, 0, 5.7)
		reward_gold = 90
		encounter_waves = HALL_WAVES
	make_materials()
	make_environment()
	make_room()
	make_mage()
	make_spell()
	make_aim_marker()
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10.4 if hall_variant else 9.25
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
	stone_floor.uv1_scale = Vector3(4.0 * arena_size.x / WIDTH, 3.0 * arena_size.y / DEPTH, 1.0)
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
	var sky: = WorldEnvironment.new()
	var setting: = Environment.new()
	setting.background_mode = Environment.BG_COLOR
	setting.background_color = Color("0d0a1d")
	setting.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	setting.ambient_light_color = Color("9a88d8")
	setting.ambient_light_energy = 0.54
	sky.environment = setting
	add_child(sky)
	var moon: = DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-58, -28, 0)
	moon.light_color = Color("a29ff2")
	moon.light_energy = 0.59
	moon.shadow_enabled = true
	add_child(moon)
	var fill: = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-37, 147, 0)
	fill.light_color = Color("bb9cfa")
	fill.light_energy = 0.28
	add_child(fill)

func box(pos: Vector3, size: Vector3, material: Material, solid: bool = false, parent: Node3D = null) -> MeshInstance3D:
	var cube: = BoxMesh.new()
	cube.size = size
	var part: = MeshInstance3D.new()
	part.position = pos
	part.mesh = cube
	part.material_override = material
	(self if parent == null else parent).add_child(part)
	if solid:
		var body: = StaticBody3D.new()
		var collider: = CollisionShape3D.new()
		var volume: = BoxShape3D.new()
		volume.size = size
		collider.shape = volume
		body.add_child(collider)
		part.add_child(body)
	return part

func layout_point(point: Vector3) -> Vector3:
	return Vector3(point.x * arena_size.x / WIDTH, point.y, point.z * arena_size.y / DEPTH)

func make_room():
	var width: = arena_size.x
	var depth: = arena_size.y
	box(Vector3(0, -0.73, 0), Vector3(width, 1.35, depth), trim, true)
	var slab: = PlaneMesh.new()
	slab.size = arena_size
	var surface: = MeshInstance3D.new()
	surface.mesh = slab
	surface.material_override = stone_floor
	add_child(surface)
	var back: = - depth * 0.5
	var left: = - width * 0.5
	make_cell_gallery(left, back)
	for section in [-1, 1]:
		var wall_width: = width * 0.5 - 1.64
		var x: = (1.64 + wall_width * 0.5) * float(section)
		box(Vector3(x, 1.65, back), Vector3(wall_width, 3.3, 0.48), stone, true)
	box(Vector3(0, 3.31, back), Vector3(3.38, 0.47, 0.48), trim, true)
	box(Vector3(left + 0.05, 3.38, 0), Vector3(0.62, 0.2, depth), trim)
	box(Vector3(0, 3.53, back), Vector3(width, 0.2, 0.62), trim)
	box(Vector3(left + 0.19, 0.14, 0), Vector3(0.64, 0.28, depth), trim)
	for x in [-7.0, -3.5, 3.5, 7.0]:
		make_pier(Vector3(x * width / WIDTH, 0, back + 0.13), 3.62, 0.62, true)
	for z in [-4.76, -0.88, 3.75]:
		make_pier(Vector3(left + 0.17, 0, z * depth / DEPTH), 3.52, 0.57, true)
	make_arch(exit_arch_position, 1.43, 1.64, 0.0, true)
	box(Vector3(0, -0.37, back - 0.98), Vector3(2.7, 0.74, 2.12), trim, true)
	for side in [-1, 1]:
		var x: = float(side) * 1.36
		box(Vector3(x, 0.7, back - 0.93), Vector3(0.24, 1.4, 2.12), stone, true)
	box(Vector3(0, 1.15, back - 1.93), Vector3(2.7, 2.3, 0.25), stone, true)
	make_reward_chest()
	make_rail(layout_point(Vector3(-7.0, 0, 5.03)), layout_point(Vector3(7.05, 0, 5.03)))
	make_rail(layout_point(Vector3(7.05, 0, -4.82)), layout_point(Vector3(7.05, 0, 5.03)))
	for pos in [Vector3(6.93, -1.5, 4.9), Vector3(-4.45, -1.5, 4.9), Vector3(1.86, -1.5, 4.9)]:
		make_pier(layout_point(pos), 1.62, 0.78, false)

	make_brazier(layout_point(Vector3(-5.52, 0, -3.52)), 0.0)
	make_brazier(layout_point(Vector3(4.34, 0, -3.9)), 1.2)
	make_brazier(layout_point(Vector3(-4.75, 0, 3.95)), 2.7)
	make_brazier(layout_point(Vector3(5.86, 0, 3.88)), 4.5)
	make_wall_hanging(Vector3(-2.6, 2.08, back + 0.3), 0.0)
	make_wall_hanging(Vector3(5.68, 2.05, back + 0.3), 0.0)
	make_wall_hanging(Vector3(left + 0.32, 2.11, 2.78), PI * 0.5)
	make_crystal_cluster(layout_point(Vector3(-5.83, 0, 4.35)))
	make_crystal_cluster(layout_point(Vector3(6.35, 0, 1.76)))
	make_crystal_cluster(layout_point(Vector3(-2.55, -1.2, 6.36)))
	make_crystal_cluster(layout_point(Vector3(6.38, -1.45, 6.02)))
	for x in [-5.9, -0.9, 3.6, 6.85]:
		var pier: = Vector3(x * width / WIDTH, -3.3, depth * 0.5 - 0.36)
		make_pier(pier, 2.74, 0.69, false)
	var rift: = OmniLight3D.new()
	rift.position = layout_point(Vector3(1.9, -0.45, 6.65))
	rift.light_color = Color("7f45ff")
	rift.light_energy = 2.7
	rift.omni_range = 7.6
	add_child(rift)
	if hall_variant:
		for pier in HALL_PIERS:
			make_pier(pier, 2.0, 0.9, true)
		make_brazier(Vector3(-1.7, 0, -4.9), 1.6)
		make_brazier(Vector3(3.1, 0, 3.8), 3.4)

func make_cell_gallery(left: float, back: float):
	var wall_start: = back
	for center_value in CELL_BAYS:
		var center: float = center_value * arena_size.y / DEPTH
		var edge: = center - CELL_BAY_HALF_WIDTH
		make_gallery_partition(left, wall_start, edge)
		make_cell(left, center)
		wall_start = center + CELL_BAY_HALF_WIDTH
	make_gallery_partition(left, wall_start, arena_size.y * 0.5)

func make_gallery_partition(left: float, start: float, end: float):
	box(Vector3(left, 1.65, (start + end) * 0.5), Vector3(0.48, 3.3, end - start), stone, true)

func make_cell(left: float, at_z: float):
	var width: = CELL_BAY_HALF_WIDTH * 2.0
	var recess: = 1.9
	var back_x: = left - recess
	box(Vector3(back_x, 1.48, at_z), Vector3(0.4, 3.2, width + 0.42), trim, true)
	box(Vector3(left - recess * 0.5, -0.24, at_z), Vector3(recess, 0.38, width + 0.39), trim, true)
	for offset in [ - CELL_BAY_HALF_WIDTH, CELL_BAY_HALF_WIDTH]:
		box(Vector3(left - recess * 0.5, 1.44, at_z + offset), Vector3(recess, 3.05, 0.36), stone, true)
	box(Vector3(left - 0.5, 2.9, at_z), Vector3(1.31, 0.65, width), stone)
	box(Vector3(back_x + 0.56, 0.26, at_z + 0.41), Vector3(0.82, 0.52, 0.41), trim)
	var lock: = make_arch(Vector3(left + 0.21, 0, at_z), 0.92, 1.09, PI * 0.5)
	lock.name = "SideCellGate"
	var lamp: = OmniLight3D.new()
	lamp.position = Vector3(left - 1.21, 0.67, at_z + 0.17)
	lamp.light_color = Color("a784ff")
	lamp.light_energy = 0.74
	lamp.omni_range = 2.94
	lamp.shadow_enabled = true
	lamp.shadow_opacity = 0.72
	add_child(lamp)

func make_wall_hanging(at: Vector3, heading: float):
	var banner: = make_atlas_sprite(TORCH_ART, Vector2i(1, 0), 2.07)
	banner.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	banner.rotation.y = heading
	banner.position = at
	banner.alpha_scissor_threshold = 0.35
	add_child(banner)

func make_crystal_cluster(at: Vector3):
	for i in range(4):
		var height: = [0.49, 0.78, 0.36, 0.4][i] as float
		var fragment: = CylinderMesh.new()
		fragment.top_radius = 0.018
		fragment.bottom_radius = 0.11 + height * 0.05
		fragment.height = height
		fragment.radial_segments = 5
		var piece: = MeshInstance3D.new()
		piece.mesh = fragment
		piece.material_override = crystal_material
		piece.rotation = Vector3(0.12 * i, 1.3 * i, -0.21 + i * 0.15)
		piece.position = at + Vector3((i - 1.5) * 0.13, height * 0.5, sin(i * 2.1) * 0.16)
		add_child(piece)
	for offset in [Vector3(-0.21, 0.06, 0.19), Vector3(0.23, 0.055, -0.17)]:
		var chip: = box(at + offset, Vector3(0.24, 0.15, 0.18), trim)
		chip.rotation.y = 0.3 + offset.x * 3.0

func make_pier(pos: Vector3, height: float, width: float, solid: bool, parent: Node3D = null):
	box(pos + Vector3.UP * height * 0.5, Vector3(width, height, width), stone, solid, parent)
	box(pos + Vector3.UP * 0.15, Vector3(width + 0.18, 0.3, width + 0.18), trim, false, parent)
	box(pos + Vector3.UP * (height - 0.16), Vector3(width + 0.13, 0.25, width + 0.13), trim, false, parent)
	box(pos + Vector3.UP * height, Vector3(width + 0.27, 0.13, width + 0.27), stone, false, parent)

func make_arch(center: Vector3, radius: float, spring: float, heading: float = 0.0, is_exit: bool = false) -> Node3D:
	var assembly: = Node3D.new()
	assembly.position = center
	assembly.rotation.y = heading
	add_child(assembly)
	var end_width: = 0.38
	for side in [-1, 1]:
		make_pier(Vector3(side * (radius + end_width * 0.5), 0, 0), spring, end_width, true, assembly)
	for i in range(16):
		var x1: = - cos(float(i) * PI / 16.0) * radius
		var x2: = - cos(float(i + 1) * PI / 16.0) * radius
		var a: = Vector2(x1, arch_height(x1, radius, spring))
		var b: = Vector2(x2, arch_height(x2, radius, spring))
		var centerline: = a.lerp(b, 0.5)
		var wedge: = box(Vector3(centerline.x, centerline.y, 0), Vector3(a.distance_to(b) + 0.12, 0.37, 0.63), stone, false, assembly)
		wedge.rotation.z = (b - a).angle()
	var bars: = assembly
	if is_exit:
		exit_gate = Node3D.new()
		assembly.add_child(exit_gate)
		bars = exit_gate
	for i in range(-5, 6):
		var x: = i * radius / 5.5
		var height: = arch_height(x, radius, spring) - 0.11
		box(Vector3(x, height * 0.5, -0.16), Vector3(0.065, height, 0.07), iron, false, bars)
	for y in [0.43, spring * 0.75, spring + 0.19]:
		box(Vector3(0, y, -0.16), Vector3(radius * 1.91, 0.11, 0.14), iron, false, bars)
	box(Vector3(0, spring * 0.76, -0.04), Vector3(0.29, 0.32, 0.08), bronze, false, bars)
	box(Vector3.UP * 1.4, Vector3(radius * 2, 2.8, 0.09), null, true, bars).visible = false
	return assembly

func make_reward_chest():
	reward_chest = Node3D.new()
	reward_chest.position = chest_position
	add_child(reward_chest)
	box(Vector3(0, 0.23, 0), Vector3(1.12, 0.45, 0.66), iron, false, reward_chest)
	chest_lid = Node3D.new()
	chest_lid.position = Vector3(0, 0.46, -0.34)
	reward_chest.add_child(chest_lid)
	box(Vector3(0, 0.09, 0.34), Vector3(1.17, 0.2, 0.71), iron, false, chest_lid)
	for x in [-0.43, 0.43]:
		box(Vector3(x, 0.2, 0.34), Vector3(0.09, 0.04, 0.73), bronze, false, chest_lid)
		box(Vector3(x, 0.23, 0.34), Vector3(0.09, 0.45, 0.04), bronze, false, reward_chest)
	box(Vector3(0, 0.45, 0.35), Vector3(0.2, 0.22, 0.07), bronze, false, reward_chest)
	var beacon: = OmniLight3D.new()
	beacon.position = Vector3.UP * 0.85
	beacon.light_color = Color("ffcf79")
	beacon.light_energy = 1.4
	beacon.omni_range = 2.5
	reward_chest.add_child(beacon)
	reward_chest.hide()

func near_reward() -> bool:
	var offset: = mage.position - chest_position
	return Vector2(offset.x, offset.z).length_squared() <= 1.65 * 1.65

func collect_reward():
	if not arena_cleared or reward_collected or finished or not near_reward():
		return
	reward_collected = true
	chest_lid.rotation.x = -0.83
	gate_animation = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	gate_animation.tween_property(exit_gate, "position:y", 3.3, 0.85)

func arch_height(x: float, radius: float, spring: float) -> float:
	return spring + sqrt(maxf(0.0, 1.0 - absf(x) / radius)) * 1.53

func make_rail(from: Vector3, to: Vector3):
	var length: = from.distance_to(to)
	var along: = (to - from).normalized()
	var angle: = atan2( - along.z, along.x)
	var center: = (from + to) * 0.5
	var base: = box(center + Vector3.UP * 0.19, Vector3(length, 0.4, 0.37), trim, true)
	base.rotation.y = angle
	for y in [0.51, 1.03]:
		var rod: = box(center + Vector3.UP * y, Vector3(length, 0.092, 0.07), iron)
		rod.rotation.y = angle
	for ii in range(floori(length / 0.38) + 1):
		var position: = from + along * (ii * 0.38)
		box(position + Vector3.UP * 0.8, Vector3(0.07, 0.75, 0.07), iron)
		var point: = box(position + Vector3.UP * 1.19, Vector3(0.093, 0.093, 0.07), bronze)
		point.rotation.z = PI / 4.0
	var pier_count: = ceili(length / 2.9)
	for i in range(pier_count + 1):
		if from.x == to.x and i == pier_count:
			continue
		make_pier(from.lerp(to, float(i) / pier_count), 1.36, 0.46, true)

func make_atlas_sprite(texture: Texture2D, cell: Vector2i, world_size: float) -> Sprite3D:
	var sprite: = Sprite3D.new()
	sprite.texture = texture
	sprite.region_enabled = true
	var unit: = texture.get_size() * 0.5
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
	var bowl: = CylinderMesh.new()
	bowl.top_radius = 0.38
	bowl.bottom_radius = 0.22
	bowl.height = 0.23
	var cup: = MeshInstance3D.new()
	cup.position = at + Vector3.UP * 1.04
	cup.mesh = bowl
	cup.material_override = bronze
	add_child(cup)
	var flame: = make_atlas_sprite(TORCH_ART, Vector2i.ZERO, 0.83)
	flame.region_rect = Rect2(253, 1, 186, 200)
	flame.pixel_size = 0.83 / 200.0
	flame.position = at + Vector3.UP * 1.51
	flame.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.shaded = false
	add_child(flame)
	var light: = OmniLight3D.new()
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
	mage.floor_snap_length = 0.2
	add_child(mage)
	var bounds: = CollisionShape3D.new()
	var capsule: = CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.58
	bounds.shape = capsule
	bounds.position.y = 0.8
	mage.add_child(bounds)
	mage_art = make_atlas_sprite(MAGE_ART, Vector2i.ZERO, 2.24)
	mage_art.shaded = false
	mage_art.position.y = 1.13
	mage.add_child(mage_art)

func start_wave():
	next_wave_in = -1.0
	for entry in encounter_waves[wave]:
		var kind: Enemy.Style = entry.kind
		var cell: = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 0)][kind] as Vector2i
		var size: float = [1.75, 2.25, 1.59, 2.72][kind]
		var sprite: = make_atlas_sprite(ENEMY_ART, cell, size)
		sprite.position.y = size * 0.52
		sprite.shaded = false
		var enemy: = Enemy.new()
		enemy.position = entry.p
		enemy.configure(kind, sprite)
		add_child(enemy)
		enemies.append(enemy)
		if kind == Enemy.Style.WARDEN:
			warden = enemy

func reset_fight():
	for enemy in enemies:
		enemy.collision_layer = 0
		enemy.queue_free()
	enemies.clear()
	warden = null
	dash_requested = false
	dash_left = 0.0
	dash_wait = 0.0
	last_direction = Vector2.DOWN
	mage.position = spawn_point
	mage.velocity = Vector3.ZERO
	mage_art.modulate = Color.WHITE
	result_label.hide()
	wave = 0
	max_health = BASE_HEALTH
	player_health = max_health
	mana_regeneration = MANA_REGEN
	spell_damage_multiplier = 1.0
	choosing_boon = false
	boon_panel.hide()
	boon_label.hide()
	kills = 0
	spell_cooldowns.fill(0.0)
	mana = MAX_MANA
	active_spell = Spell.STORM
	arcane_target = null
	aim_notice_left = 0.0
	aim_marker.hide()
	combo_notice_left = 0.0
	combo_label.hide()
	hit_flash = 0.0
	cast_left = 0.0
	automatic_windup = false
	finished = false
	arena_cleared = false
	reward_collected = false
	reward_chest.hide()
	chest_lid.rotation.x = 0.0
	if gate_animation and gate_animation.is_valid():
		gate_animation.kill()
	exit_gate.position.y = 0.0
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
	spell_ring.rotation.x = - PI * 0.5
	spell_ring.hide()
	add_child(spell_ring)
	spell_bolt = make_atlas_sprite(STORM_ART, Vector2i(1, 0), 2.55)
	spell_bolt.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	spell_bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spell_bolt.shaded = false
	spell_bolt.hide()
	add_child(spell_bolt)
	for echo in range(2):
		var bolt: = spell_bolt.duplicate() as Sprite3D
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
	var mote: = SphereMesh.new()
	mote.radius = 0.083
	mote.height = 0.166
	staff_charge.mesh = mote
	var energy: = StandardMaterial3D.new()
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

func make_aim_marker():
	var ring: = TorusMesh.new()
	ring.inner_radius = 0.29
	ring.outer_radius = 0.35
	ring.rings = 24
	ring.ring_segments = 8
	aim_material = StandardMaterial3D.new()
	aim_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	aim_marker = MeshInstance3D.new()
	aim_marker.mesh = ring
	aim_marker.material_override = aim_material
	aim_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(aim_marker)
	aim_marker.hide()

func aim_floor_point() -> Variant:
	if not get_viewport().get_visible_rect().has_point(aim_pointer):
		return null
	return Plane(Vector3.UP, 0.0).intersects_ray(
		camera.project_ray_origin(aim_pointer), camera.project_ray_normal(aim_pointer)
	)

func aim_is_valid(point: Vector3) -> bool:
	var offset: = Vector2(point.x - mage.position.x, point.z - mage.position.z)
	return absf(point.x) < arena_size.x * 0.5 - 0.3 and absf(point.z) < arena_size.y * 0.5 - 0.3 and offset.length_squared() <= MANUAL_CAST_RANGE * MANUAL_CAST_RANGE

func nearest_enemy(point: Vector3) -> Enemy:
	var nearest: Enemy
	var best_distance: = INF
	for enemy in enemies:
		var offset: = Vector2(point.x - enemy.position.x, point.z - enemy.position.z)
		var distance: = offset.length_squared()
		if distance < best_distance:
			nearest = enemy
			best_distance = distance
	return nearest

func reject_aim(message: String):
	aim_notice = message
	aim_notice_left = 1.25

func update_aim_marker(dt: float):
	aim_notice_left = maxf(0.0, aim_notice_left - dt)
	var aiming: = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not choosing_boon and not finished and not enemies.is_empty()
	aim_marker.hide()
	aim_label.visible = aiming
	if not aiming:
		aim_notice_left = 0.0
		return
	var floor_point: Variant = aim_floor_point()
	var in_room: = floor_point is Vector3 and absf(floor_point.x) < arena_size.x * 0.5 and absf(floor_point.z) < arena_size.y * 0.5
	if in_room:
		aim_marker.position = floor_point + Vector3.UP * 0.07
		aim_material.albedo_color = Color("c6a1ff") if aim_is_valid(floor_point) else Color("f39091")
		aim_marker.show()
	if aim_notice_left > 0.0:
		aim_label.text = aim_notice
	else:
		aim_label.text = "수동 조준  ·  주문 키로 시전" if in_room and aim_is_valid(floor_point) else "사거리 안의 바닥을 조준하세요"

func spell_ready(spell: Spell) -> bool:
	return spell_cooldowns[spell] <= 0.0 and mana >= float(SPELLS[spell].mana)

func try_auto_cast():
	if not auto_cast or cast_left > 0.0 or dash_left > 0.0 or enemies.is_empty() or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		return
	var closest: = nearest_enemy(mage.position)
	if not aim_is_valid(closest.position):
		return
	var chilled: Enemy
	var marked: Enemy
	for enemy in enemies:
		if not aim_is_valid(enemy.position):
			continue
		if chilled == null and enemy.chill > 0.0:
			chilled = enemy
		if marked == null and enemy.void_mark > 0.0:
			marked = enemy
	if chilled != null and spell_ready(Spell.ARCANE):
		launch_spell(Spell.ARCANE, chilled)
		return
	if marked != null and spell_ready(Spell.STORM):
		launch_spell(Spell.STORM, marked)
		return

	var grouped: = 0
	for enemy in enemies:
		var separation: = Vector2(enemy.position.x - closest.position.x, enemy.position.z - closest.position.z)
		if separation.length_squared() <= float(SPELLS[Spell.FROST].radius) ** 2:
			grouped += 1
	if grouped >= 3 and spell_ready(Spell.VOID) and mana >= float(SPELLS[Spell.VOID].mana) + float(SPELLS[Spell.STORM].mana):
		launch_spell(Spell.VOID, closest)
	elif grouped >= 2 and spell_ready(Spell.FROST) and mana >= float(SPELLS[Spell.FROST].mana) + float(SPELLS[Spell.ARCANE].mana):
		launch_spell(Spell.FROST, closest)
	elif spell_ready(Spell.ARCANE):
		launch_spell(Spell.ARCANE, closest)
	elif spell_ready(Spell.STORM):
		launch_spell(Spell.STORM, closest)

func launch_spell(spell: Spell = Spell.STORM, auto_target: Enemy = null):
	var data: Dictionary = SPELLS[spell]
	if finished or choosing_boon or dash_left > 0.0 or cast_left > 0.0 or not spell_ready(spell) or enemies.is_empty():
		return
	var spot: Vector3
	var target: Enemy
	if auto_target != null:
		target = auto_target
		spot = target.position
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		var floor_point: Variant = aim_floor_point()
		if not floor_point is Vector3 or not aim_is_valid(floor_point):
			reject_aim("사거리 안의 바닥을 조준하세요")
			return
		spot = floor_point
		if spell == Spell.ARCANE:
			target = nearest_enemy(spot)
			var offset: = Vector2(target.position.x - spot.x, target.position.z - spot.z)
			if offset.length_squared() > ARCANE_LOCK_RADIUS * ARCANE_LOCK_RADIUS or not aim_is_valid(target.position):
				reject_aim("비전 화살은 적의 발밑을 조준하세요")
				return
			spot = target.position
	else:
		target = nearest_enemy(mage.position)
		spot = target.position
	aim_notice_left = 0.0
	spot.y = 0.06
	facing_left = camera.unproject_position(spot).x < camera.unproject_position(mage.position).x
	cast_left = CAST_DURATION
	automatic_windup = auto_target != null
	active_spell = spell
	arcane_target = target if spell == Spell.ARCANE else null
	mana -= data.mana
	spell_cooldowns[spell] = data.cooldown
	hide_lightning()
	spell_light.light_color = data.tint
	staff_light.light_color = data.tint
	spell_core.modulate = Color.WHITE if spell == Spell.STORM else data.tint
	spell_ring.modulate = spell_core.modulate
	cast_resolved = false
	spell_ring.position = spot
	spell_core.position = spot + Vector3(0.28, 1.04, 0.42)
	spell_light.position = spot + Vector3.UP * 1.4
	spell_bolt.position = spot + Vector3(0.7, 2.5, 0.5)
	staff_charge.show()
	staff_light.show()
	spell_bolt.visible = spell == Spell.STORM
	spell_ring.show()
	spell_core.visible = spell != Spell.FROST
	spell_light.show()

func resolve_spell():
	cast_resolved = true
	floor_arc_left = FLOOR_ARC_LIFETIME
	var data: Dictionary = SPELLS[active_spell]
	var combo_hits: = 0
	var combo_name: = ""
	var combo_color: = Color.WHITE
	for i in range(enemies.size() - 1, -1, -1):
		var enemy: = enemies[i]
		var distance: = Vector2(enemy.position.x - spell_ring.position.x, enemy.position.z - spell_ring.position.z).length()
		if distance > data.radius:
			continue
		var amount: int = data.damage
		var combo: = ""
		match active_spell:
			Spell.ARCANE:
				if enemy.chill > 0.0:
					enemy.chill = 0.0
					amount += SHATTER_DAMAGE
					combo = "서리 파쇄"
					combo_color = Color("9ce9ff")
			Spell.FROST:
				enemy.chill = 2.0
			Spell.STORM:
				if distance < 0.82:
					amount += 11
				if enemy.void_mark > 0.0:
					enemy.void_mark = 0.0
					amount += SURGE_DAMAGE
					combo = "공허 전도"
					combo_color = Color("e5a9ff")
			Spell.VOID:
				enemy.void_mark = VOID_MARK_DURATION
				enemy.pull_toward(spell_ring.position)
		if not combo.is_empty():
			combo_name = combo
			combo_hits += 1
		amount = roundi(amount * spell_damage_multiplier)
		if enemy.style == Enemy.Style.WARDEN and enemy.follow_through > 0.0:
			amount = roundi(amount * 1.5)
		var number_position: = enemy.position + Vector3.UP * (enemy.base_height * 2.0 + 0.36)
		if combo.is_empty():
			add_damage_number(number_position, amount)
		else:
			add_damage_number(number_position, amount, combo_color)
		if enemy.receive_damage(amount, mage.position):
			enemies.remove_at(i)
			kills += 1
			enemy.collision_layer = 0
			enemy.collision_mask = 0
			enemy.warning.hide()
			var dissolve: = enemy.create_tween().set_parallel()
			dissolve.tween_property(enemy.visual, "scale", Vector3.ONE * 0.68, 0.19)
			dissolve.tween_property(enemy.visual, "modulate", Color(0.6, 0.35, 0.76, 0), 0.19)
			dissolve.chain().tween_callback(enemy.queue_free)
	if combo_hits > 0:
		combo_label.text = "%s  ·  %d명 적중" % [combo_name, combo_hits]
		combo_label.add_theme_color_override("font_color", combo_color)
		combo_notice_left = 1.5
		combo_label.show()
	if enemies.is_empty():
		next_wave_in = 1.3

func update_fight(dt: float):
	for i in range(spell_cooldowns.size()):
		spell_cooldowns[i] = maxf(0.0, spell_cooldowns[i] - dt)
	mana = minf(MAX_MANA, mana + dt * mana_regeneration)
	hit_flash = maxf(0.0, hit_flash - dt)
	mage_art.modulate = Color.WHITE.lerp(Color("f9798e"), hit_flash / 0.2)
	if cast_left > 0.0:
		cast_left = maxf(0.0, cast_left - dt)
		var phase: = 1.0 - cast_left / CAST_DURATION
		update_staff_charge(phase)
		if is_instance_valid(arcane_target) and not cast_resolved:
			spell_ring.position = Vector3(arcane_target.position.x, 0.06, arcane_target.position.z)
			spell_core.position = spell_ring.position + Vector3(0.28, 1.04, 0.42)
			spell_light.position = spell_ring.position + Vector3.UP * 1.4
		if phase >= CAST_RELEASE + 0.06 and not cast_resolved:
			resolve_spell()
		if active_spell == Spell.STORM:
			update_storm(phase, dt)
		else:
			update_spell_effect(phase, dt)
		if cast_left <= 0.0:
			spell_core.hide()
			spell_ring.hide()
			spell_bolt.hide()
			for bolt in trailing_bolts: bolt.hide()
			spell_light.hide()
			staff_charge.hide()
			staff_light.hide()
	floor_arc_left = maxf(0.0, floor_arc_left - dt)
	if active_spell == Spell.STORM:
		draw_lightning()
	else:
		draw_spell_impact()
	if next_wave_in >= 0.0:
		next_wave_in -= dt
		if next_wave_in <= 0.0:
			wave += 1
			if wave >= encounter_waves.size():
				next_wave_in = -1.0
				arena_cleared = true
				reward_chest.show()
			else:
				next_wave_in = -1.0
				choosing_boon = true
				boon_panel.show()
				first_boon_button.grab_focus()
	var incoming: = 0
	for enemy in enemies:
		incoming += enemy.advance(dt, mage, camera)
	if incoming > 0 and hit_flash <= 0.0 and dash_left <= 0.0:
		player_health = maxi(0, player_health - incoming)
		hit_flash = 0.2
		if player_health == 0:
			end_fight(false)

func choose_boon(choice: int):
	if not choosing_boon or choice < 0 or choice >= BOONS.size():
		return
	choosing_boon = false
	boon_panel.hide()
	match choice:
		Boon.VITALITY:
			max_health += 25
			player_health = mini(max_health, player_health + 45)
		Boon.FOCUS:
			mana = minf(MAX_MANA, mana + 35.0)
			mana_regeneration = MANA_REGEN * 1.5
		Boon.POWER:
			spell_damage_multiplier *= 1.2
	boon_label.text = BOONS[choice].name
	boon_label.add_theme_color_override("font_color", BOONS[choice].tint)
	boon_label.show()
	start_wave()

func hide_lightning():
	spell_bolt.hide()
	for bolt in trailing_bolts: bolt.hide()
	floor_arc_left = 0.0
	lightning_lines.clear_surfaces()

func update_storm(phase: float, dt: float):
	var impact: = CAST_RELEASE + 0.06
	var spot: = spell_ring.position
	var eye: = smoothstep(CAST_RELEASE, 0.43, phase) * (1.0 - smoothstep(0.66, 1.0, phase))
	var pulse: = exp( - pow((phase - impact) / 0.085, 2.0))
	spell_core.modulate.a = eye
	spell_ring.modulate.a = eye * 0.76
	spell_ring.rotate_object_local(Vector3(0, 0, 1), dt * 1.7)
	spell_ring.scale = Vector3.ONE * (0.57 + phase * 0.81)
	spell_core.scale = Vector3.ONE * (0.69 + phase * 0.5)
	spell_light.light_energy = eye * 2.25 + pulse * 3.65
	for i in range(LIGHTNING_SITES.size()):
		var bolt: = spell_bolt if i == 0 else trailing_bolts[i - 1]
		var flight: = clampf((phase - 0.13 - i * 0.08) / 0.26, 0.0, 1.0)
		bolt.visible = flight > 0.0 and flight < 1.0
		bolt.position = spot + LIGHTNING_SITES[i] + Vector3(0.8 + i * 0.19, 3.9 + i * 0.3, 0.73) * (1.0 - flight) + Vector3.UP * 0.63
		bolt.modulate = Color(LIGHTNING_WHITE, sin(flight * PI) * (1.0 if i == 0 else 0.65))

func update_spell_effect(phase: float, dt: float):
	var pulse: = smoothstep(0.12, 0.34, phase) * (1.0 - smoothstep(0.49, 1.0, phase))
	var radius: float = SPELLS[active_spell].radius
	spell_core.modulate.a = pulse
	spell_ring.modulate.a = pulse * 0.8
	spell_ring.scale = Vector3.ONE * radius * (0.23 + phase * 0.4)
	spell_ring.rotate_object_local(Vector3.BACK, dt * (4.0 if active_spell == Spell.VOID else 1.0))
	spell_core.scale = Vector3.ONE * (0.42 + pulse * 0.35)
	spell_light.light_energy = pulse * (7.8 if active_spell == Spell.VOID else 4.8)

func draw_spell_impact():
	lightning_lines.clear_surfaces()
	var data: Dictionary = SPELLS[active_spell]
	var tint: Color = data.tint
	var center: = spell_ring.position
	if active_spell == Spell.ARCANE:
		var phase: = (1.0 - cast_left / CAST_DURATION)
		var flight: = smoothstep(0.17, 0.34, phase)
		if flight > 0.0 and phase < 0.46:
			var destination: = center + Vector3.UP * 0.9
			var nose: = staff_charge.position.lerp(destination, flight)
			var tail: = staff_charge.position.lerp(destination, maxf(0.0, flight - 0.28))
			lightning_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES, lightning_material)
			lightning_segment(tail, nose, 0.09, Color(tint, 0.6))
			lightning_segment(tail, nose, 0.026, Color.WHITE)
			lightning_lines.surface_end()
		return
	if floor_arc_left <= 0.0:
		return
	var age: = 1.0 - floor_arc_left / FLOOR_ARC_LIFETIME
	var fade: = pow(1.0 - age, 1.6)
	var radius: float = data.radius
	lightning_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES, lightning_material)
	for i in range(12):
		var angle: = i * TAU / 12.0
		var outward: = Vector3(cos(angle), 0, sin(angle))
		if active_spell == Spell.FROST:
			var base: = center + outward * radius * (0.35 + (i % 3) * 0.18)
			var tip: = base + outward * age * 0.42 + Vector3.UP * (0.45 + 0.45 * (i % 3))
			lightning_segment(base, tip, 0.11 * fade, Color(tint, fade * 0.8))
			lightning_segment(base, tip, 0.028 * fade, Color(Color.WHITE, fade))
	if active_spell == Spell.VOID:
		draw_void_vortex(center, radius, age, fade)
	lightning_lines.surface_end()

func draw_void_vortex(center: Vector3, radius: float, age: float, fade: float):
	for arm in range(3):
		var previous: = Vector3.ZERO
		for i in range(25):
			var progress: = float(i) / 24.0
			var angle: = TAU * (arm / 3.0 + progress * 0.85 + age * 0.7)
			var reach: = lerpf(radius * 0.9, 0.24, progress) * (1.0 - age * 0.24)
			var point: = center + Vector3(cos(angle) * reach, 0.08 + 0.68 * pow(progress, 3.0), sin(angle) * reach)
			if i > 0:
				var strength: = fade * (0.27 + sin(progress * PI) * 0.7)
				lightning_segment(previous, point, 0.067, Color("8a39ff", strength * 0.56))
				lightning_segment(previous, point, 0.018, Color("f3cfff", strength))
			previous = point
	for i in range(5):
		var flight: = clampf(age * 2.9 - i * 0.14, 0.0, 1.0)
		if flight <= 0.0 or flight >= 1.0:
			continue
		var angle: = i * TAU / 5.0
		var ground: = center + Vector3(cos(angle), 0.1, sin(angle)) * radius * 0.7
		var direction: = Vector3(0.77 + i * 0.07, 4.6, 0.35)
		var nose: = ground + direction * (1.0 - flight)
		var tail: = nose + direction * 0.37
		var strength: = sin(flight * PI) * fade
		lightning_segment(nose, tail, 0.14, Color("ac60ff", strength * 0.56))
		lightning_segment(nose, tail, 0.036, Color("f5d6ff", strength))

func draw_lightning():
	lightning_lines.clear_surfaces()
	var phase: = 1.0 - cast_left / CAST_DURATION
	var link: = smoothstep(0.24, 0.32, phase) * (1.0 - smoothstep(0.39, 0.54, phase)) if cast_left > 0.0 else 0.0
	if link <= 0.001 and floor_arc_left <= 0.0:
		return
	var spot: = spell_ring.position
	lightning_lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES, lightning_material)
	if link > 0.001:
		var start: = staff_charge.position
		var finish: = spot + Vector3.UP * 0.86
		var from: = start
		for i in range(1, 10):
			var f: = i / 9.0
			var shift: = sin(f * PI) * (0.09 + link * 0.07)
			var to: = start.lerp(finish, f) + Vector3(0, sin(f * 17.0 + clock * 35.0), cos(f * 24.0 - clock * 29.0)) * shift
			lightning_segment(from, to, 0.058, Color(LIGHTNING_PURPLE, link * 0.42))
			lightning_segment(from, to, 0.018, Color(LIGHTNING_WHITE, link * 0.85))
			from = to
	if floor_arc_left > 0.0:
		var age: = 1.0 - floor_arc_left / FLOOR_ARC_LIFETIME
		var fade: = pow(1.0 - age, 1.8)
		for i in range(7):
			var angle: = i * TAU / 7.0 + 0.24
			var ray: = Vector3(sin(angle), 0, cos(angle))
			var spur: = Vector3( - ray.z, 0, ray.x)
			var root: = spot + ray * 0.13
			var reach: = (0.64 + 0.48 * absf(sin(i * 3.1 + 0.71))) * (0.73 + age * 0.37)
			var elbow: = root + ray * reach * 0.46 + spur * (0.13 if i % 2 == 0 else -0.15)
			var tip: = root + ray * reach
			lightning_segment(root, elbow, 0.05, Color(LIGHTNING_PURPLE, fade * 0.76))
			lightning_segment(root, elbow, 0.013, Color(LIGHTNING_WHITE, fade * 0.89))
			lightning_segment(elbow, tip, 0.018, Color(LIGHTNING_PURPLE, fade * 0.79))
			lightning_segment(elbow, elbow + (ray + spur * 0.68) * reach * 0.35, 0.011, Color(LIGHTNING_WHITE, fade * 0.62))
			if age < 0.7:
				var lift: = sin(age / 0.7 * PI)
				var spark: = spot + ray * (0.36 + age * reach) + Vector3.UP * (0.13 + lift * (0.38 + i % 3 * 0.21))
				lightning_segment(spark, spark - ray * 0.15 - Vector3.UP * 0.15, 0.014, Color(LIGHTNING_WHITE, fade * 0.76))
	lightning_lines.surface_end()

func lightning_segment(from: Vector3, to: Vector3, width: float, tint: Color):
	var across: = (to - from).cross(camera.global_basis.z).normalized() * width
	var a: = from - across
	var b: = from + across
	var c: = to + across
	var d: = to - across
	for vertex in [a, b, c, a, c, d]:
		lightning_lines.surface_set_color(tint)
		lightning_lines.surface_add_vertex(vertex)
func end_fight(won: bool):
	if finished:
		return
	finished = true
	dash_left = 0.0
	dash_requested = false
	cast_left = 0.0
	next_wave_in = -1.0
	for enemy in enemies:
		enemy.warning.hide()
	spell_ring.hide()
	spell_core.hide()
	hide_lightning()
	spell_light.hide()
	staff_charge.hide()
	staff_light.hide()
	result_label.text = "탈출 성공  ·  R 다시 시작" if won else "쓰러졌습니다  ·  R 다시 시작"
	result_label.show()

func update_camera(dt: float):
	var desired: = mage.position * (0.72 if hall_variant else 0.46) + Vector3(0.15, 0.62, -0.32)
	camera_focus = camera_focus.lerp(desired, minf(1.0, dt * 5.0))
	camera.position = camera_focus + CAMERA_OFFSET
	camera.look_at(camera_focus)

func add_damage_number(where: Vector3, damage: int, tint: Color = Color("ffe2b5")):
	var label: = Label3D.new()
	label.text = str(damage)
	label.font = combat_font
	label.font_size = 45
	label.outline_size = 8
	label.pixel_size = 0.008
	label.modulate = tint
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = where
	add_child(label)
	var rise: = label.create_tween().set_parallel()
	rise.tween_property(label, "position", where + Vector3(0.16, 0.72, 0), 0.54).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	rise.tween_property(label, "modulate:a", 0.0, 0.33).set_delay(0.21)
	rise.chain().tween_callback(label.queue_free)

func update_staff_charge(phase: float):
	var intensity: = smoothstep(0.0, CAST_RELEASE, phase) * (1.0 - smoothstep(CAST_RELEASE, CAST_RECOVERY, phase))
	var right: = camera.global_basis.x * (-1.0 if facing_left else 1.0)
	var offset: = -0.39 if phase < CAST_RELEASE else 1.04
	staff_charge.position = mage.position + right * offset + Vector3.UP * (2.02 if phase < CAST_RELEASE else 1.76)
	staff_charge.scale = Vector3.ONE * maxf(0.01, intensity)
	staff_charge.visible = intensity > 0.04
	staff_light.position = staff_charge.position
	staff_light.light_energy = intensity * 1.15

func update_mage_sprite(dt: float):
	var art: = MAGE_ART
	var pose: = Vector2i.ZERO
	var height: = 1.13
	var tilt: = 0.0
	var size: = Vector3.ONE
	if stride_blend > 0.2:
		pose = Vector2i(1, 0) if sin(walking * 5.2) >= 0.0 else Vector2i(0, 1)
		height += absf(sin(walking * 5.2)) * 0.048 * stride_blend
		tilt = 0.05 * stride_blend
	if cast_left > 0.0:
		var phase: = 1.0 - cast_left / CAST_DURATION
		if phase < 0.82:
			art = MAGE_COMBAT_ART
			pose = Vector2i(0, 0) if phase < CAST_RELEASE else (Vector2i(1, 0) if phase < CAST_RECOVERY else Vector2i(0, 1))
			tilt = lerpf(-0.065, 0.085, smoothstep(0.15, 0.36, phase)) * (1.0 - smoothstep(0.54, 0.86, phase))
			height = 1.1 + 0.033 * sin(phase * PI)
			size = Vector3.ONE.lerp(Vector3(1.035, 0.985, 1), sin(phase * PI))
	if hit_flash > 0.068:
		art = MAGE_COMBAT_ART
		pose = Vector2i.ONE
		tilt = -0.15 * hit_flash / 0.2
		height = 1.13
	var unit: = art.get_size() * 0.5
	mage_art.texture = art
	mage_art.pixel_size = 2.24 / unit.y
	mage_art.region_rect = MAGE_COMBAT_REGIONS[pose.y * 2 + pose.x] if art == MAGE_COMBAT_ART else Rect2(Vector2(pose) * unit, unit)
	mage_art.flip_h = facing_left
	var blend: = minf(1.0, dt * 17.0)
	mage_art.position.y = lerpf(mage_art.position.y, height, blend)
	mage_art.rotation.z = lerpf(mage_art.rotation.z, tilt * (-1.0 if facing_left else 1.0), blend)
	mage_art.scale = mage_art.scale.lerp(size, blend)

func _physics_process(dt: float):
	var movement: = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if wasd_controls:
		if Input.is_physical_key_pressed(KEY_A): movement.x -= 1.0
		if Input.is_physical_key_pressed(KEY_D): movement.x += 1.0
		if Input.is_physical_key_pressed(KEY_W): movement.y -= 1.0
		if Input.is_physical_key_pressed(KEY_S): movement.y += 1.0
	if not finished and not choosing_boon:
		movement = movement.limit_length()
		if movement.length_squared() > 0.01:
			last_direction = movement.normalized()
		dash_wait = maxf(0.0, dash_wait - dt)
		if dash_requested and not arena_cleared and dash_wait <= 0.0 and (cast_left <= 0.0 or automatic_windup):
			dash_left = DASH_DURATION
			dash_wait = DASH_COOLDOWN
			dash_direction = last_direction
		dash_requested = false
		move_mage(movement, dt)
		update_fight(dt)
		if not finished and not choosing_boon and not arena_cleared:
			try_auto_cast()
		if dash_left > 0.0:
			mage_art.modulate = Color("bbddff")
			dash_left = maxf(0.0, dash_left - dt)
		update_mage_sprite(dt)
		if reward_collected and mage.position.z < exit_threshold and absf(mage.position.x) < 1.3:
			end_fight(true)
	dash_label.text = "%d%%" % roundi(dash_charge() * 100.0)
	dash_orb.queue_redraw()
	var warden_alive: = is_instance_valid(warden) and warden.health > 0.0 and not finished
	warden_panel.visible = warden_alive
	if warden_alive:
		warden_meter.value = warden.health
		warden_label.text = "감옥의 파수꾼  ·  반격 기회" if warden.follow_through > 0.0 else "감옥의 파수꾼"
	health_meter.max_value = max_health
	health_meter.value = player_health
	health_label.text = "%d / %d" % [player_health, max_health]
	mana_meter.value = mana
	mana_label.text = "%d / %d" % [int(mana), int(MAX_MANA)]
	for i in range(SPELLS.size()):
		var data: Dictionary = SPELLS[i]
		var ready: bool = spell_cooldowns[i] <= 0.0 and mana >= data.mana
		spell_labels[i].text = "%.1f초" % spell_cooldowns[i] if spell_cooldowns[i] > 0.0 else ("%d 마나" % int(data.mana))
		spell_icons[i].modulate.a = 1.0 if ready else 0.43
	wave_label.text = "웨이브 %d / %d" % [mini(wave + 1, encounter_waves.size()), encounter_waves.size()]
	objective_label.text = "남은 적  %d    ·    처치  %d" % [enemies.size(), kills]
	gold_label.text = "골드  %d" % (reward_gold if reward_collected else 0)
	interaction_label.visible = not finished and arena_cleared and not reward_collected and near_reward()
	if finished:
		objective_label.text = "탈출 완료" if reward_collected else "전투 실패"
	elif reward_collected:
		objective_label.text = "열린 북쪽 철문으로 탈출"
	elif arena_cleared:
		objective_label.text = "보물 상자 열기  (0/1)"
	elif choosing_boon:
		objective_label.text = "인장 선택 후 전투 시작"
	elif next_wave_in >= 0.0:
		objective_label.text = "웨이브 격파"
	update_minimap()

func move_mage(movement: Vector2, dt: float):
	var right: = camera.global_basis.x
	right.y = 0.0
	var toward_viewer: = camera.global_basis.z
	toward_viewer.y = 0.0
	var direction: = dash_direction if dash_left > 0.0 else movement
	var speed: = DASH_SPEED if dash_left > 0.0 else WALK_SPEED
	var vector: = right.normalized() * direction.x + toward_viewer.normalized() * direction.y
	mage.velocity.x = vector.x * speed
	mage.velocity.z = vector.z * speed
	mage.velocity.y = -2.0
	var before: = mage.position
	mage.move_and_slide()
	var traveled: = Vector2(mage.position.x - before.x, mage.position.z - before.z).length()
	walking += traveled
	stride_blend = move_toward(stride_blend, clampf(traveled / maxf(0.001, dt * WALK_SPEED), 0.0, 1.0), dt * 8.0)
	if absf(movement.x) > 0.1 and cast_left < CAST_DURATION * (1.0 - CAST_RECOVERY):
		facing_left = movement.x < 0
	update_camera(dt)

func _process(dt: float):
	clock += dt
	update_aim_marker(dt)
	combo_notice_left = maxf(0.0, combo_notice_left - dt)
	combo_label.visible = combo_notice_left > 0.0 and not choosing_boon and not finished
	for fixture in torches:
		var light: OmniLight3D = fixture.light
		var flame: Sprite3D = fixture.flame
		var flicker: = sin(clock * 8.0 + float(fixture.phase)) * 0.12 + sin(clock * 17.0 + float(fixture.phase)) * 0.09
		light.light_energy = 2.7 + flicker
		flame.scale.y = 1.0 + flicker * 0.65
func _input(event: InputEvent):
	if event is InputEventMouse:
		aim_pointer = event.position
	if choosing_boon and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			get_viewport().set_input_as_handled()
			choose_boon(event.keycode - KEY_1)

func _unhandled_key_input(event: InputEvent):
	if not event.is_pressed() or event.is_echo(): return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://main.tscn")
	elif choosing_boon:
		return
	elif event.keycode == KEY_F3:
		auto_cast = not auto_cast
		update_control_labels()
	elif event.keycode == KEY_F2:
		wasd_controls = not wasd_controls
		update_control_labels()
	elif not wasd_controls and not finished and not arena_cleared and event.keycode in [KEY_Q, KEY_W, KEY_E, KEY_R]:
		launch_spell([KEY_Q, KEY_W, KEY_E, KEY_R].find(event.keycode) as Spell)
	elif event.keycode >= KEY_1 and event.keycode <= KEY_4:
		launch_spell((event.keycode - KEY_1) as Spell)
	elif event.keycode == KEY_SPACE:
		launch_spell()
	elif event.keycode == KEY_SHIFT and not finished:
		dash_requested = true
	elif event.keycode == KEY_E:
		collect_reward()
	elif event.keycode == KEY_R and finished:
		reset_fight()

func update_control_labels():
	cast_mode_label.text = "자동 시전 켜짐  ·  F3 수동 전환" if auto_cast else "수동 시전  ·  F3 자동 전환"
	movement_label.text = "WASD 이동  ·  F2 조작 전환" if wasd_controls else "방향키 이동  ·  F2 WASD 전환"
	for i in range(spell_key_labels.size()):
		spell_key_labels[i].text = str(i + 1) if wasd_controls else ["Q", "W", "E", "R"][i]

func make_portrait(hud: CanvasLayer):
	var portrait: = Polygon2D.new()
	portrait.polygon = PackedVector2Array([Vector2(62, 11), Vector2(112, 58), Vector2(62, 105), Vector2(12, 58)])
	var texture_size: = MAGE_PORTRAIT.get_size()
	var coordinates: = PackedVector2Array()
	for point in [Vector2(0.5, 0), Vector2(1, 0.5), Vector2(0.5, 1), Vector2(0, 0.5)]:
		coordinates.append(point * texture_size)
	portrait.uv = coordinates
	portrait.texture = MAGE_PORTRAIT
	hud.add_child(portrait)
	var ornament: = AtlasTexture.new()
	ornament.atlas = HUD_FRAMES
	ornament.region = Rect2(866, 523, 512, 480)
	var frame: = TextureRect.new()
	frame.texture = ornament
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.position = Vector2(4, 3)
	frame.size = Vector2(117, 109)
	hud.add_child(frame)
	var badge: = make_hud_panel(hud, Rect2(38, 92, 49, 21))
	make_hud_label(badge, combat_font, Vector2(7, 2), 13).text = "Lv.1"

func make_ui():
	var hud: = CanvasLayer.new()
	add_child(hud)
	combat_font = SystemFont.new()
	combat_font.font_names = PackedStringArray(["Malgun Gothic", "맑은 고딕", "Noto Sans CJK KR"])

	make_hud_panel(hud, Rect2(87, 24, 296, 67))
	health_meter = make_meter(hud, Rect2(102, 31, 268, 25), max_health, Color("a33049"))
	health_label = make_hud_label(hud, combat_font, Vector2(102, 31), 15)
	health_label.size = Vector2(268, 25)
	health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	health_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	mana_meter = make_meter(hud, Rect2(102, 60, 249, 22), MAX_MANA, Color("285eaa"))
	mana_label = make_hud_label(hud, combat_font, Vector2(102, 60), 14)
	mana_label.size = Vector2(249, 22)
	mana_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mana_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	make_portrait(hud)


	make_hud_panel(hud, Rect2(500, 20, 280, 66))
	var heading: = make_hud_label(hud, combat_font, Vector2(500, 26), 21)
	heading.text = "지하 감옥  ·  %s" % ("수감동 훈련" if hall_variant else "훈련장")
	heading.size.x = 280
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_label = make_hud_label(hud, combat_font, Vector2(500, 55), 14)
	wave_label.size.x = 280
	wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	warden_panel = make_hud_panel(hud, Rect2(450, 94, 380, 52))
	warden_label = make_hud_label(warden_panel, combat_font, Vector2(0, 4), 15)
	warden_label.size.x = 380
	warden_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warden_meter = make_meter(warden_panel, Rect2(15, 30, 350, 12), Enemy.HEALTH[Enemy.Style.WARDEN], Color("b44f64"))
	warden_panel.hide()
	boon_label = make_hud_label(hud, combat_font, Vector2(102, 118), 15)
	boon_label.hide()

	make_hud_panel(hud, Rect2(1038, 18, 168, 33))
	gold_label = make_hud_label(hud, combat_font, Vector2(1051, 24), 16)
	make_hud_panel(hud, Rect2(1038, 59, 220, 191))
	minimap = make_hud_panel(hud, Rect2(1050, 70, 196, 115))
	minimap.clip_contents = true
	minimap.draw.connect(draw_minimap_layout)
	objective_marker = ColorRect.new()
	objective_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	objective_marker.size = Vector2(10, 10)
	objective_marker.visible = false
	minimap.add_child(objective_marker)
	make_hud_label(hud, combat_font, Vector2(1052, 191), 14).text = "전투 목표"
	objective_label = make_hud_label(hud, combat_font, Vector2(1052, 219), 14)
	interaction_label = make_hud_label(hud, combat_font, Vector2(480, 570), 17)
	interaction_label.size.x = 320
	interaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_label.text = "E  상자 열기"
	interaction_label.hide()

	make_hud_panel(hud, Rect2(376, 607, 528, 99))
	var frame_texture: = AtlasTexture.new()
	frame_texture.atlas = HUD_FRAMES
	frame_texture.region = Rect2(190, 45, 465, 454)
	for i in range(SPELLS.size()):
		var data: Dictionary = SPELLS[i]
		var left: = 384.0 + 108.0 * i
		var icon: = TextureRect.new()
		icon.texture = data.icon
		icon.modulate = data.tint
		icon.mouse_filter = Control.MOUSE_FILTER_PASS
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = Vector2(left + 25, 616)
		icon.size = Vector2(58, 58)
		hud.add_child(icon)
		spell_icons.append(icon)
		var frame: = TextureRect.new()
		frame.texture = frame_texture
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.position = Vector2(left + 19, 610)
		frame.size = Vector2(70, 70)
		hud.add_child(frame)
		icon.tooltip_text = data.name
		var cost: = make_hud_label(hud, combat_font, Vector2(left, 684), 12)
		cost.size.x = 109
		cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		spell_labels.append(cost)
		var key_badge: = make_hud_panel(hud, Rect2(left + 43, 665, 24, 20))
		var key_label: = make_hud_label(key_badge, combat_font, Vector2(0, 0), 13)
		key_label.size.x = 24
		key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		spell_key_labels.append(key_label)
	dash_orb = Control.new()
	dash_orb.position = Vector2(819, 615)
	dash_orb.size = Vector2(72, 72)
	dash_orb.tooltip_text = "Shift · 회피 충전"
	hud.add_child(dash_orb)
	dash_orb.draw.connect(draw_dash_orb)
	dash_label = make_hud_label(dash_orb, combat_font, Vector2(0, 22), 15)
	dash_label.size.x = 72
	dash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var dodge_hint: = make_hud_label(dash_orb, combat_font, Vector2(0, 43), 11)
	dodge_hint.text = "SHIFT"
	dodge_hint.size.x = 72
	dodge_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cast_mode_label = make_hud_label(hud, combat_font, Vector2(26, 630), 13)
	combo_label = make_hud_label(hud, combat_font, Vector2(348, 546), 22)
	combo_label.size.x = 584
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.hide()
	make_hud_label(hud, combat_font, Vector2(26, 653), 13).text = "우클릭을 누른 채 주문 키  ·  수동 조준"
	movement_label = make_hud_label(hud, combat_font, Vector2(26, 676), 13)
	update_control_labels()
	aim_label = make_hud_label(hud, combat_font, Vector2(348, 586), 15)
	aim_label.size.x = 584
	aim_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aim_label.hide()

	var result_panel: = make_hud_panel(hud, Rect2(435, 541, 410, 60))
	result_panel.hide()
	result_label = make_hud_label(hud, combat_font, Vector2(435, 541), 23)
	result_label.size = Vector2(410, 60)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result_label.hide()
	result_label.visibility_changed.connect( func(): result_panel.visible = result_label.visible)
	make_boon_panel(hud)

func dash_charge() -> float:
	return clampf(1.0 - dash_wait / DASH_COOLDOWN, 0.0, 1.0)

func draw_dash_orb():
	var center: = Vector2(36, 36)
	var charge: = dash_charge()
	dash_orb.draw_circle(center, 34, Color("10091d"), true, -1.0, true)
	for i in range(12):
		var fraction: = float(i) / 11.0
		var glow: = Color("211435").lerp(Color("7f3fd0"), fraction * charge)
		dash_orb.draw_circle(center + Vector2(-4, -6) * fraction, lerpf(28, 7, fraction), glow, true, -1.0, true)
	dash_orb.draw_arc(center, 34, 0.0, TAU, 64, Color("b69a6f"), 2.0, true)
	dash_orb.draw_arc(center, 30, 0.0, TAU, 64, Color("53416d"), 2.0, true)
	if charge > 0.0:
		dash_orb.draw_arc(center, 30, - PI * 0.5, - PI * 0.5 + TAU * charge, 64, Color("d2a2ff"), 2.5, true)

func make_boon_panel(hud: CanvasLayer):
	boon_panel = make_hud_panel(hud, Rect2(237, 232, 806, 241))
	var heading: = make_hud_label(boon_panel, combat_font, Vector2(0, 18), 25)
	heading.text = "파수꾼전에 사용할 인장"
	heading.size.x = 806
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hint: = make_hud_label(boon_panel, combat_font, Vector2(0, 55), 14)
	hint.text = "카드를 클릭하거나 1–3 키를 누르세요"
	hint.size.x = 806
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in range(BOONS.size()):
		var boon: Dictionary = BOONS[i]
		var button: = Button.new()
		button.position = Vector2(20 + 258 * i, 87)
		button.size = Vector2(250, 132)
		button.text = "%d   %s\n\n%s" % [i + 1, boon.name, boon.effect]
		button.add_theme_font_override("font", combat_font)
		button.add_theme_font_size_override("font_size", 17)
		button.add_theme_color_override("font_color", boon.tint)
		button.add_theme_color_override("font_hover_color", Color.WHITE)
		var background: = StyleBoxFlat.new()
		background.bg_color = Color("272036")
		background.border_color = boon.tint.darkened(0.4)
		background.set_border_width_all(1)
		background.set_corner_radius_all(4)
		button.add_theme_stylebox_override("normal", background)
		var highlight: = background.duplicate() as StyleBoxFlat
		highlight.bg_color = Color("41324c")
		highlight.border_color = boon.tint
		button.add_theme_stylebox_override("hover", highlight)
		button.pressed.connect(choose_boon.bind(i))
		boon_panel.add_child(button)
		if i == 0:
			first_boon_button = button
	boon_panel.hide()


func make_hud_panel(hud: CanvasLayer, bounds: Rect2) -> Panel:
	var panel: = Panel.new()
	panel.position = bounds.position
	panel.size = bounds.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: = StyleBoxFlat.new()
	style.bg_color = Color("15111eea")
	style.border_color = Color("a3865d")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 4
	panel.add_theme_stylebox_override("panel", style)
	hud.add_child(panel)
	return panel

func draw_minimap_layout():
	var top_left: = minimap_point( - arena_size * 0.5)
	var bottom_right: = minimap_point(arena_size * 0.5)
	var room: = Rect2(top_left, bottom_right - top_left)
	minimap.draw_rect(room, Color("2a233c"))
	minimap.draw_rect(room, Color("776587"), false, 1.0)
	var edge: = - arena_size.x * 0.5
	for original_bay in CELL_BAYS:
		var bay: float = original_bay * arena_size.y / DEPTH
		var cell_top: = minimap_point(Vector2(edge, bay - CELL_BAY_HALF_WIDTH))
		var cell_bottom: = minimap_point(Vector2(edge + 1.3, bay + CELL_BAY_HALF_WIDTH))
		var cell: = Rect2(cell_top, cell_bottom - cell_top)
		minimap.draw_rect(cell, Color("483d54"))
		minimap.draw_rect(cell, Color("776587"), false, 1.0)

	if hall_variant:
		for pier in HALL_PIERS:
			var location: = minimap_point(Vector2(pier.x, pier.z))
			minimap.draw_rect(Rect2(location - Vector2(3, 3), Vector2(6, 6)), Color("675777"))

func minimap_point(at: Vector2) -> Vector2:
	var uv: = at / arena_size + Vector2(0.5, 0.5)
	return Vector2(8, 8) + uv.clamp(Vector2.ZERO, Vector2.ONE) * (minimap.size - Vector2(16, 16))

func update_minimap():
	objective_marker.visible = arena_cleared and not finished
	var objective: = exit_arch_position if reward_collected else chest_position
	objective_marker.color = Color("9ef2b3") if reward_collected else Color("ffc972")
	objective_marker.position = minimap_point(Vector2(objective.x, objective.z)) - objective_marker.size * 0.5
	var marker_count: = enemies.size() + 1
	while map_markers.size() < marker_count:
		var marker: = ColorRect.new()
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		minimap.add_child(marker)
		map_markers.append(marker)
	for i in range(map_markers.size()):
		var marker: = map_markers[i]
		marker.visible = i < marker_count
		if not marker.visible:
			continue
		var at: = mage.position if i == 0 else enemies[i - 1].position
		marker.size = Vector2(8, 8) if i == 0 else Vector2(5, 5)
		marker.color = Color("d2a1ff") if i == 0 else Color("e47588")
		marker.position = minimap_point(Vector2(at.x, at.z)) - marker.size * 0.5

func make_hud_label(hud: Node, font: Font, point: Vector2, size: int) -> Label:
	var label: = Label.new()
	label.position = point
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("eedfc3"))
	label.add_theme_color_override("font_outline_color", Color("171321"))
	label.add_theme_constant_override("outline_size", 5)
	hud.add_child(label)
	return label

func make_meter(hud: Node, bounds: Rect2, maximum: float, filling: Color) -> ProgressBar:
	var meter: = ProgressBar.new()
	meter.position = bounds.position
	meter.max_value = maximum
	meter.step = 0
	meter.value = maximum
	meter.show_percentage = false
	var base: = StyleBoxFlat.new()
	base.bg_color = Color("211b30")
	base.border_color = Color("8f7660")
	base.set_border_width_all(1)
	var fill: = StyleBoxFlat.new()
	fill.bg_color = filling
	meter.add_theme_stylebox_override("background", base)
	meter.add_theme_stylebox_override("fill", fill)
	hud.add_child(meter)
	meter.size = bounds.size
	return meter
