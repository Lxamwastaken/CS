extends Node3D

@export var enemy_scene: PackedScene
@export var player: Node3D
@export var spawn_radius: float = 15.0
@export var start_wait: float = 1.2
@export var min_wait: float = 0.25
@export var ramp_seconds: float = 300.0     # time to reach min_wait
@export var health_growth_per_minute: float = 0.5
@export var max_enemies: int = 250
@export var entries: Array[SpawnEntry] = []

@onready var run: RunManager = get_tree().get_first_node_in_group("run_manager") as RunManager
@onready var timer: Timer = $Timer


func _ready() -> void:
	timer.wait_time = start_wait
	timer.timeout.connect(_on_timer_timeout)

func _process(delta: float) -> void:
	var t: float = clampf(run.elapsed / ramp_seconds, 0.0, 1.0)
	timer.wait_time = lerpf(start_wait, min_wait, t)

func _pick_entry() -> SpawnEntry:
	var available: Array[SpawnEntry] = []
	var total: float = 0.0
	for entry in entries:
		if run.elapsed >= entry.unlock_time:               # only entries already unlocked
			available.append(entry)
			total += entry.weight
	var roll: float = randf() * total
	for entry in available:
		roll -= entry.weight                          # weighted pick
		if roll <= 0.0:
			return entry
	return available[0]
	
func _on_timer_timeout() -> void:
	if (get_tree().get_nodes_in_group("enemies").size() >= max_enemies):
		return
	var angle: float = randf() * TAU
	var offset := Vector3(cos(angle), 0.0, sin(angle)) * spawn_radius
	var entry: SpawnEntry = _pick_entry()
	var enemy: Enemy = entry.scene.instantiate()
	var minutes: float = run.elapsed / 60.0
	enemy.max_health = int(enemy.max_health * (1.0 + minutes * health_growth_per_minute))
	enemy.target = player
	enemy.speed = enemy.speed * (1.0 + run.elapsed / ramp_seconds * 2.0)
	add_child(enemy)
	enemy.global_position = player.global_position + offset
