extends SceneTree
## Run at 60 Hz on Sunfall with and without --crescent-return.
var player: Player
var run: RunManager
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _guard(offset: Vector3) -> Enemy:
	var guard := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	guard.position = player.position + offset
	current_scene.add_child(guard)
	guard._entering(2.0)
	return guard

func _strafe(down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_D
	event.keycode = KEY_D
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _throw(move: bool, lost: bool, expected: int) -> void:
	var blade := player.crescent
	player.position = Vector3(0, 0.34, 0)
	player.velocity = Vector3.ZERO
	blade.timer.start(10.0)
	for tick in 3:
		await physics_frame
	var primary := _guard(Vector3(0, 0, -6))
	var first := _guard(Vector3(2.25, 0, -3))
	var second := _guard(Vector3(4.0, 0, -1.5))
	var high := _guard(Vector3(1, 3, -4))
	run.damage_by_source.clear()
	blade._launch(primary)
	if lost:
		primary.queue_free()
	if move:
		_strafe(true)
	for tick in 50:
		await process_frame
		if not blade._active:
			break
	_strafe(false)
	_check(not blade._active and not blade._blade.visible, "Return completes")
	if not lost:
		_check(primary.max_health - primary.health == blade.damage, "Primary hit once")
	_check(first.max_health - first.health == expected, "Steered return damage")
	_check(second.health == second.max_health and high.health == high.max_health, "One extra enemy at blade height")
	_check(run.damage_by_source.get("Crescent Return", 0) == expected, "Return credit")
	print("strafe=", move, " lost=", lost, " encore=", run.encore, " ", run.damage_by_source)
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	await process_frame

func _test() -> void:
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	player = current_scene.get_node("Player")
	run = current_scene.get_node("RunManager")
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	player.crescent.equipped = true
	var args := OS.get_cmdline_user_args()
	var trial := "--crescent-return" in args and "--vale-swarms" not in args
	_check(player.crescent.return_trial == trial, "Separate trial flags")
	await _throw(false, false, 0)
	await _throw(true, false, player.crescent.damage if trial else 0)
	await _throw(true, true, 0)
	run.encore = true
	run.encore_round = 11
	await _throw(true, false, 0)
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Return failures ", failures)
	quit(int(failures > 0))
