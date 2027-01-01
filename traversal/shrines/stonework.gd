extends RefCounted
## The same cut jade sits in the shrine, the keeper's crown and the open chest.
## Bake each static assembly into one mesh. No changes to terrain collision.

const INK := Color("#1c363c")
const STONE := Color("#ffe9ba")
const SHADE := Color("#b79568")
const MOSS := Color("#4b8766")
const GOLD := Color("#f3aa38")
const BRASS := Color("#9a552d")
const JADE := Color("#32f3cf")
const LIGHT := Color("#dbfff0")
var _tool := SurfaceTool.new()

func _begin() -> void:
	_tool.clear()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)

func _finish() -> MeshInstance3D:
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.8
	_tool.set_material(paint)
	var part := MeshInstance3D.new()
	part.mesh = _tool.commit()
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part

func _face(a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	_tool.set_normal((c - a).cross(b - a).normalized())
	_tool.set_color(tint)
	_tool.add_vertex(a)
	_tool.add_vertex(b)
	_tool.add_vertex(c)

# Eight corners leave a narrow chamfer to catch the sun.
func _block(at: Vector3, size: Vector3, tint: Color, taper := 1.0) -> void:
	var corners := [Vector2(-0.72,-1), Vector2(0.72,-1), Vector2(1,-0.72), Vector2(1,0.72),
			Vector2(0.72,1), Vector2(-0.72,1), Vector2(-1,0.72), Vector2(-1,-0.72)]
	var top := at + Vector3.UP * size.y
	for i in 8:
		var a: Vector2 = corners[i] * Vector2(size.x, size.z) * 0.5
		var b: Vector2 = corners[(i+1)%8] * Vector2(size.x, size.z) * 0.5
		var u := Vector3(a.x, 0, a.y)
		var v := Vector3(b.x, 0, b.y)
		_face(top, top + u*taper, top + v*taper, tint.lightened(0.1))
		_face(at, at + v, at + u, tint)
		_face(at + u, at + v, top + u*taper, tint)
		_face(at + v, top + v*taper, top + u*taper, tint)

func shrine() -> MeshInstance3D:
	_begin()
	_block(Vector3(0,-0.18,0), Vector3(2.1,0.35,1.46), SHADE, 0.92)
	_block(Vector3(0,0.17,0), Vector3(1.85,0.12,1.22), STONE)
	_block(Vector3(0,0.29,0), Vector3(1.03,0.09,0.88), BRASS, 0.84)
	_block(Vector3(0,0.38,0), Vector3(0.87,0.06,0.73), INK)
	for side in [-1,1]:
		var height := 1.20 if side < 0 else 0.78
		var foot := Vector3(side*0.73,0.29,-0.14)
		_block(foot, Vector3(0.45,height,0.55), STONE, 0.73)
		_block(foot + Vector3.UP*(height-0.21), Vector3(0.41,0.09,0.49), GOLD)
		_block(foot + Vector3.UP*height, Vector3(0.33,0.08,0.39), MOSS, 0.72)
		_block(foot + Vector3(0,0,0.27), Vector3(0.07,0.57,0.04), INK)
	return _finish()

func seal() -> MeshInstance3D:
	_begin()
	_block(Vector3(0,-0.57,0), Vector3(0.06,0.51,0.06), JADE, 9.0)
	_block(Vector3(0,-0.06,0), Vector3(0.62,0.12,0.62), GOLD)
	_block(Vector3(0,0.06,0), Vector3(0.54,0.41,0.54), JADE, 0.18)
	_block(Vector3(0,0.47,0), Vector3(0.1,0.12,0.1), LIGHT, 0.22)
	return _finish()

func coffer() -> MeshInstance3D:
	_begin()
	_block(Vector3(0,-0.08,0), Vector3(1.66,0.23,1.17), SHADE, 0.89)
	_block(Vector3(0,0.15,0), Vector3(1.43,0.51,1.0), INK)
	for side in [-1,1]:
		_block(Vector3(side*0.46,0.15,0), Vector3(0.14,0.51,1.06), BRASS)
	_block(Vector3(0,0.60,0), Vector3(1.49,0.10,1.06), GOLD)
	_block(Vector3(0,0.7,0), Vector3(1.29,0.02,0.88), JADE)
	return _finish()

func lid() -> MeshInstance3D:
	_begin()
	_block(Vector3(0,0,0.55), Vector3(1.6,0.27,1.1), STONE, 0.82)
	for side in [-1,1]:
		_block(Vector3(side*0.45,0,0.55), Vector3(0.13,0.3,1.12), GOLD, 0.83)
	_block(Vector3(0,-0.22,1.08), Vector3(0.27,0.35,0.12), BRASS)
	_block(Vector3(0,-0.13,1.16), Vector3(0.12,0.14,0.07), JADE)
	return _finish()

func crown() -> MeshInstance3D:
	_begin()
	_block(Vector3.ZERO, Vector3(1.04,0.11,1.04), GOLD, 1.06)
	for i in 6:
		var root := Vector3.FORWARD.rotated(Vector3.UP, i*TAU/6.0)*0.45
		_block(root, Vector3(0.17,0.43 if i%2 == 0 else 0.31,0.17), GOLD, 0.13)
	_block(Vector3(0,0.1,0), Vector3(0.42,0.48,0.42), JADE, 0.15)
	return _finish()

func vault() -> MeshInstance3D:
	_begin()
	_block(Vector3(0,-0.42,0), Vector3(4.6,0.56,3.1), INK, 0.91)
	_block(Vector3(0,0.14,0), Vector3(4.2,0.1,2.85), GOLD, 0.96)
	for side in [-1,1]:
		var foot := Vector3(side*1.67,0.24,0)
		_block(foot, Vector3(0.72,1.48,0.82), BRASS, 0.76)
		_block(foot + Vector3.UP*0.16, Vector3(0.74,1.06,0.84), INK, 0.86)
		_block(foot + Vector3.UP*1.22, Vector3(0.68,0.14,0.81), GOLD)
		_block(foot + Vector3.UP*1.48, Vector3(0.56,0.81,0.62), JADE, 0.04)
	return _finish()

# The three points transfer from the sealed coffin to its keeper.
func diadem() -> MeshInstance3D:
	_begin()
	_block(Vector3.ZERO, Vector3(1.38,0.18,0.97), INK, 1.12)
	_block(Vector3.UP*0.16, Vector3(1.54,0.09,1.08), GOLD)
	for i in range(-1,2):
		var base := Vector3(i*0.55,0.24,0)
		var tip := Vector3(i*0.95,1.19 if i == 0 else 0.91,0)
		var side := Vector3.RIGHT * 0.24
		for face: int in [-1,1]:
			var ridge := base + Vector3(0,0.18,face*0.31)
			var left := base - side*face
			var right := base + side*face
			_face(left, tip, ridge, GOLD)
			_face(ridge, tip, right, STONE if i == 0 else BRASS)
			_face(left, ridge, right, JADE)
	return _finish()
