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
const ROLL_TIME := 0.44
const FIRST_STOP := 1.46
const STOP_GAP := 0.12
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
	$Latch.stop()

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
	for i in _icons.size():
		var stop := FIRST_STOP + i * STOP_GAP
		if elapsed < stop and elapsed + delta >= stop:
			$Latch.play()
			break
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
	for i in _icons.size():
		var t := smoothstep(0.17 + i * 0.085, 0.68 + i * 0.085, age)
		if t <= 0:
			continue
		var side := i - 1
		var goal := mid + Vector2(side * 438, -125 + absi(side) * 44)
		var at := focus.lerp(goal, t) + Vector2.UP * 97 * sin(t * PI)
		at = at.lerp(mid + Vector2(side * 438, 0), depart)
		var zoom := t * (1.24 + 0.23 * sin(t * PI) - 0.24 * depart)
		var light := EMBER if side == 0 else JADE
		draw_set_transform(at, side * (t - 1.0) * 0.58, Vector2.ONE * zoom)
		_glow(Vector2.ZERO, Vector2(235,214), Color(INK, 0.94))
		_glow(Vector2.ZERO, Vector2(180,162), Color(light, (0.53 + 0.46 * sin(t * PI)) * (1.0 - depart)))
		_roll(_icons[i], elapsed - (FIRST_STOP + i * STOP_GAP), light)

# Scroll only this card's artwork. Wrap the two visible portions inside
# the icon's bounds so an adjacent relic in the atlas can never peek in.
func _roll(icon: AtlasTexture, since_stop: float, light: Color) -> void:
	var remaining := clampf(-since_stop / ROLL_TIME, 0.0, 1.0)
	var phase := fposmod(-2.0 * pow(remaining, 1.5), 1.0)
	var seat := clampf(since_stop / 0.14, 0.0, 1.0)
	var bounce := 12.0 * sin(PI * seat) * (1.0 - seat)
	var trim := (1.0 - smoothstep(0.75, 1.0, remaining)) * (1.0 - seat)
	if trim > 0:
		for side in [-1, 1]:
			var p := Vector2(side * 132, 0)
			_glow(p, Vector2(34,56), Color(light, trim * 0.8))
			draw_colored_polygon([p, p + Vector2(side * 15, -9), p + Vector2(side * 15, 9)], Color(BONE, trim))
	if phase == 0:
		draw_texture_rect(icon, Rect2(-128, -110 + bounce, 256, 220), false)
		return
	_band(icon, phase - 1.0)
	_band(icon, phase)

# Foreshorten and shade the artwork as it turns away at either edge.
func _band(icon: AtlasTexture, offset: float) -> void:
	var face := 1.0 - absf(offset)
	if face < 0.001:
		return
	var src := Rect2(Vector2.ZERO, icon.get_size())
	src.size.y *= 1.0 - offset * offset
	if offset < 0:
		src.position.y = icon.get_height() - src.size.y
	var half_width := 128.0 - 26.0 * absf(offset)
	var y := -110.0 if offset < 0 else 110.0 - 220.0 * face
	var dst := Rect2(-half_width, y, half_width * 2.0, 220.0 * face)
	draw_texture_rect_region(icon, dst, src, Color(Color.WHITE, smoothstep(0.0, 0.85, face)))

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
