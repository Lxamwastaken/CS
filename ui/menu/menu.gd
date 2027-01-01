extends CanvasLayer

@export var in_run := false

@onready var heading: Label = $Center/Box/Heading
@onready var home: VBoxContainer = $Center/Box/Home
@onready var guide: VBoxContainer = $Center/Box/Guide
@onready var confirm: VBoxContainer = $Center/Box/Confirm
@onready var start: Button = $Center/Box/Home/Start
@onready var help: Button = $Center/Box/Home/Help
@onready var exit: Button = $Center/Box/Home/Exit
@onready var character_box: VBoxContainer = $Center/Box/Home/Character
@onready var vessel_button: Button = $Center/Box/Home/Character/Vessel
@onready var swift_button: Button = $Center/Box/Home/Character/Swift

func _ready() -> void:
	visible = not in_run
	$Shade.visible = in_run
	$Center/Box/Home/Logo.visible = not in_run
	$Center/Box/Home/Trial.visible = not in_run
	$Center/Box/Home/Trial.pressed.connect(_begin_trial)
	character_box.visible = not in_run
	vessel_button.pressed.connect(_select_vessel)
	swift_button.pressed.connect(_select_swift)
	_select_vessel()
	$Center/Box/Home/Outer.visible = not in_run
	$Center/Box/Home/Outer.pressed.connect(_begin_outer)
	$Center/Box/Home/Crest.visible = not in_run
	$Center/Box/Home/Crest.pressed.connect(_begin_crest)
	if in_run:
		$Center.offset_right = 0.0
		start.text = "Resume"
		exit.text = "Main menu"
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_show_home()
	$Center/Box/Guide/Goal.text += "\nAvoid hits for %ds to heal %d HP/s." % [Player.RECOVERY_DELAY, Player.RECOVERY_RATE]
	if InputMap.has_action("slide"):
		$Center/Box/Guide/Controls/Keys.text += "\nShift"
		$Center/Box/Guide/Controls/Actions.text += "\nSlide while moving"
	if InputMap.has_action("wake_shrine"):
		$Center/Box/Guide/Controls/Keys.text += "\nE"
		$Center/Box/Guide/Controls/Actions.text += "\nOpen a marked coffin"
		if not in_run or get_tree().has_group("course"):
			$Center/Box/Guide/Controls/Actions.text += " or wake a shrine"
	for button: Button in find_children("*", "Button"):
		button.gui_input.connect(_on_button_input.bind(button))
	start.pressed.connect(_resume if in_run else _begin_run)
	help.pressed.connect(_show_guide)
	exit.pressed.connect(_confirm_exit if in_run else get_tree().quit)
	$Center/Box/Guide/Back.pressed.connect(_show_home)
	$Center/Box/Confirm/Cancel.pressed.connect(_show_home)
	$Center/Box/Confirm/Leave.pressed.connect(_leave_run)

func _on_button_input(event: InputEvent, button: Button) -> void:
	# A layout change under a stationary mouse must not select Quit or Leave.
	if event is InputEventMouseMotion and event.relative != Vector2.ZERO:
		button.grab_focus()

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if not visible:
		# Charm selection and the results screen own their own pauses.
		if get_tree().paused:
			return
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		show()
		_show_home()
	elif not home.visible:
		_show_home()
	elif in_run:
		_resume()
	get_viewport().set_input_as_handled()

func _show_home() -> void:
	heading.visible = in_run
	heading.text = "Paused"
	home.show()
	guide.hide()
	confirm.hide()
	start.grab_focus()

func _show_guide() -> void:
	home.hide()
	heading.show()
	heading.text = "How to play"
	guide.show()
	$Center/Box/Guide/Back.grab_focus()

func _confirm_exit() -> void:
	home.hide()
	heading.text = "Leave this run?"
	confirm.show()
	$Center/Box/Confirm/Cancel.grab_focus()

func _resume() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _select_vessel() -> void:
	var carry = get_node_or_null("/root/StageCarry")
	if carry:
		carry.select_character(0)
		vessel_button.text = "Vessel  /  SELECTED"
		swift_button.text = "Swift Vessel  /  speed"

func _select_swift() -> void:
	var carry = get_node_or_null("/root/StageCarry")
	if carry:
		carry.select_character(1)
		vessel_button.text = "Vessel  /  balanced"
		swift_button.text = "Swift Vessel  /  SELECTED"

func _prepare_character() -> void:
	var carry = get_node_or_null("/root/StageCarry")
	if carry:
		carry.prepare_character()

func _begin_run() -> void:
	_prepare_character()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _begin_trial() -> void:
	_prepare_character()
	get_tree().change_scene_to_file("res://traversal/high_road.tscn")

func _begin_outer() -> void:
	_prepare_character()
	get_tree().change_scene_to_file("res://traversal/outer_gardens.tscn")

func _begin_crest() -> void:
	_prepare_character()
	get_tree().change_scene_to_file("res://traversal/gold_crest.tscn")

func _leave_run() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ui/menu/title.tscn")
