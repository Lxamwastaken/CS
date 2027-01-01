extends SceneTree

var player: Player
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var results := {}
	for mode in ["sprint", "slide", "hop"]:
		change_scene_to_file("res://scenes/main.tscn")
		await scene_changed
		current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
		player = current_scene.get_node("Player")
		player.position = Vector3(0, 0.1, 22)
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
		for frame in 30:
			await physics_frame
		Input.action_press("move_forward")
		var start := player.position
		var ticks := 0
		var jumping := false
		for frame in 600:
			await physics_frame
			ticks += 1
			if mode == "slide":
				Input.action_press("slide")
			else:
				Input.action_release("slide")
			if mode == "hop":
				if player.is_on_floor() and not jumping:
					Input.action_press("jump")
					jumping = true
				elif jumping and not player.is_on_floor():
					Input.action_release("jump")
					jumping = false
			if player.position.z <= -22.0:
				break
		Input.action_release("move_forward")
		Input.action_release("slide")
		Input.action_release("jump")
		results[mode] = [ticks, start.distance_to(player.position), player.position]
		current_scene.queue_free()
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Speed comparison ", results)
	if results["hop"][0] >= results["sprint"][0]:
		failures += 1
		push_error("Timed hops must beat sprinting")
	if results["hop"][0] >= results["slide"][0]:
		failures += 1
		push_error("Timed hops must beat repeated sliding")
	quit(1 if failures else 0)
