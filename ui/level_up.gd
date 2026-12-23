extends CanvasLayer

@export var pool: Array[Upgrade] = []
@export var choices: int = 3

@onready var buttons: VBoxContainer = $Center/Buttons

var player: Player


func _ready() -> void:
	visible = false
	player = get_tree().get_first_node_in_group("player") as Player
	player.leveled_up.connect(_on_leveled_up)


func _on_leveled_up(_level: int) -> void:
	for child in buttons.get_children():
		child.queue_free()
	var options: Array[Upgrade] = pool.duplicate()
	options.shuffle()
	for i in mini(choices, options.size()):
		_add_button(options[i])
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _add_button(upgrade: Upgrade) -> void:
	var button := Button.new()
	button.text = upgrade.display_name + "\n" + upgrade.description
	button.pressed.connect(_on_picked.bind(upgrade))
	buttons.add_child(button)


func _on_picked(upgrade: Upgrade) -> void:
	player.apply_upgrade(upgrade)
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED             # give the mouse back to the game
