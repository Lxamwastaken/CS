extends MultiMeshInstance3D
## Fallen leaves on the stones of the spillway. Painted together in one batch.

const FLOOR_Y := 0.028
const COLORS := [Color("#eab553"), Color("#c97a32"), Color("#ad532a"), Color("#b2a054")]
const PER_DRIFT := 9

@export var drifts: PackedVector2Array
@onready var player := get_tree().get_first_node_in_group("player") as CharacterBody3D
@onready var course := get_tree().get_first_node_in_group(&"course") as HighRoad

var _rests: Array[Transform3D] = []
var _airborne: Dictionary[int, bool] = {}
var _wind := RandomNumberGenerator.new()

func _ready() -> void:
	_wind.seed = 431
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = _folded_leaf()
	multimesh.instance_count = drifts.size() * PER_DRIFT
	for i in multimesh.instance_count:
		var center := drifts[floori(float(i) / PER_DRIFT)]
		var offset := Vector2(_wind.randfn(0, 1.25), _wind.randfn(0, 0.6)).rotated(-0.54)
		var spot := (center + offset).clampf(-28.8, 28.8)
		var point := Vector3(spot.x, FLOOR_Y, spot.y)
		var turn := Basis(Vector3.UP, _wind.randf_range(-PI, PI))
		if course:
			point.y = course.height_at(point) + 0.016
			turn = course.surface_tilt(point) * turn
		var size := _wind.randf_range(0.73, 1.25)
		_rests.append(Transform3D(turn.scaled(Vector3.ONE * size), point))
		multimesh.set_instance_transform(i, _rests[i])
		multimesh.set_instance_color(i, COLORS[_wind.randi_range(0, COLORS.size() - 1)])

func _physics_process(_delta: float) -> void:
	if not player.is_on_floor() or player.velocity.length_squared() < 1.0:
		return
	var foot := to_local(player.global_position)
	for i in _rests.size():
		if foot.distance_squared_to(_rests[i].origin) < 0.85 and not _airborne.has(i):
			_scatter(i, foot)

func _scatter(i: int, foot: Vector3) -> void:
	_airborne[i] = true
	var start := _rests[i]
	var away := start.origin - foot
	away.y = 0
	var push := away.normalized() + player.velocity.normalized() * 0.8
	var landing := (start.origin + push * _wind.randf_range(0.8, 1.5)).clampf(-29.5, 29.5)
	landing.y = FLOOR_Y
	var height := _wind.randf_range(0.28, 0.72)
	var spin := _wind.randf_range(-4.8, 4.8)
	var rest := start.basis.rotated(Vector3.UP, spin)
	if course:
		landing.y = course.height_at(landing) + 0.016
		var flat := course.surface_tilt(start.origin).inverse() * start.basis
		rest = course.surface_tilt(landing) * flat.rotated(Vector3.UP, spin)
	var flight := create_tween()
	flight.tween_method(_flutter.bind(i, start, landing, height, spin), 0.0, 1.0, 0.52 + height * 0.42)
	flight.tween_callback(_settle.bind(i, Transform3D(rest, landing)))

func _flutter(t: float, i: int, start: Transform3D, landing: Vector3, height: float, spin: float) -> void:
	var arc := 4.0 * t * (1.0 - t)
	var drift := 1.0 - (1.0 - t) * (1.0 - t)
	var point := start.origin.lerp(landing, drift) + Vector3.UP * height * arc
	var turn := start.basis.rotated(Vector3.UP, spin * drift)
	turn = turn.rotated(Vector3.RIGHT, sin(TAU * t) * arc)
	multimesh.set_instance_transform(i, Transform3D(turn, point))

func _settle(i: int, rest: Transform3D) -> void:
	_rests[i] = rest
	multimesh.set_instance_transform(i, rest)
	_airborne.erase(i)

func _folded_leaf() -> ArrayMesh:
	var stem := Vector3(-0.17, 0, 0)
	var fold := Vector3(-0.03, 0.031, 0)
	var tip := Vector3(0.21, 0.02, -0.026)
	var mesh_builder := SurfaceTool.new()
	mesh_builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: int in [-1, 1]:
		var edge := Vector3(-0.065, 0, 0.074 * side)
		mesh_builder.set_color(Color.WHITE if side == 1 else Color("#b8ac99"))
		mesh_builder.set_normal(Vector3(0, 1, side * 0.42).normalized())
		var triangles := [stem, edge, fold, fold, edge, tip]
		if side == 1:
			triangles.reverse()
		for v: Vector3 in triangles:
			mesh_builder.add_vertex(v)
	var paper := StandardMaterial3D.new()
	paper.vertex_color_use_as_albedo = true
	paper.vertex_color_is_srgb = true
	paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh_builder.set_material(paper)
	return mesh_builder.commit()
