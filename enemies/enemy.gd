extends CharacterBody3D
class_name Enemy

@export var speed: float = 3.0
@export var target: Node3D
@export var fall_acceleration: float = 75.0

func _physics_process(_delta: float) -> void:
	if target == null or not target.is_inside_tree():
		return
	var direction: Vector3 = target.global_position - global_position # arrow pointing from this enemy to the target
	direction.y = 0.0             # stay on the ground, don't fly up at the player
	direction = direction.normalized()   # make the length 1 (same fix as your diagonal movement)
	velocity.x = direction.x * speed              # direction and speed combined
	velocity.z = direction.z * speed
	move_and_slide()

	if not is_on_floor():
		velocity.y -= fall_acceleration * _delta
	move_and_slide()
