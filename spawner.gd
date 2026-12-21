extends Node3D

@export var enemy_scene: PackedScene
@export var player: Node3D
@export var spawn_radius: float = 15.0
@export var min_wait: float = 0.2
@export var ramp: float = 1.2   # each spawn multiplies the wait time by this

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
	timer.wait_time = maxf(min_wait,(timer.wait_time*ramp))            # the larger of min_wait and (current wait * ramp)
