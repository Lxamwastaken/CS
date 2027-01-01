class_name BossAttack
extends Node3D

enum Phase { IDLE, TELEGRAPH, RECOVER }
@export var cooldown: float = 4.5
@export var telegraph_seconds: float = 0.9
@export var radius: float = 5.0
@export var damage: int = 30
@export var recovery_seconds: float = 0.35
var phase := Phase.IDLE
var _age := 0.0
var _cooldown_age := 0.0
var _ring: MeshInstance3D
@onready var boss: Enemy = get_parent() as Enemy
@onready var player: Player = get_tree().get_first_node_in_group(&"player") as Player

func _ready() -> void:
	_ring = MeshInstance3D.new()
	_ring.name = "PulseWarning"
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.10
	mesh.outer_radius = 0.18
	mesh.rings = 16
	mesh.ring_segments = 8
	_ring.mesh = mesh
	_ring.material_override = _material(Color("#ffb347"))
	_ring.rotation.x = PI * 0.5
	_ring.visible = false
	add_child(_ring)

func _process(delta: float) -> void:
	if not is_instance_valid(boss) or boss.health <= 0:
		_ring.visible = false
		return
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group(&"player") as Player
	if phase == Phase.IDLE:
		_cooldown_age += delta
		if _cooldown_age >= cooldown:
			trigger_attack()
		return
	if phase == Phase.TELEGRAPH:
		_age += delta
		var progress := clampf(_age / telegraph_seconds, 0.0, 1.0)
		_ring.scale = Vector3.ONE * lerpf(0.12, radius, progress)
		if _age >= telegraph_seconds:
			_resolve()
			phase = Phase.RECOVER
			_age = 0.0
	else:
		_age += delta
		if _age >= recovery_seconds:
			phase = Phase.IDLE
			_cooldown_age = 0.0
			_ring.visible = false

func trigger_attack() -> bool:
	if phase != Phase.IDLE or not is_instance_valid(player):
		return false
	phase = Phase.TELEGRAPH
	_age = 0.0
	_ring.global_position = boss.global_position + Vector3.DOWN * 1.5
	_ring.scale = Vector3.ONE * 0.12
	_ring.visible = true
	return true

func _resolve() -> void:
	if not is_instance_valid(player) or not player.invuln_timer.is_stopped():
		return
	var flat := player.global_position - boss.global_position
	flat.y = 0.0
	if flat.length() <= radius and player.is_on_floor():
		player.take_damage(damage, "Boss pulse")

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.1
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material