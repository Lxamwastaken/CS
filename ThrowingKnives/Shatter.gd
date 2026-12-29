extends Node3D
## GroveColour's rigid skin assigns each triangle to a single joint.
## Cache each cut once. Only the pose and trajectories vary between deaths.

const LIFE := 0.38

class Cut:
	var mesh := ArrayMesh.new()
	var center := Vector3.ZERO
	var count := 0
	var bind := -1
	var label: StringName

class Piece:
	var node: MeshInstance3D
	var base: Basis
	var pivot: Vector3
	var center: Vector3
	var velocity: Vector3
	var axis: Vector3
	var speed: float
	var life: float

var _pieces: Array[Piece] = []
var _age := 0.0

static func _cut_mesh(source: Mesh, skin: Skin) -> Array[Cut]:
	var result: Array[Cut] = []
	var pieces: Dictionary = {}
	for surface: int in source.get_surface_count():
		var data := source.surface_get_arrays(surface)
		if data.is_empty() or data[Mesh.ARRAY_BONES] == null:
			continue
		var verts: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var joints: PackedInt32Array = data[Mesh.ARRAY_BONES]
		if verts.is_empty() or joints.size() != verts.size() * 4:
			continue
		var inds := PackedInt32Array()
		if data[Mesh.ARRAY_INDEX] != null:
			inds = data[Mesh.ARRAY_INDEX]
		var groups: Dictionary = {}
		var length := verts.size() if inds.is_empty() else inds.size()
		for i: int in range(0, length - 2, 3):
			var a := i if inds.is_empty() else inds[i]
			var b := i + 1 if inds.is_empty() else inds[i + 1]
			var c := i + 2 if inds.is_empty() else inds[i + 2]
			var joint := joints[a * 4]
			if joint < 0 or joint >= skin.get_bind_count():
				continue
			var label := skin.get_bind_name(joint)
			var middle := (verts[a] + verts[b] + verts[c]) / 3.0
			# A sloping split across the mask lets the center open immediately.
			var right := label == &"Head" and middle.x > 0.085 * middle.z
			var key := joint * 2 + int(right)
			if not pieces.has(key):
				var cut := Cut.new()
				cut.label = label
				cut.bind = joint
				pieces[key] = cut
				result.append(cut)
			var piece: Cut = pieces[key]
			piece.center += middle
			piece.count += 1
			if not groups.has(key):
				groups[key] = []
			var tri: Array = groups[key]
			tri.append(a)
			tri.append(b)
			tri.append(c)
		data[Mesh.ARRAY_BONES] = null
		data[Mesh.ARRAY_WEIGHTS] = null
		for key: int in groups:
			var cut: Cut = pieces[key]
			data[Mesh.ARRAY_INDEX] = PackedInt32Array(groups[key])
			cut.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
			cut.mesh.surface_set_material(cut.mesh.get_surface_count() - 1, source.surface_get_material(surface))
	for cut: Cut in result:
		cut.center /= float(cut.count)
	return result

static func prepare(rig: Skeleton3D, cache: Dictionary) -> MeshInstance3D:
	if rig == null or rig.find_bone(&"Torso") < 0 or rig.find_bone(&"Head") < 0:
		return null
	for child: Node in rig.get_children():
		var model := child as MeshInstance3D
		if not model or not model.mesh or not model.skin:
			continue
		if not cache.has(model.mesh):
			cache[model.mesh] = _cut_mesh(model.mesh, model.skin)
		return model
	return null

func scatter(rig: Skeleton3D, cache: Dictionary, away: Vector3, phase: float) -> void:
	var model := prepare(rig, cache)
	if not model:
		queue_free()
		return
	var cuts: Array[Cut] = cache[model.mesh]
	var side := Vector3.UP.cross(away).normalized()
	var size := clampf(0.7 + 0.18 * model.mesh.get_aabb().size.y, 0.85, 1.5)
	for cut: Cut in cuts:
		var bone := rig.find_bone(cut.label)
		if bone < 0:
			continue
		var rest := rig.global_transform * rig.get_bone_global_pose(bone) * model.skin.get_bind_pose(cut.bind)
		var bit := Piece.new()
		bit.node = MeshInstance3D.new()
		bit.node.mesh = cut.mesh
		bit.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bit.node)
		bit.node.transform = rest
		bit.pivot = cut.center
		bit.base = rest.basis
		bit.center = rest * cut.center
		var head := cut.label == &"Head"
		var low := String(cut.label).begins_with("Leg")
		var dir := -1.0 if cut.center.x < 0.0 else 1.0
		var spread := (rig.global_basis.x.normalized() * dir + side * phase * 0.38).normalized()
		var up := 2.0 if head else (0.38 if low else 1.22)
		var out := 0.45 if cut.label == &"Torso" else 1.45
		bit.velocity = (spread * out + Vector3.UP * up + away * (1.02 + 0.15 * (bone % 3))) * size
		bit.axis = (away * dir + side * 0.65 + Vector3.UP * (0.19 * bone - 0.5)).normalized()
		bit.speed = 4.7 + 0.58 * bone
		bit.life = LIFE * (1.0 if head else (0.61 if low else 0.81))
		_pieces.append(bit)
	if _pieces.is_empty():
		queue_free()

func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFE:
		queue_free()
		return
	for bit: Piece in _pieces:
		var t := _age / bit.life
		if t >= 1.0:
			bit.node.hide()
			continue
		var shrink := maxf(0.001, 1.0 - smoothstep(0.12, 1.0, t))
		var spin := Basis(bit.axis, bit.speed * _age)
		var basis_now := (spin * bit.base).scaled(Vector3.ONE * shrink)
		var center_now := bit.center + bit.velocity * _age + Vector3.DOWN * (8.8 * _age * _age)
		bit.node.transform = Transform3D(basis_now, center_now - basis_now * bit.pivot)
