extends CharacterBody3D

enum Style{SKELETON, KNIGHT, HOUND, WARDEN}

const HEALTH: = [33.0, 82.0, 28.0, 184.0]
const SPEED: = [1.72, 1.22, 2.62, 1.62]
const DAMAGE: = [12, 22, 11, 29]
const REACH: = [1.12, 1.52, 1.0, 2.65]
const WINDUP: = [0.54, 0.78, 0.37, 0.86]

var style: Style
var health: float
var visual: Sprite3D
var health_fill: MeshInstance3D
var warning: MeshInstance3D
var timer: = 0.0
var cooldown: = 0.0
var flash: = 0.0
var chill: = 0.0
var void_mark: = 0.0
var status_badges: Label3D
var pull_velocity: = Vector3.ZERO
var elapsed: = 0.0
var attack_point: = Vector3.ZERO
var base_height: = 0.0
var hit_direction: = Vector3.ZERO
var strike_direction: = Vector3.ZERO
var follow_through: = 0.0
var recovery_duration: = 0.2

func configure(kind: Style, sprite: Sprite3D):
	style = kind
	recovery_duration = 1.05 if style == Style.WARDEN else 0.2
	health = HEALTH[style]
	visual = sprite
	base_height = visual.position.y
	add_child(visual)
	var shape: = CollisionShape3D.new()
	var capsule: = CapsuleShape3D.new()
	capsule.height = 1.18 if style == Style.HOUND else 1.56
	capsule.radius = 0.49 if style == Style.WARDEN else (0.36 if style == Style.KNIGHT else 0.25)
	shape.shape = capsule
	shape.position.y = capsule.height * 0.5
	add_child(shape)
	var health_ui: = Node3D.new()
	health_ui.position.y = base_height * 2.0 + 0.21
	add_child(health_ui)
	make_health_bar(health_ui, Color("281b28"), Vector2(0.78, 0.111), 0.0)
	health_fill = make_health_bar(health_ui, Color("dc647c"), Vector2(0.72, 0.067), 0.006)
	status_badges = Label3D.new()
	status_badges.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_badges.font_size = 36
	status_badges.outline_size = 9
	status_badges.pixel_size = 0.007
	status_badges.position.y = 0.2
	health_ui.add_child(status_badges)
	var ring: = TorusMesh.new()
	ring.inner_radius = REACH[style] * 0.66
	ring.outer_radius = REACH[style] * 0.69
	ring.rings = 24
	ring.ring_segments = 8
	var material: = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ff755f") if style == Style.WARDEN else Color("ed8e60")
	warning = MeshInstance3D.new()
	warning.mesh = ring
	warning.material_override = material
	warning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	warning.position.y = 0.09
	warning.hide()
	add_child(warning)

func make_health_bar(parent: Node3D, color: Color, size: Vector2, distance: float) -> MeshInstance3D:
	var quad: = QuadMesh.new()
	quad.size = size
	var material: = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color = color
	var bar: = MeshInstance3D.new()
	bar.mesh = quad
	bar.material_override = material
	bar.position.z = distance
	bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(bar)
	return bar

func advance(dt: float, player: CharacterBody3D, camera: Camera3D) -> int:
	elapsed += dt
	flash = maxf(0.0, flash - dt)
	chill = maxf(0.0, chill - dt)
	void_mark = maxf(0.0, void_mark - dt)
	if chill > 0.0:
		status_badges.text = "❄ ◆" if void_mark > 0.0 else "❄"
		status_badges.modulate = Color("a8eeff")
	else:
		status_badges.text = "◆" if void_mark > 0.0 else ""
		status_badges.modulate = Color("e0a3ff")
	cooldown = maxf(0.0, cooldown - dt)
	follow_through = maxf(0.0, follow_through - dt)
	var difference: = player.position - position
	difference.y = 0.0
	var distance: = difference.length()
	var hit: = 0
	velocity = Vector3(0, -2.0, 0)
	if timer > 0.0:
		timer -= dt
		warning.scale = Vector3.ONE * lerpf(0.62, 1.0, 1.0 - maxf(0.0, timer) / WINDUP[style])
		if timer <= 0.0:
			cooldown = maxf(0.91, recovery_duration)
			follow_through = recovery_duration
			warning.hide()
			var dodge: = player.position - attack_point
			dodge.y = 0
			if dodge.length() <= REACH[style] * 0.68:
				hit = DAMAGE[style]
	elif distance < REACH[style] and cooldown <= 0.0:
		attack_point = player.position
		strike_direction = difference.normalized()
		timer = WINDUP[style]
		warning.scale = Vector3.ONE * 0.62
		warning.show()
	elif distance > (REACH[style] * 0.85) and (style != Style.WARDEN or follow_through <= 0.0):
		var speed: float = SPEED[style] * (0.58 if flash > 0.0 else 1.0)
		velocity += difference.normalized() * speed * (0.44 if chill > 0.0 else 1.0)
	velocity += pull_velocity
	pull_velocity = pull_velocity.move_toward(Vector3.ZERO, dt * 15.0)
	move_and_slide()
	if warning.visible:
		warning.position = Vector3(attack_point.x - position.x, 0.09, attack_point.z - position.z)
	visual.flip_h = camera.unproject_position(player.position).x > camera.unproject_position(position).x
	var anticipation: = clampf(1.0 - timer / float(WINDUP[style]), 0.0, 1.0) if timer > 0.0 else 0.0
	var attack: = minf(follow_through, 0.2) / 0.2
	var recoil: = flash / 0.19
	var step: = absf(sin(elapsed * (14.0 if style == Style.HOUND else 9.0))) * 0.064 if velocity.length_squared() > 4.1 else 0.0
	var displacement: = strike_direction * (attack * 0.22 - anticipation * 0.12) + hit_direction * recoil * 0.23
	var y: = base_height + step - anticipation * 0.11 + attack * 0.045
	visual.position = visual.position.lerp(Vector3(displacement.x, y, displacement.z), minf(1.0, dt * 18.0))
	var sign_screen: = 1.0 if visual.flip_h else -1.0
	var tilt: = sign_screen * (anticipation * 0.13 - attack * 0.18) + signf(hit_direction.dot(camera.global_basis.x)) * recoil * 0.16
	visual.rotation.z = lerpf(visual.rotation.z, tilt, minf(1.0, dt * 18.0))
	visual.scale = visual.scale.lerp(Vector3(1.0 + anticipation * 0.07, 1.0 - anticipation * 0.07, 1), minf(1.0, dt * 14.0))
	visual.modulate = (Color("9ee6ff") if chill > 0.0 else Color.WHITE).lerp(Color("f2baff"), recoil)
	return hit

func receive_damage(amount: float, source: Vector3) -> bool:
	health = maxf(0.0, health - amount)
	flash = 0.19
	hit_direction = Vector3(position.x - source.x, 0, position.z - source.z).normalized()
	health_fill.scale.x = health / HEALTH[style]
	return health <= 0.0



func pull_toward(center: Vector3) -> void :
	var direction: = center - position
	direction.y = 0.0
	pull_velocity = (direction * 4.0).limit_length(5.5)
