extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/measure_mixed_drops.gd -- --layout-seed=42
## Deliberately dense ring of unclaimed jade under a mixed wave. Wall times are diagnostic.
const Jade := preload("res://items/gem.tscn")
var touches := 0
var kills := 0
var failed := false

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for count in [100, 250]:
		seed(42)
		change_scene_to_file("res://traversal/sunfall_vale.tscn")
		await scene_changed
		await _sample(count)
		current_scene.queue_free()
		await process_frame
	quit(int(failed))

func _sample(count: int) -> void:
	var waves = current_scene.get_node("Spawner")
	var player: Player = waves.player
	player.get_node("CrescentAttack").equipped = true
	var run: RunManager = waves.run
	waves.timer.stop()
	waves.boss_spawned = true
	run.elapsed = 720
	run.encore = true
	run.encore_round = 11
	player.position = Vector3(0, 1, 0)
	player.xp_needed = 100000
	player.auto_attack.targets = 18
	player.auto_attack.damage = 200
	player.auto_attack.timer.wait_time = 0.1
	touches = 0
	kills = 0
	for i in 2000:
		var drop := Jade.instantiate() as Gem
		drop.position = Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * (9 + i % 71 * 0.1) + Vector3.UP * 1.32
		current_scene.add_child(drop)
		drop.collected.connect(run.collect_gold)
		drop.body_entered.connect(_contact)
	for i in count:
		waves._spawn_one()
	for enemy in get_nodes_in_group("enemies"):
		enemy.died.connect(_kill)
	var times := PackedInt64Array()
	var peak := 0
	for tick in 210:
		if tick == 135:
			player.pickup_range = 40
		var start := Time.get_ticks_usec()
		await process_frame
		times.append(Time.get_ticks_usec() - start)
		peak = maxi(peak, get_node_count())
	times.sort()
	print("MIX guards=%d contacts=%d kills=%d gold=%d xp=%d nodes=%d p50_us=%d p95_us=%d max_us=%d" % [
		count, touches, kills, run.gold, player.xp, peak, times[105], times[199], times[-1]])
	if touches != 0 or kills == 0 or run.gold < 2000 or player.xp < 2000:
		failed = true

func _contact(body: Node3D) -> void:
	if body is Enemy:
		touches += 1

func _kill() -> void:
	kills += 1
