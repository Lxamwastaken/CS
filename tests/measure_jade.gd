extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/measure_jade.gd -- --layout-seed=42
const Jade := preload("res://items/gem.tscn")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	var player: Player = current_scene.get_node("Player")
	var course = current_scene.get_node("Course")
	var drops: Array[Gem] = []
	for count in [0, 500, 2000, 5000]:
		for i in range(drops.size(), count):
			var drop := Jade.instantiate() as Gem
			var point := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * (12 + i % 40)
			point += player.position
			point.y = course.height_at(point) + 1.0
			drop.position = point
			current_scene.add_child(drop)
			drops.append(drop)
		for tick in 20:
			await process_frame
		var times := PackedInt64Array()
		for tick in 90:
			var start := Time.get_ticks_usec()
			await process_frame
			times.append(Time.get_ticks_usec() - start)
		times.sort()
		print("JADE count=%d p50_us=%d p95_us=%d nodes=%d" % [count, times[45], times[85], get_node_count()])
	for drop in drops:
		if not is_instance_valid(drop) or drop._pulling:
			push_error("Idle drop moved or collected")
			quit(1)
			return
	current_scene.queue_free()
	await process_frame
	quit()
