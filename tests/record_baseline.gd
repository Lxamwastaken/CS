extends SceneTree
## Run with godot --script res://tests/record_baseline.gd from the game project.
## No input automation or gameplay overrides. F9 marks a player-reported dodge.

func _initialize() -> void:
	scene_changed.connect(_observe)
	root.set_meta("comparison_routes", true)
	change_scene_to_file.call_deferred("res://ui/menu/title.tscn")

func _observe() -> void:
	if current_scene.scene_file_path.get_file() in ["outer_gardens.tscn", "open_gardens.tscn", "sunfall_vale.tscn"]:
		var observer := Observer.new()
		observer.name = "Baseline"
		current_scene.add_child(observer)

class Observer extends Node:
	@onready var player: Player = $"../Player"
	@onready var run: RunManager = $"../RunManager"
	@onready var waves := $"../Spawner"
	var hits := 0
	var peak_alive := 0
	var last_frame_us := 0
	var frame_times := PackedInt64Array()
	var swarm_trial := false
	var hp := 0
	var last_hit := 0.0
	var longest := 0.0
	var first_dodge := -1.0
	var next_window := 20
	var previous_hits := 0
	var previous_arrivals := 0
	var route := ""
	var rewards: Array[String] = []

	func _ready() -> void:
		route = get_parent().scene_file_path.get_file().get_basename()
		hp = player.health
		swarm_trial = route == "sunfall_vale" and waves.experiment
		player.health_changed.connect(_health)
		player.died.connect(_report.bind("death"))
		run.run_won.connect(_report.bind("clear"))
		var choices := get_node_or_null("../level_up")
		if choices:
			choices.charm_picked.connect(func(item): rewards.append(item.display_name))
			choices.relic_picked.connect(func(id): rewards.append(preload("res://relics/relic.gd").NAMES[id]))
		_report("start")

	func _input(event: InputEvent) -> void:
		if run.running and event is InputEventKey and event.keycode == KEY_F9 and event.pressed and not event.echo:
			if first_dodge < 0:
				first_dodge = run.elapsed
			_report("player_dodge")

	func _health(current: int, _maximum: int) -> void:
		if current < hp:
			hits += 1
			longest = maxf(longest, run.elapsed - last_hit)
			last_hit = run.elapsed
		hp = current

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PAUSED:
			last_frame_us = 0

	func _p95_us() -> int:
		if frame_times.is_empty():
			return 0
		var ordered := frame_times.duplicate()
		ordered.sort()
		return ordered[ceili(ordered.size() * 0.95) - 1]

	func _process(_delta: float) -> void:
		var now := Time.get_ticks_usec()
		if last_frame_us > 0:
			frame_times.append(now - last_frame_us)
		last_frame_us = now
		peak_alive = maxi(peak_alive, get_tree().get_node_count_in_group(&"enemies"))
		if run.elapsed >= next_window:
			_report("window")
			peak_alive = 0
			frame_times.clear()
			previous_hits = hits
			previous_arrivals = waves._arrivals
			next_window += 20

	func _exit_tree() -> void:
		if is_instance_valid(run) and run.running and is_instance_valid(player) and is_instance_valid(waves):
			_report("exit")

	func _report(reason: String) -> void:
		print("BASELINE ", JSON.stringify({
			"window_frame_p95_us": _p95_us(), "frames": frame_times.size(),
			"swarm_trial": swarm_trial, "window_peak_alive": peak_alive,
			"event": reason, "route": route, "seconds": run.elapsed,
			"window_hits": hits - previous_hits, "window_spawns": waves._arrivals - previous_arrivals,
			"hits": hits, "spawns": waves._arrivals, "hp": hp, "level": player.level,
			"longest_hit_free_s": maxf(longest, run.elapsed - last_hit),
			"first_dodge_marker_s": first_dodge, "death": run.death_cause,
			"kunai_damage": player.auto_attack.damage, "targets": player.auto_attack.targets,
			"interval": player.auto_attack.timer.wait_time, "picks": rewards
		}))
