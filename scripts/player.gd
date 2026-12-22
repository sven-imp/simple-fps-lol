extends CharacterBody3D
## Simple FPS player controller: WASD movement, mouse look, jumping,
## and hitscan shooting with a basic weapon viewmodel.

@export var speed: float = 5.0
@export var sprint_multiplier: float = 1.6
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.0025

@onready var camera: Camera3D = $Camera3D
@onready var muzzle: Marker3D = $Camera3D/Weapon/Muzzle

var bullets_left: int = 12
var bullets_max: int = 12
var reloading: bool = false
var can_shoot: bool = true


func _ready() -> void:
	# Lock the mouse to the screen center and hide it for FPS controls.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	# Mouse look.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -deg_to_rad(89.0), deg_to_rad(89.0))

	# Esc toggles mouse capture; clicking re-captures it.
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	# Gravity (CharacterBody3D has no built-in gravity, apply project setting).
	if not is_on_floor():
		velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta

	# Jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Movement input relative to where we are looking (yaw only).
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	var target_speed := speed
	if Input.is_key_pressed(KEY_SHIFT):
		target_speed *= sprint_multiplier

	if direction:
		velocity.x = direction.x * target_speed
		velocity.z = direction.z * target_speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

	# Shooting / reloading.
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()
	if Input.is_action_just_pressed("reload"):
		reload()


func shoot() -> void:
	if reloading:
		return
	if bullets_left <= 0:
		reload()
		return

	bullets_left -= 1
	_update_hud()
	can_shoot = false
	# Rate-of-fire cooldown.
	get_tree().create_timer(0.15).timeout.connect(func(): can_shoot = true)

	# Weapon recoil kick animation.
	var weapon := muzzle.get_parent()
	weapon.position.z += 0.06
	var tween := create_tween()
	tween.tween_property(weapon, "position:z", 0.0, 0.1)

	# Small camera recoil.
	camera.rotation.x = clamp(camera.rotation.x - 0.01, -deg_to_rad(89.0), deg_to_rad(89.0))

	# Hitscan ray from the camera through the crosshair.
	var from := camera.global_position
	var to := from - camera.global_transform.basis.z * 100.0

	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	query.collision_mask = 4  # Target layer.
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(query)

	if not hit.is_empty():
		var target: Node = hit.collider
		if target.has_method("take_damage"):
			target.take_damage(1)
		spawn_tracer(muzzle.global_position, hit.position + hit.normal * 0.02)
	else:
		spawn_tracer(muzzle.global_position, to)


func spawn_tracer(from: Vector3, to: Vector3) -> void:
	var mesh_instance := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	var length := from.distance_to(to)
	cylinder.height = length
	cylinder.top_radius = 0.01
	cylinder.bottom_radius = 0.01
	mesh_instance.mesh = cylinder

	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color(1, 0.8, 0.2)
	mat.albedo_color = Color(1, 0.8, 0.2)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh_instance.material_override = mat

	get_parent().add_child(mesh_instance)
	mesh_instance.global_position = from.lerp(to, 0.5)
	mesh_instance.look_at(to)
	mesh_instance.rotate_x(deg_to_rad(90.0))

	# Fade out and remove.
	var fade := mesh_instance.create_tween()
	fade.tween_property(mat, "transparency:alpha", 0.0, 0.15)
	fade.tween_callback(mesh_instance.queue_free)


func reload() -> void:
	if reloading or bullets_left == bullets_max:
		return
	reloading = true
	var label := get_node_or_null("/root/Main/UI/HUD/AmmoLabel")
	if label:
		label.text = "Reloading..."
	await get_tree().create_timer(1.0).timeout
	bullets_left = bullets_max
	reloading = false
	_update_hud()


func _update_hud() -> void:
	var label := get_node_or_null("/root/Main/UI/HUD/AmmoLabel")
	if label:
		label.text = "Ammo: %d / %d   [R] reload" % [bullets_left, bullets_max]
