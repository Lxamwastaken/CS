class_name AutoAttack
extends Node3D


@export var damage: int = 10
@export var attack_range: float = 8.0
@onready var timer: Timer = $Timer
@export var targets: int = 1
@onready var hit_sound: AudioStreamPlayer3D = $HitSound

func _ready() -> void:
	timer.timeout.connect(_attack)

func _attack() -> void:
	var in_range: Array[Enemy] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if global_position.distance_squared_to(enemy.global_position) < attack_range * attack_range:
			in_range.append(enemy)
	in_range.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position))
	var hit_count: int = mini(targets, in_range.size())
	$VesselAttack.call("fire", in_range, hit_count)
	for i in hit_count:
		in_range[i].take_damage(damage)
	if hit_count > 0:
		$ThrowingKnives.call("land", in_range, hit_count)
		hit_sound.pitch_scale = randf_range(0.90,1.15)
		hit_sound.play()
