extends SceneTree
## Collect an actual enemy drop on the Gold Crest slope, then retry after death.
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _run() -> void:
	change_scene_to_file("res://traversal/gold_crest.tscn")
	await scene_changed
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	var run := current_scene.get_node("RunManager") as RunManager
	var player := current_scene.get_node("Player") as Player
	var course := current_scene.get_node("Course") as HighRoad
	var label := current_scene.get_node("hud/Gold") as Label
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	var enemy := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	enemy.position = player.position + Vector3.FORWARD * 10
	enemy.position.y = course.height_at(enemy.position) + 0.1
	enemy.speed = 0
	enemy.target = player
	enemy.xp_value = 2
	current_scene.add_child(enemy)
	for tick in 90:
		await physics_frame
	_check(root.get_visible_rect().encloses(label.get_global_rect()), "Counter on screen")
	for path in ["hud/LevelLabel", "hud/HealthBar", "Hint/Runup"]:
		var other := current_scene.get_node(path) as Control
		_check(not label.get_global_rect().intersects(other.get_global_rect()), "Separate from " + path)
	enemy.take_damage(enemy.health)
	enemy.take_damage(10)
	for tick in 10:
		await physics_frame
	_check(run.gold == 0 and label.text == "0 Gold" and player.xp == 0, "No credit before collection")
	_key(KEY_W, true)
	for tick in 70:
		await physics_frame
		if run.gold > 0:
			break
	_key(KEY_W, false)
	for tick in 10:
		await physics_frame
	_check(run.gold == 1 and label.text == "1 Gold" and player.xp == 2, "One gold alongside two XP")
	player.take_damage(player.health)
	run.collect_gold()
	_check(paused and run.gold == 1, "Late pickup cannot change results")
	await process_frame
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	for tick in 60:
		await process_frame
		if current_scene and current_scene.get_node("RunManager") != run:
			break
	_check(not paused and current_scene.get_node("RunManager").gold == 0 and current_scene.get_node("hud/Gold").text == "0 Gold", "Retry clears wallet and counter")
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Gold failures ", failures)
	quit(1 if failures else 0)
