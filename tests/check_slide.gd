extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_slide.gd
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _test() -> void:
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
		var player := current_scene.get_node("Player") as Player
		var road := current_scene.get_node_or_null("Course") as HighRoad
		var rig := player.thief.get_node("Skeleton3D") as Skeleton3D
		var hips := rig.find_bone("Hips")
		var boot := rig.find_bone("Foot_R")
		var other := rig.find_bone("Foot_L")
		for frame in 24:
			await physics_frame
		Input.action_press("move_forward")
		Input.action_press("slide")
		var held := 0
		for frame in 60:
			await physics_frame
			if frame < 8:
				continue
			if not player.sliding:
				break
			var seat := rig.get_bone_global_pose(hips).origin
			var heel := rig.get_bone_global_pose(boot).origin
			var ankle := rig.get_bone_global_pose(other).origin
			_check(seat.y < 0.30 and heel.z < -0.6 and ankle.z > heel.z + 0.25,
					"Hips low with one leg extended ahead")
			var point := rig.to_global(heel)
			var floor_y := road.height_at(point) if road else 0.0
			_check(absf(point.y - floor_y - 0.11) < 0.08, "Lead boot follows the surface")
			held += 1
			if road and player.position.z < 10.6:
				Input.action_press("jump")
				break
		if road:
			_check(held > 24, "Hold the slide pose down the entire ramp")
		else:
			_check(held >= 10 and not player.sliding, "Flat slide finishes on its own")
		Input.action_release("slide")
		for frame in 10:
			await physics_frame
		_check(not player.sliding and rig.get_bone_global_pose(hips).origin.y > 0.55,
				"Return to locomotion")
		if road:
			_check(not player.is_on_floor() and player.velocity.y > 0, "Jump interrupts the slide")
		Input.action_release("move_forward")
		Input.action_release("jump")
		current_scene.queue_free()
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Slide failures: ", failures)
	quit(1 if failures else 0)
