extends SceneTree
## Run at fixed 60 Hz with mapped keys and real course collision.
const Loot := preload("res://relics/relics.gd")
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

func _tap(code: Key) -> void:
	_key(code, true)
	await physics_frame
	await physics_frame
	_key(code, false)
	await physics_frame
	await physics_frame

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
	change_scene_to_file("res://traversal/gold_crest.tscn")
	await scene_changed
	var spawner := current_scene.get_node("Spawner")
	spawner.timer.stop()
	player = current_scene.get_node("Player")
	var gate := current_scene.get_node("BossGate")
	var marker := gate.get_node("Guide/Marker") as Label
	var run := current_scene.get_node("RunManager") as RunManager
	for frame in 30:
		await physics_frame
	_check(not gate.discovered and not marker.visible, "No directions before discovery")
	var start := player.position
	var goal: Vector3 = gate.position
	var course := current_scene.get_node("Course") as HighRoad
	for x in [-3.2, 0.0, 3.2]:
		_check(is_equal_approx(course.height_at(goal + Vector3(x, 0, 2.4)), goal.y), "Level gate footing")
	await _walk(KEY_S, 2, goal.z)
	await _walk(KEY_A, 0, 8)
	_check(not gate.discovered, "Passing a shrine does not find the gate")
	await _walk(KEY_A, 0, goal.x)
	_check(gate.discovered and marker.visible and marker.text.contains("Summon"), "Walk from spawn to the medallion")
	var hint := current_scene.get_node("hud/Interact") as Label
	_check(hint.visible and hint.text.contains("[E]  Summon"), "Show the boss action in range")
	_check(gate.arch.transparency > 0.7, "Arch clears the chase camera")
	_check(not paused and not spawner.boss_spawned and not run.frenzy, "Discovery alone starts no encounter")
	await _walk(KEY_D, 0, 18)
	_check(marker.visible and marker.text.ends_with("left"), "Gate remains marked after leaving")
	_check(not hint.visible, "Clear the boss action out of range")
	_check(gate.arch.transparency == 0.0, "Restore gate at distance")
	player.view_yaw = PI
	for frame in 3:
		await physics_frame
	_check(marker.text.ends_with("right"), "Bearing follows the camera")
	player.view_yaw = 0.0
	_check(root.get_visible_rect().encloses(marker.get_global_rect()), "Marker on screen")
	for path in ["Relics/Guide/Nearest", "Shrines/Guide/Prompt"]:
		var other := current_scene.get_node(path) as Control
		_check(not marker.get_global_rect().intersects(other.get_global_rect()), "Separate from " + path)

	# Rejoin the same terrace from the opening reward and a missed jump.
	for z in [-37.0, 0.85]:
		player.position = Vector3(start.x, 0, z)
		player.position.y = course.height_at(player.position) + 0.04
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
		for frame in 20:
			await physics_frame
		var began := Engine.get_physics_frames()
		await _walk(KEY_D, 0, 31)
		await _walk(KEY_S, 2, goal.z)
		await _walk(KEY_A, 0, goal.x)
		print("From z ", z, " ticks ", Engine.get_physics_frames() - began)
		_check(player.position.distance_to(goal) < 1 and marker.visible, "Return without upgrades or jumps")
	var loot := current_scene.get_node("Relics") as Loot
	loot._spawn(goal)
	await _tap(KEY_E)
	_check(paused and loot.choices.choosing_relic and not spawner.boss_spawned, "Coffin takes priority over gate")
	await _tap(KEY_SPACE)
	await _tap(KEY_1)
	_check(not paused and not spawner.boss_spawned, "Reward never summons")
	loot.shrines.active = 0
	await _tap(KEY_E)
	_check(not spawner.boss_spawned and marker.text.contains("shrine"), "No overlap with an active shrine")
	loot.shrines.active = -1
	run.elapsed = run.boss_time + 30
	for frame in 4:
		await physics_frame
	_check(not spawner.boss_spawned and marker.visible, "Wait past eight minutes for input")
	_check(loot.shrines.seals[0].visible, "Keep unspent shrines available while waiting")
	await _tap(KEY_E)
	await _tap(KEY_E)
	_check(not marker.visible and get_node_count_in_group("final_boss") == 1, "One late boss")
	_check(not loot.shrines.seals[0].visible, "Retire idle shrines after activation")
	reload_current_scene()
	await scene_changed
	await physics_frame
	_check(not current_scene.get_node("BossGate").discovered, "Retry resets discovery")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Gate failures ", failures)
	quit(1 if failures else 0)
