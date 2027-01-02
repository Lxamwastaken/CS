extends MultiMeshInstance3D
## One scene-local batch. Each live pickup owns one dense slot.
var drops: Array[Gem] = []
var paint := ShaderMaterial.new()
var elapsed := 0.0

func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 0.4
	paint.shader = preload("res://items/jade.gdshader")
	material_override = paint
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = _cut()

func _process(delta: float) -> void:
	# Scene time freezes the whole field during level-up choices.
	elapsed += delta
	paint.set_shader_parameter("spin", elapsed * 2.2)

func register(drop: Gem) -> int:
	var slot := drops.size()
	if slot == multimesh.instance_count:
		multimesh.instance_count = maxi(64, slot * 2)
		for i in slot:
			multimesh.set_instance_transform(i, drops[i].global_transform)
	drops.append(drop)
	multimesh.set_instance_transform(slot, drop.global_transform)
	multimesh.visible_instance_count = drops.size()
	return slot

func remove_drop(slot: int) -> void:
	var last: Gem = drops.pop_back()
	if slot < drops.size():
		drops[slot] = last
		last._slot = slot
		multimesh.set_instance_transform(slot, last.global_transform)
	multimesh.visible_instance_count = drops.size()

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
	return tool.commit()
