extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_wave_mix.gd
const Spawn := preload("res://Pursuit/pursuit_spawner.gd")
const NORMAL := preload("res://enemies/Enemy.tres")
const TANK := preload("res://enemies/Tank.tres")
const FAST := preload("res://enemies/Fast.tres")
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(current_scene.name + " " + label)

func _test() -> void:
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn"]:
		seed(42)
		change_scene_to_file(path)
		await scene_changed
		var sp := current_scene.get_node("Spawner") as Spawn
		sp.timer.stop()
		_mix(sp)
		current_scene.queue_free()
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Wave mix failures: ", failures)
	quit(1 if failures else 0)

func _mix(sp: Spawn) -> void:
	for i in 3:
		sp.run.elapsed = 1.0 + 6.0 * i
		_check(sp._pick_entry().id == Spawn.KINDS[i], "Opening order")
	# Isolate each base roll. Keep the two counters interleaved with fast enemies.
	sp.run.elapsed = 100.0
	var previous: String = Spawn.KINDS.back()
	var totals := [0, 0, 0]
	for i in range(1, 13):
		for base: SpawnEntry in [NORMAL, FAST, TANK]:
			sp.entries.assign([base])
			sp.run.elapsed += 2.0
			var pick := sp._pick_entry()
			var replace := (base == NORMAL and i % 4 == 0) or (base == TANK and i % 2 == 0)
			if replace:
				var index := Spawn.KINDS.find(pick.id)
				_check(index >= 0 and pick.id != previous, "Rotate visitors on eligible slots")
				if index >= 0:
					totals[index] += 1
				previous = pick.id
			else:
				_check(pick == base, "Keep other rolls including every fast enemy")
	print(current_scene.name, " visitor counts ", totals)

	# The last roll was a visitor. Two tank rolls in the next half second
	# must both stay tanks. No extra visitor is owed when the gap ends.
	sp.run.elapsed += 0.5
	_check(sp._pick_entry() == TANK and sp._pick_entry() == TANK, "Minimum interval")
	sp.run.elapsed += 2.0
	_check(sp._pick_entry() == TANK, "No catch-up wave")
	sp._spawn_one()
	sp.run.elapsed += 2.0
	sp._spawn_one()
	sp._spawn_one()
	_check(get_node_count_in_group(&"pursuit_visitors") == 2, "Two live visitors")
	sp.run.elapsed += 2.0
	sp._spawn_one()
	sp._spawn_one()
	_check(get_node_count_in_group(&"pursuit_visitors") == 2 and get_node_count_in_group(&"kind_Tank") == 3,
			"A full visitor roster falls back to the original tank")
	_check(sp._arrivals == 5 and get_node_count_in_group(&"enemies") == 5, "No additional spawns")

	for foe in get_nodes_in_group(&"enemies"):
		foe.free()
	for frenzy in [false, true]:
		sp.boss_spawned = not frenzy
		sp.run.frenzy = frenzy
		for i in 6:
			sp.run.elapsed += 3.0
			_check(sp._pick_entry() == TANK, "Boss and frenzy keep the base table")
