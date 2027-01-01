extends SceneTree
## godot --headless --fixed-fps 60 --script tests/check_sunfall_vale.gd
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		if failures < 6:
			push_error(label)
		failures += 1

func _test() -> void:
	change_scene_to_file("res://ui/menu/title.tscn")
	await scene_changed
	await process_frame
	var button: Button = current_scene.get_node("Menu/Center/Box/Home/Vale")
	button.grab_focus()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key)
	await scene_changed
	var course = current_scene.get_node("Course")
	var player: Player = current_scene.get_node("Player")
	var waves = current_scene.get_node("Spawner")
	waves.timer.stop()
	await physics_frame
	var space := player.get_world_3d().direct_space_state
	var steepest := 0.0
	for x in range(-88, 89):
		for z in range(-88, 89):
			var point := Vector3(x, 0, z)
			var h: float = course.height_at(point)
			var dx: float = course.height_at(point + Vector3.RIGHT) - h
			var dz: float = course.height_at(point + Vector3.BACK) - h
			var opposite: float = course.height_at(point + Vector3.RIGHT + Vector3.BACK) - h
			steepest = maxf(steepest, Vector2(dx, dz).length())
			steepest = maxf(steepest, Vector2(opposite - dx, opposite - dz).length())
	_check(steepest < 0.65, "No abrupt banks")
	var spawn := player.global_position
	_check(course.height_at(spawn) > 4.0, "Start on the south slope")
	for region in current_scene.get_node("Relics").regions:
		for site in region:
			_check(site.length() < 70, "Coffin inside the rim")
	for site in current_scene.get_node("Shrines").altar_sites:
		_check(site.length() < 70, "Shrine inside the rim")
	for i in 96:
		var angle := TAU * (i + 0.5) / 96.0
		var dir := Vector3(cos(angle), 0, sin(angle))
		var edge: float = course.rim_radius(angle)
		var top := Vector3.UP * 10
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top, top + dir * 90))
		_check(hit.get("collider") == course and absf(hit.position.dot(dir) - edge) < 0.5, "Rim gap")
		var aim: Vector3 = course.inside_rim(dir * 100, 1.52)
		_check(aim.length() < edge - 1.75, "Landing clearance")
		player.global_position = dir * (edge - 1.0) + Vector3.UP
		for j in 10:
			var pos: Vector3 = waves._spawn_position()
			_check(pos.is_equal_approx(course.inside_rim(pos, 1.9)), "Arrival outside rim")
			_check(Vector2(pos.x - player.position.x, pos.z - player.position.z).length() > 14.9, "Arrival too close")
		var floor_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top + dir * 53, dir * 53))
		_check(floor_hit.has("position") and absf(floor_hit.position.y - course.height_at(dir * 53)) < 0.02, "Ground mismatch")
	player.global_position = spawn
	player.velocity = Vector3.ZERO
	for action in ["move_forward", "slide"]:
		_action(action, true)
	for i in 150:
		await physics_frame
	var travel := spawn.z - player.global_position.z
	_check(travel > 20 and player.is_on_floor(), "Downhill run")
	for action in ["move_forward", "slide"]:
		_action(action, false)
	for weapon in ["AutoAttack", "CrescentAttack"]:
		player.get_node(weapon).process_mode = Node.PROCESS_MODE_DISABLED
	for centre: Vector3 in [Vector3(-23, 0, -30), Vector3(-34, 0, 24), Vector3(39, 0, 28)]:
		await _cross(course, player, centre)
	print("Sunfall Vale failures: ", failures, "  max grade: ", steepest, "  travel: ", travel)
	quit(1 if failures else 0)

func _action(action: String, down: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = down
	Input.parse_input_event(event)

func _cross(course: HighRoad, player: Player, centre: Vector3) -> void:
	var start := centre + Vector3.BACK * 12
	start.y = course.height_at(start) + 0.08
	player.global_position = start
	player.velocity = Vector3.ZERO
	player.view_yaw = 0.0
	var guard := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	guard.target = player
	current_scene.add_child(guard)
	var behind := start + Vector3.BACK * 3
	behind.y = course.height_at(behind) + 0.02
	guard.global_position = behind
	_action("move_forward", true)
	for i in 180:
		await physics_frame
	_action("move_forward", false)
	_check(player.global_position.z < centre.z - 10 and player.is_on_floor(), "Run across %s" % centre)
	for i in 270:
		await physics_frame
	_check(guard.global_position.z < centre.z - 6 and guard.is_on_floor(), "Guard across %s" % centre)
	guard.free()
