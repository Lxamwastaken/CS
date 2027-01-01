extends MeshInstance3D
## One short entrance per spawn. The floor opens in the shape of the court inlay.
## Animate the visible pivot only. The owner controls activation and collisions.
enum Style { GUARD, FAST, TANK, BOSS, SLIPJAW, TOLLMAN, PALLBEARER }
const DURATION := [0.40, 0.32, 0.56, 0.98, 0.42, 0.58, 0.62]
const WIDTH := [0.89, 0.73, 1.23, 2.09, 1.05, 0.95, 1.26]
const INK := Color("201d2a")
const STONE := Color("544649")
const BRONZE := Color("a66b44")
const BONE := Color("fff1be")
const INLAY := Color("d69b50")
const JADE := Color("50c1b8")
const U := Vector3.UP
const F := Vector3.FORWARD
const R := Vector3.RIGHT

var style: Style
var elapsed := 0.0
var _pivot: Node3D
var _rest: Transform3D
var _width: float
var _duration: float
var _trim: Color
var _points := PackedVector3Array()
var _colors := PackedColorArray()
static var _paint: StandardMaterial3D
static var _frames: Dictionary[Vector2i, ArrayMesh] = {}

func begin(model: Node3D, variant: Style) -> void:
	name = "Arrival"
	style = variant
	_pivot = model
	_width = WIDTH[style]
	_duration = DURATION[style]
	_trim = JADE if style in [Style.FAST, Style.TOLLMAN, Style.BOSS] else INLAY
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_paint.vertex_color_use_as_albedo = true
		_paint.vertex_color_is_srgb = true
		_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = _paint
	_pivot.hide()

func advance(delta: float, target: Node3D) -> bool:
	if elapsed == 0.0:
		# The spawner and any visitor-specific placement have now run.
		if is_instance_valid(target) and target.is_inside_tree():
			var aim := target.global_position - _pivot.global_position
			aim.y = 0.0
			if aim.length_squared() > 0.0001:
				_pivot.look_at(_pivot.global_position + aim, U)
		_rest = _pivot.transform
		basis = _rest.basis.orthonormalized()
		var course := get_tree().get_first_node_in_group(&"course") as HighRoad
		if course:
			basis = course.surface_tilt(global_position) * basis
	elapsed += delta
	if elapsed + 0.000001 >= _duration:
		_pivot.transform = _rest
		_pivot.show()
		hide()
		return true
	var t := elapsed / _duration
	_pose(t)
	# Reuse the same paving meshes across waves, especially during frenzy.
	# Only the effect is quantized. Each body follows its own physics clock.
	var key := Vector2i(style, roundi(elapsed * 60.0))
	if not _frames.has(key):
		_frames[key] = _build_tiles(minf(key.y / (60.0 * _duration), 0.999))
	mesh = _frames[key]
	return false

func _pose(t: float) -> void:
	var lead := 0.23 if style == Style.BOSS else 0.105
	if t < lead:
		return
	var step := clampf((t - lead) / (0.74 - lead), 0.0, 1.0)
	var left := 1.0 - smoothstep(0.0, 1.0, step)
	var settle := sin(PI * smoothstep(0.72, 1.0, t))
	var offset := Vector3.ZERO
	var lean := Vector3.ZERO
	var growth := smoothstep(0.0, 0.53, step)
	var size := lerpf(0.14, 1.0, growth)
	match style:
		Style.GUARD:
			offset = U * (1.34 * (1.0 - step * step) - 0.10 * settle)
			lean = Vector3(-0.30 * left - 0.16 * settle, 1.35 * left, 0.09 * left)
		Style.FAST:
			# Cut in from the flank, leaning into a short braking step.
			offset = (R * 1.52 - F * 0.50) * left + U * 0.32 * sin(PI * step)
			lean = Vector3(-0.34 * left, 0.45 * left, 0.64 * left - 0.19 * settle)
		Style.TANK:
			size = 1.0
			offset = U * (-2.85 * left + 0.44 * sin(PI * step) - 0.17 * settle)
			lean = Vector3(-0.58 * left - 0.17 * settle, -0.31 * left, 0.0)
		Style.BOSS:
			size = lerpf(0.34, 1.0, growth)
			offset = U * (3.05 * (1.0 - step * step) - 0.26 * settle)
			lean = Vector3(0.15 * left - 0.17 * settle, -1.15 * left, 0.0)
		Style.SLIPJAW:
			offset = -F * 1.48 * left + U * (0.90 * sin(PI * step) - 0.10 * settle)
			lean.x = (0.55 - 1.05 * step) * sin(PI * step) - 0.12 * settle
		Style.TOLLMAN:
			offset = U * (1.05 * left - 0.08 * settle) + R * (0.52 * left)
			lean = Vector3(0.0, 0.56 * left, 0.58 * left - 0.19 * settle)
		Style.PALLBEARER:
			# Hinge the lid and legs upright as a single rigid silhouette.
			size = lerpf(0.58, 1.0, growth)
			offset = -F * 0.56 * left + U * (-0.49 * left + 0.31 * sin(PI * step) - 0.09 * settle)
			lean = Vector3(-1.34 * left + 0.14 * settle, -0.28 * left, 0.0)
	var pose := _rest * Transform3D(Basis.from_euler(lean).scaled(Vector3.ONE * size), offset)
	var first_frame := not _pivot.visible
	_pivot.transform = pose
	_pivot.show()
	if first_frame:
		_pivot.reset_physics_interpolation()

func _tri(a: Vector3, b: Vector3, c: Vector3, paint: Color) -> void:
	_points.append(a)
	_points.append(b)
	_points.append(c)
	_colors.append(paint)
	_colors.append(paint)
	_colors.append(paint)

func _build_tiles(t: float) -> ArrayMesh:
	_points.clear()
	_colors.clear()
	var open := smoothstep(0.0, 0.21, t)
	var close := 1.0 - smoothstep(0.66, 1.0, t)
	var kick := sin(PI * clampf((t - 0.65) / 0.35, 0.0, 1.0))
	var perimeter := _width * (0.30 + open * 0.70)
	var span := perimeter * (0.4 + 0.6 * close)
	var centre := U * 0.065
	# Four bronze-backed tiles lift off a diamond, then break apart on landing.
	for i in 4:
		var a := F.rotated(U, PI * 0.5 * i)
		var b := a.cross(U)
		var mid := (a + b) * 0.5
		var midpoint := centre + mid * span
		var tip := midpoint.lerp(centre + a * span, close)
		var next := midpoint.lerp(centre + b * span, close)
		var root := centre + mid * span * (1.0 - close)
		_tri(root, tip, next, INK)
		var outside := mid * span * (0.14 * close + 0.38 * kick)
		var lift := U * span * close * (0.06 + 0.57 * sin(t * PI))
		var ridge := (tip + next) * 0.5 + outside + lift
		# Share the ridge and split the face into four facets with no overdraw.
		var glint := tip.lerp(next, 0.22)
		var edge := tip.lerp(next, 0.76)
		var rim := ridge.lerp(next, 0.28)
		_tri(tip, glint, ridge, BONE)
		_tri(glint, edge, ridge, _trim)
		_tri(edge, rim, ridge, BRONZE)
		_tri(edge, next, rim, STONE)
		if t < 0.65:
			var spark := centre + a * (span * 0.84)
			var ray := spark + U * span * (0.4 + (i % 2) * 0.31) * sin(t * PI / 0.65)
			_tri(spark - b * 0.055, ray, spark + b * 0.055, _trim)
		else:
			for j in 2:
				var drift := (a + b * (0.23 if j == 0 else -0.5)).normalized()
				var shard := centre + drift * perimeter * (0.72 + (t - 0.65) * 2.65)
				shard.y += perimeter * kick * (0.24 + 0.17 * ((i + j) % 3))
				var width := perimeter * (0.085 + 0.065 * j) * close
				var corner := shard + U * width * 1.4 + drift * width
				_tri(shard - b * width, shard + b * width, corner, INK)
				_tri(shard + b * width, corner, shard + drift * width * 2.2, _trim)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = _points
	data[Mesh.ARRAY_COLOR] = _colors
	var tiles := ArrayMesh.new()
	tiles.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	return tiles
