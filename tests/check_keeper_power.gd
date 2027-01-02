extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_keeper_power.gd
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var player := current_scene.get_node("Player") as Player
	var power := player.get_node("KeeperPower") as KeeperPower
	current_scene.get_node("Spawner").timer.stop()
	player.auto_attack.timer.stop()
	player.global_position += Vector3.RIGHT * 6
	_check(power.equipped_power == KeeperPower.Power.NONE, "Keeper power starts locked")
	power.offer_power(KeeperPower.Power.TOLLMAN_WAVE)
	_check(power.equipped_power == KeeperPower.Power.TOLLMAN_WAVE, "Tollman wave equips explicitly")
	var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	foe.target = player
	foe.position = player.position + Vector3(3.0, 0.0, 0.0)
	foe.speed = 0.0
	current_scene.add_child(foe)
	for tick in 90:
		await physics_frame
		if not foe.is_spawning():
			break
	_check(not foe.is_spawning(), "Arrival completed")
	var before := foe.health
	var origin := player.global_position + Vector3.UP * 0.06
	for down in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_Q
		key.pressed = down
		Input.parse_input_event(key)
		Input.flush_buffered_events()
		await process_frame
		await process_frame
	_check(foe.health == before - ceili(player.auto_attack.damage * power.damage_ratio), "Tollman wave damages nearby foes once")
	_check(not power.activate(), "Cooldown prevents input spam")
	var ring := power.get_node_or_null("TollmanWave") as MeshInstance3D
	_check(ring != null, "Q creates the wave")
	if ring:
		var size := ring.get_aabb().size
		_check(is_equal_approx(size.x, 2 * power.radius) and is_equal_approx(size.z, size.x), "Horizontal mesh reaches cast radius")
		player.position.x += 2
		var early := ring.scale.x
		await create_timer(0.08).timeout
		_check(is_instance_valid(ring) and ring.global_position.is_equal_approx(origin) and ring.scale.x > early, "Wave expands at original cast")
		await create_timer(0.25).timeout
		_check(not is_instance_valid(ring), "Wave removed")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Keeper power failures: ", failures)
	quit(1 if failures else 0)
