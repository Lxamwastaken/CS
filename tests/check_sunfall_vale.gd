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
	var button: Button = current_scene.get_node("Menu/Center/Box/Home/Start")
	_check(button.has_focus(), "Default title focus")
	for route in ["Trial", "Vale", "Outer", "OpenGardens", "Crest"]:
		_check(not button.get_parent().get_node(route).visible, "Hidden comparison " + route)
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key)
	await scene_changed
	var course = current_scene.get_node("Course")
	var player: Player = current_scene.get_node("Player")
	var waves = current_scene.get_node("Spawner")
	_check(current_scene.scene_file_path == "res://traversal/sunfall_vale.tscn", "Enter starts Vale")
	_check(waves.gate_required and current_scene.has_node("BossGate"), "Manual gate")
	var loot = current_scene.get_node("Relics")
	_check(loot.site_rng != null and loot.chests.size() == 1 and loot._shops.is_empty(), "Free opening")
	_check(loot.run.gold_enabled and loot.regions.size() == 6, "Gold economy")
	loot._place(0)
	_check(loot._shops.size() == 1, "Priced timed coffin")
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
		var press := InputEventAction.new()
		press.action = action
		press.pressed = true
		Input.parse_input_event(press)
	for i in 150:
		await physics_frame
	var travel := spawn.z - player.global_position.z
	_check(travel > 20 and player.is_on_floor(), "Downhill run")
	for action in ["move_forward", "slide"]:
		Input.action_release(action)
	var gate = current_scene.get_node("BossGate")
	player.global_position = gate.global_position + Vector3.UP
	player.velocity = Vector3.ZERO
	for tick in 30:
		await physics_frame
	_check(gate.discovered and not waves.boss_spawned, "Discovery is passive")
	for down in [true, false]:
		var summon := InputEventKey.new()
		summon.physical_keycode = KEY_E
		summon.keycode = KEY_E
		summon.pressed = down
		Input.parse_input_event(summon)
		Input.flush_buffered_events()
		await physics_frame
		await physics_frame
	_check(waves.boss_spawned, "E summons boss")
	print("Sunfall Vale failures: ", failures, "  max grade: ", steepest, "  travel: ", travel)
	player.get_node("Steps").stop()
	current_scene.queue_free()
	await process_frame
	# Fixed-FPS tests can exit before the audio thread releases the last step.
	OS.delay_msec(160)
	await process_frame
	quit(1 if failures else 0)
