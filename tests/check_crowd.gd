extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_crowd.gd
## Append -- --compare to alternate slide limits in the same High Road crowd.
## Compare wall time on the same machine. Timing is diagnostic, never a pass threshold.
const Waves := preload("res://systems/spawner.gd")
const Choices := preload("res://ui/level_up.gd")
var failures := 0
var wins := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failures += 1
		push_error(reason)

func _test() -> void:
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn",
			"res://traversal/outer_gardens.tscn"]:
		seed(42)
		change_scene_to_file(path)
		await scene_changed
		await _crowd()
		current_scene.queue_free()
		paused = false
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Crowd failures: ", failures)
	quit(1 if failures else 0)

func _crowd() -> void:
	var player := current_scene.get_node("Player") as Player
	var waves := current_scene.get_node("Spawner") as Waves
	var run := waves.run
	# check_finish covers the boss and picks. Here keep every arrival alive
	# until the normal timer fills the arena, then free slots in small batches.
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	player.max_health = 10000
	player.health = player.max_health
	player.pickup_range = 0.0
	waves.boss_spawned = true
	run.elapsed = run.boss_time
	wins = 0
	run.run_won.connect(func() -> void: wins += 1)
	run.start_frenzy()
	waves.timer.start(waves.frenzy_wait)
	for frame in 720:
		await physics_frame
		if get_node_count_in_group(&"enemies") >= waves.max_enemies:
			break
	_check(run.frenzy_spawned == waves.max_enemies, "Fill without overrunning the cap")
	var times := PackedInt64Array()
	var before := player.health
	var last := Time.get_ticks_usec()
	for frame in 120:
		await physics_frame
		var now := Time.get_ticks_usec()
		times.append(now - last)
		last = now
	times.sort()
	print(current_scene.name, " at cap ", waves.max_enemies, " median/p95 ms ",
			times[60] / 1000.0, " / ", times[114] / 1000.0, " HP lost ", before - player.health)
	_check(player.health < before, "Enemies still reach the player")
	_check(run.frenzy_spawned == waves.max_enemies and get_node_count_in_group(&"enemies") == waves.max_enemies,
			"Hold the cap without losing enemies")
	if waves.course and OS.get_cmdline_user_args().has("--compare") and has_group(&"enemies"):
		await _compare_slides()
	var menu := current_scene.get_node("level_up") as Choices
	for frame in 420:
		await physics_frame
		if paused:
			# Even with no pickup radius, jade can land directly on the player.
			if run.running and menu.visible and menu.pending > 0 and not menu.choosing_relic:
				(menu.buttons.get_child(0) as BaseButton).pressed.emit()
				continue
			break
		if frame % 6 != 0:
			continue
		var killed := 0
		for enemy: Enemy in get_nodes_in_group(&"enemies"):
			if not enemy.is_spawning():
				enemy.take_damage(enemy.health)
				killed += 1
				if killed == 12:
					break
	_check(run.frenzy_spawned == run.frenzy_total and not has_group(&"enemies"), "Drain the full frenzy")
	_check(paused and wins == 1 and not run.running, "Award victory exactly once")

func _compare_slides() -> void:
	const BLOCKS := 16
	const TICKS := 8
	var crowd := get_nodes_in_group(&"enemies")
	var current := (crowd[0] as Enemy).max_slides
	if current == 6:
		print("Already using the original six slides")
		return
	var faster := 0
	var baseline := 0
	var candidate := 0
	# Reverse the order on alternate blocks to reduce bias from changing load.
	for block in BLOCKS:
		var original_us := 0
		var current_us := 0
		var order := [6, current, current, 6] if block % 2 == 0 else [current, 6, 6, current]
		for limit: int in order:
			for enemy: Enemy in crowd:
				enemy.max_slides = limit
			var start := Time.get_ticks_usec()
			for frame in TICKS:
				await physics_frame
			if limit == 6:
				original_us += Time.get_ticks_usec() - start
			else:
				current_us += Time.get_ticks_usec() - start
		baseline += original_us
		candidate += current_us
		if current_us < original_us:
			faster += 1
	for enemy: Enemy in crowd:
		enemy.max_slides = current
	var divisor := 2 * BLOCKS * TICKS * 1000.0
	print("Mean ms/tick at 6 vs ", current, " slides: ", baseline / divisor, " / ",
			candidate / divisor, " (current faster in ", faster, "/", BLOCKS, " blocks)")
