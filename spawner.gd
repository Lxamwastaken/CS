extends Node3D

@export var enemy_scene: PackedScene
@export var player: Node3D
@export var spawn_radius: float = 15.0

@onready var timer: Timer = $Timer

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)

func _on_timer_timeout() -> void:
	var angle: float = randf() * TAU
	var offset := Vector3(cos(angle), 0.0, sin(angle)) * spawn_radius
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.target = player
	add_child(enemy)
	enemy.global_position = player.global_position + offset
