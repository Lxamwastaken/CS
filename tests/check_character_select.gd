extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_character_select.gd
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	var carry = root.get_node("StageCarry")
	var menu = load("res://ui/menu/menu.tscn").instantiate()
	root.add_child(menu)
	menu.swift_button.grab_focus()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key)
		await process_frame
	_check(carry.selected_character == 1, "Enter selects Swift")
	menu.queue_free()
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var player = current_scene.get_node("Player")
	_check(player.speed == 11.5 and player.max_health == 85 and player.auto_attack.damage == 8, "Swift stats")
	_check(carry.selected_character == 1, "Pause menu keeps selection")
	player.speed += 2.0
	player.health = 54
	carry.capture(player, current_scene.get_node_or_null("Relics"))
	change_scene_to_file("res://traversal/outer_gardens.tscn")
	await scene_changed
	player = current_scene.get_node("Player")
	_check(is_equal_approx(player.jump_impulse, 17.4) and player.speed == 13.5 and player.health == 54, "Stage carries jump and build")
	reload_current_scene()
	await scene_changed
	player = current_scene.get_node("Player")
	_check(player.speed == 11.5 and player.health == 85, "Retry resets upgrades")
	carry.select_character(0)
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	player = current_scene.get_node("Player")
	_check(player.speed == 9.0 and player.max_health == 100, "Default profile")
	print("Character selection failures: ", failures)
	quit(1 if failures else 0)
