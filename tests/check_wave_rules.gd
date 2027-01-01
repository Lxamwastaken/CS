extends SceneTree
## godot --headless --script tests/check_wave_rules.gd
const Spawner := preload("res://systems/spawner.gd")
var failures := 0
var wins := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)

func _clear_guards() -> void:
	for guard in get_nodes_in_group("enemies"):
		guard.free()

func _test() -> void:
	var run := RunManager.new()
	root.add_child(run)
	run.run_won.connect(func(): wins += 1)
	var waves := Spawner.new()
	var timer := Timer.new()
	timer.name = "Timer"
	waves.add_child(timer)
	waves.player = Node3D.new()
	root.add_child(waves.player)
	var entry := SpawnEntry.new()
	entry.scene = preload("res://enemies/enemy.tscn")
	entry.id = "guard"
	waves.entries.append(entry)
	root.add_child(waves)

	run.elapsed = 29.99
	waves._on_timer_timeout()
	var first := get_first_node_in_group("enemies") as Enemy
	_check(first.max_health == 30 and first.target == waves.player, "Opening guard")
	_check(first.is_in_group("kind_guard"), "Spawn group")
	_clear_guards()
	run.elapsed = 30.0
	waves._on_timer_timeout()
	var second := get_first_node_in_group("enemies") as Enemy
	_check(second.max_health == 37 and is_equal_approx(second.speed, 4.2), "Half-minute step")
	_clear_guards()

	waves.gate_required = true
	run.elapsed = run.boss_time + waves.overtime_ramp_seconds
	waves._process(0.0)
	_check(is_equal_approx(timer.wait_time, waves.min_wait / 1.75), "Overtime interval")
	run.frenzy_total = 2
	waves.boss_scene = entry.scene
	waves.boss_health_override = 4200
	waves.summon_boss()
	waves.summon_boss()
	var boss := get_first_node_in_group("final_boss") as Enemy
	_check(get_node_count_in_group("final_boss") == 1 and boss.max_health == 4200, "One boss")
	_check(boss.target == waves.player and boss.global_position.length() > 0.0, "Boss placement")
	boss.died.emit()
	boss.free()
	waves._process(0.0)
	_check(run.frenzy and is_equal_approx(timer.wait_time, waves.frenzy_wait), "Frenzy interval")
	waves.max_enemies = 1
	waves._on_timer_timeout()
	_check(run.frenzy_spawned == 1 and get_node_count_in_group("enemies") == 1, "Cap within batch")
	_clear_guards()
	run._process(0.0)
	_check(wins == 0, "Wait for outstanding spawns")
	waves.max_enemies = 10
	waves._on_timer_timeout()
	_check(run.frenzy_spawned == 2 and get_node_count_in_group("enemies") == 1, "Partial last batch")
	run._process(0.0)
	_check(wins == 0, "Wait for last guard")
	_clear_guards()
	run._process(0.0)
	_check(wins == 1 and run.frenzy and not run.running, "Preserve frenzy for unlocks")

	run.continue_after_victory()
	waves._process(0.0)
	_check(is_equal_approx(timer.wait_time, waves.min_wait * 0.45), "Encore interval")
	waves._on_timer_timeout()
	_check(get_node_count_in_group("enemies") == 2, "Encore pair")
	run._process(run.encore_duration)
	waves._on_timer_timeout()
	waves._spawn_one()
	_check(wins == 1 and get_node_count_in_group("enemies") == 2, "Stop at deadline")
	_clear_guards()
	run._process(0.0)
	run._process(0.0)
	_check(wins == 2 and not run.encore and not run.running, "Exactly one encore clear")
	print("Wave rule failures: ", failures)
	quit(1 if failures else 0)
