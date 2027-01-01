extends SceneTree
## Run at fixed 60 Hz with mapped keys and real course collision.
var player: Player
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label + " at " + str(player.position if player else Vector3.ZERO))

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _walk(code: Key, axis: int, target: float) -> void:
	var direction := signf(target - player.position[axis])
	_key(code, true)
	for tick in 550:
		await physics_frame
		if direction * (target - player.position[axis]) <= 0.0:
			break
		_check(tick < 549, "Walk timed out")
	_key(code, false)
	for tick in 12:
		await physics_frame
	_check(absf(player.position[axis] - target) < 1.4, "Walk to %.1f" % target)

func _run() -> void:
	root.set_meta("comparison_routes", true)
	change_scene_to_file("res://ui/menu/title.tscn")
	await scene_changed
	await process_frame
	var home := current_scene.get_node("Menu/Center/Box/Home") as Control
	_check(root.get_visible_rect().encloses(home.get_global_rect()), "Menu fits")
	(home.get_node("Crest") as Button).pressed.emit()
	await scene_changed
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	player = current_scene.get_node("Player")
	var start := player.position
	var chest: Node3D = current_scene.get_node("Relics").chests[0]
	for tick in 25:
		await physics_frame
	var camera := root.get_camera_3d()
	var goal := chest.global_position + Vector3.UP
	_check(camera.is_position_in_frustum(goal), "Coffin in view")
	var ray := PhysicsRayQueryParameters3D.create(camera.global_position, goal, 1, [player.get_rid()])
	_check(player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(), "Clear sightline")
	var shortcut := 0
	for mode in ["jump", "miss", "walk", "swift"]:
		player.position = start
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
		if mode == "swift":
			for i in 5:
				player.apply_upgrade(preload("res://upgrades/Swift_Feet.tres"))
		for tick in 40:
			await physics_frame
		var began := Engine.get_physics_frames()
		if mode in ["jump", "swift"]:
			_key(KEY_W, true)
			_key(KEY_SHIFT, true)
			for tick in 110:
				await physics_frame
				if player.position.z <= 9.25:
					break
			_key(KEY_SPACE, true)
			_key(KEY_SHIFT, false)
			for tick in 65:
				await physics_frame
				if tick > 3 and player.is_on_floor():
					break
			_key(KEY_SPACE, false)
			_key(KEY_W, false)
			print(mode, " landed ", player.position)
			_check(player.is_on_floor() and player.position.z <= -3 and player.position.y > 4, "Clear break")
		else:
			if mode == "miss":
				await _walk(KEY_W, 2, 0.85)
				_check(player.position.y < 1, "Land on low court")
			await _walk(KEY_D, 0, 31)
		await _walk(KEY_W, 2, -37)
		if mode in ["miss", "walk"]:
			await _walk(KEY_A, 0, 18)
		_check(player.position.distance_to(chest.position) < 2.7, "Reach coffin")
		var elapsed := Engine.get_physics_frames() - began
		print(mode, " ticks ", elapsed)
		if mode == "jump":
			shortcut = elapsed
		elif mode == "walk":
			_check(elapsed > shortcut, "Jump saves time")
			await _walk(KEY_D, 0, 31)
			await _walk(KEY_S, 2, 22)
			await _walk(KEY_A, 0, 18)
			_check(player.position.distance_to(start) < 1.5, "Return to crest")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Crest failures ", failures)
	quit(1 if failures else 0)
