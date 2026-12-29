extends CharacterBody3D
class_name Enemy

@export var speed: float = 4.0
@export var target: Node3D
@export var fall_acceleration: float = 75.0
@export var stop_distance: float = 0.9
@export var max_health: int = 30
@export var gem_scene: PackedScene
@export var xp_value: int = 1
@export var xp_levels: int = 0        # above 0 means: drop enough XP for this many levels
@export var kill_y: float = -10.0
@export var respawn_if_fallen: bool = false
@export var damage_number_scene: PackedScene

var health: int
@onready var pivot: Node3D = $Pivot

func _physics_process(_delta: float) -> void:
	if global_position.y < kill_y:
		_fell_off()
		return
	if target == null or not target.is_inside_tree():
		return
	var direction: Vector3 = target.global_position - global_position # arrow pointing from this enemy to the target
	direction.y = 0.0             # stay on the ground, don't fly up at the player
	if direction.length_squared() > 0.0001:
		pivot.look_at(pivot.global_position + direction, Vector3.UP)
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

signal died

func take_damage(amount: int) -> void:
	if health <= 0:
		return                        # already dead, ignore extra hits this frame
	health = maxi(0, health - amount)
	_show_damage(amount)
	if health == 0:
		died.emit()
		_drop_gem()
		queue_free()

func _drop_gem() -> void:
	var gem: Gem = gem_scene.instantiate()
	if xp_levels > 0:
		var p: Player = get_tree().get_first_node_in_group("player") as Player
		gem.xp_value = p.xp_for_levels(xp_levels)
		gem.always_pull = true
	else:
		gem.xp_value = xp_value
	get_tree().current_scene.add_child(gem)
	gem.global_position = global_position + Vector3(0.0, 1.0, 0.0)
	gem.reset_physics_interpolation()

func _fell_off() -> void:
	if respawn_if_fallen and target != null:
		global_position = target.global_position + Vector3(10.0, 1.0, 0.0)
		velocity = Vector3.ZERO
	else:
		queue_free()

func _show_damage(amount: int) -> void:
	var number: DamageNumber = damage_number_scene.instantiate()
	get_tree().current_scene.add_child(number)
	number.global_position = global_position + Vector3(0.0, 2.0, 0.0)
	number.reset_physics_interpolation()
	number.play(amount)
