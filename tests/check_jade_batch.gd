extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_jade_batch.gd
const Jade := preload("res://items/gem.tscn")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	var player: Player = current_scene.get_node("Player")
	var run: RunManager = current_scene.get_node("RunManager")
	for i in 130:
		var drop := Jade.instantiate() as Gem
		drop.collected.connect(run.collect_gold)
		current_scene.add_child(drop)
		drop.global_position = Vector3(i * 0.1, 1, 0)
	await process_frame
	var batch = current_scene.get_node("JadeBatch")
	var uniforms: Array = batch.paint.shader.get_shader_uniform_list()
	_check(uniforms.any(func(entry): return entry.name == "spin"), "Jade shader exposes spin")
	_check(batch.multimesh.visible_instance_count == 130, "Batch growth")
	var tail: Gem = batch.drops.back()
	var first: Gem = batch.drops[3]
	first.always_pull = true
	for tick in 120:
		await physics_frame
		if not is_instance_valid(first):
			break
	_check(not is_instance_valid(first) and tail._slot == 3, "Compact on collection")
	_check(batch.multimesh.visible_instance_count == 129, "Hide vacated slot")
	_check(run.gold == 1 and player.xp == 1, "First award")
	tail.global_position = player.global_position + Vector3.UP + Vector3.RIGHT * 4
	for tick in 60:
		await physics_frame
		if not is_instance_valid(tail):
			break
	_check(not is_instance_valid(tail) and run.gold == 2 and player.xp == 2, "Swapped pickup")
	for drop in batch.drops:
		drop.queue_free()
	await process_frame
	await process_frame
	_check(batch.multimesh.visible_instance_count == 0, "Empty batch")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Jade batch failures: ", failures)
	quit(1 if failures else 0)
