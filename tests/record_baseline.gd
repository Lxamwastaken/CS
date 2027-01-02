extends SceneTree
## Run with godot --script res://tests/record_baseline.gd from the game project.
## F6 marks a voluntary detour, F7 a build-changing pick after resuming,
## F9 a forced dodge. Only these player reports count toward marker gaps.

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
	var first_detour := -1.0
	var first_build := -1.0
	var last_marker := 0.0
	var longest_gap := 0.0
	var marker_count := 0
	var layout_seed := -1
	var next_window := 20
	var window_seconds := 20
	var window_dodges := 0
	var next_sample := 0.0
	var samples := 0
	var nearby_sum := 0
	var surrounded := 0
	var previous_hits := 0
	var previous_arrivals := 0
	var route := ""
	var rewards: Array[String] = []

	func _ready() -> void:
		route = get_parent().scene_file_path.get_file().get_basename()
		hp = player.health
		swarm_trial = route == "sunfall_vale" and waves.experiment
		if route == "sunfall_vale":
			window_seconds = 10
			next_window = window_seconds
		var loot := get_node_or_null("../Relics")
		if loot and loot.site_rng:
			layout_seed = loot.site_rng.seed
		player.health_changed.connect(_health)
		player.died.connect(_report.bind("death"))
		run.run_won.connect(_report.bind("clear"))
		var choices := get_node_or_null("../level_up")
		if choices:
			choices.charm_picked.connect(func(item): _picked(item.display_name))
			choices.relic_picked.connect(func(id): _picked(preload("res://relics/relic.gd").NAMES[id]))
		_report("start")

	func _picked(title: String) -> void:
		rewards.append(title)
		_report("pick")

	func _input(event: InputEvent) -> void:
		if not run.running or not event is InputEventKey or not event.pressed or event.echo:
			return
		var reason: String
		match event.keycode:
			KEY_F6:
				reason = "player_detour"
				if first_detour < 0:
					first_detour = run.elapsed
			KEY_F7:
				if rewards.is_empty():
					return
				reason = "player_build"
				if first_build < 0:
					first_build = run.elapsed
			KEY_F9:
				reason = "player_dodge"
				window_dodges += 1
				if first_dodge < 0:
					first_dodge = run.elapsed
			_:
				return
		longest_gap = maxf(longest_gap, run.elapsed - last_marker)
		last_marker = run.elapsed
		marker_count += 1
		_report(reason)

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

	# A half-circle without nearby enemy centres counts as an open side.
	# This measures geometry only. Ignore obstacles and player intent.
	static func _surrounded(angles: PackedFloat64Array) -> bool:
		if angles.size() < 3:
			return false
		angles.sort()
		if angles[0] + TAU - angles[-1] >= PI:
			return false
		for i in range(1, angles.size()):
			if angles[i] - angles[i - 1] >= PI:
				return false
		return true

	func _sample_crowd() -> void:
		var angles := PackedFloat64Array()
		for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
			if enemy.is_queued_for_deletion() or enemy.health <= 0 or enemy.is_spawning():
				continue
			var offset := enemy.global_position - player.global_position
			if offset.length_squared() <= 4.5 * 4.5:
				angles.append(atan2(offset.z, offset.x))
		samples += 1
		nearby_sum += angles.size()
		if _surrounded(angles):
			surrounded += 1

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
			next_window += window_seconds
			window_dodges = 0
			samples = 0
			nearby_sum = 0
			surrounded = 0
		if run.elapsed >= next_sample:
			_sample_crowd()
			next_sample = (floori(run.elapsed * 10.0) + 1) / 10.0

	func _exit_tree() -> void:
		if is_instance_valid(run) and run.running and is_instance_valid(player) and is_instance_valid(waves):
			_report("exit")

	func _report(reason: String) -> void:
		print("BASELINE ", JSON.stringify({
			"layout_seed": layout_seed, "x": player.position.x, "z": player.position.z,
			"first_detour_s": first_detour, "first_build_marker_s": first_build,
			"marker_count": marker_count,
			"longest_marker_gap_s": maxf(longest_gap, run.elapsed - last_marker) if marker_count else null,
			"damage_sources": run.damage_by_source, "gold": run.gold,
			"crescent": player.crescent.equipped, "crescent_damage": player.crescent.damage,
			"crescent_cooldown": player.crescent.cooldown,
			"crescent_return_trial": player.crescent.return_trial,
			"window_frame_p95_us": _p95_us(), "frames": frame_times.size(),
			"swarm_trial": swarm_trial, "window_peak_alive": peak_alive,
			"event": reason, "route": route, "seconds": run.elapsed,
			"window_hits": hits - previous_hits, "window_spawns": waves._arrivals - previous_arrivals,
			"window_dodges": window_dodges, "crowd_samples": samples,
			"mean_nearby": float(nearby_sum) / samples if samples else null,
			"surrounded_fraction": float(surrounded) / samples if samples else null,
			"hits": hits, "spawns": waves._arrivals, "hp": hp, "level": player.level,
			"longest_hit_free_s": maxf(longest, run.elapsed - last_hit),
			"first_dodge_marker_s": first_dodge, "death": run.death_cause,
			"kunai_damage": player.auto_attack.damage, "targets": player.auto_attack.targets,
			"interval": player.auto_attack.timer.wait_time, "picks": rewards
		}))
