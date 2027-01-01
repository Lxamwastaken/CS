extends Node3D

# First approach from the spillway, then from either flank.
const OPENING_BEARINGS := [-1.38, -2.36, -0.63]

@export var player: Node3D
@export var entries: Array[SpawnEntry] = []
@export var spawn_radius: float = 15.0
@export var arena_half_size: float = 28.0       # a little inside the 30 m edge
@export var max_enemies: int = 250

@export var start_wait: float = 1.2
@export var min_wait: float = 0.25
@export var ramp_seconds: float = 300.0     # time to reach min_wait
@export var health_growth_per_minute: float = 0.5
@export var speed_growth: float = 0.5      # +50% speed by the end of ramp_seconds

@export var gate_required := false
@export var boss_scene: PackedScene
@export var boss_health_override := 0
@export var overtime_ramp_seconds: float = 90.0  # delayed gate pressure reaches its cap over this window
@export var frenzy_wait: float = 0.1
@export var frenzy_batch: int = 3
@export var frenzy_ramp_seconds: float = 60.0     # how long the frenzy speed-up takes

var boss_spawned: bool = false
var _arrivals := 0

@onready var run: RunManager = get_tree().get_first_node_in_group("run_manager") as RunManager
@onready var timer: Timer = $Timer
@onready var course := get_tree().get_first_node_in_group(&"course") as HighRoad

func _ready() -> void:
	timer.wait_time = start_wait
	timer.timeout.connect(_on_timer_timeout)

func _process(_delta: float) -> void:
	timer.wait_time = _spawn_interval()
	if not gate_required and not boss_spawned and run.elapsed >= run.boss_time:
		summon_boss()

func _spawn_interval() -> float:
	if run.frenzy:
		return frenzy_wait
	if run.encore:
		return min_wait * 0.45
	var progress := clampf(run.elapsed / ramp_seconds, 0.0, 1.0)
	var interval := lerpf(start_wait, min_wait, pow(progress, 2.0))
	if gate_required and not boss_spawned and run.elapsed > run.boss_time:
		return maxf(min_wait * 0.55, interval / _overtime_factor())
	return interval

func _overtime_factor() -> float:
	if not gate_required or boss_spawned or run.frenzy or run.elapsed <= run.boss_time:
		return 1.0
	return 1.0 + clampf((run.elapsed - run.boss_time) / overtime_ramp_seconds, 0.0, 1.0) * 0.75

func summon_boss() -> void:
	if boss_spawned or run.frenzy or not run.running:
		return
	boss_spawned = true
	var boss: Enemy = boss_scene.instantiate()
	boss.target = player
	if boss_health_override > 0:
		boss.max_health = boss_health_override
	boss.died.connect(run.start_frenzy)
	_place_enemy(boss, &"final_boss")

func _pick_entry() -> SpawnEntry:
	var available: Array[SpawnEntry] = []
	var total: float = 0.0
	for entry in entries:
		if run.elapsed < entry.unlock_time:
			continue
		if entry.max_alive > 0 and get_tree().get_node_count_in_group("kind_" + entry.id) >= entry.max_alive:
			continue
		available.append(entry)
		total += entry.weight
	if available.is_empty():
		return entries[0]
	var roll: float = randf() * total
	for entry in available:
		roll -= entry.weight
		if roll <= 0.0:
			return entry
	return available[0]

func _on_timer_timeout() -> void:
	if run.wave_spawns_finished():
		return
	var count := frenzy_batch if run.frenzy else (2 if run.encore else 1)
	for i in count:
		_spawn_one()

func _spawn_one() -> void:
	# A batch can reach either limit midway through the timer callback.
	if run.wave_spawns_finished() or get_tree().get_node_count_in_group(&"enemies") >= max_enemies:
		return
	var entry := _pick_entry()
	var enemy: Enemy = entry.scene.instantiate()
	if course:
		# Packed slopes can use all six slide attempts against neighbours.
		# Keep floor and wall slides, then retry the chase next physics tick.
		enemy.max_slides = 3
	enemy.target = player
	if run.elapsed >= 120.0 and _arrivals % 8 == 0:
		var elite := enemy.get_node_or_null("EliteModifier") as EliteModifier
		if elite:
			elite.set_modifier(EliteModifier.Type.VOLATILE)
	_scale_enemy(enemy)
	_place_enemy(enemy, "kind_" + entry.id, _arrivals)
	_arrivals += 1
	if run.frenzy:
		run.frenzy_spawned += 1

func _scale_enemy(enemy: Enemy) -> void:
	# Keep early enemies at three hits. A single extra HP at 4s used to make it four.
	var minutes := floorf(run.elapsed / 30.0) * 0.5
	var speed_t: float = clampf(run.elapsed / ramp_seconds, 0.0, 1.0)
	var overtime: float = _overtime_factor()
	var health_factor: float = 1.0
	var speed_factor: float = 1.0
	if run.frenzy:
		health_factor = 1.0 + run.frenzy_elapsed / 15.0
		speed_factor = 1.0 + run.frenzy_elapsed / frenzy_ramp_seconds
	elif run.encore:
		health_factor = 1.0 + clampf(run.encore_elapsed / run.encore_duration, 0.0, 1.0) * 0.5
		speed_factor = health_factor
	var base_health := enemy.max_health * (1.0 + minutes * health_growth_per_minute)
	enemy.max_health = int(base_health * health_factor * (1.0 + (overtime - 1.0) * 0.5))
	enemy.speed = enemy.speed * (1.0 + speed_t * speed_growth) * speed_factor * overtime

func _place_enemy(enemy: Enemy, group: StringName, arrival := -1) -> void:
	add_child(enemy)
	enemy.add_to_group(group)
	enemy.global_position = _spawn_position(arrival)
	enemy.reset_physics_interpolation()

func _spawn_position(arrival: int = -1) -> Vector3:
	var pos: Vector3 = player.global_position
	for i in 10:
		var angle := randf() * TAU
		if i == 0 and arrival >= 0 and arrival < OPENING_BEARINGS.size():
			angle = OPENING_BEARINGS[arrival]
		pos = player.global_position + Vector3(cos(angle), 0.0, sin(angle)) * spawn_radius
		pos.y = 0.02
		if course and not pos.is_equal_approx(course.inside_rim(pos, 2.0)):
			continue
		if absf(pos.x) <= arena_half_size and absf(pos.z) <= arena_half_size:
			break
	pos.x = clampf(pos.x, -arena_half_size, arena_half_size)
	pos.z = clampf(pos.z, -arena_half_size, arena_half_size)
	if course:
		# If every random bearing missed a curved edge, aim inward instead
		# of collapsing the spawn onto the player's feet.
		if not pos.is_equal_approx(course.inside_rim(pos, 2.0)):
			var centre := Vector3(0, pos.y, 0)
			pos = Vector3(player.global_position.x, pos.y, player.global_position.z).move_toward(centre, spawn_radius)
		pos.y += course.height_at(pos)
	return pos
