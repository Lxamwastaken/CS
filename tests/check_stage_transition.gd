extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_stage_transition.gd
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
	var relics := current_scene.get_node("Relics")
	var carry = root.get_node("StageCarry")
	player.auto_attack.damage = 77
	player.speed = 12.0
	relics.effects.equip(0)
	player.get_node("KeeperPower").equip_power(1)
	carry.capture(player, relics)
	change_scene_to_file("res://traversal/outer_gardens.tscn")
	await scene_changed
	var next_player := current_scene.get_node("Player") as Player
	var next_run := current_scene.get_node("RunManager") as RunManager
	var next_relics := current_scene.get_node("Relics")
	_check(next_player.auto_attack.damage == 77, "Damage carries into the second region")
	_check(is_equal_approx(next_player.speed, 12.0), "Movement upgrades carry into the second region")
	_check(next_relics.effects.ranks[0] == 1, "Relic ranks carry into the second region")
	_check(next_player.get_node("KeeperPower").equipped_power == 1, "Keeper power carries into the second region")
	_check(next_run.elapsed < 0.1 and not next_run.frenzy, "Stage encounters reset on entry")
	current_scene.queue_free()
	print("Stage transition failures: ", failures)
	quit(1 if failures else 0)
