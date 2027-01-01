extends SceneTree
## godot --headless --fixed-fps 60 --script tests/check_open_gardens.gd
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)

func _test() -> void:
	root.set_meta("comparison_routes", true)
	change_scene_to_file("res://ui/menu/title.tscn")
	await scene_changed
	await process_frame
	var button: Button = current_scene.get_node("Menu/Center/Box/Home/OpenGardens")
	button.grab_focus()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key)
	await scene_changed
	_check(current_scene.name == "OpenGardens", "Title route")
	var player := current_scene.get_node("Player") as Node3D
	var waves = current_scene.get_node("Spawner")
	var shrines = current_scene.get_node("Shrines")
	var loot = current_scene.get_node("Relics")
	_check(shrines.altar_sites.size() == 3 and shrines.keepers.size() == 3, "Three keepers")
	_check(loot.opening_chest and loot.regions.size() == 6, "Opening and timed coffins")
	for region in loot.regions:
		for site in region:
			_check(maxf(absf(site.x), absf(site.y)) < 88, "Reachable coffin")
	var ground := current_scene.get_node("Ground")
	var walls := current_scene.get_node("ArenaWalls")
	await physics_frame
	var space := player.get_world_3d().direct_space_state
	for dir in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3.UP * 7, Vector3.UP * 7 + dir * 95))
		_check(hit.get("collider") == walls and absf(hit.position.dot(dir) - 90.0) < 0.05, "Wall at 90 m")
	for x in [-87, 87]:
		for z in [-87, 87]:
			var corner := Vector3(x, 0, z)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(corner + Vector3.UP, corner + Vector3.DOWN))
			_check(hit.get("collider") == ground and absf(hit.position.y) < 0.01, "Corner floor")
			player.global_position = corner + Vector3.UP
			for i in 100:
				var spawn: Vector3 = waves._spawn_position()
				_check(absf(spawn.x) <= 88 and absf(spawn.z) <= 88 and absf(spawn.x) > 70 and absf(spawn.z) > 70, "Spawn near corner")
	print("Open Gardens failures: ", failures)
	quit(1 if failures else 0)
