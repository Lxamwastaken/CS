extends "res://tests/record_baseline.gd"

func _initialize() -> void:
	super._initialize()
	_test.call_deferred()

func _key(code: Key) -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = down
		root.push_input(key)

func _test() -> void:
	await scene_changed
	await process_frame
	current_scene.get_node("Menu/Center/Box/Home/OpenGardens").grab_focus()
	_key(KEY_ENTER)
	await scene_changed
	var sample = current_scene.get_node("Baseline")
	var run = sample.run
	run.set_process(false)
	sample.waves.timer.stop()
	run.elapsed = 4.0
	sample.player.take_damage(10)
	run.elapsed = 7.0
	_key(KEY_F9)
	run.elapsed = 10.0
	_key(KEY_F9)
	sample.player.health_changed.emit(92, 100)
	run.elapsed = 20.0
	sample.waves._arrivals = 8
	await process_frame
	await process_frame
	var ok: bool = sample.hits == 1 and sample.previous_hits == 1 and sample.previous_arrivals == 8 and sample.first_dodge == 7.0
	run.elapsed = 22.0
	sample.player.take_damage(10)
	ok = ok and sample.longest == 18.0 and sample.hits == 2
	change_scene_to_file("res://traversal/outer_gardens.tscn")
	await scene_changed
	sample = current_scene.get_node("Baseline")
	ok = ok and sample.hits == 0 and sample.first_dodge < 0
	sample.player.take_damage(1000, "Boss pulse")
	ok = ok and sample.hits == 1 and sample.run.death_cause == "Boss pulse"
	paused = false
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	sample = current_scene.get_node("Baseline")
	ok = ok and sample.swarm_trial == ("--vale-swarms" in OS.get_cmdline_user_args())
	sample.waves.timer.stop()
	sample.waves._spawn_one()
	# SceneTree.process_frame fires before the observer samples each frame.
	await process_frame
	await process_frame
	await process_frame
	_key(KEY_F9)
	ok = ok and sample.peak_alive == 1 and sample.first_dodge >= 0
	ok = ok and sample._p95_us() > 0
	paused = true
	ok = ok and sample.last_frame_us == 0
	paused = false
	sample.frame_times = PackedInt64Array(range(20, 0, -1))
	ok = ok and sample._p95_us() == 19 and sample.frame_times[0] == 20
	print("Baseline observer passed: ", ok)
	quit(0 if ok else 1)
