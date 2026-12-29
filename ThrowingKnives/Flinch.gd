extends Node
## Sits on the visible skeleton only. Never touches a CharacterBody, Pivot or collider.

var _rig: Skeleton3D
var _base: Transform3D
var _surfaces: Array[MeshInstance3D] = []
var _flash: Material
var _push := Vector3.ZERO
var _axis := Vector3.RIGHT
var _age := 0.0
var _duration := 0.0
var _strength := 1.0
var _lit := false

func _ready() -> void:
	_rig = get_parent() as Skeleton3D
	_base = _rig.transform
	for node: Node in _rig.get_children():
		if node is MeshInstance3D:
			_surfaces.append(node as MeshInstance3D)
	set_process(false)

func play(direction: Vector3, flash: Material, seconds: float, strength: float) -> void:
	_age = 0.0
	_duration = seconds
	_strength = strength
	_flash = flash
	if not is_processing():
		_base = _rig.transform
	var parent_basis := _rig.get_parent_node_3d().global_basis
	_push = parent_basis.inverse() * direction
	_axis = parent_basis.inverse() * Vector3.UP.cross(direction)
	if _axis.is_zero_approx():
		_axis = Vector3.RIGHT
	_axis = _axis.normalized()
	if seconds > 0.0:
		for part: MeshInstance3D in _surfaces:
			if is_instance_valid(part) and part.material_overlay == null:
				part.material_overlay = _flash
		_lit = true
	_pose(0.58)
	set_process(true)

func _pose(amount: float) -> void:
	var kick := amount * _strength
	var tilt := Basis(_axis, 0.077 * kick)
	_rig.transform = Transform3D(tilt * _base.basis, _base.origin + _push * (0.059 * kick))

func _clear_flash() -> void:
	for part: MeshInstance3D in _surfaces:
		if is_instance_valid(part) and part.material_overlay == _flash:
			part.material_overlay = null
	_lit = false

func _process(delta: float) -> void:
	_age += delta
	if _lit and _age >= _duration:
		_clear_flash()
	if _age < 0.035:
		_pose(lerpf(0.58, 1.0, _age / 0.035))
	elif _age < 0.17:
		_pose(1.0 - smoothstep(0.035, 0.17, _age))
	else:
		_rig.transform = _base
		if not _lit:
			set_process(false)

func _exit_tree() -> void:
	if is_instance_valid(_rig):
		_rig.transform = _base
		if _lit:
			_clear_flash()
