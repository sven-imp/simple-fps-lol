extends RigidBody3D
## Shootable target cube. Takes damage from the player's hitscan shots,
## flashes red, and respawns at a random spot after being destroyed.

@export var max_health: int = 3
@export var respawn_area_size: float = 14.0

var health: int = max_health
var _mat: StandardMaterial3D


func _ready() -> void:
	# Give each target its own material so hit flashes don't affect others.
	var mesh := $MeshInstance3D as MeshInstance3D
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.9, 0.3, 0.25)
	_mat.emission_enabled = true
	_mat.emission = Color(0.2, 0.0, 0.0)
	mesh.material_override = _mat


func take_damage(amount: int) -> void:
	health -= amount

	# Flash white on hit.
	_mat.emission = Color(1, 1, 1)
	var tween := create_tween()
	tween.tween_property(_mat, "emission", Color(0.2, 0.0, 0.0), 0.2)

	if health <= 0:
		var main := get_tree().current_scene
		if main and main.has_method("add_score"):
			main.add_score(10)
		_destroyed()


func _destroyed() -> void:
	freeze = true
	var scale_tween := create_tween()
	scale_tween.tween_property(self, "scale", Vector3.ZERO, 0.25)
	scale_tween.tween_callback(_respawn)


func _respawn() -> void:
	scale = Vector3.ONE
	health = max_health
	freeze = false

	# Random position within the arena, slightly above the floor.
	var half := respawn_area_size * 0.5
	global_position = Vector3(
		randf_range(-half, half),
		randf_range(0.6, 2.5),
		randf_range(-half, half)
	)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO

	# Pop-in animation.
	scale = Vector3.ZERO
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
