extends RefCounted
## Pallbearer's two rigid shells are painted into one skinned surface. Bake
## just those triangles once, in the same rest space for the field and opening.
const RIG := preload("res://Pursuit/art/Pallbearer.tscn")
static var _case: ArrayMesh
static var _cover: ArrayMesh

static func build() -> MeshInstance3D:
	if not _case:
		_bake()
	var body := MeshInstance3D.new()
	body.mesh = _case
	var lid := MeshInstance3D.new()
	lid.name = "Lid"
	lid.mesh = _cover
	body.add_child(lid)
	return body

static func _bake() -> void:
	var rig := RIG.instantiate()
	var model := rig.get_node("Pallbearer_Rig/Skeleton3D/Pallbearer_Mesh") as MeshInstance3D
	var data := model.mesh.surface_get_arrays(0)
	var parts := {}
	for name in [&"Torso", &"Head"]:
		var part := SurfaceTool.new()
		part.begin(Mesh.PRIMITIVE_TRIANGLES)
		part.set_material(model.mesh.surface_get_material(0))
		parts[name] = part

	# The closed coffin leans forward on the rig. Stand the painted face
	# upwards, with the nail heads towards -Z and the heel on the ground.
	var length_axis := Vector3(-0.209, 0.874, 0.438).normalized()
	var face := Vector3(-0.045, 0.439, -0.898).normalized()
	var basis := Basis(length_axis.cross(face), face, -length_axis).orthonormalized().transposed()
	var heel: Vector3
	for bind in model.skin.get_bind_count():
		if model.skin.get_bind_name(bind) == &"Head":
			heel = model.skin.get_bind_pose(bind).affine_inverse().origin
	var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var indices: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	for i in range(0, indices.size(), 3):
		var name := model.skin.get_bind_name(bones[indices[i] * 4])
		if not parts.has(name):
			continue
		var tool: SurfaceTool = parts[name]
		for j in 3:
			var v := indices[i+j]
			var p: Vector3 = data[Mesh.ARRAY_VERTEX][v]
			tool.set_color(data[Mesh.ARRAY_COLOR][v])
			tool.set_normal(basis * data[Mesh.ARRAY_NORMAL][v])
			tool.add_vertex((basis * (p - heel) + Vector3(0, 0.517, 0.859)) * 0.91)
	_case = parts[&"Torso"].commit()
	_cover = parts[&"Head"].commit()
	rig.free()
