extends "res://traversal/course.gd"
## Four terraces around the original jump. The corners dip back to the court.

func _init() -> void:
	super(48)

func _profile(x: float, z: float) -> float:
	var original := super._profile(x, z)
	# Broad flat fighting surfaces, with ramps on all four approaches.
	var sides := minf(2.4, minf(_bank(absf(x) - 37, 10, 0.4), _bank(z, 34, 0.24)))
	var ends := minf(1.8, minf(_bank(absf(z) - 37, 9, 0.36), _bank(x, 34, 0.18)))
	# A lower diagonal connects each pair of ramps.
	var corner := minf(_bank(absf(x) + absf(z) - 61, 8, 0.12), (minf(absf(x), absf(z)) - 21) * 0.16)
	return maxf(original, FLOOR + maxf(corner, maxf(sides, ends)))

func _tile(x: int, z: int) -> Color:
	if maxi(absi(x), absi(z)) < 27:
		return super._tile(x, z)
	# Jade borders run out into the low corner crossings. Gold marks the
	# centre of each terrace so the turn is readable from the other side.
	var across := maxf(absf(x + 0.5), absf(z + 0.5))
	var along := minf(absf(x + 0.5), absf(z + 0.5))
	var edge := absf(across - 37) if along <= 24 else absf(across + along - 61) * 0.7
	if is_equal_approx(edge, 3.5):
		return GOLD if int(along) % 8 == 0 else VERDIGRIS
	# Offset the north medallion to line up with the launch and first chest.
	if z < -30 and absi(x) < 10:
		along = absf(x + 3.5)
	if edge + along == 3 or (edge == 0.5 and along < 1):
		return GOLD
	if edge + along < 3:
		return VERDIGRIS
	return SAND.darkened(posmod(floori(x / 3.0) * 3 + floori(z / 2.0) * 7, 5) * 0.022)

func _ready() -> void:
	super._ready()
	var art := preload("res://traversal/terrace_art.gd").new()
	var fangs := art.fangs()
	var bell := art.bell()
	fangs.name = "SlipjawFangs"
	bell.name = "TollmanBell"
	$"../SpillwayGardens/Rim/Arch02".add_child(fangs)
	$"../SpillwayGardens/Rim/Arch03".add_child(bell)

func _inlays(stone: SurfaceTool) -> void:
	super._inlays(stone)
	# The long terraces are flat here. Bake both routes into the existing floor
	# mesh. Offset towards the water to clear the player silhouette.
	for side in [-1, 1]:
		_sign(stone, Vector2(-3 + side * 8, -38.25), side * PI / 2)
		_sign(stone, Vector2(side * 8, 38.25), side * PI / 2)
		_sign(stone, Vector2(side * 38.25, -13), PI)
		_sign(stone, Vector2(side * 38.25, 13), 0)

func _sign(stone: SurfaceTool, centre: Vector2, angle: float) -> void:
	var frame := Transform2D(angle, Vector2(1, 1.45), 0, centre)
	var floor_y := height_at(Vector3(centre.x, 0, centre.y)) + 0.018
	var accent := GOLD if centre.x > 0 else Color("#56dbc2")
	_mosaic(stone, frame, floor_y, INK, [
		Vector2(-1.6,-1.2), Vector2(0,-1.8), Vector2(1.6,-1.2),
		Vector2(1.3,1.3), Vector2(0,1.6), Vector2(-1.3,1.3)])
	_mosaic(stone, frame, floor_y, INK, [
		Vector2(-1.55,-1.5), Vector2(0,-2.65), Vector2(1.55,-1.5), Vector2(0,-2.0)])
	var top := floor_y + 0.012
	if centre.x < 0:
		for side in [-1, 1]:
			_mosaic(stone, frame, top, accent, [
				Vector2(0.25*side,-0.9), Vector2(1.14*side,-0.9),
				Vector2(0.95*side,0.3), Vector2(0.18*side,1.05), Vector2(0.45*side,0.14)])
	else:
		_mosaic(stone, frame, top, accent, [
			Vector2(-1.15,0.54), Vector2(-0.76,0.12), Vector2(-0.61,-0.69),
			Vector2(0,-1.1), Vector2(0.61,-0.69), Vector2(0.76,0.12), Vector2(1.15,0.54)])
		_mosaic(stone, frame, top, accent, [Vector2(-0.35,0.68), Vector2(0.35,0.68), Vector2(0,1.12)])

func _mosaic(stone: SurfaceTool, frame: Transform2D, y: float, tint: Color, shape: PackedVector2Array) -> void:
	var points := frame * shape
	stone.set_color(tint)
	stone.set_normal(Vector3.UP)
	for i in Geometry2D.triangulate_polygon(points):
		stone.add_vertex(Vector3(points[i].x, y, points[i].y))
