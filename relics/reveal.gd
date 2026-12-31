extends Control
## The level-up layer runs during pause. Only the hand already rolled by Relics
## is shown here. Skipping reveals that same hand and never spends a pick.
signal finished
signal claim_finished

const Relic := preload("res://relics/relic.gd")
const CHEST := preload("res://relics/coffer.svg")
const FONT := preload("res://ui/type/Fraunces_700Bold.ttf")
const BOUGH := preload("res://ui/ink/bough.svg")
const GOLD := Color("#ffc13c")
const PALE := Color("#fff5cb")
const JADE := Color("#5dffdf")
const CORAL := Color("#ff6234")
const OPEN := 0.62
const DURATION := 2.05
const SLAM := 0.15
var elapsed := 0.0
var skipped := false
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
		$Burst.pitch_scale = 1.1 if _rank == 0 else 0.81
		$Burst.play()
	elapsed += delta
	if elapsed >= _duration:
		_finish()
	else:
		queue_redraw()

func _glow(at: Vector2, radius: Vector2, colour: Color) -> void:
	draw_texture_rect(_light, Rect2(at - radius, radius * 2), false, colour)

func _star(at: Vector2, r: float, tint: Color) -> void:
	var u := Vector2.RIGHT * r
	var v := Vector2.DOWN * r
	draw_colored_polygon([at-u, at-(u+v)*0.18, at-v*1.35, at+(u-v)*0.18,
			at+u, at+(u+v)*0.18, at+v*1.35, at+(v-u)*0.18], tint)

func _draw() -> void:
	if _rank > 0:
		_draw_claim()
		return
	var t := elapsed
	var age := maxf(0, t - OPEN)
	var hit := smoothstep(0, 0.048, age) * (1.0 - smoothstep(0.09, 0.39, age))
	var rise := smoothstep(0, 0.48, age)
	var exit := smoothstep(DURATION - 0.33, DURATION, t)
	var mid := size * 0.5
	var origin := mid + Vector2.DOWN * (16 + 152 * rise + 430 * exit)
	var zoom := 0.38 + 0.72 * smoothstep(0, 0.19, t) + 0.30 * hit - 0.33 * rise
	var charge := smoothstep(0.19, OPEN, t) * (1.0 - rise)
	var cut := smoothstep(0.47, 0.55, t) * (1.0 - smoothstep(0, 0.09, age))
	var shake := sin(t * 81) * charge * (1.0 - cut)
	var pivot := origin + Vector2(10 * shake, -22 * sin(t * 7.5) - 45 * hit)
	zoom -= 0.18 * cut
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015,0.07,0.115,0.91))
	_glow(mid, Vector2(1120,840), Color("#0b625f"))
	_sun(mid, age, hit)
	_sparks(mid, age)
	if cut > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.01,0.035,0.065,0.9 * cut))
	draw_set_transform(pivot, shake * 0.045, Vector2.ONE * zoom)
	_coffer(age, charge)
	if cut > 0:
		draw_set_transform(pivot, -0.22)
		var reach := 1420 * smoothstep(0.5, 0.59, t)
		_glow(Vector2.ZERO, Vector2(reach,55), Color(GOLD, cut))
		draw_line(Vector2(-reach,0), Vector2(reach,0), Color(PALE,cut), 7, true)
		_star(Vector2.ZERO, 140 * cut, PALE)
	draw_set_transform(Vector2.ZERO)
	_spray(mid, age)
	_treasures(mid, age, exit)
	draw_set_transform(mid)
	draw_string(FONT, Vector2(-500,-392), "Ancient chest", HORIZONTAL_ALIGNMENT_CENTER, 1000, 76, PALE)
	draw_texture_rect(BOUGH, Rect2(-465,-434,168,28), false)
	draw_texture_rect(BOUGH, Rect2(297,-434,-168,28), false)
	var hint := 1.0 - smoothstep(1.6, 1.78, t)
	_glow(Vector2(0,462), Vector2(365,70), Color(0.01,0.06,0.10,hint))
	draw_string(FONT, Vector2(-400,472), "Space or click to skip", HORIZONTAL_ALIGNMENT_CENTER, 800, 27, Color(Color("#c7f6df"),hint))

func _sun(mid: Vector2, age: float, hit: float) -> void:
	var burst := 1.0 - exp(-age * 11)
	var centre := mid + Vector2.DOWN * 48
	_glow(centre, Vector2(980,790) * burst, Color(1,0.35,0.02,0.77))
	for i in 36:
		var ray := Vector2.from_angle(TAU * i / 36 + elapsed * 0.19 + burst * 0.42)
		var reach := (850 + 420 * sin(i * 7.0)) * (0.5 + 0.65 * burst)
		var tint := GOLD if i % 3 else JADE
		draw_colored_polygon([centre, centre + ray.rotated(-0.072) * reach,
				centre + ray * reach * 0.78, centre + ray.rotated(0.044) * reach],
				Color(tint, 0.06 + burst * 0.12 + hit * 0.34))
	for i in 12:
		var angle := TAU * i / 12 - elapsed * 0.26
		var radius := 307 + 45 * sin(elapsed * 3) + burst * 154
		draw_arc(centre, radius, angle + 0.04, angle + 0.49, 16, Color(GOLD,0.54), 3, true)
		draw_arc(centre, radius + 13, angle + 0.08, angle + 0.45, 12, Color(JADE,0.45), 2, true)
		_star(centre + Vector2.from_angle(angle) * radius, 13, GOLD)
	for i in 2:
		var wave := (age - i * 0.115) / 0.51
		if wave > 0 and wave < 1:
			draw_arc(centre, 100 + wave * 900, 0, TAU, 100,
					Color(PALE if i == 0 else JADE, 1.0 - wave), 16 * (1.0 - wave), true)

func _sparks(mid: Vector2, age: float) -> void:
	for i in 62:
		var dir := Vector2.from_angle(i * 2.4 + elapsed * 0.48)
		var dist := 1.0 - fmod(i * 0.71 + elapsed * 0.85, 1.0)
		var pos := mid + dir * (140 + dist * 950)
		var tint := JADE if i % 3 == 0 else PALE
		_star(pos, 3 + 7 * dist, Color(tint, 1.0 - dist * 0.6))
		if age < 0.2:
			draw_line(pos, pos + dir * 55 * (1.0 - dist), Color(GOLD,0.38), 2, true)

func _coffer(age: float, charge: float) -> void:
	var hinge := cos(PI * smoothstep(0, 0.23, age))
	_glow(Vector2(0,88), Vector2(460,120), Color(0,0.04,0.1,0.8))
	if hinge < -0.001:
		draw_texture_rect_region(CHEST, Rect2(-320,-65 + 244 * hinge,640,-260 * hinge), Rect2(0,1040,1280,520))
	draw_texture_rect_region(CHEST, Rect2(-320,-80,640,260), Rect2(0,0,1280,520))
	if hinge > 0.001:
		draw_texture_rect_region(CHEST, Rect2(-320,-65 - 102 * hinge,640,260 * hinge), Rect2(0,520,1280,520))
	if age == 0:
		_glow(Vector2.ZERO, Vector2(380,22 + charge * 23), Color(GOLD, charge))
		_star(Vector2(0,-16), 62 * charge + 2, PALE)
	else:
		var flare := 1.0 - exp(-age * 19)
		for i in 13:
			var base := Vector2((i - 6) * 27, -8)
			var tip := base + Vector2((i - 6) * 88, -410 - 154 * sin(i * 3.7 + elapsed * 6)) * flare
			draw_colored_polygon([base - Vector2(30,0), tip, base + Vector2(30,0)],
					Color(GOLD if i % 2 else PALE, flare * 0.64))
		_glow(Vector2(0,-55), Vector2(495,400) * flare, Color("#ffae14"))
		_glow(Vector2(0,-28), Vector2(370,109) * flare, PALE)
		_star(Vector2(0,-33), 74 * flare, Color.WHITE)

func _spray(mid: Vector2, age: float) -> void:
	# Fixed trajectories keep confetti out of the run's random streams.
	for i in 112:
		var t := age - (i % 8) * 0.041
		if t <= 0:
			continue
		var velocity := Vector2.from_angle(i * 2.4) * (480 + 605 * absf(sin(i * 41.3)))
		velocity.y -= 490
		var at := mid + Vector2(0,85) + t * velocity + Vector2.DOWN * 915 * t * t
		var tint: Color = [PALE, CORAL, GOLD, JADE][i % 4]
		var r := 6 + 11 * absf(cos(i * 0.47))
		if i % 5 == 0:
			_star(at, r * 1.4, tint)
		else:
			var axis := Vector2.from_angle(i + t * 7) * r
			var wing := axis.orthogonal() * (0.13 + 0.44 * absf(sin(i + t * 13)))
			draw_colored_polygon([at-axis, at-wing, at+axis, at+wing], tint)

func _treasures(mid: Vector2, age: float, exit: float) -> void:
	for i in _icons.size():
		var t := clampf((age - 0.1 - i * 0.095) / 0.49, 0, 1)
		if t <= 0:
			continue
		var fly := 1.0 - pow(1.0 - t, 3.0)
		var side := i - 1
		var goal := Vector2(side * 438, -170 + absi(side) * 95)
		var arc := 52 if side == 0 else 116
		var pos := Vector2(0,122).lerp(goal, fly) + Vector2.UP * arc * sin(PI * t)
		pos = pos.lerp(Vector2(side * 438, 0), exit)
		var icon_scale := (fly + 0.33 * sin(t * PI)) * (1.34 - exit * 0.34)
		draw_set_transform(mid + pos, (1 - fly) * (i - 1.5) * 1.3, Vector2.ONE * icon_scale)
		_glow(Vector2.ZERO, Vector2(250,215), Color(JADE,0.88))
		draw_texture_rect(_icons[i], Rect2(-128,-110,256,220), false)
		_star(Vector2(93,-73), 10 + 28 * absf(sin(6 * age + i)), PALE)

# The pick is already equipped. Rank controls only the extent of the crest.
func _draw_claim() -> void:
	var mid := size * 0.5
	var age := maxf(0.0, elapsed - SLAM)
	var fly := smoothstep(0.0, SLAM, elapsed)
	var force := exp(-age * 10.0)
	var hit := smoothstep(0, 0.045, age) * force
	var centre := mid + Vector2(0, -88) + Vector2(sin(age * 91), sin(age * 69)) * 24 * hit
	var at := _origin.lerp(centre, fly)
	var scale_up := 1.0 + 1.14 * fly + 0.76 * hit
	draw_rect(Rect2(Vector2.ZERO, size), Color("#051b26"))
	_glow(centre, Vector2(1080,820), Color("#075954"))
	_sun(centre - Vector2.DOWN * 48, age, hit)
	_sparks(centre, age)
	if age > 0:
		var spread := 1.0 - exp(-age * 17)
		var span := (0.66 + _rank * 0.11) * spread
		for side in [-1, 1]:
			draw_set_transform(centre, side * (-0.18 * hit + 0.04 * sin(age * 5)),
					Vector2(side * span, spread))
			_wing()
		draw_set_transform(Vector2.ZERO)
		_spray(centre, age)
		_glow(centre, Vector2(440,440), Color("#ffb737"))
		for i in 12:
			var angle := TAU * i / 12 + age * 0.7
			var radius := 274 * spread
			draw_arc(centre, radius, angle, angle + 0.46, 16, GOLD, 7, true)
			_star(centre + Vector2.from_angle(angle + 0.49) * radius, 13, PALE)
	draw_set_transform(at, (fly - 1.0) * 0.45, Vector2.ONE * scale_up)
	draw_texture_rect(_icons[0], Rect2(-128,-110,256,220), false)
	if age > 0:
		_star(Vector2(81,-62), 15 + 9 * sin(age * 7), PALE)
		draw_set_transform(mid + Vector2(0, 114 * (1 - smoothstep(0, 0.14, age))))
		_caption()

func _wing() -> void:
	# Fan the blades out from the seal, with a long red streamer at max rank.
	if _rank == Relic.RANKS.size():
		draw_colored_polygon([Vector2(158,78), Vector2(536,202), Vector2(913,126),
				Vector2(818,213), Vector2(900,242), Vector2(505,262)], CORAL)
		draw_colored_polygon([Vector2(163,81), Vector2(520,231), Vector2(860,223),
				Vector2(900,242), Vector2(505,262)], Color("#b73522"))
	for i in (3 + _rank):
		var tail := Vector2(194, -80 + 30 * i)
		var tip := Vector2(913 - 61 * i, -364 + 99 * i)
		var bend := Vector2(482 - 20 * i, -215 + 74 * i)
		var edge := bend + Vector2(-43,73)
		draw_colored_polygon([tail, bend, tip, edge, tail + Vector2(0,59)],
				GOLD if i % 2 == 0 else JADE)
		draw_colored_polygon([tail, bend, tip, bend.lerp(edge, 0.35)], PALE)

func _caption() -> void:
	draw_colored_polygon([Vector2(-585,213), Vector2(590,190), Vector2(520,260),
			Vector2(579,314), Vector2(-581,332), Vector2(-515,268)], Color("#082331"))
	draw_string(FONT, Vector2(-510,290), Relic.NAMES[_chosen], HORIZONTAL_ALIGNMENT_CENTER, 1020, 92, PALE)
	var label: String = "MAX RANK  III" if _rank == Relic.RANKS.size() else "RANK  " + Relic.RANKS[_rank - 1]
	_glow(Vector2(0,370), Vector2(490,109), Color("#051b26"))
	draw_string(FONT, Vector2(-400,394), label, HORIZONTAL_ALIGNMENT_CENTER, 800, 53, GOLD)
	draw_texture_rect(BOUGH, Rect2(-415,355,168,28), false)
	draw_texture_rect(BOUGH, Rect2(247,355,-168,28), false)
