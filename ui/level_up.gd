extends CanvasLayer

signal charm_picked(upgrade: Upgrade)

const Charm := preload("res://ui/charm.gd")

@export var pool: Array[Upgrade] = []
@export var choices: int = 3

@onready var buttons: HBoxContainer = $Center/Box/Buttons
@onready var heading: Label = $Center/Box/Header/Level

var player: Player
var pending: int = 0
var _choosing_level: int

func _ready() -> void:
	visible = false
	player = get_tree().get_first_node_in_group("player") as Player
	player.leveled_up.connect(_on_leveled_up)
	player.died.connect(_cancel_choices)

func _cancel_choices() -> void:
	pending = 0
	hide()

func _add_button(upgrade: Upgrade) -> void:
	var button := Charm.new()
	button.setup(upgrade, player, buttons.get_child_count())
	button.pressed.connect(_on_picked.bind(upgrade))
	buttons.add_child(button)

func _on_leveled_up(level: int) -> void:
	pending += 1
	if pending == 1:
		_choosing_level = level
		_show_choices()

func _roll_choices(for_level: int) -> Array[Upgrade]:
	var options: Array[Upgrade] = pool.duplicate()
	options.shuffle()
	# A first hand of utility alone can leave the starting knife behind the
	# faster waves. Keep a random damage or Sweep option for the first picks.
	if player.quick_start and for_level <= 4 and choices > 0:
		for i in options.size():
			if options[i].stat in [Upgrade.Stat.DAMAGE, Upgrade.Stat.TARGET]:
				if i >= choices:
					options[choices - 1] = options[i]
				break
	return options.slice(0, choices)

func _show_choices() -> void:
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()
	for option in _roll_choices(_choosing_level):
		_add_button(option)
	heading.text = "LEVEL  %d" % _choosing_level
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	(buttons.get_child(0) as Control).grab_focus()

func _unhandled_key_input(event: InputEvent) -> void:
	var input := event as InputEventKey
	if not visible or not input or not input.pressed or input.echo:
		return
	var slot := int(input.keycode) - KEY_1
	if slot >= 0 and slot < buttons.get_child_count():
		get_viewport().set_input_as_handled()
		(buttons.get_child(slot) as BaseButton).pressed.emit()

func _on_picked(upgrade: Upgrade) -> void:
	if not visible or pending <= 0:
		return
	player.apply_upgrade(upgrade)
	charm_picked.emit(upgrade)
	pending -= 1
	if pending > 0:
		_choosing_level += 1
		_show_choices()
		return
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
