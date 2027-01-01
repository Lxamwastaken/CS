extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_momentum.gd
var failures := 0
var player: Player

func _initialize() -> void:
	_run.call_deferred()

func _key(code: Key, down: bool) -> void:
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
	for path in ["res://scenes/main.tscn", "res://traversal/high_road.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
		player = current_scene.get_node("Player")
		for stacks in [0, 5]:
			for i in stacks:
				player.apply_upgrade(preload("res://upgrades/Swift_Feet.tres"))
			if player.quick_start:
				await _launch("up", true)
				var banked := await _launch("down", true)
				_check(banked > player.speed * 1.8, "Downhill slide jump carries momentum")
			else:
				await _launch("flat", true)
				await _wall_jump()
				await _corner()
				await _steer()
		if player.quick_start:
			for i in 9:
				player.apply_upgrade(preload("res://upgrades/Swift_Feet.tres"))
			await _launch("down", true)
		current_scene.queue_free()
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Momentum failures: ", failures)
	quit(1 if failures else 0)

func _launch(route: String, release: bool) -> float:
	var uphill := route == "up"
	var downhill := route == "down"
	player.position = Vector3(-3, 5.35, 22) if downhill else Vector3(-3, 2.8, 12)
	if route == "flat":
		player.position = Vector3(0, 0.1, 20)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	for tick in 24:
		await physics_frame
	_check(player.is_on_floor(), "Settle before launch")
	var forward := KEY_S if uphill else KEY_W
	Input.action_press("move_forward" if not uphill else "move_back")
	Input.action_press("slide")
	for tick in (90 if downhill else 7):
		await physics_frame
		_check_cap()
		if downhill and player.position.z < 10.8:
			break
	var before := absf(player.velocity.z)
	Input.action_release("slide")
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	_check_cap()
	var launch := absf(player.velocity.z)
	_check(player.velocity.y > 0 and not player.sliding, "Jump leaves slide pose")
	Input.action_release("slide")
	if uphill:
		Input.action_release("jump")
	for tick in 100:
		await physics_frame
		_check_cap()
		if player.is_on_floor():
			break
	print(route, " speed ", player.speed, " release ", release, " before ", before, " launch ", launch, " landed ", absf(player.velocity.z), " at ", player.position)
	_check(player.is_on_floor(), "Return to floor")
	if downhill:
		_check(launch >= minf(before * 0.98, Player.MAX_TRAVERSAL_SPEED), "Carry banked speed across the lip")
		_check(player.position.z < -2 and player.position.y > 2.2, "Land on north deck")
	Input.action_release("jump")
	Input.action_release("move_forward")
	Input.action_release("move_back")
	return launch

func _check_cap() -> void:
	var horizontal := Vector2(player.velocity.x, player.velocity.z)
	_check(horizontal.length() <= Player.MAX_TRAVERSAL_SPEED + 0.001, "Horizontal cap")

func _wall_jump() -> void:
	player.position = Vector3(27.0, 0.1, 0.0)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	for frame in 30:
		await physics_frame
	Input.action_press("move_right")
	Input.action_press("jump")
	for frame in 12:
		await physics_frame
	Input.action_release("jump")
	var touched := false
	for frame in 60:
		await physics_frame
		if player.is_on_wall() and not player.is_on_floor():
			touched = true
			break
	_check(touched, "Reach a vertical wall while airborne")
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("jump")
	_check(player.velocity.y > 0.0 and player.velocity.x < -1.0, "Wall jump redirects away from the wall")
	_check(Vector2(player.velocity.x, player.velocity.z).length() <= Player.MAX_TRAVERSAL_SPEED + 0.001, "Wall jump respects the cap")
	Input.action_release("move_right")

func _corner() -> void:
	player.position = Vector3(29.4, 0.1, -29.4)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	for frame in 40:
		await physics_frame
	_key(KEY_W, true)
	_key(KEY_D, true)
	var launches := 0
	var touched := false
	for frame in 95:
		if frame % 10 == 0:
			_key(KEY_SPACE, true)
		elif frame % 10 == 2:
			_key(KEY_SPACE, false)
		var before := player.velocity.y
		await physics_frame
		_check_cap()
		if player.velocity.y > before + 3.0 and player.velocity.y > 1.0:
			launches += 1
		if player.is_on_wall() and not player.is_on_floor():
			touched = true
		if launches > 0 and player.is_on_floor():
			break
	for code in [KEY_W, KEY_D, KEY_SPACE]:
		_key(code, false)
	_check(touched and launches == 2 and player.is_on_floor(), "Corner allows one kick then forces landing")

func _steer() -> void:
	# Corner mashing can leave an ordinary jump buffered for the next landing.
	player.position = Vector3(0, 0.1, 15)
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	for frame in 60:
		await physics_frame
	_check(player.is_on_floor(), "Settle before steering")
	_key(KEY_W, true)
	for frame in 12:
		await physics_frame
	_key(KEY_SPACE, true)
	for frame in 6:
		await physics_frame
	_key(KEY_SPACE, false)
	_key(KEY_D, true)
	for frame in 8:
		await physics_frame
		_check_cap()
	_check(not player.is_on_floor() and player.velocity.x > 1 and player.velocity.z < -1, "Steer diagonally while airborne")
	_key(KEY_D, false)
	_key(KEY_W, false)
	for frame in 40:
		await physics_frame
