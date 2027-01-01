extends "res://traversal/outer_gardens.gd"
## The broken east ridge points at the opening coffin. The low court
## connects both halves to the bell terrace without a jump.

func _profile(x: float, z: float) -> float:
	var garden := super._profile(x, z)
	var across := absf(x - 18)
	var bank := _bank(across, 14, 0.58)
	var launch := clampf(4.2 + (z - 10) * 0.22, 4.2, 6.4)
	launch = minf(launch, minf((z - 1) * 0.6, (35 - z) * 0.53))
	var landing := minf(4.2, (z + 47) * 0.5)
	# A square lip in the middle opens out into climbable shoulders.
	landing = minf(landing, maxf(0, -z) * 1.4 + maxf(0, across - 3) * 0.52)
	landing = minf(landing, (7 - z) * 0.45)
	return maxf(garden, FLOOR + minf(bank, maxf(launch, landing)))

func _tile(x: int, z: int) -> Color:
	var dx := absf(x + 0.5 - 18)
	var dz := absf(z + 0.5 + 37)
	if dx + dz <= 4:
		return GOLD if dx + dz == 4 else VERDIGRIS
	if dx < 3 and z in [8, 9]:
		return GOLD
	if dx == 3.5 and ((z >= 8 and z <= 22) or (z <= -4 and z >= -32)):
		return VERDIGRIS
	if x == 31 and z >= -37 and z <= 22:
		return GOLD if z % 6 == 0 else VERDIGRIS
	if x >= 22 and x < 31 and z in [22, -37]:
		return VERDIGRIS
	return super._tile(x, z)

func _inlays(stone: SurfaceTool) -> void:
	super._inlays(stone)
	for z in [19, 16, 13]:
		_paint(stone, 16.4, z, 1.6, 0.38, INK, -0.65)
		_paint(stone, 18, z - 0.65, 1.6, 0.38, INK, 0.65)
	_paint(stone, 15, -4, 6, 0.6, VERDIGRIS)
