extends "res://traversal/shrines/stonework.gd"
## One static mesh. Tall silhouettes sit beyond the chase line and camera boom.
func _init() -> void:
	_begin()

func rim(a: Vector3, b: Vector3, i: int) -> void:
	# Carry the bank out under the trees, then taper it into the water.
	var outer_a := a.normalized() * (98.0 + 2.0 * sin(5 * a.x / 80.0))
	var outer_b := b.normalized() * (98.0 + 2.0 * sin(5 * b.x / 80.0))
	var low_a := outer_a * 1.055 + Vector3.DOWN * 4
	var low_b := outer_b * 1.055 + Vector3.DOWN * 4
	_face(a, outer_a, b, MOSS)
	_face(b, outer_a, outer_b, MOSS)
	_face(outer_a, low_a, outer_b, INK)
	_face(outer_b, low_a, low_b, INK)
	var out := (a + b).normalized()
	var up := Vector3.UP * (0.85 + 0.11 * (i % 3))
	var back := out * 2.6
	var tint := SHADE if i % 4 else MOSS
	_face(a, a + up, b, tint)
	_face(b, a + up, b + up, tint)
	_face(a + up + back, a + back, b + up + back, SHADE)
	_face(b + up + back, a + back, b + back, SHADE)
	_face(a + up, a + up + back, b + up, MOSS)
	_face(b + up, a + up + back, b + up + back, MOSS)
	if i % 4 == 0:
		_block(a, Vector3(1.15, 1.65, 1.15), STONE, 0.82)
		_block(a + Vector3.UP * 1.65, Vector3(0.85, 0.15, 0.85), JADE)

func _spire(at: Vector3, height: float) -> void:
	_block(at, Vector3(5, 2, 5), MOSS, 0.86)
	_block(at + Vector3.UP * 2, Vector3(3.8, height - 3, 3.8), STONE, 0.68)
	_block(at + Vector3.UP * (height - 1), Vector3(3, 0.32, 3), GOLD)
	_block(at + Vector3.UP * (height - 0.68), Vector3(3.6, 0.68, 3.6), INK)
	_block(at + Vector3.UP * height, Vector3(1.6, 2.4, 1.6), JADE, 0.08)

# Small clumps leave the middle and the attack warning plane readable.
const SPRING := Vector3(39, 0.32, 28)

func meadow(course: HighRoad) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 603
	for i in 420:
		var centre := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(32.0, 81.0)
		var bloom := i % 4 == 0
		for j in 9:
			var p := centre + Vector2(rng.randf_range(-2.6, 2.6), rng.randf_range(-1.3, 1.3))
			if (p - Vector2(SPRING.x, SPRING.z)).length() < 12:
				continue
			var foot := Vector3(p.x, 0, p.y)
			foot.y = course.height_at(foot) - 0.02
			var height := rng.randf_range(0.13, 0.42)
			var tint := Color("#b6cb59") if j % 3 else Color("#498651")
			for axis in [Vector3.RIGHT, Vector3.BACK]:
				var tip: Vector3 = foot + (Vector3.UP + axis * 0.52) * height
				var side: Vector3 = axis * 0.085
				_face(foot-side, foot+side, tip, tint)
				_face(foot+side, foot-side, tip, tint)
			if bloom and j < 4:
				_block(foot + Vector3.UP * height * 0.8, Vector3(0.14, 0.09, 0.14), GOLD if i % 8 else LIGHT, 1.6)

# A thin sheet of water on the flat southeast shelf, below the attack decals.
static func _shore(angle: float) -> Vector3:
	var radius := 1.0 + 0.11 * sin(3.0 * angle) + 0.07 * cos(5.0 * angle)
	return Vector3(cos(angle) * 10, 0, sin(angle) * 6.7) * radius

func spring() -> void:
	var centre := SPRING + Vector3.UP * 0.016
	var colours := [Color("#236b76"), Color("#328c90"), Color("#50b7ae"), Color("#95d9bd"), Color("#d4c891")]
	var bands := [0.0, 0.38, 0.68, 0.89, 1.0, 1.08]
	for i in 48:
		var a := _shore(TAU * i / 48)
		var b := _shore(TAU * (i + 1) / 48)
		for j in colours.size():
			var p: Vector3 = centre + a * bands[j]
			var q: Vector3 = centre + b * bands[j]
			var r: Vector3 = centre + a * bands[j+1]
			var s: Vector3 = centre + b * bands[j+1]
			_face(p, r, s, colours[j])
			if j > 0:
				_face(p, s, q, colours[j])
		if i % 7 < 3:
			var pad := centre + a * (0.77 + 0.08 * sin(i))
			_block(pad, Vector3(0.75, 0.018, 0.65), MOSS)
			if i % 7 == 0:
				_block(pad + Vector3.UP * 0.018, Vector3(0.22, 0.14, 0.22), LIGHT, 1.55)
		if i % 9 < 4:
			var size := 0.6 + 0.36 * cos(i)
			_block(centre + a * 1.09, Vector3(size, 0.32 * size, size * 1.35), INK, 0.64)

func gold_bank(course: HighRoad) -> void:
	# Private seed keeps decoration independent of combat rolls.
	var rng := RandomNumberGenerator.new()
	rng.seed = 193
	for i in 650:
		var t := rng.randf_range(-1.0, 1.0)
		var p := Vector3(-37 + 7 * t * t + rng.randfn(0, 1.8), 0, 24 + 13 * t)
		p.y = course.height_at(p)
		var stem := Vector3(0.08, rng.randf_range(0.16, 0.43), 0.06)
		var side := Vector3.RIGHT * 0.06
		_face(p-side, p+side, p+stem, MOSS)
		_face(p+side, p-side, p+stem, MOSS)
		var tip := p + stem
		var tint := GOLD if i % 5 else Color("#ffdf77")
		var x := Vector3.RIGHT * 0.16
		var z := Vector3.BACK * 0.16
		_face(tip-x, tip-z, tip+x, tint)
		_face(tip+x, tip+z, tip-x, tint)

func landmarks() -> MeshInstance3D:
	# North sundial, twin western fangs, the eastern bell and southern crown.
	for side in [-1, 1]:
		_spire(Vector3(side * 10, 0, -92), 15)
		_spire(Vector3(-95, 0, -20 + side * 6), 17 + side * 3)
	var centre := Vector3(0, 19, -92)
	for i in 36:
		var angle := TAU * i / 36
		var spoke := Vector3(cos(angle), sin(angle), 0)
		var next := Vector3(cos(angle + TAU / 36), sin(angle + TAU / 36), 0)
		var a := centre + spoke * 8
		var b := centre + next * 8
		var c := centre + spoke * 10
		var d := centre + next * 10
		var tint := STONE if i % 3 else GOLD
		_face(a, b, c, tint)
		_face(c, b, d, tint)
		var depth := Vector3.FORWARD * 1.5
		_face(a+depth, c+depth, b+depth, tint)
		_face(c+depth, d+depth, b+depth, tint)
		_face(c, d, c+depth, BRASS)
		_face(d, d+depth, c+depth, BRASS)
		_face(a, a+depth, b, GOLD)
		_face(b, a+depth, b+depth, GOLD)
		if i % 3 == 0:
			_face(d, c, centre + (spoke + next).normalized() * 12, GOLD)
	_block(centre - Vector3.UP * 2, Vector3(3, 4, 3), JADE, 0.18)
	for side in [-1, 1]:
		_spire(Vector3(96, 0, -11 + side * 7), 21)
	_block(Vector3(96, 19, -11), Vector3(4, 2, 20), STONE)
	_block(Vector3(96, 10, -11), Vector3(8, 9, 8), BRASS, 0.38)
	_block(Vector3(96, 9, -11), Vector3(9, 1, 9), GOLD)
	for i in range(-2, 3):
		_spire(Vector3(-5 + i * 6, 0, 91), 22 - abs(i) * 4)
	return _finish()
