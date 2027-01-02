extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_elite_modifier.gd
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
	current_scene.get_node("Spawner").timer.stop()
	player.auto_attack.timer.stop()
	var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	foe.target = player
	foe.speed = 0
	foe.position = player.position + Vector3(8.0, 0.0, 0.0)
	current_scene.add_child(foe)
	for tick in 60:
		await physics_frame
	var elite := foe.get_node("EliteModifier") as EliteModifier
	elite.set_modifier(EliteModifier.Type.VOLATILE)
	_check(is_instance_valid(elite._label) and elite._label.text == "VOLATILE", "Volatile marker is visible")
	var before := player.health
	foe.take_damage(foe.health)
	await physics_frame
	_check(player.health == before, "Moving away avoids the volatile blast")
	var close := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	close.target = player
	close.speed = 0
	close.position = player.position + Vector3(2.8, 0.0, 0.0)
	current_scene.add_child(close)
	for tick in 60:
		await physics_frame
	var close_elite := close.get_node("EliteModifier") as EliteModifier
	close_elite.set_modifier(EliteModifier.Type.VOLATILE)
	var close_before := player.health
	var damage := close_elite.explosion_damage
	close.take_damage(close.health)
	await physics_frame
	_check(player.health == close_before - damage, "Nearby volatile elite detonates once")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Elite modifier failures: ", failures)
	quit(1 if failures else 0)
