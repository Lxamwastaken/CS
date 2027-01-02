extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_crescent.gd
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	var player := current_scene.get_node("Player") as Player
	var crescent := player.get_node("CrescentAttack") as CrescentAttack
	_check(is_instance_valid(crescent), "Crescent weapon is present with the player")
	_check(crescent.damage > 0 and crescent.attack_range > 0.0, "Crescent has bounded combat values")
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	var pickup := current_scene.get_node("CrescentPickup") as Node3D
	_check(not crescent.equipped and pickup.visible, "Kunai-only start")
	_key(KEY_W, true)
	for tick in 120:
		await physics_frame
		if player.position.z <= pickup.position.z + 1.0:
			break
	_key(KEY_W, false)
	for tick in 8:
		await physics_frame
	var hint := current_scene.get_node("hud/Interact") as Label
	_check(hint.visible and hint.text.contains("Equip Crescent") and not crescent.equipped, "Walking into range does not equip")
	_key(KEY_E, true)
	await physics_frame
	await physics_frame
	_key(KEY_E, false)
	await physics_frame
	_check(crescent.equipped and not is_instance_valid(pickup) and not paused, "E equips without pausing")
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	foe.target = player
	foe.speed = 0.0
	foe.position = player.position + Vector3(0, 0, -4)
	current_scene.add_child(foe)
	for cycle in 3:
		for tick in 150:
			if crescent._active:
				break
			await process_frame
		_check(crescent._active and crescent._blade.visible, "Automatic release %d" % cycle)
		for tick in 60:
			if not crescent._active:
				break
			await process_frame
		_check(not crescent._active and not crescent._blade.visible, "Return and hide")
		var expected := (cycle + 1) * crescent.damage
		_check(foe.health == foe.max_health - expected, "One hit per release")
		_check(current_scene.get_node("RunManager").damage_by_source.get("Crescent", 0) == expected, "Damage credit")
	root.get_node("StageCarry").capture(player, current_scene.get_node("Relics"))
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	await process_frame
	await process_frame
	_check(current_scene.get_node("Player/CrescentAttack").equipped and not current_scene.has_node("CrescentPickup"), "Carry preserves weapon without a duplicate pickup")
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	_check(not current_scene.get_node("Player/CrescentAttack").equipped, "New run starts fresh")
	for stacks in [0, 5]:
		await _moving_throw(stacks)
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Crescent failures: ", failures)
	quit(1 if failures else 0)

func _moving_throw(stacks: int) -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	var player := current_scene.get_node("Player") as Player
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	for i in stacks:
		player.apply_upgrade(preload("res://upgrades/Swift_Feet.tres"))
	var blade := player.crescent
	var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	foe.target = player
	foe.position = player.position + Vector3.FORWARD * 8.0
	current_scene.add_child(foe)
	for tick in 120:
		await process_frame
		if blade._active:
			break
	_check(blade._active, "Moving throw starts")
	var start := player.global_position
	var impact_error := INF
	var catch_error := INF
	var hit_frame := -1
	_key(KEY_D, true)
	for tick in 60:
		await process_frame
		if not blade._active:
			break
		if hit_frame < 0 and foe.health < foe.max_health:
			hit_frame = tick + 1
			impact_error = blade._blade.global_position.distance_to(foe.global_position + Vector3.UP * 1.55)
		catch_error = blade._blade.global_position.distance_to(player.global_position + Vector3.UP * 1.1)
	_key(KEY_D, false)
	print("Swift ", stacks, " impact frame ", hit_frame, " offset ", impact_error, " last visible gap ", catch_error)
	_check(player.global_position.distance_to(start) > 5.0, "Player moved during throw")
	_check(hit_frame == ceili(blade.flight_seconds * 60.0) and foe.health == foe.max_health - blade.damage, "Single timed hit")
	_check(impact_error < 0.2, "Visible strike follows the moving enemy")
	_check(not blade._active and catch_error < 1.0, "Visible return reaches the moving player")
	if stacks == 0:
		await _lost_target(player, foe)

func _lost_target(player: Player, foe: Enemy) -> void:
	var blade := player.crescent
	var other := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	other.position = player.position + Vector3.RIGHT * 3
	current_scene.add_child(other)
	other._entering(2.0)
	foe.position = player.position + Vector3.FORWARD * 4
	blade._launch(foe)
	await process_frame
	var last_point := blade._destination
	foe.queue_free()
	for tick in 60:
		await process_frame
		if not blade._active:
			break
	_check(blade._destination == last_point and other.health == other.max_health, "No mid-flight retarget")
	_check(not blade._active and not blade._blade.visible, "Losing a target still ends the flight")

func _key(code: Key, down: bool) -> void:
	var input := InputEventKey.new()
	input.keycode = code
	input.physical_keycode = code
	input.pressed = down
	Input.parse_input_event(input)
	Input.flush_buffered_events()
