extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_boss_attack.gd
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
	var run := current_scene.get_node("RunManager") as RunManager
	var spawner := current_scene.get_node("Spawner")
	spawner.timer.stop()
	run.boss_time = 0.0
	# The timed spawner checks its deadline in _process, after process_frame.
	await process_frame
	await process_frame
	var boss := get_first_node_in_group(&"final_boss") as Enemy
	_check(is_instance_valid(boss), "Final boss spawns for the attack test")
	if not is_instance_valid(boss):
		quit(1)
		return
	var attack := boss.get_node("BossAttack") as BossAttack
	_check(attack.radius == 5.0 and attack.telegraph_seconds == 0.9, "Boss attack has a readable bounded telegraph")
	boss.global_position = player.global_position + Vector3(2.0, 0.0, 0.0)
	await physics_frame
	var before := player.health
	_check(attack.trigger_attack(), "Boss can start its pulse")
	for tick in 70:
		await physics_frame
	_check(player.health == before - attack.damage, "Grounded player is hit once by the pulse")
	_check(attack.phase == BossAttack.Phase.RECOVER or attack.phase == BossAttack.Phase.IDLE, "Pulse leaves its danger window")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Boss attack failures: ", failures)
	quit(1 if failures else 0)
