extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_endless.gd
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _accept(button: Button) -> void:
	button.grab_focus()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key)

func _test() -> void:
	change_scene_to_file("res://traversal/sunfall_vale.tscn" if "--vale" in OS.get_cmdline_user_args() else "res://scenes/main.tscn")
	await scene_changed
	var run = get_first_node_in_group("run_manager")
	var screen = current_scene.get_node("CanvasLayer")
	var player = current_scene.get_node("Player")
	run.set_process(false)
	var targets: int = player.auto_attack.targets
	var sweep := preload("res://upgrades/Sweep.tres")
	var choices = current_scene.get_node("level_up")
	for pick in 18:
		choices.pending = 1
		choices.show()
		choices._on_picked(sweep)
	run.running = false
	player.level = 27
	run.record_damage("Kunai", 91)
	var start: float = run.elapsed
	run.run_won.emit()
	for wave in range(101):
		_check(player.auto_attack.targets == targets + 18 and run.charm_counts.get(sweep, 0) == 18, "Sweep stacks retained")
		_check(paused and screen.visible, "Stop at each clear")
		if wave > 0:
			_check(screen.stay_button.text.begins_with("Endless %d " % wave), "Next round")
		_accept(screen.stay_button)
		run.continue_after_victory()
		_check(not paused and run.encore and run.encore_round == wave, "Single start")
		_check(run.encore_elapsed == 0 and player.level == 27, "Build retained")
		var last := Node.new()
		current_scene.add_child(last)
		last.add_to_group("enemies")
		run._process(59.0)
		_check(run.running, "No early clear")
		run._process(1.0)
		_check(run.running, "Wait for last enemy")
		last.free()
		run._process(0.0)
	_check(run.elapsed == start + 6060.0 and run.damage_by_source["Kunai"] == 91, "Totals retained")
	_check(screen.summary.text.contains("Endless 100"), "Round on results")
	_accept(screen.restart_button)
	await scene_changed
	run = get_first_node_in_group("run_manager")
	_check(not paused and run.encore_round == -1 and run.damage_by_source.is_empty(), "Fresh retry")
	run.set_process(false)
	run.running = false
	screen = current_scene.get_node("CanvasLayer")
	run.run_won.emit()
	_accept(screen.stay_button)
	run._process(run.encore_duration)
	_accept(screen.stay_button)
	run._process(run.encore_duration)
	_check(paused and screen.summary.text.contains("Endless 1"), "Endless exit checkpoint")
	_accept(screen.get_node("Center/Box/MainMenu"))
	await scene_changed
	_check(not paused and current_scene.scene_file_path == "res://ui/menu/title.tscn", "Leave to title")
	print("Endless failures: ", failures)
	quit(1 if failures else 0)
