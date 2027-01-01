extends Node3D

const Relic := preload("res://relics/relic.gd")
const Art := preload("res://relics/art.gd")
const KnifeArt := preload("res://ThrowingKnives/KnifeArt.gd")
const Visitor := preload("res://Pursuit/visitor.gd")

@onready var player: Player = $"../../Player"
@onready var run: RunManager = $"../../RunManager"
@onready var course := get_tree().get_first_node_in_group(&"course") as HighRoad
# Existing Thief attachments. Leave the throwing hand and head silhouette alone.
const GEAR := {
	Relic.FEATHER: "DivineFeather",
	Relic.STORM: "GodsEye",
	Relic.CHAIN: "TempleChains",
}

var ranks: Array[int] = [0, 0, 0, 0, 0, 0]
var art := Art.new()
var blades: Array[MeshInstance3D] = []
var blasts: Array[Vector3] = []
var _next_cut := 0.0
var _last_cut: Dictionary[int, float] = {}
var _lure_ready := 0.0
var _sliding := false
var _peak := 0.0

func _ready() -> void:
	player.auto_attack.volley_landed.connect(_volley)

func equip(id: int) -> void:
	ranks[id] += 1
	if ranks[id] == 1 and GEAR.has(id):
		# Stage restoration also replays equip. Never interrupt a throw or slide.
		player.thief.equip(GEAR[id], true, false)
	if id == Relic.ORBIT:
		var knife := KnifeArt.build()[0] if blades.is_empty() else blades[0].mesh
		while blades.size() < 2 + ranks[id]:
			var blade := MeshInstance3D.new()
			blade.mesh = knife
			add_child(blade)
			blades.append(blade)
		_place_blades()

func _available(enemy: Enemy) -> bool:
	return enemy.health > 0 and not enemy.is_queued_for_deletion() and not enemy.is_spawning()

func _volley(hits: Array[Enemy]) -> void:
	if not run.running or (not ranks[Relic.FEATHER] and not ranks[Relic.STORM]):
		return
	var crowd := get_tree().get_nodes_in_group(&"enemies")
	var cuts := PackedVector3Array()
	var arcs := PackedVector3Array()
	# One direct or piercing hit per foe, even where two Sweep paths cross.
	var struck := hits.duplicate()
	if ranks[Relic.FEATHER]:
		var pierce_budget := _projectile_pierce_budget()
		for first in hits:
			var axis := first.global_position - player.global_position
			axis.y = 0
			if not axis.is_zero_approx():
				_extend(first, axis.normalized(), pierce_budget, crowd, struck, cuts)
	if ranks[Relic.STORM]:
		_extend(hits[0], Vector3.ZERO, _projectile_arc_budget(), crowd, hits.duplicate(), arcs)
	art.volley(self, cuts, arcs)

func _projectile_pierce_budget() -> int:
	return mini(4, ranks[Relic.FEATHER] + (1 if _projectile_resonance() else 0))

func _projectile_arc_budget() -> int:
	return mini(4, 1 + ranks[Relic.STORM] + (1 if _projectile_resonance() else 0))

func _projectile_resonance() -> bool:
	return ranks[Relic.FEATHER] >= 2 and ranks[Relic.STORM] >= 2

func movement_landing_radius() -> float:
	return 3.0 + ranks[Relic.EARTH] + (1.0 if _movement_resonance() else 0.0)

func _movement_resonance() -> bool:
	return ranks[Relic.EARTH] > 0 and ranks[Relic.CLOAK] > 0

func _extend(first: Enemy, axis: Vector3, count: int, crowd: Array[Node], struck: Array[Enemy],
		links: PackedVector3Array) -> void:
	var lightning := axis == Vector3.ZERO
	var source := first.global_position
	var power := player.auto_attack.damage
	for hop in count:
		var best: Enemy
		var distance := 25.0
		for foe: Enemy in crowd:
			var offset := foe.global_position - source
			var d := offset.length_squared()
			if d >= distance or absf(offset.y) > 2.4 or not _available(foe) or foe in struck:
				continue
			if not lightning:
				var along := offset.dot(axis)
				var from_first := foe.global_position - first.global_position
				from_first.y = 0
				if along <= 0.0 or from_first.cross(axis).length_squared() > 0.85 * 0.85:
					continue
			best = foe
			distance = d
		if not best:
			break
		struck.append(best)
		links.append(source + Vector3.UP)
		links.append(best.global_position + Vector3.UP)
		source = best.global_position
		best.take_damage(ceili(power * 0.5) if lightning else power, "Storm Pendant" if lightning else "Razor Feather")

func _physics_process(_delta: float) -> void:
	if not run.running:
		return
	if not blades.is_empty():
		_place_blades()
		if run.elapsed >= _next_cut:
			_cut()
	if ranks[Relic.CLOAK] and player.sliding and not _sliding and run.elapsed >= _lure_ready:
		_leave_decoy()
	_sliding = player.sliding
	if player.is_on_floor():
		if ranks[Relic.EARTH] and _peak - player.global_position.y >= 1.5:
			_bursts([player.global_position], true)
		_peak = player.global_position.y
	else:
		_peak = maxf(_peak, player.global_position.y)
	# Secondary kills enqueue their own bursts. Never recurse through a crowd.
	if not blasts.is_empty():
		var centres: Array[Vector3] = []
		for i in mini(4, blasts.size()):
			centres.append(blasts.pop_front())
		_bursts(centres, false)

func _bursts(centres: Array[Vector3], landing: bool) -> void:
	var radius := movement_landing_radius() if landing else 3.0
	var power := player.auto_attack.damage
	if not landing:
		power = ceili(power * (1 + ranks[Relic.CHAIN]) * 0.25)
	art.waves(self, centres, radius, course, landing)
	# Share the lookup, but check health again after every explosion.
	var crowd := get_tree().get_nodes_in_group(&"enemies")
	for centre in centres:
		for foe: Enemy in crowd:
			if centre.distance_squared_to(foe.global_position) <= radius * radius and _available(foe):
				foe.take_damage(power, "Earthbreaker" if landing else "Chain Reaction")

func _place_blades() -> void:
	var camera := get_viewport().get_camera_3d()
	for i in blades.size():
		var angle := run.elapsed * 4.0 + TAU * i / blades.size()
		var offset := Vector3(1.8, 0.95, 0).rotated(Vector3.UP, angle)
		var blade := blades[i]
		blade.position = player.global_position + offset
		# Keep +X tangent to the orbit and roll the broad face toward the lens.
		var tangent := Vector3.FORWARD.rotated(Vector3.UP, angle)
		var view := camera.global_position - blade.global_position if camera else Vector3.UP
		var edge := view.cross(tangent).normalized()
		if edge.is_zero_approx():
			edge = Vector3.UP
		blade.basis = Basis(tangent, edge, tangent.cross(edge))

func _cut() -> void:
	_next_cut = run.elapsed + 0.08
	for key: int in _last_cut.keys():
		if run.elapsed >= _last_cut[key]:
			_last_cut.erase(key)
	for foe: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if player.global_position.distance_squared_to(foe.global_position) > 10.0 or not _available(foe):
			continue
		if _last_cut.has(foe.get_instance_id()):
			continue
		for blade in blades:
			if blade.position.distance_squared_to(foe.global_position + Vector3.UP) < 0.9:
				_last_cut[foe.get_instance_id()] = run.elapsed + 0.5
				foe.take_damage(player.auto_attack.damage, "Orbiting Blades")
				break

func _leave_decoy() -> void:
	_lure_ready = run.elapsed + 6.0
	var ghost := art.phantom()
	add_child(ghost)
	ghost.position = player.global_position
	ghost.rotation.y = player.view_yaw
	for foe: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if foe is Visitor or foe.xp_levels > 0 or not _available(foe):
			continue
		if ghost.position.distance_squared_to(foe.global_position) <= 100.0:
			foe.lure = ghost
	var fade := ghost.create_tween()
	fade.tween_interval(0.75 + ranks[Relic.CLOAK])
	fade.tween_property(ghost, "transparency", 1.0, 0.25)
	fade.tween_callback(ghost.queue_free)
