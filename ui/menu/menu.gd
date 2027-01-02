extends CanvasLayer

@export var in_run := false

@onready var heading: Label = $Center/Box/Heading
@onready var home: VBoxContainer = $Center/Box/Home
@onready var guide: VBoxContainer = $Center/Box/Guide
@onready var confirm: VBoxContainer = $Center/Box/Confirm
@onready var start: Button = $Center/Box/Home/Start
@onready var help: Button = $Center/Box/Home/Help
@onready var exit: Button = $Center/Box/Home/Exit
@onready var character_box: HBoxContainer = $Center/Box/Home/Character
@onready var vessel_button: Button = $Center/Box/Home/Character/Vessel
@onready var lookout_button: Button = $Center/Box/Home/Character/Lookout
@onready var swift_button: Button = $Center/Box/Home/Character/Swift

func _ready() -> void:
	visible = not in_run
	$Shade.visible = in_run
	$Center/Box/Home/Logo.visible = not in_run
	var comparisons := not in_run and (get_tree().root.has_meta("comparison_routes")
			or "--comparison-routes" in OS.get_cmdline_user_args())
	$Center/Box/Home/Trial.visible = comparisons
	$Center/Box/Home/Trial.pressed.connect(_begin_trial)
	character_box.visible = not in_run
	if not in_run:
		vessel_button.pressed.connect(_select.bind(0))
		swift_button.pressed.connect(_select.bind(1))
		lookout_button.disabled = not StageCarry.unlocks.lookout
		lookout_button.pressed.connect(_select.bind(2))
		_select(StageCarry.selected_character)
	$Center/Box/Home/Outer.visible = comparisons
	$Center/Box/Home/Outer.pressed.connect(_begin_outer)
	$Center/Box/Home/Vale.visible = comparisons
	$Center/Box/Home/Vale.pressed.connect(_begin_vale)
	if not in_run:
		start.text = "Spillway Gardens" if comparisons else "Begin run   /   Sunfall Vale"
	if not in_run or get_tree().current_scene.scene_file_path == "res://traversal/sunfall_vale.tscn":
		$Center/Box/Guide/Goal.text = "Collect jade for levels and gold for coffins.\nPress E at the south gate to summon the boss.\nClear the frenzy to earn an encore."
		$Center/Box/Guide/Goal.text += "\nPress E by the gold Crescent downhill.\nPick 4 to upgrade it instead of a charm."
	$Center/Box/Home/OpenGardens.visible = comparisons
	$Center/Box/Home/OpenGardens.pressed.connect(_begin_open_gardens)
	$Center/Box/Home/Crest.visible = comparisons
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
		$Center/Box/Guide/Controls/Actions.text += "\nOpen a coffin or jade chest"
		if not in_run or get_tree().has_group("course"):
			$Center/Box/Guide/Controls/Actions.text += " or wake a shrine"
	for button: Button in find_children("*", "Button"):
		button.gui_input.connect(_on_button_input.bind(button))
	start.pressed.connect(_resume if in_run else (_begin_flat if comparisons else _begin_vale))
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

func _select(id: int) -> void:
	StageCarry.select_character(id)
	vessel_button.text = "Vessel" + ("  ✓" if id == 0 else "")
	swift_button.text = "Swift Vessel" + ("  ✓" if id == 1 else "")

	lookout_button.text = "Lookout" + ("  ✓" if id == 2 else "")
	var hint := "Clear the frenzy to unlock Lookout"
	if StageCarry.unlocks.lookout:
		hint = "Lookout gains 4 m reach with 25% longer between throws"
	$Center/Box/Home/Details.text = "Swift gains speed, jump and reach for 15 less HP and 2 less damage.\n" + hint

func _begin_flat() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _begin_trial() -> void:
	get_tree().change_scene_to_file("res://traversal/high_road.tscn")

func _begin_outer() -> void:
	get_tree().change_scene_to_file("res://traversal/outer_gardens.tscn")

func _begin_crest() -> void:
	get_tree().change_scene_to_file("res://traversal/gold_crest.tscn")

func _begin_open_gardens() -> void:
	get_tree().change_scene_to_file("res://traversal/open_gardens.tscn")

func _begin_vale() -> void:
	get_tree().change_scene_to_file("res://traversal/sunfall_vale.tscn")

func _leave_run() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ui/menu/title.tscn")
