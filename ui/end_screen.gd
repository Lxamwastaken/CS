extends CanvasLayer

@onready var message: Label = $Center/Box/Message
@onready var summary: Label = $Center/Box/Summary
@onready var charms: HBoxContainer = $Center/Box/Charms
@onready var restart_button: Button = $Center/Box/RestartButton
@onready var stay_button: Button = $Center/Box/StayButton
@onready var next_stage_button: Button = $Center/Box/NextStageButton

var run: RunManager
var player: Player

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
	run.charm_counts[upgrade] = run.charm_counts.get(upgrade, 0) + 1

func _show(won: bool) -> void:
	if visible:
		return
	message.text = "You survived" if won else "You fell"
	var seconds := floori(run.prior_seconds + run.elapsed)
	summary.text = "%02d:%02d     /     Level %d" % [seconds / 60, seconds % 60, player.level]
	if run.encore_round > 0:
		summary.text += "     /     Endless %d" % run.encore_round
	if not won:
		summary.text += "     /     Fell to %s" % run.death_cause
	$Center/Box/Location/Place.text = _route().to_upper()
	$Center/Box/Report.text = run.damage_report() + "\n" + _discoveries()
	var notice: String = StageCarry.unlocks.record_result(won, run.frenzy)
	if not notice.is_empty():
		summary.text += "\n" + notice
	restart_button.text = "Play again" if won else "Try again"
	stay_button.visible = won
	if run.encore_round >= 0:
		stay_button.text = "Endless %d  /  %d s" % [run.encore_round + 1, ceili(run.encore_duration)]
	next_stage_button.visible = won and get_tree().current_scene.scene_file_path not in [
		"res://traversal/outer_gardens.tscn", "res://traversal/sunfall_vale.tscn"]
	charms.visible = not run.charm_counts.is_empty()
	for child in charms.get_children():
		child.queue_free()
	for item: Upgrade in run.charm_counts:
		_add_print(item, run.charm_counts[item])
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	restart_button.grab_focus()

func _route() -> String:
	var scene := get_tree().current_scene
	var route := scene.scene_file_path.get_file().get_basename().capitalize()
	if route == "Main":
		route = "Spillway Gardens"
	var loot := scene.get_node_or_null("Relics")
	if loot and loot.get("site_rng") != null:
		route += "  /  Layout seed %d" % loot.site_rng.seed
	return route if run.prior_route.is_empty() else run.prior_route + "  →  " + route

func _discoveries() -> String:
	var names := PackedStringArray()
	var effects := get_tree().current_scene.get_node_or_null("Relics/Effects")
	if effects:
		for id in effects.ranks.size():
			if effects.ranks[id] > 0:
				names.append(preload("res://relics/relic.gd").NAMES[id])
	return "Relics discovered    " + ("None" if names.is_empty() else "  /  ".join(names))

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
		carry.previous_result = {"route": _route(), "seconds": run.prior_seconds + run.elapsed,
			"charms": run.charm_counts.duplicate(), "damage": run.damage_by_source.duplicate()}
		carry.capture(player, get_tree().current_scene.get_node_or_null("Relics"))
	get_tree().paused = false
	visible = false
	get_tree().change_scene_to_file("res://traversal/outer_gardens.tscn")

func _on_stay() -> void:
	if not visible or not stay_button.visible or run.running:
		return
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
