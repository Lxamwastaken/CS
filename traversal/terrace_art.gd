extends "res://traversal/shrines/stonework.gd"
## Arch ornaments use the existing shrine palette. Local +Z faces the court.
const ENAMEL := Color("#12978e")
const HONEY := Color("#ffcc58")

# Join two rings in the XZ plane. Offsetting their centres bends the fangs.
func _band(low: Vector2, r0: float, high: Vector2, r1: float, colour: Color) -> void:
	const SIDES := 12
	var start := Vector3(low.x, low.y, 0)
	var end := Vector3(high.x, high.y, 0)
	for i in SIDES:
		var a := Vector3.RIGHT.rotated(Vector3.DOWN, i * TAU / SIDES)
		var b := Vector3.RIGHT.rotated(Vector3.DOWN, (i + 1) * TAU / SIDES)
		if r0 > 0:
			_face(start + a*r0, start + b*r0, end + a*r1, colour)
		if r1 > 0:
			_face(start + b*r0, end + b*r1, end + a*r1, colour)

func fangs() -> MeshInstance3D:
	_begin()
	_block(Vector3(0,4.04,0), Vector3(3.65,0.36,1.12), INK, 0.92)
	_block(Vector3(0,4.38,0), Vector3(3.5,0.11,1.14), GOLD, 0.88)
	for side in [-1, 1]:
		var tip := Vector2(0.35 * side, 1.36)
		var bend := Vector2(0.97 * side, 2.55)
		var root := Vector2(1.04 * side, 3.8)
		_band(tip, 0, bend, 0.37, JADE)
		_band(bend, 0.37, root, 0.6, ENAMEL)
		_band(root, 0.63, root + Vector2(0, 0.24), 0.72, GOLD)
		_block(Vector3(0.29 * side, 3.4, 0), Vector3(0.06,0.65,0.08), STONE, 7.0)
	# A gold setting holds a cut stone between the roots.
	_block(Vector3(0,3.75,0.61), Vector3(0.05,0.48,0.07), GOLD, 20)
	_block(Vector3(0,4.23,0.61), Vector3(1,0.48,1.4), GOLD, 0.05)
	_block(Vector3(0,3.98,1.03), Vector3(0.04,0.25,0.06), JADE, 14)
	_block(Vector3(0,4.23,1.03), Vector3(0.56,0.25,0.84), ENAMEL, 0.07)
	return _finish()

func bell() -> MeshInstance3D:
	_begin()
	_block(Vector3(0,4.3,0), Vector3(0.22,1.25,0.22), BRASS)
	# The jade clapper hangs below the flared bronze lip.
	_flare(1.17, 0, 1.54, 0.35, ENAMEL)
	_flare(1.54, 0.35, 1.82, 0.16, JADE)
	_flare(1.82, 0.16, 2.05, 0.16, BRASS)
	_flare(2.05, 0, 2.05, 1.46, INK)
	_flare(2.05, 1.46, 2.28, 1.46, HONEY)
	_flare(2.28, 1.46, 2.55, 1.12, GOLD)
	_flare(2.55, 1.12, 2.72, 1.08, INK)
	_flare(2.72, 1.08, 3.76, 0.91, GOLD)
	_flare(3.76, 0.91, 3.92, 0.92, BRASS)
	_flare(3.92, 0.92, 4.32, 0.48, HONEY)
	_flare(4.32, 0.48, 4.46, 0, GOLD)
	for i in 8:
		var stud := Vector3.FORWARD.rotated(Vector3.UP, i * PI / 4) * 1.01
		_block(stud + Vector3.UP * 2.94, Vector3(0.22,0.24,0.22), BRASS)
	return _finish()

func _flare(y0: float, r0: float, y1: float, r1: float, tint: Color) -> void:
	_band(Vector2(0,y0), r0, Vector2(0,y1), r1, tint)
