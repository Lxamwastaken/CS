class_name Gem
extends Area3D

@export var xp_value: int = 1
@export var pull_speed: float = 20.0

var player: Player
var always_pull: bool = false
var _pulling := false
@onready var course := get_tree().get_first_node_in_group(&"course") as HighRoad

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	player = get_tree().get_first_node_in_group("player") as Player

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var destination := player.global_position + Vector3.UP
	# A pickup already on its way shouldn't be stranded by a slide or jump.
	if not _pulling:
		_pulling = always_pull or global_position.distance_squared_to(destination) < player.pickup_range ** 2
	if _pulling:
		var pace := maxf(pull_speed, player.velocity.length() + 6.0)
		global_position = global_position.move_toward(destination, pace * delta)
		if course:
			global_position.y = maxf(global_position.y, course.height_at(global_position) + 0.34)

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		(body as Player).add_xp(xp_value)
		queue_free()
