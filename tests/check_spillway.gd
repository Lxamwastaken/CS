extends SceneTree
## Run after importing the project with godot --headless --script tests/check_spillway.gd
## Test the visible triangles. Decorative ruins have no physics colliders.

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var arena := preload("res://scenes/main.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	var player := arena.get_node("Player") as CharacterBody3D
	var camera := player.get_node("CameraPivot/Camera3D") as Camera3D
	var garden := arena.get_node("SpillwayGardens") as Node3D
	var suns := 0
	for light: DirectionalLight3D in arena.find_children("*", "DirectionalLight3D", true, false):
		if light.is_visible_in_tree():
			suns += 1

	# Spawn starts above the floor. Let the camera settle on the grounded player.
	for tick in 60:
		await physics_frame
		if player.is_on_floor():
			break
	if not player.is_on_floor():
		push_error("The player never landed.")
		quit(1)
		return
	await process_frame
	await process_frame

	# Sample the full camera turn at the starting pitch, including all four walls.
	var offset := camera.get_camera_transform().origin - player.global_position
	var scenery := _scenery(garden)
	var blocked := 0
	var samples := 0
	var coords := PackedFloat32Array([-29.5, 29.5])
	for i in range(-28, 29, 2):
		coords.append(i)
	for x in coords:
		for z in coords:
			var feet := Vector3(x, 0, z)
			for i in 16:
				var eye := feet + offset.rotated(Vector3.UP, TAU * i / 16.0)
				var hit := scenery.intersect_segment(eye, feet + Vector3.UP * 1.15)
				if not hit.is_empty():
					if blocked == 0:
						print("First obstruction from ", eye, " toward player at ", feet)
					blocked += 1
				samples += 1
	print("Spillway Gardens — sun count %d, blocked views %d/%d" % [suns, blocked, samples])
	arena.queue_free()
	await process_frame
	quit(0 if suns == 1 and blocked == 0 else 1)

func _scenery(garden: Node3D) -> TriangleMesh:
	var faces := PackedVector3Array()
	for item: MeshInstance3D in garden.find_children("*", "MeshInstance3D", true, false):
		if item.is_visible_in_tree() and item.mesh:
			faces.append_array(item.global_transform * item.mesh.get_faces())
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = faces
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh.generate_triangle_mesh()
