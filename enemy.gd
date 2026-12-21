extends CharacterBody3D

@export var speed: float = 3.0
@export var target: Node3D


func _physics_process(_delta: float) -> void:
	if target == null:
		return
	var direction: Vector3 = $"../Player".global_position - $".".global_position # arrow pointing from this enemy to the target
	direction.y = 0.0             # stay on the ground, don't fly up at the player
	direction = direction.normalized()   # make the length 1 (same fix as your diagonal movement)
	velocity = direction * speed                # direction and speed combined
	move_and_slide()
