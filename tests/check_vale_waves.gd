extends SceneTree
## Compare the effective interval against the inherited rules at every second.
const Vale := preload("res://traversal/vale_waves.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _compare(waves: Vale, factor: float) -> void:
	waves.experiment = false
	var normal := waves._spawn_interval()
	waves.experiment = true
	if not is_equal_approx(waves._spawn_interval(), normal * factor):
		failures += 1

func _run() -> void:
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	var waves: Vale = current_scene.get_node("Spawner")
	var run := waves.run
	if waves.experiment != ("--vale-swarms" in OS.get_cmdline_user_args()):
		failures += 1
	for second in 301:
		run.elapsed = second
		var factor := 1.0
		if second >= 30 and second < 300:
			if second % 30 < 10:
				factor = 1.0 / 3.0
			elif second % 30 < 20:
				factor = 2.0
		_compare(waves, factor)
		waves.boss_spawned = true
		_compare(waves, 1.0)
		waves.boss_spawned = false
		run.frenzy = true
		_compare(waves, 1.0)
		run.frenzy = false
		run.encore = true
		_compare(waves, 1.0)
		run.encore = false
	run.elapsed = 30.0
	for i in 40:
		var guard := Node.new()
		current_scene.add_child(guard)
		guard.add_to_group("enemies")
	_compare(waves, 1.0)
	current_scene.queue_free()
	await process_frame
	print("Vale wave failures: ", failures)
	quit(int(failures > 0))
