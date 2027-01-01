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
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var player := current_scene.get_node("Player") as Player
	var crescent := player.get_node("CrescentAttack") as CrescentAttack
	_check(is_instance_valid(crescent), "Crescent weapon is present with the player")
	_check(crescent.damage > 0 and crescent.attack_range > 0.0, "Crescent has bounded combat values")
	var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	foe.target = player
	foe.global_position = player.global_position + Vector3(0.0, 0.0, -4.0)
	current_scene.add_child(foe)
	await physics_frame
	var before := foe.health
	crescent._launch(foe)
	for tick in 50:
		await physics_frame
	_check(foe.health == before - crescent.damage, "Crescent hits its target exactly once")
	_check(not crescent._active and not crescent._blade.visible, "Crescent returns and clears its visual")
	current_scene.queue_free()
	print("Crescent failures: ", failures)
	quit(1 if failures else 0)