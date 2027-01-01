extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_unlocks.gd
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

const Unlocks = preload("res://systems/unlocks.gd")

func _run() -> void:
	var path := "user://unlock_test_%s.cfg" % Time.get_ticks_usec()
	var carry = root.get_node("StageCarry")
	carry.unlocks = Unlocks.new(path)
	carry.select_character(2)
	_check(carry.selected_character == 0, "Locked profile unavailable")
	carry.unlocks.record_result(false, true)
	carry.unlocks.record_result(true, false)
	_check(not FileAccess.file_exists(path), "Loss and encore grant nothing")
	var old := ConfigFile.new()
	old.set_value("future", "other", 7)
	old.save(path)
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var run = get_first_node_in_group("run_manager")
	run.start_frenzy()
	run.frenzy_spawned = run.frenzy_total
	run._process(0.01)
	_check(current_scene.get_node("CanvasLayer").summary.text.contains("Lookout unlocked"), "First clear notice")
	paused = false
	current_scene.free()
	carry.unlocks = Unlocks.new(path)
	_check(carry.unlocks.lookout and carry.unlocks.record_result(true, true) == "", "Reload and repeat")
	var saved := ConfigFile.new()
	_check(saved.load(path) == OK and saved.get_value("future", "other") == 7, "Unknown keys survive")
	var menu = load("res://ui/menu/menu.tscn").instantiate()
	root.add_child(menu)
	menu.lookout_button.grab_focus()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key)
		await process_frame
	_check(carry.selected_character == 2, "Enter selects unlocked Lookout")
	menu.queue_free()
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var attack = current_scene.get_node("Player").auto_attack
	_check(attack.attack_range == 12.0 and is_equal_approx(attack.timer.wait_time, 0.60), "Range and cadence trade")
	DirAccess.remove_absolute(path)
	print("Unlock failures: ", failures)
	quit(1 if failures else 0)
