extends SubViewport
## A short-lived, isolated close-up. No arena lights, enemies or post effects.
const Coffin := preload("res://relics/coffin.gd")
const HINGE := Vector3(-0.49, 0.49, 0)
var body := Coffin.build()
var lid := body.get_node("Lid") as MeshInstance3D
var eye := Camera3D.new()
var fire := OmniLight3D.new()
var rim := OmniLight3D.new()

func _ready() -> void:
	size = Vector2i(1200, 800)
	own_world_3d = true
	transparent_bg = true
	handle_input_locally = false
	gui_disable_input = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	msaa_3d = Viewport.MSAA_2X
	add_child(body)
	add_child(eye)
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#abbacf")
	env.ambient_light_energy = 0.52
	eye.environment = env
	_light(Vector3(-3, 6, 3), Color("#ffdda9"), 1.75)
	_light(Vector3(3, 2, -5), Color("#7aedeb"), 2.1)
	body.add_child(fire)
	fire.position = Vector3(0.03, 0.73, 0.02)
	fire.light_color = Color("#ff9134")
	fire.omni_range = 1.85
	body.add_child(rim)
	rim.light_color = Color("#4ff5d8")
	rim.omni_range = 1.4

func _light(from: Vector3, colour: Color, energy: float) -> void:
	var source := DirectionalLight3D.new()
	source.light_color = colour
	source.light_energy = energy
	add_child(source)
	source.look_at_from_position(from, Vector3.ZERO)

func pose(time: float, strike: float) -> void:
	var age := maxf(time - strike, 0)
	var strain := smoothstep(0.08, strike, time) * (1.0 - smoothstep(0, 0.08, age))
	var release := smoothstep(0, 0.33, age)
	var settle := smoothstep(0.04, 0.94, age)
	var angle := 1.85 * release + 0.18 * sin(21 * (age - 0.33)) * release * (1.0 - settle)
	var joint := Basis(Vector3.BACK, angle)
	var rattle := Vector3(0.009 * sin(time * 73), 0.022 * absf(sin(time * 42)), 0) * strain
	lid.transform = Transform3D(joint, HINGE - joint * HINGE + rattle)
	body.rotation.y = -0.84 - 0.27 * smoothstep(0, strike, time) - 0.26 * settle
	eye.size = 3.2 - 0.49 * smoothstep(0, strike, time) + 0.55 * release + 0.65 * settle
	var target := Vector3.UP * (0.49 + 0.45 * release + 0.38 * settle)
	eye.look_at_from_position(target + Vector3(0, 5.6 - 2.2 * settle, 4.6), target)
	var flare := smoothstep(0, 0.12, age) * (1.0 - smoothstep(0.15, 0.62, age))
	fire.light_energy = 0.3 * strain + 6.0 * flare + 2.4 * release * (1.0 - settle)
	rim.position = Vector3(-0.4, 0.95 + release * 0.6, 0.8 - 1.55 * smoothstep(0, strike, time))
	rim.light_energy = (1.1 * strain + 3.0 * release) * (1.0 - settle)
