class_name EliteModifier
extends Node3D

enum Type { NONE, VOLATILE }
@export var explosion_radius: float = 3.5
@export var explosion_damage: int = 20
var modifier := Type.NONE
var _detonated := false
var _ring: MeshInstance3D
var _label: Label3D
@onready var enemy: Enemy = get_parent() as Enemy

func _ready() -> void:
	if enemy:
		enemy.died.connect(_on_enemy_died)

func set_modifier(next: Type) -> void:
	if modifier == next:
		return
	modifier = next
	if modifier == Type.VOLATILE:
		_build_volatile_marker()

func _build_volatile_marker() -> void:
	_ring = MeshInstance3D.new()
	_ring.name = "VolatileRing"
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.62
	mesh.outer_radius = 0.72
	mesh.rings = 12
	mesh.ring_segments = 8
	_ring.mesh = mesh
	_ring.material_override = _material()
	_ring.rotation.x = PI * 0.5
	_ring.position.y = 0.12
	add_child(_ring)
	_label = Label3D.new()
	_label.name = "VolatileLabel"
	_label.text = "VOLATILE"
	_label.font_size = 32
	_label.outline_size = 8
	_label.modulate = Color("#ffb347")
	_label.outline_modulate = Color("#24131a")
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position.y = 2.35
	add_child(_label)

func _material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#ff7a2f")
	material.emission_enabled = true
	material.emission = Color("#ffb347")
	material.emission_energy_multiplier = 1.2
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

func _on_enemy_died() -> void:
	if modifier != Type.VOLATILE or _detonated:
		return
	_detonated = true
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if is_instance_valid(player) and player.global_position.distance_to(global_position) <= explosion_radius and player.invuln_timer.is_stopped():
		player.take_damage(explosion_damage, "Volatile blast")
	if is_instance_valid(_ring):
		var tween := create_tween()
		tween.tween_property(_ring, "scale", Vector3.ONE * explosion_radius, 0.18)
		tween.parallel().tween_property(_ring, "transparency", 1.0, 0.18)