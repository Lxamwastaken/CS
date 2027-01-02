extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_recovery.gd
const ToughSkin := preload("res://upgrades/Tough_Skin.tres")
const Choices := preload("res://ui/level_up.gd")
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(current_scene.scene_file_path + " " + reason)

func _wait(seconds: float) -> void:
	for tick in roundi(seconds * Engine.physics_ticks_per_second):
		await physics_frame

func _test() -> void:
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		(current_scene.get_node("Spawner/Timer") as Timer).stop()
		await _burst()
		if not paused:
			quit(1)
			return
		(current_scene.get_node("CanvasLayer/Center/Box/RestartButton") as Button).pressed.emit()
		await scene_changed
		(current_scene.get_node("Spawner/Timer") as Timer).stop()
		await physics_frame
		await _recovery()
		current_scene.queue_free()
		paused = false
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Recovery failures: ", failures)
	quit(1 if failures else 0)

func _recovery() -> void:
	var player := current_scene.get_node("Player") as Player
	var label := current_scene.get_node("hud/HealthBar/HealthText") as Label
	var menu := current_scene.get_node("level_up") as Choices
	_check(player.health == 100 and not paused and not "+2/s" in label.text, "Fresh retry")
	player.take_damage(80)
	await _wait(4.0)
	paused = true
	await _wait(2.0)
	paused = false
	await _wait(1.25)
	_check(player.health == 20, "The five-second wait excludes paused time")
	await _wait(0.5)
	_check(player.health == 21 and "LOW" in label.text and "+2/s" in label.text, "First point and low HP warning")
	_check(not (current_scene.get_node("hud/DamageFeedback") as Control).visible, "Healing must not flash damage")

	# Interrupt halfway to the next point. No partial progress carries over.
	player.take_damage(10)
	_check(not "+2/s" in label.text, "A hit clears the recovery cue")
	await _wait(5.3)
	_check(player.health == 11, "Every hit restarts the full delay")
	await _wait(4.7)
	_check(player.health == 21, "Ten clean seconds restore one contact hit")

	menu.pool.assign([ToughSkin])
	player.add_xp(player.xp_needed)
	await _wait(2.0)
	_check(paused and player.health == 21, "No regeneration during a charm choice")
	(menu.buttons.get_child(0) as BaseButton).pressed.emit()
	for i in 13:
		player.apply_upgrade(ToughSkin)
	_check(player.health == 301 and player.max_health == 380, "Tough Skin adds current and maximum HP")
	await _wait(2.0)
	_check(player.health == 305, "Fourteen Tough Skin picks keep the same recovery rate")
	await _wait(39.0)
	_check(player.health == 380 and not "+2/s" in label.text, "Stop at full HP")
	player.take_damage(10)
	(current_scene.get_node("RunManager") as RunManager).running = false
	await _wait(6.0)
	_check(player.health == 370, "No healing once the run ends")

func _burst() -> void:
	var player := current_scene.get_node("Player") as Player
	var run := current_scene.get_node("RunManager") as RunManager
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	# Keep the contact attacker alive for all ten hits.
	player.get_node("CrescentAttack").process_mode = Node.PROCESS_MODE_DISABLED
	var enemy := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	enemy.target = player
	enemy.position = player.position + Vector3.RIGHT * 2.0
	current_scene.add_child(enemy)
	var changes: Array[int] = []
	player.health_changed.connect(func(hp: int, _max: int) -> void: changes.append(hp))
	await _wait(7.0)
	_check(changes == [90, 80, 70, 60, 50, 40, 30, 20, 10, 0], "Ten consecutive contacts still kill")
	_check(paused and not run.running, "Death stops the run")
	await _wait(6.0)
	_check(player.health == 0, "No healing after death")
