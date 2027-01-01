extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/measure_escapes.gd -- --pair=11
## Same 20 s exposure starting 20 m before the first corner. Keep starter weapons and HP.
const GUARD := preload("res://enemies/enemy.tscn")
const VISITORS := [preload("res://Pursuit/Slipjaw.tscn"), preload("res://Pursuit/Tollman.tscn"), preload("res://Pursuit/Pallbearer.tscn")]
const ACTIONS := ["move_right", "move_forward", "move_left", "move_back"]
var failed := false

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var trial := 11
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--pair="):
			trial = int(arg.trim_prefix("--pair="))
	print("map,seed,evade,ticks,spawned,hits,hp,turns,jumps,slides,damage")
	for map in ["outer_gardens", "open_gardens"]:
		for evade in [false, true]:
			await _trial(map, trial, evade)
	quit(1 if failed else 0)

func _press(action: String, down: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _trial(map: String, trial: int, evade: bool) -> void:
	paused = false
	change_scene_to_file("res://traversal/%s.tscn" % map)
	await scene_changed
	var player: Player = current_scene.get_node("Player")
	var course: HighRoad = current_scene.get_node("Course")
	var waves = current_scene.get_node("Spawner")
	var run: RunManager = current_scene.get_node("RunManager")
	waves.get_node("Timer").stop()
	var edge := float(course.half_extent - 4)
	var start := Vector3(edge - 20, 0, edge)
	start.y = course.height_at(start) + 0.1
	player.global_position = start
	player.view_yaw = 0.0
	for i in 15:
		await physics_frame
	var ticks := 0
	var hits := 0
	var turns := 0
	var jumps := 0
	var slides := 0
	var count := 0
	var hp := player.health
	var last_slide := false
	var last_y := 0.0
	_press(ACTIONS[0], true)
	while ticks < 1200 and hp > 0:
		if ticks % 30 == 0:
			seed(trial * 10000 + ticks)
			var at: Vector3 = waves._spawn_position()
			var scene: PackedScene = VISITORS[(count / 4) % 3] if count % 4 == 0 else GUARD
			var foe := scene.instantiate() as Enemy
			foe.target = player
			foe.max_slides = 3
			foe.xp_value = 0
			waves.add_child(foe)
			foe.global_position = at
			count += 1
		if evade:
			var phase := ticks % 90
			if phase in [0, 1]:
				_press("slide", phase == 0)
			if phase in [14, 15]:
				_press("jump", phase == 14)
		await physics_frame
		ticks += 1
		if player.health < hp:
			hits += 1
		hp = player.health
		if player.sliding and not last_slide:
			slides += 1
		if player.velocity.y > 10 and last_y <= 0:
			jumps += 1
		last_y = player.velocity.y
		last_slide = player.sliding
		var pos := player.global_position
		var progress: float = [pos.x, -pos.z, -pos.x, pos.z][turns % 4]
		if progress >= edge:
			_press(ACTIONS[turns % 4], false)
			turns += 1
			_press(ACTIONS[turns % 4], true)
	_press(ACTIONS[turns % 4], false)
	_press("jump", false)
	_press("slide", false)
	var damage := 0
	for value in run.damage_by_source.values():
		damage += value
	if player.max_health != 100 or player.level != 1 or damage == 0 or (evade and (slides == 0 or jumps == 0)):
		failed = true
	print("%s,%d,%s,%d,%d,%d,%d,%d,%d,%d,%d" % [map, trial, evade, ticks, count, hits, hp, turns, jumps, slides, damage])
