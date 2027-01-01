extends CanvasLayer

@onready var message: Label = $Center/Box/Message
@onready var summary: Label = $Center/Box/Summary
@onready var charms: HBoxContainer = $Center/Box/Charms
@onready var restart_button: Button = $Center/Box/RestartButton
@onready var stay_button: Button = $Center/Box/StayButton
@onready var next_stage_button: Button = $Center/Box/NextStageButton

var run: RunManager
var player: Player
var _picks: Dictionary[Upgrade, int] = {}

func _ready() -> void:
	visible = false
	player = get_tree().get_first_node_in_group("player") as Player
	run = get_tree().get_first_node_in_group("run_manager") as RunManager
	player.died.connect(_show.bind(false))
	run.run_won.connect(_show.bind(true))
	restart_button.pressed.connect(_on_restart)
	stay_button.pressed.connect(_on_stay)
	next_stage_button.pressed.connect(_on_next_stage)
	$Center/Box/MainMenu.pressed.connect(_on_main_menu)

func _on_charm_picked(upgrade: Upgrade) -> void:
	_picks[upgrade] = _picks.get(upgrade, 0) + 1

func _show(won: bool) -> void:
	if visible:
		return
	message.text = "You survived" if won else "You fell"
	summary.text = "%s     /     Level %d" % [run.clock_text(), player.level]
	var notice: String = StageCarry.unlocks.record_result(won, run.frenzy)
	if not notice.is_empty():
		summary.text += "\n" + notice
	restart_button.text = "Play again" if won else "Try again"
	stay_button.visible = won
	next_stage_button.visible = won and get_tree().current_scene.scene_file_path != "res://traversal/outer_gardens.tscn"
	charms.visible = not _picks.is_empty()
	for child in charms.get_children():
		child.queue_free()
	for item: Upgrade in _picks:
		_add_print(item, _picks[item])
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	restart_button.grab_focus()

func _add_print(item: Upgrade, count: int) -> void:
	var entry := VBoxContainer.new()
	var icon := TextureRect.new()
	icon.texture = item.illustration
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(105, 92)
	var label := Label.new()
	label.text = item.display_name
	if count > 1:
		label.text += " ×%d" % count
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 23)
	label.add_theme_color_override("font_color", Color("#ffefca"))
	charms.add_child(entry)
	entry.add_child(icon)
	entry.add_child(label)

func _on_next_stage() -> void:
	var carry = get_node_or_null("/root/StageCarry")
	if carry:
		carry.capture(player, get_tree().current_scene.get_node_or_null("Relics"))
	get_tree().paused = false
	visible = false
	get_tree().change_scene_to_file("res://traversal/outer_gardens.tscn")

func _on_stay() -> void:
	get_tree().paused = false
	visible = false
	run.continue_after_victory()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ui/menu/title.tscn")
