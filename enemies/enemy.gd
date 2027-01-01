extends CharacterBody3D
class_name Enemy

const Arrival := preload("res://enemies/arrival.gd")
@export var arrival_style: Arrival.Style = Arrival.Style.GUARD

@export var speed: float = 4.0
@export var target: Node3D
var lure: Node3D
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
var _arrival: Arrival
var _active_layer: int
@onready var pivot: Node3D = $Pivot
@onready var course := get_tree().get_first_node_in_group(&"course") as HighRoad

func _physics_process(delta: float) -> void:
	if _entering(delta):
		return
	if global_position.y < kill_y:
		_fell_off()
		return
	if target == null or not target.is_inside_tree():
		return
	var goal := lure if is_instance_valid(lure) else target
	var direction: Vector3 = goal.global_position - global_position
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
		velocity.y -= fall_acceleration * delta

func _ready() -> void:
	if course:
		# The steep broken faces stop a running player but remain climbable
		# for pursuers. Travel speed is measured along the surface.
		floor_max_angle = deg_to_rad(77.0)
		floor_constant_speed = true
		floor_snap_length = 0.45
	health = max_health
	add_to_group("enemies")
	_begin_arrival()

# Count arrivals toward wave and frenzy limits even before they can be hit.
func _begin_arrival() -> void:
	_active_layer = collision_layer
	collision_layer = 0
	_arrival = Arrival.new()
	add_child(_arrival)
	_arrival.begin(pivot, arrival_style)

func is_spawning() -> bool:
	return _arrival != null

func _entering(delta: float) -> bool:
	if _arrival == null:
		return false
	if _arrival.advance(delta, target):
		_arrival.queue_free()
		_arrival = null
		collision_layer = _active_layer
	return true

signal died

@onready var _stats_run := get_tree().get_first_node_in_group(&"run_manager") as RunManager

func take_damage(amount: int, source: String = "Other") -> void:
	if health <= 0 or is_spawning():
		return
	if _stats_run and _stats_run.running and amount > 0:
		_stats_run.record_damage(source, mini(amount, health))
	health = maxi(0, health - amount)
	_show_damage(amount)
	if health == 0:
		died.emit()
		get_tree().call_group(&"relics", &"on_enemy_defeated", self)
		_drop_gem()
		queue_free()

func _drop_gem() -> void:
	var gem: Gem = gem_scene.instantiate()
	# One enemy drop carries one gold, regardless of the jade's XP or level bonus.
	var run := get_tree().get_first_node_in_group(&"run_manager") as RunManager
	if run and run.gold_enabled:
		gem.collected.connect(run.collect_gold, CONNECT_ONE_SHOT)
	gem.xp_value = xp_value
	gem.reward_levels = xp_levels
	gem.always_pull = xp_levels > 0
	get_tree().current_scene.add_child(gem)
	gem.global_position = global_position + Vector3(0.0, 1.0, 0.0)
	gem.reset_physics_interpolation()

func _fell_off() -> void:
	if respawn_if_fallen and target != null:
		global_position = target.global_position + Vector3(10.0, 1.0, 0.0)
		velocity = Vector3.ZERO
		reset_physics_interpolation()
		_begin_arrival()
	else:
		queue_free()

func _show_damage(amount: int) -> void:
	var number: DamageNumber = damage_number_scene.instantiate()
	get_tree().current_scene.add_child(number)
	number.global_position = global_position + Vector3(0.0, 2.0, 0.0)
	number.reset_physics_interpolation()
	number.play(amount)
