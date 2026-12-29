class_name RunManager
extends Node

signal run_won
signal frenzy_started

@export var boss_time: float = 480.0

var elapsed: float = 0.0
var frenzy_elapsed: float = 0.0
var running: bool = true
var frenzy: bool = false

@export var frenzy_total: int = 300        # enemies spawned during the frenzy
var frenzy_spawned: int = 0

func _enter_tree() -> void:
	add_to_group("run_manager")


func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	if frenzy:
		frenzy_elapsed += delta
		if frenzy_spawned >= frenzy_total and get_tree().get_nodes_in_group("enemies").size() == 0:
			running = false
			run_won.emit()


func start_frenzy() -> void:
	frenzy = true
	frenzy_started.emit()

func clock_text() -> String:
	return "%02d:%02d" % [floori(elapsed / 60.0), int(elapsed) % 60]
