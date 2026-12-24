class_name Gem
extends Area3D

@export var xp_value: int = 1
@export var pull_speed: float = 20.0

var player: Player
var always_pull: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	player = get_tree().get_first_node_in_group("player") as Player

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var to_player: Vector3 = (player.global_position + Vector3(0.0, 1.0, 0.0)) - global_position
	if always_pull or to_player.length() < player.pickup_range:
		global_position += to_player.normalized() * pull_speed * delta

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		(body as Player).add_xp(xp_value)
		queue_free()                                 # remove the gem
