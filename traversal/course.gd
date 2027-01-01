class_name HighRoad
extends StaticBody3D
## One metre grid in world space. The same triangles drive the stonework,
## physical floor, spawn points and attack warnings. No invisible boxes.

const FLOOR := 0.024
const SAND := Color("#edd5a4")
const INK := Color("#254849")
const VERDIGRIS := Color("#4c8d80")
const GOLD := Color("#ffb333")
var half_extent: int
var _width: int
var _heights := PackedFloat32Array()

func _init(extent := 30) -> void:
	half_extent = extent
	_width = 2 * half_extent + 1
	# The garden dresses the ground before this node receives _ready.
	for z in range(-half_extent, half_extent + 1):
		for x in range(-half_extent, half_extent + 1):
			_heights.append(_profile(x, z))

func _ready() -> void:
	_build()
	var hint: Label = $"../Hint/Runup"
	var fade := create_tween()
	fade.tween_interval(6.0)
	fade.tween_property(hint, "modulate:a", 0.0, 0.5)

# A bank has a flat crown and a bevel on each side. The high road runs north.
static func _bank(across: float, half_width: float, grade: float) -> float:
	return maxf(0.0, half_width - absf(across)) * grade

func _profile(x: float, z: float) -> float:
	# South launch. Ten metres of downhill feed a two metre takeoff lip.
	var runup := clampf(2.2 + (z - 11.0) * 0.30, 2.2, 5.2)
	var south := minf(runup, _bank(x + 3, 13, 0.53))
	south = minf(south, minf((z - 5) * 0.55, (34 - z) * 0.54))

	# The opposite lip starts eleven metres away. A miss lands on the old court.
	var north := minf(clampf(2.2 + (-z - 6) * 0.25, 2.2, 4.2), _bank(x + 3, 11, 0.54))
	north = minf(north, minf((2 - z) * 0.55, (z + 25) * 0.52))
	# A broken central face stops a missed jump. Both shoulders taper into ramps.
	north = minf(north, maxf(0.0, -z - 1) * 2.2 + maxf(0.0, absf(x + 3) - 3) * 0.55)

	# A cross-slope descends east off the north deck. A shorter western bank
	# leads back to centre. The open lanes round their ends are walkable.
	var east := minf(_bank(z + 14, 9, 0.51), minf(4.2, (24 - x) * 0.21))
	east = minf(east, (x + 11) * 0.52)
	var west := minf(_bank(x + 22, 7, 0.52), minf(3.2, (z + 15) * 0.2))
	west = minf(west, (19 - z) * 0.47)
	var h := maxf(maxf(south, north), maxf(east, west))

	# Fallen parapets intercept the outside lap. Jump the dark face or turn
	# around its short end. Enemies can scramble over the bevel.
	h = maxf(h, _parapet(x - 22, z - 6, 10, 1.8))
	h = maxf(h, _parapet(z + 25, x - 10, 7, 2.0))
	h = maxf(h, _parapet(x + 25, z + 17, 7, 1.6))
	h = maxf(h, _parapet(z - 24, x + 17, 8, 1.8))
	return FLOOR + maxf(0.0, h)

static func _parapet(along: float, across: float, reach: float, height: float) -> float:
	return minf(1.0, minf(reach - absf(along), 2 - absf(across))) * height

# Square courses already use the spawner and visitor axis limits.
# Curved courses can further constrain a world-space point.
func inside_rim(point: Vector3, _margin: float) -> Vector3:
	return point

func height_at(point: Vector3) -> float:
	var x := clampf(point.x + half_extent, 0.0, _width - 1)
	var z := clampf(point.z + half_extent, 0.0, _width - 1)
	var i := mini(int(x), _width - 2)
	var j := mini(int(z), _width - 2)
	var a := j * _width + i
	var u := x - i
	var v := z - j
	if u + v <= 1.0:
		return _heights[a] * (1.0 - u - v) + _heights[a + 1] * u + _heights[a + _width] * v
	return _heights[a + _width + 1] * (u + v - 1.0) + _heights[a + _width] * (1.0 - u) + _heights[a + 1] * (1.0 - v)

func surface_tilt(point: Vector3) -> Basis:
	# Average over a small patch so a leaf or an arrival seal can straddle a join.
	var dx := Vector3.RIGHT * 0.2
	var dz := Vector3.BACK * 0.2
	var normal := Vector3(height_at(point - dx) - height_at(point + dx), 0.4,
			height_at(point - dz) - height_at(point + dz)).normalized()
	return Basis(Quaternion(Vector3.UP, normal))

# Attack geometry uses a horizontal local frame whose origin sits 58 mm above the floor.
func drape(frame: Transform3D, vertex: Vector3) -> Vector3:
	vertex.y += height_at(frame * vertex) - frame.origin.y + 0.058
	return vertex

func _build() -> void:
	var points := PackedVector3Array()
	for z in range(-half_extent, half_extent + 1):
		for x in range(-half_extent, half_extent + 1):
			points.append(Vector3(x, _heights[points.size()], z))

	var faces := PackedVector3Array()
	var stone := SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in _width - 1:
		for x in _width - 1:
			var i := z * _width + x
			var a := points[i]
			var b := points[i + 1]
			var c := points[i + _width]
			var d := points[i + _width + 1]
			faces.append_array(PackedVector3Array([a, b, c, d, c, b]))
			if maxf(maxf(a.y, b.y), maxf(c.y, d.y)) <= FLOOR + 0.001:
				continue  # Keep the original court visible in the low lanes.
			var colour := _tile(x - half_extent, z - half_extent)
			_face(stone, a, b, c, colour)
			_face(stone, d, c, b, colour)
	_inlays(stone)
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.92
	stone.set_material(material)
	var surface := MeshInstance3D.new()
	surface.mesh = stone.commit()
	add_child(surface)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)

func _tile(x: int, z: int) -> Color:
	# Irregular flagstone blocks, with a dark cap on the broken walls.
	var joint := floori((x + (z & 2)) / 3.0)
	var wear := posmod(joint * 19 + floori(z / 2.0) * 7, 5) * 0.022
	if (x >= 13 and z in [5, 6]) or (z <= -20 and x in [9, 10]) or (x <= -20 and z in [-18, -17]) or (z >= 17 and x in [-18, -17]):
		return GOLD.darkened(wear)
	if x in [-7, 0] and z >= 9 and z <= 24:
		return VERDIGRIS.darkened(wear)
	return SAND.darkened(wear)

static func _face(stone: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	var normal := (c - a).cross(b - a).normalized()
	stone.set_normal(normal)
	stone.set_color(INK if normal.y < 0.70 else colour)
	for p: Vector3 in [a, b, c]:
		stone.add_vertex(p)

func _paint(stone: SurfaceTool, x: float, z: float, w: float, d: float, tint: Color, skew := 0.0) -> void:
	var a := Vector3(x, 0, z)
	var b := Vector3(x + w, 0, z + skew)
	var c := a + Vector3.BACK * d
	var e := b + Vector3.BACK * d
	for v: Vector3 in [a, b, c, e, c, b]:
		v.y = height_at(v) + 0.018
		stone.set_normal(Vector3.UP)
		stone.set_color(tint)
		stone.add_vertex(v)

func _inlays(stone: SurfaceTool) -> void:
	for z in [18, 15, 12]:
		_paint(stone, -4.6, z, 1.6, 0.38, INK, -0.65)
		_paint(stone, -3, z - 0.65, 1.6, 0.38, INK, 0.65)
	_paint(stone, -6, 9.05, 6, 0.31, INK)
	_paint(stone, -6, 9.36, 6, 1.6, GOLD)
	_paint(stone, -6, -2.7, 6, 0.6, VERDIGRIS)
	for x in [-6, -0.3]:
		_paint(stone, x, -5.7, 0.3, 3, VERDIGRIS)
