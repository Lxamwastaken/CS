extends SceneTree
## Run at fixed 60 Hz with mapped keys and real course collision.
var player: Player
var goals := {}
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
		if player.is_on_floor():
			for point: Vector2 in goals:
				if point.distance_to(Vector2(player.position.x, player.position.z)) < 1.0:
					goals[point] = true
		if direction * (target - player.position[axis]) <= 0.0:
			break
		_check(tick < 549, "Walk timed out")
	_key(code, false)
	for tick in 12:
		await physics_frame
	_check(absf(player.position[axis] - target) < 1.4, "Walk to %.1f" % target)

func _layout(scene: Node, number: int) -> Array:
	scene.configure(number)
	var shrine := scene.get_node("Shrines")
	var loot := scene.get_node("Relics")
	var sites: Array = loot._layout(RandomNumberGenerator.new())
	_check(sites.size() == 6 and sites[0] == Vector2(18, -37), "Opening stays on the crest")
	_check(shrine.altar_sites[2] == shrine.cache_sites[2], "Pallbearer guards its coffin")
	for i in 3:
		var altar: Vector2 = shrine.altar_sites[i]
		_check(altar.distance_to(shrine.arrival_sites[i]) == 9.0, "Keeper approach")
		sites.append(altar)
		if i != 2:
			sites.append(shrine.cache_sites[i])
	return sites

func _run() -> void:
	# Load after StageCarry is registered for the scene's menu scripts.
	var scene := (load("res://traversal/gold_crest.tscn") as PackedScene).instantiate()
	var gate := scene.get_node("BossGate") as Node3D
	var gate_site := Vector2(gate.position.x, gate.position.z)
	var unique := {}
	for number in scene.COUNT:
		var sites := _layout(scene, number)
		unique[str(sites)] = true
		for i in sites.size():
			goals[sites[i]] = false
			_check(gate_site.distance_to(sites[i]) >= 9, "No overlap with gate discovery")
			for j in i:
				_check(sites[i].distance_to(sites[j]) >= 8.0, "Keep rewards and prompts apart")
		var first: int = scene.get_node("Relics").site_rng.randi()
		_layout(scene, number ^ 255)
		_check(_layout(scene, number) == sites, "Seed reproduces layout")
		_check(scene.get_node("Relics").site_rng.randi() == first, "Site stream resets")
	_check(unique.size() == 256, "Distinct layouts")
	scene.free()

	change_scene_to_file("res://traversal/gold_crest.tscn")
	await scene_changed
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	player = current_scene.get_node("Player")
	var shrine := current_scene.get_node("Shrines")
	var loot := current_scene.get_node("Relics")
	var header: Label = current_scene.get_node("PauseMenu/Center/Box/Header/Location")
	_check(header.text.ends_with("SEED %d" % loot.site_rng.seed), "Pause shows the active seed")
	var course: HighRoad = current_scene.get_node("Course")
	for point: Vector2 in goals:
		var centre := Vector3(point.x, 0, point.y)
		for step in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			_check(absf(course.height_at(centre + step) - course.height_at(centre)) < 0.05, "Level footing at " + str(point))
	for i in 3:
		var pos: Vector3 = shrine.altars[i].position
		_check(Vector2(pos.x, pos.z) == shrine.altar_sites[i], "Altar placed before ready")
	for tick in 25:
		await physics_frame
	# Every possible reward lies on this one continuous, unassisted circuit.
	await _walk(KEY_D, 0, 37)
	await _walk(KEY_W, 2, -37)
	await _walk(KEY_A, 0, -37)
	await _walk(KEY_S, 2, 37)
	await _walk(KEY_D, 0, 37)
	_check(current_scene.get_node("BossGate").discovered, "Reach gate along the reward circuit")
	await _walk(KEY_W, 2, 22)
	await _walk(KEY_A, 0, 18)
	for point in goals:
		_check(goals[point], "Missed site " + str(point))
	_check(player.position.distance_to(Vector3(18, 6.4, 22)) < 1, "Back at spawn")
	_check(shrine.active == -1 and not paused, "No forced shrine or coffin")
	for i in 5:
		loot._due = 0
		await physics_frame
		await physics_frame
	_check(loot.chests.size() == 6, "All timed coffins placed")
	for chest in loot.chests:
		_check(goals.has(Vector2(chest.position.x, chest.position.z)), "Coffin on circuit")
	# Approach the actual selected east altar and opt in after the lap.
	await _walk(KEY_D, 0, 37)
	await _walk(KEY_W, 2, shrine.altar_sites[0].y)
	_check(shrine.active == -1 and shrine.prompt.visible, "Wait for interaction")
	_key(KEY_E, true)
	await physics_frame
	await physics_frame
	_key(KEY_E, false)
	_check(shrine.active == 0 and is_instance_valid(shrine.keeper), "Wake east keeper")
	print(unique.size(), " layouts, ", goals.size(), " sites, failures ", failures)
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	quit(1 if failures else 0)
