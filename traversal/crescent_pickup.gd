extends MeshInstance3D
## A run-local weapon on the descent between spawn and the first coffin.
@onready var player: Player = $"../Player"
@onready var weapon: CrescentAttack = player.get_node("CrescentAttack")
@onready var run: RunManager = $"../RunManager"
var floor_y: float

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	weapon.return_trial = "--crescent-return" in args and "--vale-swarms" not in args
	if weapon.equipped:
		queue_free()
		return
	floor_y = $"../Course".height_at(position)
	position.y = floor_y + 1.25
	mesh = weapon._blade.mesh
	material_override = weapon._blade.material_override
	var sign := Label3D.new()
	sign.text = "CRESCENT  /  LINE UP THE RETURN" if weapon.return_trial else "CRESCENT"
	sign.font = preload("res://ui/type/ValeCut.ttf")
	sign.font_size = 40
	sign.pixel_size = 0.007
	sign.outline_size = 8
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.modulate = Color("#ffda80")
	sign.position.y = 1.12
	add_child(sign)

func _physics_process(_delta: float) -> void:
	if weapon.equipped:
		queue_free()
		return
	if not run.running:
		return
	position.y = floor_y + 1.25 + sin(run.elapsed * 2.6) * 0.12
	rotation.y = player.view_yaw
	if player.position.distance_to(position) <= 2.7 and $"../hud".offer("Equip Crescent  /  Free"):
		weapon.equipped = true
		queue_free()
