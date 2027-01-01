class_name AutoAttack
extends Node3D

signal volley_landed(hits: Array[Enemy])

@export var damage: int = 10
@export var attack_range: float = 8.0
@export var targets: int = 1
@export_range(0.0, 0.2, 0.005) var flight_seconds := 0.11
@onready var timer: Timer = $Timer
@onready var hit_sound: AudioStreamPlayer3D = $HitSound
const OPENER := 0.19
var bonus_targets := 0
var focus: Enemy
var volley: Array[Enemy] = []

func _ready() -> void:
	timer.timeout.connect(_attack)

func flight_time() -> float:
	# Keep the visual lead large enough to prime before sub-frame cooldowns.
	# This changes scheduling of the kunai preview only; timer damage cadence is unchanged.
	return minf(flight_seconds, maxf(timer.wait_time * 0.54, 0.08))

func _process(_delta: float) -> void:
	if timer.paused:
		return
	if timer.is_stopped():
		# A ready weapon waits for a target, not another full cooldown.
		var nearby := _nearest(1)
		if nearby.is_empty():
			focus = null
			return
		focus = nearby[0]
		var interval := timer.wait_time
		timer.start(minf(interval, OPENER))
		timer.wait_time = interval
	if not volley.is_empty():
		return
	var left := timer.time_left
	if left <= flight_time():
		# Once released, each blade follows the same enemy through impact.
		volley = _nearest(targets + bonus_targets)
		if volley.is_empty():
			focus = null
			timer.stop()
		else:
			focus = volley[0]
	elif left <= flight_time() + 0.14 and (not is_instance_valid(focus) or _distance_squared(focus) >= attack_range * attack_range):
		var nearby := _nearest(1)
		focus = null if nearby.is_empty() else nearby[0]

func _can_target(enemy: Enemy) -> bool:
	return (is_instance_valid(enemy) and enemy.is_inside_tree()
		and not enemy.is_queued_for_deletion() and not enemy.is_spawning())

# Use the arena plane so jumping does not shorten the attack radius.
func _distance_squared(enemy: Enemy) -> float:
	if not _can_target(enemy):
		return INF
	var offset := enemy.global_position - global_position
	return offset.x * offset.x + offset.z * offset.z

func _nearest(count: int) -> Array[Enemy]:
	# Keep only the nearest N, in order. Sweep usually needs one or two.
	var hits: Array[Enemy] = []
	if count <= 0 or targets <= 0:
		return hits
	var distances := PackedFloat32Array()
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		var distance := _distance_squared(enemy)
		if distance >= attack_range * attack_range:
			continue
		var index := distances.bsearch(distance, false)
		if index < count:
			distances.insert(index, distance)
			hits.insert(index, enemy)
			if hits.size() > count:
				hits.pop_back()
				distances.resize(count)
	return hits

func _attack() -> void:
	# Very short cooldowns may pass the entire flight window in one frame.
	var hits := _nearest(targets + bonus_targets) if volley.is_empty() else volley
	volley = []
	for i in range(hits.size() - 1, -1, -1):
		var enemy := hits[i]
		# A relic can kill a locked target mid-flight. A freed object cannot
		# even be passed to a function typed as Enemy.
		if not is_instance_valid(enemy) or not _can_target(enemy):
			hits.remove_at(i)
	if hits.is_empty():
		focus = null
		timer.stop()
		return
	$VesselAttack.call("fire", hits, hits.size())
	for enemy in hits:
		enemy.take_damage(damage, "Kunai")
	if hits[0].is_queued_for_deletion():
		var next := _nearest(1)
		focus = null if next.is_empty() else next[0]
	$ThrowingKnives.call("land", hits, hits.size())
	volley_landed.emit(hits)
	hit_sound.pitch_scale = randf_range(0.94, 1.09)
	hit_sound.play()
