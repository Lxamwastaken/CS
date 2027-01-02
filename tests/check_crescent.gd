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
	print("Crescent failures: ", failures)
	quit(1 if failures else 0)

func _key(code: Key, down: bool) -> void:
	var input := InputEventKey.new()
	input.keycode = code
	input.physical_keycode = code
	input.pressed = down
	Input.parse_input_event(input)
	Input.flush_buffered_events()
