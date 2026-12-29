extends MeshInstance3D
## Shared low-poly drop. Only the mesh moves, never the pickup area.

static var _jade: ArrayMesh
var _phase: float

func _ready() -> void:
	if not _jade:
		_jade = _cut()
	mesh = _jade
	# Stagger the spin without consuming a roll from the spawner or upgrade pool.
	_phase = float(get_instance_id() % 157) * 0.04

func _process(delta: float) -> void:
	_phase += delta * 2.2
	position.y = sin(_phase) * 0.045
	rotation = Vector3(0.08, _phase, 0.14)

static func _cut() -> ArrayMesh:
	# Two jade points held by a hammered brass band.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crown := [Color("#ceffec"), Color("#61ffd1"), Color("#2bd7be"), Color("#29a59a")]
	var base := [Color("#047375"), Color("#169c88"), Color("#55e8b4"), Color("#145861")]
	var brass := [Color("#ffda77"), Color("#cd7433")]
	for i in 6:
		var left := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 6.0) * 0.164
		var right := Vector3.RIGHT.rotated(Vector3.UP, (i + 1) * TAU / 6.0) * 0.164
		var band := Vector3.UP * 0.036
		tool.set_color(crown[i % 4])
		tool.add_vertex(left + band)
		tool.add_vertex(right + band)
		tool.add_vertex(Vector3.UP * 0.267)
		tool.set_color(brass[i % 2])
		for point: Vector3 in [left, right, right + band, left, right + band, left + band]:
			tool.add_vertex(point)
		tool.set_color(base[i % 4])
		tool.add_vertex(right)
		tool.add_vertex(left)
		tool.add_vertex(Vector3.DOWN * 0.24)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	tool.set_material(material)
	return tool.commit()
