extends "res://traversal/course.gd"
## Fixed hills with a low, continuous loop between them. No stepped platforms.
const ValeArt := preload("res://traversal/vale_art.gd")
const Bush := preload("res://GroveColour/GroveColour/Nature/Bush.tscn")
const Bank := preload("res://GroveColour/GroveColour/Nature/MossBank.tscn")
const SEGMENTS := 96

func _init() -> void:
	super(90)

static func _hill(x: float, z: float, width: float, depth: float) -> float:
	var u := x / width
	var v := z / depth
	return 1.0 - smoothstep(0.0, 1.0, u * u + v * v)

func _profile(x: float, z: float) -> float:
	# End the visible meadow behind the coping. The outer bank meets the lagoon.
	if Vector2(x, z).length() > rim_radius(atan2(z, x)) + 0.5:
		return FLOOR
	var rise := 5.6 * _hill(x + 4, z - 34, 31, 32)
	rise += 6.4 * _hill(x + 52, z + 13, 26, 38)
	rise += 4.7 * _hill(x - 53, z + 6, 29, 27)
	rise += 3.8 * _hill(x - 7, z + 54, 40, 22)
	return 0.32 + rise * (1.0 - smoothstep(52.0, 76.0, Vector2(x, z).length()))

static func rim_radius(angle: float) -> float:
	return 81.0 + 3.5 * sin(3.0 * angle + 0.4) + 2.0 * cos(2.0 * angle)

static func _rim_point(angle: float) -> Vector3:
	return Vector3(cos(angle), 0, sin(angle)) * rim_radius(angle)

func inside_rim(point: Vector3, margin: float) -> Vector3:
	# Allow for the chord between neighbouring stones and the wall thickness.
	var limit := rim_radius(atan2(point.z, point.x)) - margin * 1.04 - 0.45
	var flat := Vector2(point.x, point.z)
	if flat.length_squared() <= limit * limit:
		return point
	flat = flat.limit_length(limit)
	return Vector3(flat.x, point.y, flat.y)

func _ready() -> void:
	$"../SpillwayGardens/Arena".hide()
	super._ready()
	var art := ValeArt.new()
	for i in SEGMENTS:
		var a := _rim_point(TAU * i / SEGMENTS)
		var b := _rim_point(TAU * (i + 1) / SEGMENTS)
		var wall := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(a.distance_to(b) + 0.18, 24, 0.5)
		wall.shape = box
		wall.position = (a + b) * 0.5 + Vector3.UP * 11
		wall.rotation.y = -atan2(b.z - a.z, b.x - a.x)
		add_child(wall)
		art.rim(a, b, i)
	_dress_shore()
	art.meadow(self)
	add_child(art.landmarks())

func _dress_shore() -> void:
	var grove := $"../Woodland"
	for tree in grove.get_children():
		var radial := (tree as Node3D).position.normalized()
		var along := radial.cross(Vector3.UP)
		var mound := Bank.instantiate() as Node3D
		grove.add_child(mound)
		mound.position = tree.position + radial * 2.2
		mound.rotation.y = atan2(-along.z, along.x)
		mound.scale = Vector3(1.3, 1.35, 0.95)
		for side in [-1, 1]:
			var shrub := Bush.instantiate() as Node3D
			grove.add_child(shrub)
			shrub.position = tree.position + along * (side * 4.5)
			shrub.scale = Vector3.ONE * (1.5 + side * 0.37)

func _tile(x: int, z: int) -> Color:
	# Patches of moss and sunlit grass follow the land rather than tile seams.
	var light := 0.5 + 0.23 * sin(x * 0.13 + z * 0.07) + 0.17 * cos(z * 0.23 - x * 0.05)
	return Color("#397761").lerp(Color("#9bb95b"), light)

func _inlays(stone: SurfaceTool) -> void:
	# Interrupted limestone traces lead to the three shrine hills and the sun ring.
	var rng := RandomNumberGenerator.new()
	rng.seed = 728
	for goal: Vector2 in [Vector2(53,-6), Vector2(-52,-13), Vector2(-5,58), Vector2(0,-65)]:
		var axis := goal.normalized()
		var across := axis.orthogonal()
		for i in range(5, int(goal.length()) - 4):
			if rng.randf() < 0.28:
				continue
			var centre := axis * i + across * (sin(i * 0.13) * 2.1 + rng.randf_range(-0.25, 0.25))
			var side := across * rng.randf_range(0.55, 1.25)
			var step := axis * 0.36
			var tint := SAND.darkened(rng.randf_range(0.06, 0.24))
			for p: Vector2 in [centre-side-step, centre+side-step, centre-side+step,
					centre+side+step, centre-side+step, centre+side-step]:
				var at := Vector3(p.x, 0, p.y)
				at.y = height_at(at) + 0.038
				stone.set_normal(Vector3.UP)
				stone.set_color(tint)
				stone.add_vertex(at)
