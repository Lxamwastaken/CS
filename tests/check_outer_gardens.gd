extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_outer_gardens.gd
## Play the route with mapped keys. Only the ambient waves and jade pickups are isolated.
const Routes := preload("res://traversal/shrines/shrines.gd")
const Chests := preload("res://relics/relics.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
var player: Player
var routes: Routes
var loot: Chests
var failures := 0
var west_guided := false

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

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

func _walk(code: Key, axis: int, target: float) -> void:
	var sign_before := signf(target - player.position[axis])
	_key(code, true)
	for tick in 650:
		await physics_frame
		if routes.prompt.visible and routes.prompt.text.contains("Slipjaw") and player.position.x < 0:
			if player.position.distance_to(routes.altars[1].position) > 20:
				west_guided = true
		if paused or (target - player.position[axis]) * sign_before <= 0:
			break
	_key(code, false)
	for tick in 12:
		await physics_frame
	_check(absf(player.position[axis] - target) < 2.5, "Reach %s on axis %d at %s" % [target, axis, player.position])

func _test() -> void:
	seed(42)
	change_scene_to_file("res://ui/menu/title.tscn")
	await scene_changed
	await process_frame
	var home := current_scene.get_node("Menu/Center/Box/Home") as Control
	_check(root.get_visible_rect().encloses(home.get_global_rect()), "All title choices fit")
	(home.get_node("Outer") as Button).pressed.emit()
	await scene_changed
	routes = current_scene.get_node("Shrines") as Routes
	player = routes.player
	loot = current_scene.get_node("Relics") as Chests
	routes.spawner.timer.stop()
	# Even at the wall the chase camera must stay in front of the new art.
	var lens := player.get_node("CameraPivot/Camera3D") as Camera3D
	var reach := routes.course.half_extent + lens.position.length() + absf(lens.h_offset)
	var rim := current_scene.get_node("SpillwayGardens/Rim")
	var west := rim.get_node("Arch02/SlipjawFangs") as MeshInstance3D
	var east := rim.get_node("Arch03/TollmanBell") as MeshInstance3D
	_check(west.is_visible_in_tree() and (west.global_transform * west.get_aabb()).end.x < -reach, "Fangs clear the camera")
	_check(east.is_visible_in_tree() and (east.global_transform * east.get_aabb()).position.x > reach, "Bell clears the camera")
	player.pickup_range = 0.0
	loot._rng.seed = 42
	for tick in 15:
		await physics_frame
	_check(routes.course.half_extent == 48 and loot.chests.size() == 1, "Expanded bounds and starting chest")
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	for tick in 90:
		await physics_frame
		if player.position.z < 10.8:
			break
	_key(KEY_SPACE, true)
	for tick in 45:
		await physics_frame
	_key(KEY_SPACE, false)
	_key(KEY_SHIFT, false)
	_check(player.position.z < -2, "Original jump still clears")
	await _walk(KEY_W, Vector3.AXIS_Z, -37)
	var chest_x := loot.chests[0].position.x
	if absf(chest_x - player.position.x) > 1:
		await _walk(KEY_A if chest_x < player.position.x else KEY_D, Vector3.AXIS_X, chest_x)
	print("Gold chest at ", player.position, " after ", routes.run.elapsed, " s")
	var outside := 0
	for i in 64:
		var point := routes.spawner._spawn_position()
		_check(absf(point.z) <= 46.0 and is_equal_approx(point.y, routes.course.height_at(point) + 0.02), "Spawn on the expanded course")
		if point.z < -30.0:
			outside += 1
	_check(outside > 0, "Waves follow the player beyond the old wall")
	await _tap(KEY_E)
	_check(paused and loot.choices.choosing_relic and player.level == 1, "Relic without a free level")
	await _tap(KEY_SPACE)
	await _tap(KEY_1)
	_check(not paused and loot.chests.is_empty() and loot._sites.size() == 5, "Opening consumes one timed slot")
	# Cut across the northwest bend, then cross the original south deck to the east.
	if absf(player.position.x + 3) > 1:
		await _walk(KEY_D if player.position.x < -3 else KEY_A, Vector3.AXIS_X, -3)
	_key(KEY_S, true)
	await _walk(KEY_A, Vector3.AXIS_X, -37)
	_key(KEY_S, false)
	_check(west_guided, "Identify Slipjaw while still more than 20 m away")
	await _challenge(1, Visitor.Species.SLIPJAW)
	await _walk(KEY_D, Vector3.AXIS_X, 37)
	_check(routes.prompt.visible and routes.prompt.text.contains("Tollman"), "Identify Tollman at the east bend")
	await _challenge(0, Visitor.Species.TOLLMAN)
	_check(routes.spent == [true, true] and player.level == 3, "One choice per detour")
	_check(routes.player.auto_attack.bonus_targets == 2, "Twin jade still applies")
	routes.run.elapsed = 149.5
	await physics_frame
	await physics_frame
	_check(loot.chests.is_empty(), "No extra chest")
	routes.run.elapsed = 150
	await physics_frame
	await physics_frame
	_check(loot.chests.size() == 1, "Second timed chest")
	player.take_damage(player.health)
	(current_scene.get_node("CanvasLayer/Center/Box/RestartButton") as Button).pressed.emit()
	await scene_changed
	_check(current_scene.scene_file_path == "res://traversal/outer_gardens.tscn", "Retry keeps map")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Outer Gardens failures: ", failures)
	quit(1 if failures else 0)

func _challenge(index: int, species: int) -> void:
	await _walk(KEY_S if index == 1 else KEY_W, Vector3.AXIS_Z, 0)
	_check(routes.prompt.visible and routes.active == -1, "Walk onto shrine without starting it")
	var limit := routes.spawner.max_enemies
	routes.spawner.max_enemies = 0
	await _tap(KEY_E)
	var name_at_gate := "Tollman" if index == 0 else "Slipjaw"
	_check(routes.active == -1 and routes.prompt.text.contains(name_at_gate), "Blocked challenge still names the keeper")
	routes.spawner.max_enemies = limit
	await physics_frame
	print(routes.prompt.text, " at ", player.position, " after ", routes.run.elapsed, " s")
	await _tap(KEY_E)
	if not is_instance_valid(routes.keeper):
		_check(false, "Wake keeper")
		return
	_check(routes.keeper.species == species and not paused, "Right miniboss without a relic prompt")
	var attacked := false
	for tick in 850:
		await physics_frame
		if routes.state == Routes.State.OPEN or paused:
			break
		if routes.keeper.state == Visitor.State.ATTACK:
			attacked = true
			if species == Visitor.Species.SLIPJAW:
				_check(routes.keeper.aim.x < -33, "Pounce aims beyond the original wall")
	_check(attacked and routes.state == Routes.State.OPEN, "Real attacks and kunai defeat the keeper")
	await _walk(KEY_S, Vector3.AXIS_Z, 18)
	_check(paused and loot.choices.pending == 1 and not loot.choices.choosing_relic, "One shrine pick")
	await _tap(KEY_1)
