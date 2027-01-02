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
	_key(KEY_F7)
	var no_marker: bool = sample.marker_count == 0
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
	var ok: bool = no_marker and sample.hits == 1 and sample.previous_hits == 1 and sample.previous_arrivals == 8 and sample.first_dodge == 7.0
	ok = ok and sample.next_window == 40 and sample.window_dodges == 0
	_key(KEY_F6)
	ok = ok and sample.first_detour == 20.0 and sample.longest_gap == 10.0
	run.elapsed = 22.0
	sample.player.take_damage(10)
	ok = ok and sample.longest == 18.0 and sample.hits == 2
	change_scene_to_file("res://traversal/outer_gardens.tscn")
	await scene_changed
	sample = current_scene.get_node("Baseline")
	ok = ok and sample.hits == 0 and sample.first_dodge < 0
	ok = ok and sample.marker_count == 0 and sample.first_detour < 0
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
	ok = ok and sample.window_dodges == 1 and sample.next_window == 10
	ok = ok and sample._p95_us() > 0
	ok = ok and sample.layout_seed == current_scene.get_node("Relics").site_rng.seed
	sample.run.set_process(false)
	sample.run.elapsed = 12.0
	sample.player.add_xp(sample.player.xp_needed)
	await process_frame
	_key(KEY_F6)
	ok = ok and paused and sample.first_detour < 0
	_key(KEY_1)
	await process_frame
	ok = ok and not paused and sample.rewards.size() == 1 and sample.first_build < 0
	_key(KEY_F7)
	sample.run.elapsed = 16.0
	_key(KEY_F7)
	ok = ok and sample.first_build == 12.0 and sample.marker_count == 3
	ok = ok and sample.window_dodges == 0 and sample.next_window == 20
	ok = ok and _check_crowd(sample)
	paused = true
	ok = ok and sample.last_frame_us == 0
	paused = false
	sample.frame_times = PackedInt64Array(range(20, 0, -1))
	ok = ok and sample._p95_us() == 19 and sample.frame_times[0] == 20
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Baseline observer passed: ", ok)
	quit(0 if ok else 1)

func _check_crowd(sample: Observer) -> bool:
	if Observer._surrounded(PackedFloat64Array([-0.2, 0.0, 0.2])):
		return false
	if Observer._surrounded(PackedFloat64Array([-PI, -PI * 0.5, 0.0])):
		return false
	var previous := sample.nearby_sum
	var rings := sample.surrounded
	var foes: Array[Enemy] = []
	for i in 4:
		var guard := preload("res://enemies/enemy.tscn").instantiate() as Enemy
		current_scene.add_child(guard)
		guard.global_position = sample.player.global_position + Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 3) * (3.0 if i < 3 else 5.0)
		foes.append(guard)
	sample._sample_crowd()
	if sample.nearby_sum != previous:
		return false  # Arrival animations are harmless.
	for guard in foes:
		guard._entering(2.0)
	sample._sample_crowd()
	if sample.nearby_sum != previous + 3 or sample.surrounded != rings + 1:
		return false
	foes[0].queue_free()
	foes[1].health = 0
	sample._sample_crowd()
	return sample.nearby_sum == previous + 4 and sample.surrounded == rings + 1
