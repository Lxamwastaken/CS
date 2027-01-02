extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_difficulty.gd
var failures := 0
func _initialize() -> void:
	_run.call_deferred()
func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)
func _run() -> void:
	for path in ["res://scenes/main.tscn", "res://traversal/gold_crest.tscn", "res://traversal/sunfall_vale.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		var run = current_scene.get_node("RunManager")
		var hud := current_scene.get_node("hud")
		var waves := current_scene.get_node("Spawner")
		# Hold exact boundary times while the HUD processes its first frame.
		run.set_process(false)
		waves.timer.stop()
		run.elapsed = 20.0
		await process_frame
		await physics_frame
		_check(hud.threat_label.text == "THREAT  /  FIRST WAVE", path + " first wave")
		run.elapsed = 45.0
		await physics_frame
		_check(hud.threat_label.text.contains("FAST ENEMIES"), path + " fast unlock")
		run.elapsed = 90.0
		await physics_frame
		_check(hud.threat_label.text.contains("TANKS"), path + " tank unlock")
		run.elapsed = run.boss_time - 20.0
		await physics_frame
		_check(hud.threat_label.text.contains("BOSS IN"), path + " boss warning")
		if waves.gate_required:
			var shrines = current_scene.get_node("Shrines")
			shrines._wake(0)
			run.elapsed = run.boss_time + 1.0
			await physics_frame
			_check(hud.threat_label.text.contains("OVERTIME") and hud.threat_label.text.contains("SOUTH GATE"), path + " overtime gate guidance")
			run.elapsed = run.boss_time + 90.0
			await physics_frame
			_check(hud.threat_label.text.contains("+90 s"), path + " overtime timer")
			waves.boss_spawned = true
			await physics_frame
			_check(shrines.prompt.visible and not hud.threat_label.get_global_rect().intersects(shrines.prompt.get_global_rect()), path + " active keeper during boss")
		else:
			waves.boss_spawned = true
			await physics_frame
			_check(hud.threat_label.text == "BOSS ACTIVE", path + " active boss")
		run.frenzy = true
		run.frenzy_spawned = 17
		await physics_frame
		_check(hud.threat_label.text.contains("FRENZY") and hud.threat_label.text.contains("283"), path + " frenzy")
		var threat_rect = hud.threat_label.get_global_rect()
		var shrine_prompt := current_scene.get_node_or_null("Shrines/Guide/Prompt") as Label
		if shrine_prompt:
			_check(shrine_prompt.visible, path + " active keeper during frenzy")
			_check(not hud.power_label.get_global_rect().intersects(shrine_prompt.get_global_rect()), path + " keeper clears power text")
			_check(not threat_rect.intersects(shrine_prompt.get_global_rect()), path + " shrine prompt remains separate")
		current_scene.queue_free()
		paused = false
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Difficulty failures: ", failures)
	quit(1 if failures else 0)

