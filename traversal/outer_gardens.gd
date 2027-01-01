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
