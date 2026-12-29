extends RefCounted
## Local +X runs along the blade. The collar is at x=0.
## Distinct planes and a broad cutting edge keep the profile visible at combat distance.

const GRIP := 0.137
const TIP := 0.514
const TIE := -0.438
const INK := Color("#231e2c")
const BROWN := Color("#523444")
const IRON := Color("#354157")
const SLATE := Color("#657689")
const PEARL := Color("#dce5e4")
const EDGE := Color("#fff9d9")
const BRASS := Color("#d48c33")
const GOLD := Color("#ffe197")
const RUST := Color("#814021")
const RED := Color("#ca3526")
const DARK_RED := Color("#76192a")

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	st.set_color(tint)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	_tri(st, a, b, c, tint)
	_tri(st, a, c, d, tint)

static func _start(paint: Material) -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(paint)
	return st

# Faceted collar and cloth grip. A skew gives the wrapping an uneven seam.
static func _band(st: SurfaceTool, a: float, b: float, h: float, w: float, skew: float,
		top: Color, mid: Color, base: Color) -> void:
	var l: Array[Vector3] = []
	var r: Array[Vector3] = []
	for i: int in 8:
		var theta := TAU * (i + 0.5) / 8.0
		var p := Vector3(skew * cos(theta), h * cos(theta), w * sin(theta))
		l.append(p + Vector3.RIGHT * a)
		r.append(p + Vector3.RIGHT * b)
	for i: int in 8:
		var j := (i + 1) % 8
		var col := mid if i in [1, 5] else (top if i in [0, 6, 7] else base)
		_quad(st, l[i], r[i], r[j], l[j], col)
		_tri(st, l[i], l[j], Vector3.RIGHT * a, base)
		_tri(st, r[j], r[i], Vector3.RIGHT * b, mid)

# A real hole through the faceted pommel stays visible as the blade banks.
static func _ring(st: SurfaceTool) -> void:
	const N := 12
	var center := Vector3(-0.338, 0.0, 0.0)
	var rim: Array[Vector3] = []
	for i: int in N:
		var a := TAU * (i + 0.5) / N
		rim.append(Vector3(cos(a), sin(a), 0.0))
	var depth := Vector3.BACK * 0.023
	for i: int in N:
		var j := (i + 1) % N
		var a := center + rim[i] * 0.112
		var b := center + rim[j] * 0.112
		var c := center + rim[j] * 0.066
		var d := center + rim[i] * 0.066
		_quad(st, a - depth, a + depth, b + depth, b - depth, INK)
		_quad(st, d - depth, d + depth, c + depth, c - depth, INK)
		for side: float in [-1.0, 1.0]:
			var offset := depth * side
			var inner := center + rim[i] * 0.088 + offset * 1.34
			var next := center + rim[j] * 0.088 + offset * 1.34
			var outer_color := SLATE if i in [0, 1, 2, 3, 4] else INK
			_quad(st, a + offset, b + offset, next, inner, PEARL if i == 3 else outer_color)
			_quad(st, inner, next, c + offset, d + offset, IRON if i < 6 else SLATE)

static func _knife(paint: Material) -> ArrayMesh:
	var st := _start(paint)
	# The kite-shaped blade narrows to a short neck. A pale grind outlines
	# the dark forged facets when the kunai crosses a sunlit part of the court.
	var neck := Vector3(-0.02, 0.0, 0.0)
	var top := Vector3(0.112, 0.153, 0.0)
	var bottom := Vector3(0.112, -0.153, 0.0)
	var tip := Vector3(TIP, 0.0, 0.0)
	for side: float in [-1.0, 1.0]:
		var ridge := Vector3(0.134, 0.0, 0.059 * side)
		var hi := Vector3(0.12, 0.116, 0.022 * side)
		var lo := Vector3(0.12, -0.112, 0.021 * side)
		var end := Vector3(0.472, 0.0, 0.010 * side)
		var foot := Vector3(0.008, 0.0, 0.029 * side)
		_quad(st, neck, top, hi, foot, SLATE)
		_quad(st, top, tip, end, hi, Color("#aab9c5"))
		_quad(st, tip, bottom, lo, end, EDGE)
		_quad(st, bottom, neck, foot, lo, PEARL)
		_tri(st, foot, hi, ridge, IRON)
		_tri(st, foot, ridge, lo, Color("#56657a"))
		_tri(st, hi, end, ridge, INK)
		_tri(st, end, lo, ridge, IRON)
		# A single sun-gold lozenge on the central ridge.
		_quad(st, Vector3(.071,0,.054*side), Vector3(.121,.024,.061*side),
			Vector3(.182,0,.058*side), Vector3(.121,-.024,.061*side), GOLD)
	_band(st, -0.237, 0.009, 0.047, 0.044, 0.0, BROWN, INK, INK)
	for i: int in 4:
		var x := -0.208 + i * 0.046
		_band(st, x, x + 0.036, 0.05, 0.048, -0.011, Color("#ffeaca"), Color("#d9c4ab"), Color("#8b6b60"))
	_band(st, -0.054, -0.004, 0.055, 0.050, -0.005, RED, DARK_RED, BROWN)
	_band(st, -0.011, 0.028, 0.067, 0.048, 0.0, GOLD, BRASS, RUST)
	_band(st, -0.256, -0.215, 0.054, 0.044, 0.0, RED, DARK_RED, BROWN)
	_ring(st)
	return st.commit()

static func _rag(paint: Material) -> ArrayMesh:
	var st := _start(paint)
	var root := Vector3(0.012, 0.026, 0.0)
	var low := Vector3(0.012, -0.023, 0.0)
	var fold := Vector3(-0.043, 0.045, -0.016)
	var mid := Vector3(-0.053, -0.012, 0.022)
	_quad(st, root, fold, mid, low, RED)
	_tri(st, fold, Vector3(-0.14, 0.020, 0.009), mid, Color("#eb4931"))
	_tri(st, low, mid, Vector3(-0.112, -0.056, -0.015), DARK_RED)
	return st.commit()

static func _spark(paint: Material, light: Color, dark: Color) -> ArrayMesh:
	var st := _start(paint)
	var a := Vector3(-0.41, 0.0, 0.0)
	var b := Vector3(0.83, 0.0, 0.0)
	var c := Vector3(-0.055, 0.16, -0.08)
	var d := Vector3(0.0, -0.18, -0.07)
	var e := Vector3(0.0, -0.045, 0.2)
	_tri(st, c, b, e, light)
	_tri(st, e, b, d, dark)
	_tri(st, c, d, b, light)
	_tri(st, a, c, e, dark)
	_tri(st, a, e, d, dark)
	_tri(st, a, c, d, dark)
	return st.commit()

static func build() -> Array[ArrayMesh]:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	return [_knife(paint), _rag(paint), _spark(paint, EDGE, BRASS),
			_spark(paint, Color("#f5b04a"), RUST), _spark(paint, SLATE, INK)]
