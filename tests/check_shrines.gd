extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_shrines.gd
const Routes := preload("res://traversal/shrines/shrines.gd")
const LevelMenu := preload("res://ui/level_up.gd")
var routes: Routes
var player: Player
var menu: LevelMenu
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(value: bool, label: String) -> void:
	if not value:
		failures += 1
		push_error(label)

func _walk_to(spot: Vector2) -> void:
	player.global_position = routes._ground(spot) + Vector3.UP * 0.04
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	for i in 6:
		await physics_frame

func _tap() -> void:
	Input.action_press(&"wake_shrine")
	await physics_frame
	await physics_frame
	Input.action_release(&"wake_shrine")
	await physics_frame

func _test() -> void:
	seed(42)
	change_scene_to_file("res://traversal/high_road.tscn")
	await scene_changed
	routes = current_scene.get_node("Shrines") as Routes
	player = routes.player
	menu = current_scene.get_node("level_up") as LevelMenu
	routes.spawner.timer.stop()
	# Isolate the chest from the regular jade that drops at the keeper's feet.
	player.pickup_range = 0.0
	player.add_xp(1)
	await _tap()
	_check(routes.active == -1, "No remote activation")
	await _walk_to(Routes.ALTARS[0])
	_check(routes.prompt.visible and routes.active == -1, "Crossing a shrine is optional")
	routes.spawner.max_enemies = 0
	await _tap()
	_check(routes.active == -1, "Respect spawn limit")
	routes.spawner.max_enemies = 250
	await _tap()
	if not is_instance_valid(routes.keeper):
		push_error("Shrine did not wake")
		quit(1)
		return
	var first := routes.keeper
	await _tap()
	_check(routes.keeper == first and first.is_spawning(), "One keeper and one entrance")
	_check(not routes.chests[0].visible, "No prize before victory")
	for frame in 760:
		await physics_frame
		if routes.state == Routes.State.OPEN:
			break
	_check(player.health < player.max_health and player.health > 0, "Keeper can land its attack")
	_check(routes.state == Routes.State.OPEN and routes.chests[0].visible, "Real kunai reveal a chest")
	_check(player.level == 1 and player.auto_attack.bonus_targets == 0, "Detour required")
	await _walk_to(Routes.CACHES[0])
	var hint := current_scene.get_node("hud/Interact") as Label
	_check(not paused and hint.visible and hint.text.contains("[E]  Claim"), "Wait for an explicit jade chest claim")
	await _tap()
	_check(not hint.visible, "Hide the action while choosing")
	if not paused or menu.pending != 1:
		push_error("Collecting a chest must open exactly one choice")
		quit(1)
		return
	_check(player.level == 2 and player.xp == 1, "Carry partial XP through the free level")
	var clock := routes.run.elapsed
	for frame in 12:
		await physics_frame
	_check(routes.run.elapsed == clock and routes.boost.visible, "Picking a charm freezes the boost")
	_pick()
	await _walk_to(Routes.ALTARS[0])
	await _tap()
	_check(routes.spent[0] and routes.active == -1, "Cannot farm the first shrine")
	await _walk_to(Routes.ALTARS[1])
	await _tap()
	if not is_instance_valid(routes.keeper):
		push_error("West shrine did not wake")
		quit(1)
		return
	routes.keeper.queue_free()
	for frame in 4:
		await physics_frame
	_check(routes.active == -1 and not routes.chests[1].visible, "Despawn cannot grant loot")
	await _tap()
	for frame in 42:
		await physics_frame
	var until := routes.expires
	routes.keeper.take_damage(routes.keeper.health)
	await _walk_to(Routes.CACHES[1])
	await _tap()
	_check(is_equal_approx(routes.expires, until + Routes.DURATION), "Extend time on second cache")
	_check(player.auto_attack.bonus_targets == 2 and menu.pending == 1, "No stacked multiplier")
	_pick()
	await _check_throw()
	player.take_damage(player.health)
	(current_scene.get_node("CanvasLayer/Center/Box/RestartButton") as Button).pressed.emit()
	await scene_changed
	routes = current_scene.get_node("Shrines") as Routes
	player = routes.player
	_check(routes.spent == [false, false] and player.auto_attack.bonus_targets == 0, "Fresh retry")
	routes.spawner.timer.stop()
	routes.run.elapsed = routes.run.boss_time
	await _walk_to(Routes.ALTARS[0])
	await _tap()
	_check(routes.spawner.boss_spawned and routes.active == -1, "No new challenge during boss")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Shrine failures: ", failures)
	quit(1 if failures else 0)

func _pick() -> void:
	for button: BaseButton in menu.buttons.get_children():
		if button.get("item").stat != Upgrade.Stat.TARGET:
			button.pressed.emit()
			return

func _check_throw() -> void:
	var atk := player.auto_attack
	atk.set_process(false)
	atk.timer.stop()
	atk.volley.clear()
	player.apply_upgrade(preload("res://upgrades/Sweep.tres"))
	var targets: Array[Enemy] = []
	for i in 4:
		var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
		foe.max_health = 500
		foe.position = player.position + Vector3(2.0 + i, 0, 0)
		current_scene.add_child(foe)
		targets.append(foe)
	for frame in 40:
		await physics_frame
	atk._attack()
	for foe in targets:
		_check(foe.health == 500 - atk.damage, "Boosted Sweep hit four targets")
	routes.run.elapsed = routes.expires
	await physics_frame
	await physics_frame
	_check(atk.bonus_targets == 0 and atk.targets == 2 and not routes.boost.visible, "Retain Sweep at expiry")
	atk._attack()
	for i in 4:
		var hits := 2 if i < 2 else 1
		_check(targets[i].health == 500 - hits * atk.damage, "Normal Sweep only hits nearest two")
