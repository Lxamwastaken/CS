class_name KeeperPower
extends Node3D

const Visitor := preload("res://Pursuit/visitor.gd")
enum Power { NONE, TOLLMAN_WAVE }

signal power_changed(label: String)
@export var cooldown: float = 8.0
@export var radius: float = 4.5
@export var damage_ratio: float = 0.6
var equipped_power: Power = Power.NONE
var pending_power: Power = Power.NONE
var cooldown_left := 0.0
@onready var player: Player = get_parent() as Player
@onready var run: RunManager = get_tree().get_first_node_in_group(&"run_manager") as RunManager

func _ready() -> void:
	var carry = get_node_or_null("/root/StageCarry")
	if carry:
		carry.apply_power(self)

func _process(delta: float) -> void:
	cooldown_left = maxf(0.0, cooldown_left - delta)
	for node in get_tree().get_nodes_in_group(&"pursuit_visitors"):
		var visitor := node as Visitor
		if visitor and visitor.species == Visitor.Species.TOLLMAN:
			# The signal belongs to the live visitor and disappears with it.
			var callback := _on_visitor_died.bind(visitor)
			if not visitor.died.is_connected(callback):
				visitor.died.connect(callback)
	if equipped_power == Power.NONE:
		return
	if Input.is_action_just_pressed(&"keeper_replace") and pending_power != Power.NONE:
		replace_pending()
	elif Input.is_action_just_pressed(&"keeper_power"):
		activate()

func _on_visitor_died(visitor: Visitor) -> void:
	if visitor.species == Visitor.Species.TOLLMAN:
		offer_power(Power.TOLLMAN_WAVE)

func offer_power(power: Power) -> void:
	if power == Power.NONE or power == equipped_power:
		return
	if equipped_power == Power.NONE:
		equip_power(power)
	else:
		pending_power = power
		power_changed.emit("R / REPLACE %s" % _name(power))

func equip_power(power: Power) -> void:
	equipped_power = power
	pending_power = Power.NONE
	power_changed.emit(_name(power))

func replace_pending() -> void:
	if pending_power == Power.NONE:
		return
	equip_power(pending_power)

func activate() -> bool:
	if equipped_power == Power.NONE or cooldown_left > 0.0 or not run.running:
		return false
	if equipped_power == Power.TOLLMAN_WAVE:
		_fire_tollman_wave()
	cooldown_left = cooldown
	return true

func _fire_tollman_wave() -> void:
	var base_damage := player.auto_attack.damage
	if player.crescent.equipped:
		base_damage = maxi(base_damage, player.crescent.damage)
	var power := ceili(base_damage * damage_ratio)
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and enemy.global_position.distance_to(global_position) <= radius:
			enemy.take_damage(power, "Tollman Wave")
	var ring := MeshInstance3D.new()
	ring.name = "TollmanWave"
	var mesh := TorusMesh.new()
	mesh.outer_radius = radius
	mesh.inner_radius = radius - 0.08
	mesh.rings = 12
	mesh.ring_segments = 8
	ring.mesh = mesh
	ring.material_override = _wave_material()
	# Damage resolves at the cast position. Leave the horizontal wave there.
	ring.top_level = true
	add_child(ring)
	ring.global_position = global_position + Vector3.UP * 0.06
	ring.scale = Vector3(0.04, 1.0, 0.04)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3.ONE, 0.28)
	tween.parallel().tween_property(ring, "transparency", 1.0, 0.28)
	tween.tween_callback(ring.queue_free)

func _wave_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#16beb8")
	material.emission_enabled = true
	material.emission = Color("#92fff2")
	material.emission_energy_multiplier = 1.4
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material

func hud_text() -> String:
	if pending_power != Power.NONE:
		return "Q / %s   |   R / REPLACE" % _name(pending_power)
	if equipped_power == Power.NONE:
		return ""
	if cooldown_left > 0.0:
		return "Q / %s   %.1f s" % [_name(equipped_power), cooldown_left]
	return "Q / %s   READY" % _name(equipped_power)

func _name(power: Power) -> String:
	return "TOLLMAN WAVE" if power == Power.TOLLMAN_WAVE else "NONE"
