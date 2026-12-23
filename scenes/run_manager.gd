class_name RunManager
extends Node

signal run_won
signal frenzy_started

@export var boss_time: float = 480.0
@export var frenzy_duration: float = 60.0

var elapsed: float = 0.0
var frenzy_elapsed: float = 0.0
var running: bool = true
var frenzy: bool = false


func _enter_tree() -> void:
	add_to_group("run_manager")


func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	if frenzy:
		frenzy_elapsed += delta
		if frenzy_elapsed >= frenzy_duration:
			running = false
			run_won.emit()


func start_frenzy() -> void:
	frenzy = true
	frenzy_started.emit()
