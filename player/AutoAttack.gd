class_name AutoAttack
extends Node3D


@export var damage: int = 10
@export var attack_range: float = 8.0
@onready var timer: Timer = $Timer

func _ready() -> void:
	timer.timeout.connect(_attack)


func _attack() -> void:
	var nearest: Enemy = null
	var best: float = attack_range * attack_range
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		var dist: float = global_position.distance_squared_to(enemy.global_position)
		if dist < best:
			best = dist
			nearest = enemy
	if nearest != null:
		nearest.take_damage(damage)
