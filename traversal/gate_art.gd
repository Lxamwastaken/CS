extends "res://traversal/shrines/stonework.gd"
## Open lintel frames the south medallion. Match the chamfered shrine stones.
func arch() -> MeshInstance3D:
	_begin()
	for side in [-1, 1]:
		var foot := Vector3(side * 3.2, -0.1, 0)
		_block(foot, Vector3(1.6, 0.4, 1.6), INK, 0.87)
		_block(foot + Vector3.UP * 0.4, Vector3(1.4, 0.2, 1.4), GOLD, 0.9)
		_block(foot + Vector3.UP * 0.6, Vector3(1.18, 4.8, 1.18), STONE, 0.72)
		for face in [-1, 1]:
			var strip := foot + Vector3(0, 0.65, face * 0.54)
			_block(strip, Vector3(0.38, 4.55, 0.14), INK, 0.85)
			_block(strip + Vector3(0, 0.52, face * 0.08), Vector3(0.09, 3.5, 0.04), JADE)
		_block(foot + Vector3.UP * 5.34, Vector3(1.0, 0.45, 1.0), BRASS, 1.52)
		_block(foot + Vector3.UP * 5.79, Vector3(1.6, 0.18, 1.6), GOLD)
		_block(Vector3(side * 4.55, 6.32, 0), Vector3(0.76, 1.28, 1.18), GOLD, 0.08)
	_block(Vector3(0, 5.87, 0), Vector3(9.3, 0.6, 1.4), INK, 1.08)
	_block(Vector3(0, 6.47, 0), Vector3(10.1, 0.15, 1.5), GOLD)
	_block(Vector3(0, 6.62, 0), Vector3(9.3, 0.34, 1.45), MOSS, 0.76)
	# Twin gold diamonds frame the rotating jade seal from either approach.
	for face in [-1, 1]:
		var low := Vector3(0, 4.92, face * 0.85)
		_block(low, Vector3(0.12, 1.34, 0.04), GOLD, 22)
		_block(low + Vector3.UP * 1.34, Vector3(2.64, 1.34, 0.88), GOLD, 1.0 / 22)
		_block(low + Vector3(0, 0.26, face * 0.26), Vector3(0.1, 1.08, 0.04), INK, 21)
		_block(low + Vector3(0, 1.34, face * 0.26), Vector3(2.1, 1.08, 0.84), INK, 1.0 / 21)
	return _finish()
