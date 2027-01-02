extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_finish.gd
const Choices := preload("res://ui/level_up.gd")
const Spawns := preload("res://systems/spawner.gd")
var errors := 0
var wins := 0
var losses := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		errors += 1
		push_error(reason)

func _choose(menu: Choices) -> void:
	var before := menu.pending
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_1
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	_check(menu.pending == before - 1, "One key press spends one pick")

func _test() -> void:
	seed(42)
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn",
			"res://traversal/outer_gardens.tscn", "res://traversal/gold_crest.tscn",
			"res://traversal/sunfall_vale.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		await _finish(path)
		current_scene.queue_free()
		paused = false
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Finish failures: ", errors)
	quit(1 if errors else 0)

func _finish(path: String) -> void:
	var player := current_scene.get_node("Player") as Player
	var run := current_scene.get_node("RunManager") as RunManager
	var waves := current_scene.get_node("Spawner") as Spawns
	var menu := current_scene.get_node("level_up") as Choices
	var result := current_scene.get_node("CanvasLayer")
	var gold_route := path in ["res://traversal/gold_crest.tscn", "res://traversal/sunfall_vale.tscn"]
	_check(current_scene.get_node("hud/Gold").visible == gold_route, "Gold counter matches route")
	waves.timer.stop()
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	if gold_route:
		player.position = current_scene.get_node("BossGate").position + Vector3.UP * 0.04
		for tick in 6:
			await physics_frame
		for down in [true, false]:
			var event := InputEventKey.new()
			event.keycode = KEY_E
			event.physical_keycode = KEY_E
			event.pressed = down
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			await physics_frame
			await physics_frame
		_check(waves.boss_spawned and run.elapsed < 1, "Early gate summon")
	else:
		run.elapsed = run.boss_time
	run.frenzy_total = 7
	wins = 0
	run.run_won.connect(func() -> void: wins += 1)
	for tick in 85:
		await physics_frame
	var boss := get_first_node_in_group(&"enemies") as Enemy
	if not is_instance_valid(boss) or boss.is_spawning():
		_check(false, "Boss should be active after the entrance")
		return
	var label := current_scene.get_node("hud/RemainingLabel") as Label
	var expected := 600 if path == "res://scenes/main.tscn" else 4200
	_check(boss.max_health == expected and boss.health == expected, "Boss health matches the map")
	boss.take_damage(100)
	for tick in 2:
		await physics_frame
	_check(label.visible and label.text.contains("%d / %d HP" % [expected - 100, expected]), "Track damage under the clock")
	# While the boss drop is travelling, a smaller gem finishes the current
	# level. A second jade point must still be there after all five picks.
	player.level = 19
	player.xp_needed = player.level_cost(player.level)
	player.add_xp(player.xp_needed - 1)
	boss.take_damage(boss.health)
	_check(run.frenzy, "A boss kill starts the final wave")
	var jade := preload("res://items/gem.tscn").instantiate() as Gem
	jade.position = player.position + Vector3.UP
	jade.xp_value = 2
	current_scene.add_child(jade)
	for tick in 10:
		await physics_frame
		if paused:
			break
	_check(menu.pending == 1 and paused and player.level == 20, "Ordinary XP still opens a choice")
	_choose(menu)
	for tick in 180:
		await physics_frame
		if paused:
			break
	print(path, " boss picks ", menu.pending, " jade ", player.xp)
	_check(menu.pending == 5 and player.level == 25 and player.xp == 1, "Five boss picks plus spare jade")
	_check(run.gold == int(gold_route), "Boss pays one gold on gold routes, spare jade pays none")
	for i in 5:
		if menu.pending == 0:
			break
		_check(paused and menu.visible, "World stays paused until the last choice")
		_choose(menu)
	_check(not paused and not menu.visible, "Final pick resumes play")

	await physics_frame
	await physics_frame
	_check(label.visible and label.text.begins_with("Frenzy"), "Frenzy replaces the boss health")

	# The last batch has one slot left. Keep one enemy alive to test the gate.
	for batch in 4:
		waves._on_timer_timeout()
	_check(run.frenzy_spawned == 7 and get_node_count_in_group(&"enemies") == 7, "No batch overflow")
	for tick in 65:
		await physics_frame
	var survivors := get_nodes_in_group(&"enemies")
	player.pickup_range = 0.0
	for i in survivors.size() - 1:
		var foe := survivors[i] as Enemy
		foe.take_damage(foe.health)
	for tick in 3:
		await process_frame
	_check(not paused and run.running and wins == 0, "Victory waits for the last enemy")
	var last := survivors.back() as Enemy
	last.take_damage(last.health)
	for tick in 4:
		await process_frame
	_check(paused and wins == 1 and result.visible and not run.running, "Win once")
	_check(result.stay_button.visible and result.restart_button.visible, "Victory offers stay and leave")
	result.stay_button.pressed.emit()
	await process_frame
	_check(run.running and run.encore and not result.visible, "Stay resumes an encore")
	run.running = false
	var level := player.level
	player.add_xp(player.xp_needed)
	_check(player.level == level and not menu.visible, "A late pickup cannot reopen choices on victory")
	result.restart_button.pressed.emit()
	await scene_changed
	var retry := current_scene.get_node("Player") as Player
	var retry_run := current_scene.get_node("RunManager") as RunManager
	var retry_menu := current_scene.get_node("level_up") as Choices
	_check(current_scene.scene_file_path == path and retry.level == 1 and not paused and not retry_run.frenzy, "Fresh retry")
	_check(retry_run.gold == 0, "Victory retry resets gold")
	losses = 0
	retry.died.connect(func() -> void: losses += 1)
	# The same physics step can also deliver a lethal hit after a pickup.
	retry.add_xp(retry.xp_needed)
	_check(paused and retry_menu.visible, "A choice was open before the lethal hit")
	var stale := retry_menu.buttons.get_child(0) as BaseButton
	retry.take_damage(retry.health)
	stale.pressed.emit()
	retry.take_damage(10)
	retry.add_xp(retry.xp_needed)
	_check(paused and not retry_run.running and losses == 1, "Death ends the run exactly once")
	_check(not retry_menu.visible and retry_menu.pending == 0 and retry.level == 2, "Death wins over a late pickup")
	_check((current_scene.get_node("CanvasLayer")).visible, "Defeat owns the pause")
