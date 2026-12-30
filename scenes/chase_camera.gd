extends Marker3D
## Track the ground under a jump so the horizon stays readable while kiting.

@onready var player := get_parent() as Player
@onready var lens: Camera3D = $Camera3D
@onready var _height := position.y
@onready var _normal_fov := lens.fov
var _floor_y := 0.0
var _rise := 0.0

func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_follow(0.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotation.x = clampf(rotation.x - event.screen_relative.y * player.sensitivity, -0.98, -0.16)

func _process(delta: float) -> void:
	_follow(delta)

func _follow(delta: float) -> void:
	var feet := player.get_global_transform_interpolated().origin
	if player.is_on_floor():
		_floor_y = player.global_position.y
	var blend := 1.0 - exp(-12.0 * delta)
	_rise = lerpf(_rise, clampf(feet.y - _floor_y, 0.0, 3.0) * 0.32, blend)
	rotation.y = player.view_yaw
	global_position = Vector3(feet.x, _floor_y + _height + _rise, feet.z)
	var pace := Vector2(player.velocity.x, player.velocity.z).length()
	var boost := smoothstep(player.speed, player.speed * 1.6, pace)
	lens.fov = lerpf(lens.fov, _normal_fov + 4.0 * boost, blend)
