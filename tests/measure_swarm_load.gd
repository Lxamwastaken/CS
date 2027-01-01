extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/measure_swarm_load.gd
## Stress probe only. It does not alter normal spawn budgets or balance.

const ENEMY := preload("res://enemies/enemy.tscn")
const COUNTS := [100, 250, 500]
const SAMPLE_FRAMES := 60

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var player := current_scene.get_node("Player") as Player
	var run := current_scene.get_node("RunManager") as RunManager
	var spawner := current_scene.get_node_or_null("Spawner")
	if spawner:
		spawner.process_mode = Node.PROCESS_MODE_DISABLED
	player.get_node("AutoAttack").process_mode = Node.PROCESS_MODE_DISABLED
	player.get_node("CrescentAttack").process_mode = Node.PROCESS_MODE_DISABLED
	run.running = false
	for count in COUNTS:
		var spawned: Array[Enemy] = []
		for index in count:
			var foe := ENEMY.instantiate() as Enemy
			foe.target = player
			foe.global_position = player.global_position + Vector3(cos(index * TAU / count), 0.0, sin(index * TAU / count)) * 14.0
			current_scene.add_child(foe)
			spawned.append(foe)
		await process_frame
		var start := Time.get_ticks_usec()
		for frame in SAMPLE_FRAMES:
			await physics_frame
		var elapsed_ms := float(Time.get_ticks_usec() - start) / 1000.0
		print("SWARM_LOAD count=%d frames=%d wall_ms=%.2f avg_frame_ms=%.3f" % [
			count, SAMPLE_FRAMES, elapsed_ms, elapsed_ms / SAMPLE_FRAMES])
		for foe in spawned:
			if is_instance_valid(foe):
				foe.queue_free()
		await process_frame
	current_scene.queue_free()
	quit()
