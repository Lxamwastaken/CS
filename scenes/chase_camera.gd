extends Marker3D
## Track the ground under a jump so the horizon stays readable while kiting.

@onready var player := get_parent() as Player
@onready var lens: Camera3D = $Camera3D
@onready var _height := position.y
@onready var _normal_fov := lens.fov
@onready var _course := get_tree().get_first_node_in_group(&"course") as HighRoad
@onready var _pitch := rotation.x
var _floor_y := 0.0
var _rise := 0.0
var _clearance := 0.0

func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if _course:
		_floor_y = player.global_position.y
	_follow(0.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_pitch = clampf(_pitch - event.screen_relative.y * player.sensitivity, -0.98, -0.16)

func _process(delta: float) -> void:
	_follow(delta)

func _follow(delta: float) -> void:
	var feet := player.get_global_transform_interpolated().origin
	var blend := 1.0 - exp(-12.0 * delta)
	if player.is_on_floor():
		_floor_y = lerpf(_floor_y, feet.y, blend) if _course else player.global_position.y
	elif _course and feet.y < _floor_y:
		_floor_y = feet.y
	_rise = lerpf(_rise, clampf(feet.y - _floor_y, 0.0, 3.0) * 0.32, blend)
	rotation.y = player.view_yaw
	global_position = Vector3(feet.x, _floor_y + _height + _rise, feet.z)
	rotation.x = _pitch
	if _course and _course.is_node_ready():
		_clear_bank(blend)
	var pace := Vector2(player.velocity.x, player.velocity.z).length()
	var boost := smoothstep(player.speed, player.speed * 1.6, pace)
	lens.fov = lerpf(lens.fov, _normal_fov + 4.0 * boost, blend)

func _clear_bank(blend: float) -> void:
	# Look down over a bank instead of zooming into the scarf. Restore the
	# requested pitch smoothly once the terrain is behind the camera.
	var back := Vector3.BACK.rotated(Vector3.UP, rotation.y)
	var shoulder := global_basis.x * lens.h_offset
	var needed := 0.0
	for i in range(1, 17):
		var fraction := i / 16.0
		var distance := lens.position.z * cos(_pitch) * fraction
		var point := global_position + back * distance + shoulder * fraction
		var rise := _course.height_at(point) + 0.32 - global_position.y
		needed = maxf(needed, atan2(rise, distance) + _pitch)
	_clearance = maxf(needed, lerpf(_clearance, 0.0, blend))
	rotation.x = maxf(-1.18, _pitch - _clearance)
