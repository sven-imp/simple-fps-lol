extends Node3D
## Main level: spawns a set of shootable targets and tracks the score.

const TargetScene := preload("res://scenes/target.tscn")

@export var target_count: int = 6

var score: int = 0


func _ready() -> void:
	randomize()
	for i in target_count:
		var target := TargetScene.instantiate()
		var angle := float(i) / float(target_count) * TAU
		var radius := randf_range(4.0, 9.0)
		target.position = Vector3(cos(angle) * radius, randf_range(0.6, 2.2), sin(angle) * radius)
		$Targets.add_child(target)
	_update_hud()


func add_score(points: int) -> void:
	score += points
	_update_hud()


func _update_hud() -> void:
	var label := $UI/HUD/ScoreLabel as Label
	if label:
		label.text = "Score: %d" % score
