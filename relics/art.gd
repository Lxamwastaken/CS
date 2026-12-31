extends "res://traversal/shrines/stonework.gd"
## Share the garden's cut stone and brass. Gold marks a relic, jade a shrine.
const SUN := Color("#ffce50")
const ARC := Color("#1bcfd5")
var _rims: Array[Vector3] = []

func chest() -> MeshInstance3D:
	var body := preload("res://relics/coffin.gd").build()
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

func _flash(parent: Node, seconds: float) -> MeshInstance3D:
	var shape := _finish()
	var paint := shape.mesh.surface_get_material(0) as StandardMaterial3D
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	parent.add_child(shape)
	var fade := shape.create_tween()
	fade.tween_property(shape, "transparency", 1.0, seconds)
	fade.tween_callback(shape.queue_free)
	return shape

# All links in one volley share a lifetime, a mesh and a fade.
func volley(parent: Node, cuts: PackedVector3Array, arcs: PackedVector3Array) -> void:
	if cuts.is_empty() and arcs.is_empty():
		return
	_begin()
	for i in range(0, cuts.size(), 2):
		_streak(cuts[i], cuts[i + 1], false)
	for i in range(0, arcs.size(), 2):
		_streak(arcs[i], arcs[i + 1], true)
	_flash(parent, 0.16)

func _streak(start: Vector3, end: Vector3, lightning: bool) -> void:
	var side := (end - start).cross(Vector3.UP).normalized()
	var prev := start
	var count := 5 if lightning else 1
	for i in count:
		var next := start.lerp(end, float(i + 1) / count)
		if i < count - 1:
			next += side * (0.26 if i % 2 else -0.26) + Vector3.UP * (0.57 if i % 2 else 0.14)
		for axis: Vector3 in [side, Vector3.UP]:
			var width := axis * (0.095 if lightning else 0.04)
			_face(prev - width, prev + width, next - width, ARC if lightning else GOLD)
			_face(next - width, next + width, prev + width, LIGHT if lightning else SUN)
		prev = next

# Keep a splinter burst at every kill. Nearby kills can share a fading
# ground rim, leaving the enemy warning shapes readable underneath.
func waves(parent: Node, centres: Array[Vector3], radius: float, course: HighRoad, landing: bool) -> void:
	_begin()
	var added: Array[Vector3] = []
	for centre in centres:
		if not landing:
			_splinters(centre)
			if _rims.any(func(p: Vector3): return p.distance_squared_to(centre) < radius * radius * 0.25):
				continue
			_rims.append(centre)
			added.append(centre)
		_rim(centre, radius, course, landing)
	var shape := _flash(parent, 0.26)
	if not added.is_empty():
		shape.tree_exiting.connect(_forget_rims.bind(added))

func _forget_rims(centres: Array[Vector3]) -> void:
	for centre in centres:
		_rims.erase(centre)

func _splinters(centre: Vector3) -> void:
	for i in 7:
		var ray := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 7.0)
		var edge := ray.cross(Vector3.UP) * 0.09
		var base := centre + Vector3.UP * 0.38 + ray * 0.19
		var tip := centre + ray * 0.98 + Vector3.UP * (0.95 if i % 2 else 0.64)
		_face(base - edge, base + edge, tip, SUN if i % 2 else STONE)

func _rim(centre: Vector3, radius: float, course: HighRoad, landing: bool) -> void:
	var count := 28 if landing else 14
	for i in count:
		var ray := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / count) * radius
		var a := centre + ray
		var b := centre + ray.rotated(Vector3.UP, 0.19)
		var c := centre + ray * 0.81
		if course:
			a.y = course.height_at(a)
			b.y = course.height_at(b)
			c.y = course.height_at(c)
		_face(a + Vector3.UP * 0.09, b + Vector3.UP * 0.09, c + Vector3.UP * 0.26, SUN if landing else GOLD)
