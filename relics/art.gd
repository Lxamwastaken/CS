extends "res://traversal/shrines/stonework.gd"
## Share the garden's cut stone and brass. Gold marks a relic, jade a shrine.
const SUN := Color("#ffce50")
const ARC := Color("#75fff6")

func chest() -> MeshInstance3D:
	var body := coffer()
	var cover := lid()
	cover.name = "Lid"
	body.add_child(cover)
	cover.position = Vector3(0, 0.72, -0.55)
	_begin()
	_block(Vector3.ZERO, Vector3(0.08, 0.37, 0.08), GOLD, 6.0)
	_block(Vector3.UP * 0.37, Vector3(0.48, 0.43, 0.48), SUN, 0.04)
	var beacon := _finish()
	beacon.name = "Seal"
	body.add_child(beacon)
	beacon.position.y = 1.46
	var beam := MeshInstance3D.new()
	beam.name = "Beam"
	var shaft := CylinderMesh.new()
	shaft.radial_segments = 8
	shaft.bottom_radius = 0.24
	shaft.top_radius = 0.03
	shaft.height = 12.0
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(SUN, 0.43)
	shaft.material = glow
	beam.mesh = shaft
	beam.position.y = 7.0
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(beam)
	return body

func phantom() -> MeshInstance3D:
	_begin()
	_block(Vector3.ZERO, Vector3(1.05, 1.12, 0.74), MOSS, 0.54)
	_block(Vector3.UP * 1.1, Vector3(0.73, 0.16, 0.64), JADE, 0.9)
	_block(Vector3.UP * 1.26, Vector3(0.61, 0.56, 0.58), INK, 0.69)
	for side in [-1, 1]:
		_block(Vector3(side * 0.1, 1.46, 0.257), Vector3(0.08, 0.09, 0.05), LIGHT)
		_block(Vector3(side * 0.36, 0.22, 0), Vector3(0.14, 0.94, 0.46), JADE, 0.32)
	var ghost := _finish()
	ghost.transparency = 0.28
	return ghost

func _flash(parent: Node, seconds: float) -> void:
	var shape := _finish()
	var paint := shape.mesh.surface_get_material(0) as StandardMaterial3D
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	parent.add_child(shape)
	var fade := shape.create_tween()
	fade.tween_property(shape, "transparency", 1.0, seconds)
	fade.tween_callback(shape.queue_free)

func streak(parent: Node, start: Vector3, end: Vector3, lightning: bool) -> void:
	_begin()
	var side := (end - start).cross(Vector3.UP).normalized()
	var prev := start
	var count := 5 if lightning else 1
	for i in count:
		var next := start.lerp(end, float(i + 1) / count)
		if i < count - 1:
			next += (side + Vector3.UP) * (0.19 if i % 2 else -0.19)
		for axis in [side, Vector3.UP]:
			var width: Vector3 = axis * 0.065
			_face(prev - width, prev + width, next - width, ARC if lightning else SUN)
			_face(next - width, next + width, prev + width, LIGHT)
		prev = next
	_flash(parent, 0.16)

func wave(parent: Node, centre: Vector3, radius: float, course: HighRoad, landing: bool) -> void:
	_begin()
	# Draw a broken rim on the actual bank, leaving attack warnings visible.
	for i in 28:
		var ray := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 28.0) * radius
		var a := centre + ray
		var b := centre + ray.rotated(Vector3.UP, 0.19)
		var c := centre + ray * (0.81 if landing else 0.63)
		if course:
			a.y = course.height_at(a)
			b.y = course.height_at(b)
			c.y = course.height_at(c)
		_face(a + Vector3.UP * 0.09, b + Vector3.UP * 0.09, c + Vector3.UP * 0.26, SUN if landing else Color("#ff672b"))
	_flash(parent, 0.26)
