class_name CrescentAttack
extends Node3D

@export var damage: int = 8
@export var attack_range: float = 10.0
@export var cooldown: float = 1.15
@export var flight_seconds: float = 0.34
var equipped := true
const BLADE_RADIUS := 0.72
var return_trial := false
var _can_cut := false
@onready var _run := get_tree().get_first_node_in_group(&"run_manager") as RunManager

var _blade: MeshInstance3D
var _target: Enemy
var _from := Vector3.ZERO
var _destination := Vector3.ZERO
var _age := 0.0
var _hit := false
var _active := false
@onready var timer: Timer = $Timer
@onready var player: Player = get_parent() as Player

func _ready() -> void:
	_blade = MeshInstance3D.new()
	_blade.name = "CrescentBlade"
	# Flight points are in world space. Physics movement must not drag the blade.
	_blade.top_level = true
	_blade.mesh = _make_mesh()
	_blade.material_override = _make_material()
	_blade.visible = false
	add_child(_blade)

func _make_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#e8b951")
	material.emission_enabled = true
	material.emission = Color("#7a4820")
	material.emission_energy_multiplier = 0.7
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

func _make_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 14
	var outer_radius := BLADE_RADIUS
	var inner_radius := 0.47
	var inner_offset := 0.22
	for index in segments:
		var a0 := lerpf(-2.25, 2.25, float(index) / segments)
		var a1 := lerpf(-2.25, 2.25, float(index + 1) / segments)
		var outer0 := Vector3(cos(a0) * outer_radius, sin(a0) * outer_radius, 0.0)
		var outer1 := Vector3(cos(a1) * outer_radius, sin(a1) * outer_radius, 0.0)
		var inner0 := Vector3(inner_offset + cos(a0) * inner_radius, sin(a0) * inner_radius, 0.0)
		var inner1 := Vector3(inner_offset + cos(a1) * inner_radius, sin(a1) * inner_radius, 0.0)
		surface.set_uv(Vector2.ZERO)
		surface.add_vertex(outer0)
		surface.set_uv(Vector2.ZERO)
		surface.add_vertex(outer1)
		surface.set_uv(Vector2.ZERO)
		surface.add_vertex(inner1)
		surface.set_uv(Vector2.ZERO)
		surface.add_vertex(outer0)
		surface.set_uv(Vector2.ZERO)
		surface.add_vertex(inner1)
		surface.set_uv(Vector2.ZERO)
		surface.add_vertex(inner0)
	return surface.commit()

func _process(delta: float) -> void:
	if not equipped:
		return
	if _active:
		_age += delta
		var total := flight_seconds * 2.0
		var progress := clampf(_age / total, 0.0, 1.0)
		# Track the locked target until impact. Keep its last point if it dies.
		var point: Vector3
		if not _hit:
			if is_instance_valid(_target) and _can_target(_target):
				_destination = _target.global_position + Vector3.UP
			point = _from.lerp(_destination, minf(progress * 2.0, 1.0))
		else:
			# Return from the impact point to the player's current position.
			point = _destination.lerp(global_position + Vector3.UP * 1.1, progress * 2.0 - 1.0)
		var previous := _blade.global_position
		_blade.global_position = point + Vector3.UP * sin(progress * PI) * 0.55
		_blade.rotation.z += delta * 16.0
		if _can_cut and _run.running and not _run.encore:
			_cut_return(previous, _blade.global_position)
		if not _hit and progress >= 0.5:
			_hit = true
			if is_instance_valid(_target) and _can_target(_target):
				_can_cut = return_trial and not _run.encore
				_target.take_damage(damage, "Crescent")
		if progress >= 1.0:
			_active = false
			_blade.visible = false
		return
	if timer.is_stopped() and player.health > 0:
		var enemy := _nearest()
		if enemy:
			_launch(enemy)
			timer.start(cooldown)

func _cut_return(start: Vector3, finish: Vector3) -> void:
	# Sweep the visible segment, including the last frame of a fast catch.
	var reach := start.distance_to(finish) + BLADE_RADIUS
	var reach_squared := reach * reach
	var first: Enemy
	var nearest := INF
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		var centre := enemy.global_position + Vector3.UP
		if centre.distance_squared_to(start) > reach_squared or enemy == _target:
			continue
		if enemy.health <= 0 or not _can_target(enemy):
			continue
		var point := Geometry3D.get_closest_point_to_segment(centre, start, finish)
		if centre.distance_squared_to(point) <= BLADE_RADIUS * BLADE_RADIUS:
			var distance := start.distance_squared_to(point)
			if distance < nearest:
				first = enemy
				nearest = distance
	if first:
		_can_cut = false
		first.take_damage(damage, "Crescent Return")

func _can_target(enemy: Enemy) -> bool:
	return is_instance_valid(enemy) and enemy.is_inside_tree() and not enemy.is_queued_for_deletion() and not enemy.is_spawning()

func _nearest() -> Enemy:
	var chosen: Enemy
	var best := attack_range * attack_range
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if not _can_target(enemy):
			continue
		var offset := enemy.global_position - global_position
		var distance := offset.x * offset.x + offset.z * offset.z
		if distance < best:
			best = distance
			chosen = enemy
	return chosen

func _launch(enemy: Enemy) -> void:
	_target = enemy
	_from = global_position + Vector3.UP * 1.1
	_destination = enemy.global_position + Vector3.UP * 1.0
	_age = 0.0
	_hit = false
	_can_cut = false
	_active = true
	_blade.global_position = _from
	_blade.visible = true
