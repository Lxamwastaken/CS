extends CanvasLayer

signal charm_picked(upgrade: Upgrade)
signal relic_picked(id: int)

const Charm := preload("res://ui/charm.gd")
const Reveal := preload("res://relics/reveal.gd")
const RelicCard := preload("res://relics/card.gd")
const EDGE := preload("res://upgrades/Moon_Edge.tres")
const TEMPO := preload("res://upgrades/Moon_Tempo.tres")

@export var pool: Array[Upgrade] = []
@export var choices: int = 3
@export var crescent_choices := false
var _offer_edge := true

@onready var reveal: Reveal = $Reveal
@onready var shade: ColorRect = $Shade
@onready var buttons: HBoxContainer = $Center/Box/Buttons
@onready var heading: Label = $Center/Box/Header/Level
@onready var title: Label = $Center/Box/Title

var player: Player
var pending: int = 0
var _choosing_level: int
var choosing_relic := false
var _purchase := Callable()

func _ready() -> void:
	visible = false
	player = get_tree().get_first_node_in_group("player") as Player
	reveal.finished.connect(_present)
	player.leveled_up.connect(_on_leveled_up)
	player.died.connect(_cancel_choices)
	var run := get_tree().get_first_node_in_group(&"run_manager") as RunManager
	if run:
		run.run_won.connect(_cancel_choices)

func _cancel_choices() -> void:
	reveal.cancel()
	_purchase = Callable()
	pending = 0
	choosing_relic = false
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
		if not choosing_relic:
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
	var hand: Array[Upgrade] = options.slice(0, choices)
	# A pickup must never crowd out a starter choice or consume another RNG roll.
	if crescent_choices and player.crescent.equipped:
		var at_limit := player.crescent.cooldown <= 2.0 * player.crescent.flight_seconds
		hand.append(EDGE if _offer_edge or at_limit else TEMPO)
	return hand

func _clear_buttons() -> void:
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()

func offer_relics(options: Array[int], ranks: Array[int], price := 0, purchase := Callable()) -> void:
	_purchase = purchase
	choosing_relic = true
	_clear_buttons()
	for id in options:
		var card := RelicCard.new()
		card.setup_relic(id, ranks[id] + 1, buttons.get_child_count())
		card.pressed.connect(_pick_relic.bind(id, card))
		buttons.add_child(card)
	if _purchase.is_valid():
		heading.text = "ESC   /   LEAVE"
		title.text = "Buy one for %d Gold" % price
		_open()
		return
	heading.text = "PALLBEARER"
	title.text = "Choose a relic"
	$Center.hide()
	reveal.play(options)
	_open()

func _pick_relic(id: int, card: BaseButton) -> void:
	if not choosing_relic or reveal.visible or card.get_parent() != buttons:
		return
	if not _purchase.is_null() and (not _purchase.is_valid() or not _purchase.call()):
		return
	choosing_relic = false
	_purchase = Callable()
	relic_picked.emit(id)
	_continue()

func _show_choices() -> void:
	_clear_buttons()
	for option in _roll_choices(_choosing_level):
		_add_button(option)
	if crescent_choices and player.crescent.equipped:
		_offer_edge = not _offer_edge
	heading.text = "LEVEL  %d" % _choosing_level
	title.text = "Choose a charm"
	_open()

func _open() -> void:
	# Keep the paused arena visible through the opening and the hand.
	shade.self_modulate.a = 0.4 if choosing_relic else 1.0
	for label: Label in [heading, title]:
		if choosing_relic:
			label.add_theme_constant_override("outline_size", 8)
			label.add_theme_color_override("font_outline_color", Color("#10232a"))
		else:
			label.remove_theme_constant_override("outline_size")
			label.remove_theme_color_override("font_outline_color")
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not reveal.visible:
		_present()

func _present() -> void:
	$Center.show()
	(buttons.get_child(0) as Control).grab_focus()

func _unhandled_key_input(event: InputEvent) -> void:
	var input := event as InputEventKey
	if not visible or reveal.visible or not input or not input.pressed or input.echo:
		return
	if choosing_relic and not _purchase.is_null() and input.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_purchase = Callable()
		choosing_relic = false
		_continue()
		return
	var slot := int(input.keycode) - KEY_1
	if slot >= 0 and slot < buttons.get_child_count():
		get_viewport().set_input_as_handled()
		(buttons.get_child(slot) as BaseButton).pressed.emit()

func _on_picked(upgrade: Upgrade) -> void:
	if not visible or choosing_relic or pending <= 0:
		return
	player.apply_upgrade(upgrade)
	charm_picked.emit(upgrade)
	pending -= 1
	_choosing_level += 1
	_continue()

func _continue() -> void:
	if pending > 0:
		_show_choices()
		return
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
