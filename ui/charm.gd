extends BaseButton
## Cut-paper tiles keep a fixed hit area when the selection rises.
const TYPE := preload("res://ui/type/ValeCut.ttf")
const INK := Color("#16383b")
const JADE := Color("#176651")
const RED := Color("#ad321e")
const SEAL := [Vector2(176, 501), Vector2(222, 498),
		Vector2(225, 542), Vector2(178, 546)]

var item: Upgrade
var before: String
var after: String
var key: int
var _number_size := 31
var _lift := 0.0
var _motion: Tween

func setup(upgrade: Upgrade, player: Player, index: int) -> void:
	item = upgrade
	_setup_tag(index)
	var value := _current(player)
	before = _format(value)
	after = _format(player._apply_to(value, item))
	for number: String in [before, after]:
		while TYPE.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, _number_size).x > 117 and _number_size > 19:
			_number_size -= 1
	accessibility_name = "%d. %s. %s, %s to %s" % [key, item.display_name, item.description, before, after]

func _setup_tag(index: int) -> void:
	key = index + 1
	custom_minimum_size = Vector2(400, 636)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	focus_mode = Control.FOCUS_ALL
	mouse_entered.connect(grab_focus)
	focus_entered.connect(_raise.bind(true))
	focus_exited.connect(_raise.bind(false))

func _current(player: Player) -> float:
	var attack := player.auto_attack
	match item.stat:
		Upgrade.Stat.CRESCENT_DAMAGE: return player.crescent.damage
		Upgrade.Stat.CRESCENT_COOLDOWN: return player.crescent.cooldown
		Upgrade.Stat.DAMAGE: return attack.damage
		Upgrade.Stat.ATTACK_SPEED: return attack.timer.wait_time
		Upgrade.Stat.MOVE_SPEED: return player.speed
		Upgrade.Stat.MAX_HEALTH: return player.max_health
		Upgrade.Stat.PICKUP_RANGE: return player.pickup_range
		Upgrade.Stat.ATTACK_RANGE: return attack.attack_range
		Upgrade.Stat.TARGET: return attack.targets
	return 0.0

func _format(value: float) -> String:
	match item.stat:
		Upgrade.Stat.ATTACK_SPEED, Upgrade.Stat.CRESCENT_COOLDOWN: return "%.2f s" % value if value >= 0.1 else "%d ms" % roundi(value * 1000)
		Upgrade.Stat.MOVE_SPEED: return String.num(value, 1).trim_suffix(".0") + " m/s"
		Upgrade.Stat.ATTACK_RANGE, Upgrade.Stat.PICKUP_RANGE: return String.num(value, 1).trim_suffix(".0") + " m"
	return str(int(value))

func _raise(active: bool) -> void:
	if _motion:
		_motion.kill()
	_motion = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion.tween_method(_move, _lift, 1.0 if active else 0.0, 0.14)

func _move(amount: float) -> void:
	_lift = amount
	queue_redraw()

func _draw() -> void:
	draw_set_transform(Vector2(0, roundf(30 - 22 * _lift)))
	_tile(Color("#ecd7ac"), RED if has_focus() else Color("#986d48"))
	_draw_face()
	_draw_key()

func _tile(paper: Color, edge: Color) -> void:
	draw_rect(Rect2(12, 20, 380, 574), Color("#140f17"))
	draw_rect(Rect2(8, 4, 376, 570), edge)
	draw_rect(Rect2(0, 16, 392, 546), edge)
	draw_rect(Rect2(12, 20, 368, 538), paper)
	draw_rect(Rect2(24, 12, 344, 552), paper)
	for i in 38:
		var x := 28 + (i * 137) % 336
		var y := 22 + (i * 79) % 38
		draw_rect(Rect2(x, y, 5 + i % 4 * 3, 5), Color(edge, 0.44))
	for x in [32, 352]:
		draw_rect(Rect2(x, 526, 10, 10), edge)

func _draw_face() -> void:
	draw_texture_rect(item.illustration, Rect2(72, 111, 256, 220), false)
	draw_string(TYPE, Vector2(30, 366), item.display_name, HORIZONTAL_ALIGNMENT_CENTER, 340, 39, INK)
	draw_string(get_theme_default_font(), Vector2(30, 427), item.description, HORIZONTAL_ALIGNMENT_CENTER, 340, 25, INK)
	draw_string(TYPE, Vector2(46, 471), before, HORIZONTAL_ALIGNMENT_RIGHT, 117, _number_size, INK)
	draw_string(TYPE, Vector2(237, 471), after, HORIZONTAL_ALIGNMENT_LEFT, 117, _number_size, JADE)
	draw_colored_polygon(PackedVector2Array([Vector2(174,460), Vector2(206,457),
			Vector2(201,449), Vector2(223,459), Vector2(201,470), Vector2(206,462)]), RED)

func _draw_key() -> void:
	draw_colored_polygon(PackedVector2Array(SEAL), RED if has_focus() else Color("#e5c588"))
	draw_string(TYPE, Vector2(175, 533), str(key), HORIZONTAL_ALIGNMENT_CENTER, 50, 32,
			Color("#fff5d1") if has_focus() else INK)
	if has_focus():
		draw_line(Vector2(142, 522), Vector2(164, 522), RED, 3, true)
		draw_line(Vector2(237, 522), Vector2(259, 522), RED, 3, true)
