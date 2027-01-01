extends SceneTree
## godot --headless --fixed-fps 60 --script tests/measure_perimeter.gd
## Controlled pursuit benchmark. No weapons, special attacks or upgrades.
const GUARD := preload("res://enemies/enemy.tscn")
const ACTIONS := ["move_right", "move_forward", "move_left", "move_back", "move_right"]
var completed := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	print("map,seed,seconds,first_hit_s,first_leg_s,hits,corner_hits,turns,guards")
	for map in ["outer_gardens", "open_gardens"]:
		for trial in [11, 22, 33, 44, 55]:
			await _lap(map, trial)
	quit(0 if completed == 10 else 1)

func _press(action: String, down: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _lap(map: String, trial: int) -> void:
	change_scene_to_file("res://traversal/%s.tscn" % map)
	await scene_changed
	var player: Player = current_scene.get_node("Player")
	var course: HighRoad = current_scene.get_node("Course")
	var waves = current_scene.get_node("Spawner")
	waves.get_node("Timer").stop()
	for node in ["AutoAttack", "CrescentAttack"]:
		player.get_node(node).process_mode = Node.PROCESS_MODE_DISABLED
	# Keep measuring past a lethal number of contacts.
	player.max_health = 10000
	player.health = player.max_health
	var edge := float(course.half_extent - 4)
	var start := Vector3(0, 0, edge)
	start.y = course.height_at(start) + 0.1
	player.global_position = start
	player.view_yaw = 0.0
	for i in 15:
		await physics_frame
	var turns := 0
	var ticks := 0
	var hits := 0
	var corner_hits := 0
	var first_hit := -1.0
	var first_leg := -1.0
	var old_hp := player.health
	_press(ACTIONS[0], true)
	while ticks < 6000:
		if ticks % 30 == 0:
			# Isolate each roll from decoration and animation RNG.
			seed(trial * 10000 + ticks)
			var at: Vector3 = waves._spawn_position()
			var guard := GUARD.instantiate() as Enemy
			guard.target = player
			guard.max_slides = 3
			waves.add_child(guard)
			guard.global_position = at
		await physics_frame
		ticks += 1
		var pos := player.global_position
		if player.health < old_hp:
			hits += 1
			if hits == 1:
				first_hit = ticks / 60.0
			if minf(absf(pos.x), absf(pos.z)) >= edge - 8.0:
				corner_hits += 1
		old_hp = player.health
		var progress: float = [pos.x, -pos.z, -pos.x, pos.z, pos.x][turns]
		if progress < (0.0 if turns == 4 else edge):
			continue
		_press(ACTIONS[turns], false)
		if turns == 4:
			break
		if turns == 0:
			first_leg = ticks / 60.0
		turns += 1
		_press(ACTIONS[turns], true)
	_press(ACTIONS[turns], false)
	var guards := get_node_count_in_group("enemies")
	if ticks >= 6000 or guards != ceili(ticks / 30.0):
		push_error("Incomplete lap or unexpected guard count on %s" % map)
	else:
		completed += 1
	print("%s,%d,%.2f,%.2f,%.2f,%d,%d,%d,%d" % [map, trial, ticks / 60.0,
			first_hit, first_leg, hits, corner_hits, turns, guards])
