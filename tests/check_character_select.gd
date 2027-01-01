extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_character_select.gd
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	var carry = get_node("/root/StageCarry")
	carry.select_character(1)
	carry.prepare_character()
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var player := current_scene.get_node("Player") as Player
	_check(is_equal_approx(player.speed, 11.5), "Swift Vessel is faster")
	_check(is_equal_approx(player.jump_impulse, 17.4), "Swift Vessel jumps higher")
	_check(player.max_health == 85 and player.auto_attack.damage == 8, "Swift Vessel trades HP and damage")
	carry.select_character(0)
	carry.prepare_character()
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var vessel := current_scene.get_node("Player") as Player
	_check(is_equal_approx(vessel.speed, 9.0) and vessel.max_health == 100, "Vessel keeps the baseline profile")
	current_scene.queue_free()
	print("Character selection failures: ", failures)
	quit(1 if failures else 0)