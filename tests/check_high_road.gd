extends SceneTree
## Run godot --headless --fixed-fps 60 --script res://tests/check_high_road.gd
## Drive the actual controller across the course without changing its tuning.

const Spawn := preload("res://systems/spawner.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
const START := Vector3(-3, 5.35, 22)
var player: Player
var road: HighRoad
var failed := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		push_error(message)

func _run() -> void:
	seed(42)
	root.set_meta("comparison_routes", true)
	change_scene_to_file("res://ui/menu/title.tscn")
	await scene_changed
	var trial := current_scene.get_node("Menu/Center/Box/Home/Trial") as Button
	trial.pressed.emit()
	await scene_changed
	road = current_scene.get_node("Course") as HighRoad
	player = current_scene.get_node("Player") as Player
	var spawner := current_scene.get_node("Spawner") as Spawn
	spawner.process_mode = Node.PROCESS_MODE_DISABLED
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	_check(player.position.is_equal_approx(START), "Trial starts on the south deck")
	for i in 32:
		var spot := spawner._spawn_position(i)
		_check(is_equal_approx(spot.y, road.height_at(spot) + 0.02), "Spawn must follow the floor")

	await _jump_gap(false)
	await _jump_gap(true)
	await _bypass()
	await _wall()
	await _toll()
	_release()
	player.take_damage(player.health)
	var retry := current_scene.get_node("CanvasLayer/Center/Box/RestartButton") as Button
	retry.pressed.emit()
	await scene_changed
	_check(current_scene.has_node("Course"), "Retry must stay on High Road")
	for frame in 120:
		await physics_frame
		if has_group(&"pursuit_visitors"):
			break
	_check(has_group(&"pursuit_visitors"), "Real run must spawn a visitor")
	current_scene.queue_free()
	await process_frame
	# The audio mixer runs in real time even under --fixed-fps. Allow the
	# last landing sound to detach before tearing down the headless server.
	OS.delay_msec(150)
	await process_frame
	print("High Road failures: ", failed)
	quit(1 if failed else 0)

func _release() -> void:
	for action: StringName in [&"move_forward", &"slide", &"jump"]:
		Input.action_release(action)

func _place(at: Vector3) -> void:
	_release()
	player.global_position = at
	player.velocity = Vector3.ZERO
	player.sliding = false
	player.reset_physics_interpolation()
	for frame in 20:
		await physics_frame
	_check(player.is_on_floor(), "Player must settle on the course")

func _jump_gap(slide: bool) -> void:
	await _place(START)
	Input.action_press("move_forward")
	if slide:
		Input.action_press("slide")
	for frame in 120:
		await physics_frame
		if player.position.z < 10.8:
			break
	var lip := player.position.z
	_check(lip > 9.35 and lip < 11.0, "Reach takeoff stripe")
	Input.action_press("jump")
	var airborne := false
	for frame in 90:
		await physics_frame
		if not player.is_on_floor():
			airborne = true
		elif airborne:
			break
	_check(airborne and player.is_on_floor(), "Jump and land")
	print("Slide ", slide, " travelled ", snappedf(lip - player.position.z, 0.01), " m to ", player.position)
	Input.action_release("jump")
	if slide:
		_check(player.position.z < -2 and player.position.y > 2.2, "Clear the eleven metre gap")
		Input.action_press("jump")
		await physics_frame
		await physics_frame
		_check(player.velocity.y > 0 and -player.velocity.z > player.speed, "Chain a fast second jump")
	else:
		_check(player.position.y < 0.1 and player.position.z > 0, "Running jump falls into low lane")
		for frame in 36:
			await physics_frame
		_check(player.position.z > -1.2, "Cannot walk straight through the broken lip")
		Input.action_press("jump")
		for frame in 48:
			await physics_frame
		_check(player.position.z < -2 and player.position.y > 2.2, "Jump back up after a miss")

func _bypass() -> void:
	# Follow the eastern shoulder on foot without using slide or jump.
	await _place(Vector3(3, 2.3, 10))
	Input.action_press("move_forward")
	for frame in 125:
		await physics_frame
	_check(player.position.z < -4 and player.position.y > 2.2, "Shoulder must be walkable")

func _wall() -> void:
	await _place(Vector3(22, 0.1, 11))
	Input.action_press("move_forward")
	for frame in 50:
		await physics_frame
	_check(player.position.z > 7.0, "East wall must interrupt a running lap")
	Input.action_press("jump")
	for frame in 55:
		await physics_frame
	_check(player.position.z < 5.0, "Wall is jumpable")

	await _place(Vector3(22, 0.1, 11))
	var tank := preload("res://enemies/enemy_tank.tscn").instantiate() as Enemy
	tank.target = player
	tank.speed = 5
	tank.position = Vector3(22, 0.1, 1)
	current_scene.add_child(tank)
	for frame in 210:
		await physics_frame
		if tank.position.z > 8:
			break
	_check(tank.position.z > 8, "Pursuers can climb the wall")
	tank.queue_free()

	var gem := preload("res://items/gem.tscn").instantiate() as Gem
	gem.position = Vector3(22, 0.45, 3)
	gem.always_pull = true
	current_scene.add_child(gem)
	var before := player.xp
	for frame in 60:
		await physics_frame
		if not is_instance_valid(gem):
			break
		_check(gem.position.y > road.height_at(gem.position), "XP must clear the wall")
	_check(player.xp > before, "XP can cross a wall and be collected")

func _toll() -> void:
	await _place(Vector3(-3, 2.3, -4))
	var bell := preload("res://Pursuit/Tollman.tscn").instantiate() as Visitor
	bell.target = player
	bell.position = Vector3(-3, 0.1, 0)
	bell._deployed = true
	current_scene.add_child(bell)
	var before := player.health
	var saw_warning := false
	for frame in 240:
		await physics_frame
		if is_instance_valid(bell._mark) and not saw_warning:
			var frame_3d := bell._mark.global_transform
			var local := frame_3d.affine_inverse() * player.position
			local.y = 0.0
			var point := frame_3d * road.drape(frame_3d, local)
			_check(absf(point.y - player.position.y - 0.058) < 0.03, "Warning follows raised deck")
			saw_warning = true
		if player.health < before:
			break
	_check(saw_warning and player.health == before - bell.attack_damage, "Wave hits grounded player upstairs")
	bell.queue_free()
