extends Node3D
## All coordinates are world-space, except the knot on the hilt.
## Hold, flight and contact use the same mesh. Gameplay supplies the real hit.

const Art := preload("res://ThrowingKnives/KnifeArt.gd")
const LIFE := 0.174
## Minimum time a thrown kunai remains visible, independent of cooldown.
## Fast attack timers may be shorter than one rendered frame.
const FLIGHT_MIN := 0.080
const ANGLES := [-0.95, 0.53, 1.15, 2.46, 3.61, 4.17]
const LENGTHS := [0.13, 0.27, 0.16, 0.20, 0.11, 0.20]


var _knife: MeshInstance3D
var _ribbon: MeshInstance3D
var _sparks: Array[MeshInstance3D] = []
var _directions: Array[Vector3] = []
var _size := 1.0
var _age := 0.0
var _frame := Basis.IDENTITY
var _point := Vector3.ZERO
var _dead := false
var upright := false
var _bank := 0.0
var _started := false
var _lateral := Vector3.RIGHT
var _carry := Vector3.UP
var _from := Vector3.ZERO
var _flight_origin := Vector3.ZERO
var _flight_destination := Vector3.ZERO
var _flight_age := 0.0
var _flight_duration := 0.0
var _flight_active := false

func _mesh(shape: Mesh, label: String) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = shape
	piece.name = label
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piece)
	return piece

func setup(shapes: Array[ArrayMesh], size_factor: float, high: bool, accent: float) -> void:
	upright = high
	_bank = accent
	set_process(false)
	_size = size_factor
	_knife = _mesh(shapes[0], "Kunai")
	_ribbon = _mesh(shapes[1], "ScarfKnot")

func _plane(heading: Vector3) -> Basis:
	# Keep the broad side readable for both a chase camera and a side view.
	var x := heading.normalized() if not heading.is_zero_approx() else Vector3.FORWARD
	var cam := get_viewport().get_camera_3d()
	var view := cam.global_basis.z if cam else Vector3(0.55, 0.55, 0.8)
	var z := view - x * view.dot(x)
	if z.length_squared() < 0.005:
		z = Vector3.UP if absf(x.y) < 0.97 else Vector3.RIGHT
		z -= x * z.dot(x)
	z = z.normalized()
	return Basis(x, z.cross(x).normalized(), z)

func _place(pivot: Vector3, face: Basis, scale_factor: float, flutter: float) -> void:
	var scaled := face.scaled(Vector3.ONE * maxf(0.001, _size * scale_factor))
	_knife.transform = Transform3D(scaled, pivot)
	var rippled := scaled * Basis(Vector3.BACK, flutter)
	_ribbon.transform = Transform3D(rippled, pivot + scaled.x * Art.TIE)

func hold(grip: Vector3, facing: Basis, t: float) -> void:
	var reach := smoothstep(0.08, 0.90, t)
	var dir := Vector3(0.74, 0.08, -0.65)
	if upright:
		dir = Vector3(0.84 - 0.65 * reach, 0.10 + reach, -0.40 + 0.41 * reach)
	else:
		dir = Vector3(0.84 + 0.12 * reach, -0.26 + 0.33 * reach, -0.52 + 0.32 * reach)
	var face := _plane(facing * dir)
	var amount := lerpf(0.69, 1.0, reach)
	_place(grip + face.x * (Art.GRIP * amount * _size), face, amount, -0.14 + 0.4 * t)

func _release(start: Vector3, heading: Vector3) -> void:
	# Capture the horizontal axis once. Camera movement cannot reverse the throw midair.
	var cam := get_viewport().get_camera_3d()
	_lateral = cam.global_basis.x if cam else heading.cross(Vector3.UP)
	_lateral.y = 0.0
	if _lateral.length_squared() < 0.001:
		_lateral = Vector3.RIGHT
	_lateral = _lateral.normalized()
	if heading.dot(_lateral) < -0.06:
		_lateral = -_lateral
	_carry = Vector3.UP if upright else _lateral
	_from = start + _carry * (Art.GRIP * _size)
	_started = true

func fly(start: Vector3, destination: Vector3, t: float) -> void:
	var heading := start.direction_to(destination)
	if heading.is_zero_approx():
		heading = Vector3.FORWARD
	if not _started:
		_release(start, heading)
	var span := minf(1.0, start.distance_to(destination) / 3.5)
	var arc := 4.0 * t * (1.0 - t)
	# Leave the bright ring in profile during the first half of the flight.
	# A flat throw sweeps outwards. A high throw turns down from the top of its arc.
	var curl := 0.15 * cos(PI * t) + _bank
	var carry := (_carry + (_lateral if upright else Vector3.UP) * curl).normalized()
	var turn := smoothstep(0.45, 0.98, t)
	var direction := carry.slerp(heading, turn)
	var roll := (0.20 if upright else -0.29) * sin(TAU * t)
	var face := _plane(direction) * Basis(Vector3.RIGHT, roll)
	var curve := Vector3.UP * 0.50 if upright else _lateral * 0.31 + Vector3.UP * 0.055
	var end := destination - heading * (Art.TIP * _size - 0.048)
	var pivot := _from.lerp(end, t) + curve * arc * span
	_place(pivot, face, 1.0 + 0.043 * arc, 0.23 * cos(t * TAU * 1.4) - 0.08)

func launch_flight(start: Vector3, destination: Vector3, duration: float) -> void:
	# Flight rendering is independent of the attack timer. This keeps fast
	# cooldowns readable without changing when damage is applied.
	_flight_origin = start
	_flight_destination = destination
	_flight_duration = maxf(FLIGHT_MIN, duration)
	_flight_age = 0.0
	_flight_active = true
	_started = false
	show()
	add_to_group("kunai_visual")
	set_process(true)

func strike(point: Vector3, incoming: Vector3, shapes: Array[ArrayMesh], phase: float, dead: bool) -> void:
	_flight_active = false
	_age = 0.0
	_point = point
	_frame = _plane(incoming)
	_dead = dead
	var cam := get_viewport().get_camera_3d()
	var side := cam.global_basis.x if cam else _frame.x
	var high := cam.global_basis.y if cam else _frame.y
	for k: int in ANGLES.size():
		var angle := float(ANGLES[k]) + phase
		var axis := side * cos(angle) + high * sin(angle)
		axis += _frame.z * (0.18 + 0.07 * (k % 3)) - _frame.x * 0.53
		_directions.append(axis.normalized())
		_sparks.append(_mesh(shapes[2 + k % 3], "Chip%d" % k))
	_draw_strike(0.0)
	set_process(true)

func _draw_strike(t: float) -> void:
	# The point seats for a few frames, then the hilt kicks back and clears the XP drop.
	var release := smoothstep(0.21, 0.79, t)
	var retreat := _frame.x * (-0.34 * release) + Vector3.DOWN * (0.24 * release * release)
	var face := _frame * Basis(Vector3.BACK, 0.58 * release)
	var radius := 1.0 - release
	var pivot := _point + retreat - face.x * (Art.TIP * _size * radius - 0.048)
	_place(pivot, face, radius, -0.5 * sin(9.0 * t))
	_knife.visible = t < 0.78
	_ribbon.visible = _knife.visible
	for k: int in _sparks.size():
		var ray := _directions[k]
		var spread := (0.42 + 0.073 * (k % 3)) * (1.24 if _dead else 1.0)
		var path := ray * (0.06 + spread * (1.0 - (1.0 - t) * (1.0 - t))) + Vector3.DOWN * 0.21 * t * t
		var length := float(LENGTHS[k]) * 1.28 * _size * (1.0 - t * t)
		var basis_now := _plane(ray).scaled(Vector3.ONE * length)
		_sparks[k].transform = Transform3D(basis_now, _point + path)

func _process(delta: float) -> void:
	if _flight_active:
		_flight_age += delta
		fly(_flight_origin, _flight_destination,
			clampf(_flight_age / maxf(_flight_duration, 0.001), 0.0, 1.0))
		if _flight_age >= _flight_duration:
			_flight_active = false
			hide()
			queue_free()
		return
	_age += delta
	if _age >= LIFE:
		queue_free()
	else:
		_draw_strike(_age / LIFE)
