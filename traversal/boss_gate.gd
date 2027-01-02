extends Node3D
## Discovery is passive. Require a fresh press at the south medallion.
const Art := preload("res://traversal/gate_art.gd")
const Directions := preload("res://traversal/shrines/shrines.gd").DIRECTIONS
const Waves := preload("res://systems/spawner.gd")
const Loot := preload("res://relics/relics.gd")
const REACH := 3.0
const DISCOVERY_RADIUS := 6.0

@onready var player: Player = $"../Player"
@onready var run: RunManager = $"../RunManager"
@onready var waves := $"../Spawner" as Waves
@onready var loot: Loot = $"../Relics"
@onready var marker: Label = $Guide/Marker
var discovered := false
var arch: MeshInstance3D
var seal: MeshInstance3D

func _ready() -> void:
	position.y = $"../Course".height_at(position)
	var art := Art.new()
	arch = art.arch()
	add_child(arch)
	arch.position.z = 2.4
	seal = art.seal()
	arch.add_child(seal)
	seal.position.y = 4.15
	seal.scale = Vector3.ONE * 1.35
	player.died.connect(marker.hide)
	run.run_won.connect(marker.hide)

func _process(delta: float) -> void:
	# Fade the entire assembly if the camera looks through it at the player.
	var eye := get_viewport().get_camera_3d().global_position
	var focus := player.get_global_transform_interpolated().origin + Vector3.UP * 1.15
	var bounds := arch.get_aabb().grow(0.35)
	var blocked := bounds.intersects_segment(arch.to_local(eye), arch.to_local(focus)) != null
	arch.transparency = move_toward(arch.transparency, 0.86 if blocked else 0.0, delta * 10.0)
	seal.transparency = arch.transparency
	seal.rotation.y = run.elapsed * 1.6
	if not run.running or waves.boss_spawned or run.frenzy:
		marker.hide()
		return
	var offset := (global_position - player.global_position).rotated(Vector3.UP, -player.view_yaw)
	if offset.length() <= DISCOVERY_RADIUS:
		if not discovered:
			discovered = true
			seal.scale = Vector3.ONE * 1.75
		marker.text = "Boss gate found"
		if offset.length() <= REACH:
			if loot.shrines.active >= 0:
				marker.text = "Finish the shrine first"
			elif not _coffin_in_reach():
				marker.text = "Summon boss"
	elif discovered:
		var index := posmod(roundi(atan2(offset.x, -offset.z) / (PI * 0.25)), 8)
		marker.text = "Gate   /   %d m %s" % [ceili(offset.length()), Directions[index]]
	elif run.elapsed >= run.boss_time:
		marker.text = "Find the south gate"
	marker.visible = discovered or run.elapsed >= run.boss_time

func _coffin_in_reach() -> bool:
	# An elite can drop a free reward on the medallion. Give that prompt priority.
	for chest in loot.chests:
		if chest.global_position.distance_to(player.global_position) <= Loot.REACH:
			return true
	return false

func _physics_process(_delta: float) -> void:
	if not discovered or waves.boss_spawned or not run.running or run.frenzy or get_tree().paused:
		return
	if player.global_position.distance_to(global_position) > REACH or _coffin_in_reach():
		return
	if loot.shrines.active >= 0:
		$"../hud".offer("Finish the shrine first", false)
	elif $"../hud".offer("Summon boss"):
		waves.summon_boss()
		seal.hide()
		marker.hide()
