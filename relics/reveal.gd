extends Control
## The level-up layer runs during pause. Only the hand already rolled by Relics
## is shown here. Skipping reveals that same hand and never spends a pick.
signal finished

const Relic := preload("res://relics/relic.gd")
const Stage := preload("res://relics/coffin_stage.gd")
const FONT := preload("res://ui/type/Fraunces_700Bold.ttf")
const BONE := Color("#fff1ce")
const EMBER := Color("#ff8e32")
const JADE := Color("#6be7cb")
const INK := Color("#10232a")
const OPEN := 0.62
const DURATION := 2.05
const BREAK_TIME := 1.42
const FRAME := Vector2(1512, 1008)
var elapsed := 0.0
var _stage: Stage
var _icons: Array[AtlasTexture] = []
var _light := GradientTexture2D.new()

func _ready() -> void:
	_light.gradient = Gradient.new()
	_light.gradient.offsets = PackedFloat32Array([0, 0.18, 0.55, 1])
	_light.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.78), Color(1,1,1,0.19), Color(1,1,1,0)])
	_light.width = 256
	_light.height = 256
	_light.fill = GradientTexture2D.FILL_RADIAL
	_light.fill_from = Vector2(0.5, 0.5)
	_light.fill_to = Vector2(1, 0.5)
	cancel()

func play(hand: Array[int]) -> void:
	_stage = Stage.new()
	add_child(_stage)
	_stage.pose(0, OPEN)
	for id in hand:
		_icons.append(Relic.icon(id))
	elapsed = 0
	show()
	set_process(true)
	set_process_input(true)
	queue_redraw()
	$Rush.play()

func cancel() -> void:
	if _stage:
		_stage.queue_free()
		_stage = null
	set_process(false)
	set_process_input(false)
	hide()
	_icons.clear()
	$Burst.stop()
	$Impact.stop()
	$Rush.stop()
	$Crack.stop()

func _finish() -> void:
	cancel()
	finished.emit()

func _input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if (event.is_action("ui_accept") or event.is_action("ui_cancel")
			or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
			or (event is InputEventKey and event.keycode in [KEY_SPACE, KEY_1, KEY_2, KEY_3])):
		get_viewport().set_input_as_handled()
		_finish()

func _process(delta: float) -> void:
	if elapsed < OPEN and elapsed + delta >= OPEN:
		$Impact.play()
		$Burst.play()
	if elapsed < BREAK_TIME and elapsed + delta >= BREAK_TIME:
		$Crack.play()
	elapsed += delta
	if elapsed >= DURATION:
		_finish()
	else:
		_stage.pose(elapsed, OPEN)
		queue_redraw()

func _glow(at: Vector2, radius: Vector2, colour: Color) -> void:
	draw_texture_rect(_light, Rect2(at - radius, radius * 2), false, colour)

# Project the actual rim and cavity. The light stays on the wood as the
# coffin turns, even on screens wider than the 16:9 design size.
func _project(point: Vector3) -> Vector2:
	var pixel := _stage.eye.unproject_position(_stage.body.to_global(point))
	return (pixel / Vector2(_stage.size) - Vector2(0.5, 0.5)) * FRAME

func _draw() -> void:
	if not _stage:
		return
	var mid := size * 0.5
	var age := maxf(0, elapsed - OPEN)
	var hit := smoothstep(0, 0.08, age) * (1.0 - smoothstep(0.13, 0.56, age))
	var depart := smoothstep(1.58, DURATION, elapsed)
	var tremor := Vector2(sin(age * 82), sin(age * 61)) * hit * 12 * exp(-age * 6)
	var centre := mid + tremor
	var focus := centre + _project(Vector3(0, 0.39, 0))
	_glow(focus, Vector2(670,418), Color(0.01,0.035,0.06,0.8 * (1.0 - depart)))
	_glow(focus, Vector2(880,503), Color(EMBER, hit * 0.65))
	draw_texture_rect(_stage.get_texture(), Rect2(centre - FRAME * 0.5, FRAME), false, Color(Color.WHITE, 1.0 - depart))
	var charge := smoothstep(0.05, OPEN, elapsed) * (1.0 - smoothstep(0.08, 0.38, age))
	if charge > 0:
		_seam(centre, charge)
	if age > 0:
		_rays(centre, focus, age, hit, depart)
		_embers(focus, age)
		_treasures(mid, focus, age, depart)
	draw_set_transform(mid)
	_caption("Pallbearer’s coffin", -391, 64)
	_caption("Space or click to skip", 471, 26)

func _caption(text: String, y: int, pixels: int) -> void:
	var at := Vector2(-500, y)
	draw_string_outline(FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, 1000, pixels, 7, INK)
	draw_string(FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, 1000, pixels, BONE)

func _seam(centre: Vector2, charge: float) -> void:
	var ends := [Vector3(-0.30,0.48,0.93), Vector3(0.30,0.48,0.93),
			Vector3(0.57,0.48,-0.45), Vector3(0.32,0.48,-0.94)]
	var a := centre + _project(ends[0])
	for i in range(1, ends.size()):
		var b := centre + _project(ends[i])
		var edge := b - a
		draw_set_transform(a + edge * 0.5, edge.angle())
		_glow(Vector2.ZERO, Vector2(edge.length() * 0.82, 49), Color(EMBER, charge * 0.86))
		draw_set_transform(Vector2.ZERO)
		draw_line(a, b, Color(BONE, charge), 2.0 + 4.0 * charge, true)
		a = b

func _rays(centre: Vector2, focus: Vector2, age: float, hit: float, depart: float) -> void:
	var lift := smoothstep(0, 0.25, age)
	if lift < 0.001:
		return
	var strength := (hit + lift * 0.35) * (1.0 - depart)
	var axis := centre + _project(Vector3(0, 0.39, -0.52)) - focus
	for i in 13:
		var spread := float(i - 6) / 6.0
		var base := focus + axis * spread
		var tip := base + Vector2(388 * spread, -470 - 166 * sin(i * 2.1 + age)) * lift
		var tint := JADE if i % 4 == 0 else EMBER
		var end := Color(tint, 0)
		var start := Color(tint, 0.5 * strength)
		draw_polygon([base - Vector2(12,0), base + Vector2(12,0), tip + Vector2(76,0), tip - Vector2(76,0)],
				[start, start, end, end])
	_glow(focus, Vector2(493,279), Color(EMBER, strength * 0.72))
	draw_set_transform(focus, axis.angle())
	_glow(Vector2.ZERO, Vector2(354,102), Color(EMBER, minf(1, strength)))
	_glow(Vector2.ZERO, Vector2(279,53), Color(BONE, minf(1, strength)))
	_glow(Vector2.ZERO, Vector2(645,13), Color(BONE, hit))
	draw_set_transform(Vector2.ZERO)

func _treasures(mid: Vector2, focus: Vector2, age: float, depart: float) -> void:
	var since_break := elapsed - BREAK_TIME
	var opening := clampf(since_break / 0.28, 0.0, 1.0)
	var flash := smoothstep(-0.09, 0.02, since_break) * (1.0 - smoothstep(0.02, 0.21, since_break))
	for i in _icons.size():
		var t := smoothstep(0.17 + i * 0.065, 0.61 + i * 0.065, age)
		if t <= 0:
			continue
		var side := i - 1
		var goal := mid + Vector2(side * 438, -125 + absi(side) * 44)
		var at := focus.lerp(goal, t) + Vector2.UP * 97 * sin(t * PI)
		at = at.lerp(mid + Vector2(side * 438, -13), depart)
		var zoom := t * (1.24 + 0.23 * sin(t * PI) - 0.18 * depart)
		var tilt := side * (t - 1.0) * 0.58
		draw_set_transform(at, tilt, Vector2.ONE * zoom)
		_glow(Vector2.ZERO, Vector2(235,214), Color(INK, 0.94))
		_glow(Vector2.ZERO, Vector2(180,162), Color(JADE, (0.53 + 0.46 * sin(t * PI)) * (1.0 - depart)))
		_glow(Vector2.ZERO, Vector2(198,168), Color(EMBER, flash))
		if opening < 1:
			_seal(at, tilt, zoom, opening, flash)
		if opening > 0:
			# The relic comes forward as the brass falls behind it.
			draw_set_transform(at, 0, Vector2.ONE * zoom)
			var scale_up := smoothstep(0, 0.52, opening) + 0.11 * sin(PI * opening)
			var half_size := Vector2(128, 110) * scale_up
			draw_texture_rect(_icons[i], Rect2(-half_size, half_size * 2), false)

# Both halves follow the same arc until the centre seam breaks. Their
# mirrored brass rims then tumble outwards, clearing the card artwork.
func _seal(at: Vector2, tilt: float, zoom: float, opening: float, flash: float) -> void:
	var fade := 1.0 - smoothstep(0.32, 1.0, opening)
	for side in [-1, 1]:
		var flight := Vector2(side * (290 - 145 * opening), 305 * opening - 128) * opening
		var scale_xy := Vector2(side * (1.0 - 0.86 * opening), 1.0 - 0.42 * opening) * zoom
		draw_set_transform(at + flight, tilt + side * opening * 1.7, scale_xy)
		draw_colored_polygon([Vector2(0,-96), Vector2(45,-96), Vector2(82,-45),
				Vector2(57,86), Vector2(0,104)], Color("#33242a", fade))
		draw_colored_polygon([Vector2(0,-96), Vector2(45,-96), Vector2(82,-45),
				Vector2(54,77), Vector2(0,93)], Color("#b97340", fade))
		draw_colored_polygon([Vector2(0,-96), Vector2(45,-96), Vector2(82,-45),
				Vector2(62,-41), Vector2(0,-75)], Color("#ffcf88", fade))
		draw_colored_polygon([Vector2(0,-85), Vector2(39,-85), Vector2(71,-42),
				Vector2(46,69), Vector2(0,82)], Color("#133334", fade))
		draw_colored_polygon([Vector2(4,-81), Vector2(37,-81), Vector2(65,-42),
				Vector2(39,63), Vector2(4,74)], Color("#216557" if side < 0 else "#194b45", fade))
		draw_colored_polygon([Vector2(3,-81), Vector2(37,-81), Vector2(64,-42),
				Vector2(36,-70)], Color("#63a486", fade))
		for p in [Vector2(54,-40), Vector2(32,51)]:
			draw_colored_polygon([p+Vector2(-5,-2), p+Vector2(0,-6), p+Vector2(6,0),
					p+Vector2(1,6), p+Vector2(-6,3)], Color("#ffcb7f", fade))
		draw_line(Vector2(0,-94), Vector2(0,92), Color(BONE, flash * fade), 5.0, true)
	draw_set_transform(at, tilt, Vector2.ONE * zoom)
	if opening == 0:
		# The three cuts on the Pallbearer's lid.
		for i in [-1, 0, 1]:
			var p := Vector2(i * 20, -6 + i * 4)
			draw_colored_polygon([p+Vector2(-17,35), p+Vector2(3,-23), p+Vector2(19,-39),
					p+Vector2(7,-2)], BONE)
	else:
		# Chips of brass and jade kick away from the seam.
		for i in 9:
			var direction := Vector2.UP.rotated(i * 2.4)
			var p := direction * (32 + (152 + 24 * (i % 3)) * opening)
			p.y += 70 * opening * opening
			var edge := direction.orthogonal() * (3 + i % 4)
			draw_colored_polygon([p + edge, p + direction * 17, p - edge, p - direction * 6],
					Color(JADE if i % 3 == 0 else BONE, fade))
	if flash > 0:
		_glow(Vector2.ZERO, Vector2(59,184), Color(BONE, flash))
		_glow(Vector2.ZERO, Vector2(210,22), Color(BONE, flash))

func _embers(origin: Vector2, age: float) -> void:
	# Hot splinters and ash follow the two fractures in Pallbearer's attack.
	for i in 82:
		var t := age - (i % 13) * 0.023
		if t <= 0 or t >= 1:
			continue
		var sign_x := -1 if i % 2 else 1
		var speed := Vector2(sign_x * (120 + 620 * absf(sin(i * 7.3))), -280 - 870 * absf(cos(i * 4.2)))
		var p := origin + Vector2(sign_x * (i % 8) * 22, -20) + t * speed + Vector2.DOWN * 526 * t * t
		var streak := (speed + Vector2.DOWN * (1052 * t)) * (0.004 + 0.023 * (1.0 - t))
		# Retain a small chip even at the top of the arc.
		var edge := streak.orthogonal().normalized() * (1.3 + i % 3)
		draw_colored_polygon([p + streak, p - edge, p - streak, p + edge],
				Color(EMBER if i % 4 else BONE, 1.0 - t))
		if i % 5 == 0:
			_glow(p, Vector2(24,24), Color(EMBER, 0.76 * (1.0 - t)))
