extends CharacterBody3D
class_name Enemy

@export var speed: float = 4.0
@export var target: Node3D
@export var fall_acceleration: float = 75.0
@export var stop_distance: float = 0.9
@export var max_health: int = 30
@export var gem_scene: PackedScene
var health: int

func _physics_process(_delta: float) -> void:
	if target == null or not target.is_inside_tree():
		return
	var direction: Vector3 = target.global_position - global_position # arrow pointing from this enemy to the target
	direction.y = 0.0             # stay on the ground, don't fly up at the player
	if direction.length() < stop_distance:    # close enough, stop moving
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		direction = direction.normalized()   # make the length 1 (same fix as your diagonal movement)
		velocity.x = direction.x * speed              # direction and speed combined
		velocity.z = direction.z * speed
	move_and_slide()

	if not is_on_floor():
		velocity.y -= fall_acceleration * _delta




func _ready() -> void:
	health = max_health
	add_to_group("enemies")


func take_damage(amount: int) -> void:
	health = maxi(0, health - amount)            # subtract, never below 0
	if health == 0:
		_drop_gem()
		queue_free()                 # remove this enemy from the scene

func _drop_gem() -> void:
	var gem: Gem = gem_scene.instantiate()
	get_tree().current_scene.add_child(gem)
	gem.global_position = global_position + Vector3(0.0, 1.0, 0.0)
