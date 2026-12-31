extends Control
## The level-up layer runs during pause. Only the hand already rolled by Relics
## is shown here. Skipping reveals that same hand and never spends a pick.
signal finished
signal claim_finished

const Relic := preload("res://relics/relic.gd")
const Stage := preload("res://relics/coffin_stage.gd")
const FONT := preload("res://ui/type/Fraunces_700Bold.ttf")
const BRASS := Color("#cb8c50")
const BONE := Color("#f3deba")
const EMBER := Color("#ed7130")
const OPEN := 0.62
const DURATION := 2.05
const SLAM := 0.15
var elapsed := 0.0
var skipped := false
var _stage: Stage
var _rank := 0
var _chosen := -1
var _origin: Vector2
var _duration: float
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
	_rank = 0
	_stage = Stage.new()
	add_child(_stage)
	_stage.pose(0, OPEN)
	for id in hand:
		_icons.append(Relic.icon(id))
	_start(DURATION)
	$Rush.play()

func claim(id: int, rank: int, origin: Vector2) -> void:
	_chosen = id
	_rank = rank
	_origin = origin
	_icons.append(Relic.icon(id))
	_start(1.2 if rank == Relic.RANKS.size() else 1.0)

func _start(seconds: float) -> void:
	skipped = false
	elapsed = 0
	_duration = seconds
	show()
	set_process(true)
	set_process_input(true)
	queue_redraw()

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

func _finish() -> void:
	cancel()
	if _rank == 0:
		finished.emit()
	else:
		claim_finished.emit()

func _input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if (event.is_action("ui_accept") or event.is_action("ui_cancel")
			or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
			or (event is InputEventKey and event.keycode in [KEY_SPACE, KEY_1, KEY_2, KEY_3])):
		get_viewport().set_input_as_handled()
		skipped = true
		_finish()

func _process(delta: float) -> void:
	var impact := OPEN if _rank == 0 else SLAM
	if elapsed < impact and elapsed + delta >= impact:
		$Impact.pitch_scale = 0.54 if _rank == 0 else 0.44
		$Impact.play()
		$Burst.pitch_scale = 0.64 if _rank == 0 else 0.8
		$Burst.play()
	elapsed += delta
	if _stage:
		_stage.pose(elapsed, OPEN)
	if elapsed >= _duration:
		_finish()
	else:
		queue_redraw()

func _glow(at: Vector2, radius: Vector2, colour: Color) -> void:
	draw_texture_rect(_light, Rect2(at - radius, radius * 2), false, colour)

func _draw() -> void:
	var mid := size * 0.5
	var age := maxf(0.0, elapsed - (OPEN if _stage else SLAM))
	var hit := smoothstep(0, 0.06, age) * (1.0 - smoothstep(0.08, 0.55, age))
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0e1018"))
	_glow(mid, Vector2(1110,803), Color("#25403f"))
	_glow(mid, Vector2(830,578), Color(0.54,0.24,0.10,hit * 0.74))
	if _stage:
		_opening(mid, age, hit)
	else:
		_claim(mid, age, hit)

func _opening(mid: Vector2, age: float, hit: float) -> void:
	var depart := smoothstep(1.58, DURATION, elapsed)
	var sink := smoothstep(0, 0.64, age)
	var focus := mid + Vector2(0, 156 * sink)
	var tremor := Vector2(sin(age * 82), sin(age * 61)) * hit * 12 * exp(-age * 6)
	_glow(mid + Vector2.DOWN * 155, Vector2(740,257), Color(0.01,0.02,0.035,0.94))
	draw_texture_rect(_stage.get_texture(), Rect2(mid + tremor - Vector2(756,504), Vector2(1512,1008)),
			false, Color(Color.WHITE, 1.0 - depart))
	if age > 0:
		var heat := (hit * 0.63 + 0.26 * sink) * (1.0 - depart)
		_glow(focus, Vector2(460,220), Color(1,0.48,0.12,heat))
		_embers(focus, age)
	draw_set_transform(mid)
	draw_string(FONT, Vector2(-500,-391), "Pallbearer’s coffin", HORIZONTAL_ALIGNMENT_CENTER, 1000, 64, BONE)
	draw_string(FONT, Vector2(-400,471), "Space or click to skip", HORIZONTAL_ALIGNMENT_CENTER, 800, 26, BONE)
	for i in _icons.size():
		var t := smoothstep(0.17 + i * 0.085, 0.68 + i * 0.085, age)
		if t <= 0.0:
			continue
		var side := i - 1
		var to := Vector2(side * 438, -125 + absi(side) * 44)
		var at := focus.lerp(mid + to, t) + Vector2.UP * 97 * sin(t * PI)
		at = at.lerp(mid + Vector2(side * 438, 0), depart)
		var zoom := t * (1.24 + 0.23 * sin(t * PI) - 0.24 * depart)
		draw_set_transform(at, side * (t-1.0) * 0.58, Vector2.ONE * zoom)
		_glow(Vector2.ZERO, Vector2(212,202), Color(0.03,0.047,0.06,0.84))
		draw_texture_rect(_icons[i], Rect2(-128,-110,256,220), false)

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

func _claim(mid: Vector2, age: float, hit: float) -> void:
	var arrive := smoothstep(0, SLAM, elapsed)
	var centre := mid + Vector2.UP * 95
	var at := _origin.lerp(centre, arrive)
	if age > 0:
		_embers(centre + Vector2.DOWN * 124, age)
		# Three cuts at full rank echo the orange seams beneath the lid.
		draw_set_transform(centre, -0.24)
		for i in _rank:
			var y := (i - (_rank - 1) * 0.5) * 89
			var reach := (432 + i * 49) * smoothstep(0.03*i, 0.12 + 0.03*i, age)
			if reach < 1:
				continue
			for side in [-1, 1]:
				draw_colored_polygon([Vector2(0,y-32),Vector2(side*reach,y-61),Vector2(0,y+33)], Color("#783c2b"))
				draw_colored_polygon([Vector2(0,y-14),Vector2(side*reach,y-61),Vector2(0,y+14)], EMBER)
		draw_set_transform(mid)
		draw_string(FONT, Vector2(-530,289), Relic.NAMES[_chosen], HORIZONTAL_ALIGNMENT_CENTER, 1060, 89, BONE)
		var label: String = "MAX RANK  III" if _rank == Relic.RANKS.size() else "RANK  " + Relic.RANKS[_rank - 1]
		draw_string(FONT, Vector2(-400,376), label, HORIZONTAL_ALIGNMENT_CENTER, 800, 44, BRASS)
	draw_set_transform(at, (arrive - 1.0) * 0.28, Vector2.ONE * (1 + 1.31 * arrive + 0.28 * hit))
	_glow(Vector2.ZERO, Vector2(163,145), Color("#151822"))
	draw_texture_rect(_icons[0], Rect2(-128,-110,256,220), false)
