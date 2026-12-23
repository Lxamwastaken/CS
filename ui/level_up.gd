extends CanvasLayer

@export var pool: Array[Upgrade] = []
@export var choices: int = 3

@onready var buttons: VBoxContainer = $Center/Buttons

var player: Player


func _ready() -> void:
	visible = false
	player = get_tree().get_first_node_in_group("player") as Player
	player.leveled_up.connect(_on_leveled_up)

func _add_button(upgrade: Upgrade) -> void:
	var button := Button.new()
	button.text = upgrade.display_name + "\n" + upgrade.description
	button.pressed.connect(_on_picked.bind(upgrade))
	buttons.add_child(button)

var pending: int = 0

func _on_leveled_up(_level: int) -> void:
	pending += 1
	if pending == 1:
		_show_choices()

func _show_choices() -> void:
	for child in buttons.get_children():
		child.queue_free()
	var options: Array[Upgrade] = pool.duplicate()
	options.shuffle()
	for i in mini(choices, options.size()):
		_add_button(options[i])
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_picked(upgrade: Upgrade) -> void:
	player.apply_upgrade(upgrade)
	pending -= 1
	if pending > 0:
		_show_choices()
		return
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED    # give the mouse back to the game
