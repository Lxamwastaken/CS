extends SceneTree
## Fixed 60 Hz. Extend the flat test lane without changing the playable map.
var player: Player
var failures := 0
var held := {}

func _initialize() -> void:
	_run.call_deferred()

func _key(code: Key, down: bool) -> void:
	if held.get(code, false) == down:
		return
	held[code] = down
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	current_scene.get_node("Ground").scale.z = 6.0
	current_scene.get_node("ArenaWalls").scale.z = 6.0
	player = current_scene.get_node("Player")
	for stacks in [0, 5]:
		for i in stacks:
			player.apply_upgrade(preload("res://upgrades/Swift_Feet.tres"))
		var times := {}
		for mode in ["sprint", "slide", "hop", "buffer", "late", "spam", "wall", "chain"]:
			times[mode] = await _race(mode)
		for mode in ["hop", "wall", "chain"]:
			_check(times[mode] < times.slide and times[mode] < times.sprint, mode + " beats both baselines")
		_check(times.buffer < times.slide and times.hop < times.late and times.hop < times.spam, "Timing beats late jumps and mashing")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Speed failures ", failures)
	quit(1 if failures else 0)

func _race(mode: String) -> int:
	player.position = Vector3(29.45, 0.1, 60)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	for tick in 40:
		await physics_frame
	var peak := 0.0
	var ground := 0
	var launches := 0
	var kicks := 0
	var slides := 0
	var was_sliding := false
	var wall := mode in ["wall", "chain"]
	var kicked := false
	var flight_kicks := 0
	var ticks := 0
	_key(KEY_W, true)
	while ticks < 950 and player.position.z > -60.0:
		var floor_now := player.is_on_floor()
		ground = ground + 1 if floor_now else 0
		if floor_now:
			kicked = false
			flight_kicks = 0
		var jump := false
		match mode:
			"hop": jump = ground == 1
			"buffer": jump = ticks == 0 or (player.velocity.y < -8 and player.position.y < 0.8)
			"late": jump = ground == 10
			"spam": jump = ticks % 9 == 3
			"wall", "chain":
				jump = ground == (6 if mode == "wall" else 1) or (player.is_on_wall() and not kicked and not floor_now and player.velocity.y < 6.0)
				if jump and not floor_now:
					kicked = true
		_key(KEY_D, wall and not floor_now and (player.velocity.y < 7.0 or jump))
		_key(KEY_SHIFT, (mode == "slide" and ticks % 3 == 0) or (mode == "spam" and ticks == 0) or (mode == "chain" and ticks == 0))
		_key(KEY_SPACE, jump)
		var last_y := player.velocity.y
		await physics_frame
		ticks += 1
		if player.sliding and not was_sliding:
			slides += 1
		was_sliding = player.sliding
		if player.velocity.y > last_y + 3.0 and player.velocity.y > 1.0:
			launches += 1
			if not floor_now:
				kicks += 1
				flight_kicks += 1
				_check(flight_kicks == 1, "One wall jump per flight")
		peak = maxf(peak, Vector2(player.velocity.x, player.velocity.z).length())
	for code in [KEY_W, KEY_D, KEY_SPACE, KEY_SHIFT]:
		_key(code, false)
	print(player.speed, " ", mode, " ticks ", ticks, " peak ", snappedf(peak, 0.01), " jumps ", launches, " kicks ", kicks, " slides ", slides)
	_check(ticks < 950 and peak <= Player.MAX_TRAVERSAL_SPEED + 0.001, "Finish within the cap")
	_check(wall or kicks == 0, "No free airborne jumps")
	_check(not wall or kicks >= 2, "Repeated wall exits")
	_check(mode != "slide" or slides >= 5, "Multiple actual slides")
	return ticks
