class_name RunManager
extends Node

signal run_won

@export var win_time: float = 600.0

var elapsed: float = 0.0
var running: bool = true

func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	if elapsed >= win_time:
		running = false
		run_won.emit()

func _enter_tree() -> void:
	add_to_group("run_manager")
