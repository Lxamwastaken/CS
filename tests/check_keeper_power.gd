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
	_check(power.equipped_power == KeeperPower.Power.NONE, "Keeper power starts locked")
	power.offer_power(KeeperPower.Power.TOLLMAN_WAVE)
	_check(power.equipped_power == KeeperPower.Power.TOLLMAN_WAVE, "Tollman wave equips explicitly")
	var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	foe.target = player
	foe.global_position = player.global_position + Vector3(1.0, 0.0, 0.0)
	current_scene.add_child(foe)
	await physics_frame
	var before := foe.health
	_check(power.activate(), "Keeper power activates when ready")
	_check(foe.health == before - ceili(player.auto_attack.damage * power.damage_ratio), "Tollman wave damages nearby foes once")
	_check(not power.activate(), "Cooldown prevents input spam")
	current_scene.queue_free()
	print("Keeper power failures: ", failures)
	quit(1 if failures else 0)