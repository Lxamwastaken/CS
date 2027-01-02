extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_kunai_visual_continuity.gd -- --layout-seed=42
## Time the production scene with controlled Endless crowds. No GPU timings.
const Guard := preload("res://enemies/enemy.tscn")
const Blade := preload("res://ThrowingKnives/Blade.gd")
const FRAMES := 90
var failures := 0
var volleys := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for count in [100, 250, 500]:
		if "--largest-only" in OS.get_cmdline_user_args() and count != 500:
			continue
		change_scene_to_file("res://traversal/sunfall_vale.tscn")
		await scene_changed
		var run: RunManager = current_scene.get_node("RunManager")
		run.encore = true
		run.encore_round = 11
		current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
		var player: Player = current_scene.get_node("Player")
		player.position = Vector3(0, 1, 0)
		var attack: AutoAttack = player.auto_attack
		attack.timer.paused = true
		attack.targets = 18
		attack.volley_landed.connect(func(_hits): volleys += 1)
		# Durable guards hold a clear measuring lane around the player.
		for i in count:
			var foe := Guard.instantiate() as Enemy
			foe.target = player
			foe.max_health = 100000
			foe.stop_distance = 5.8
			foe.speed = 0.35
			foe.position = Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * (6.0 + i * 0.046)
			foe.position.y = current_scene.get_node("Course").height_at(foe.position) + 0.15
			current_scene.add_child(foe)
		for tick in 90:
			await process_frame
		for ms in [250, 100, 92, 50, 20, 10]:
			attack.timer.wait_time = ms * 0.001
			attack.timer.paused = false
			for tick in 30:
				await process_frame
			volleys = 0
			var before: int = run.damage_by_source.get("Kunai", 0)
			var moving := 0
			var peak := 0
			var costs := PackedInt64Array()
			for tick in FRAMES:
				var start := Time.get_ticks_usec()
				await process_frame
				costs.append(Time.get_ticks_usec() - start)
				var crossing := 0
				for blade in attack.get_node("ThrowingKnives").get_children():
					if blade is Blade and blade._knife.is_visible_in_tree():
						var d: Vector3 = blade._knife.global_position - player.global_position
						var radius := Vector2(d.x, d.z).length()
						if radius > 0.9 and radius < 4.7:
							crossing += 1
				peak = maxi(peak, crossing)
				if crossing > 0:
					moving += 1
			costs.sort()
			var damage: int = run.damage_by_source.get("Kunai", 0) - before
			print("KUNAI guards=%d ms=%d volleys=%d damage=%d crossing_frames=%d peak=%d p50_us=%d p95_us=%d" % [
				count, ms, volleys, damage, moving, peak, costs[45], costs[85]])
			if volleys == 0 or damage != volleys * attack.targets * attack.damage or moving < 2:
				failures += 1
			if ms <= 50 and moving < FRAMES * 0.95:
				failures += 1
		current_scene.queue_free()
		await process_frame
	print("Kunai failures: ", failures)
	quit(1 if failures else 0)
