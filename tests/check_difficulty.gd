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
	for path in ["res://scenes/main.tscn", "res://traversal/gold_crest.tscn"]:
		change_scene_to_file(path)
		await scene_changed
		var run = current_scene.get_node("RunManager")
		var hud := current_scene.get_node("hud")
		var waves := current_scene.get_node("Spawner")
		run.elapsed = 20.0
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
		if run.gate_required:
			run.elapsed = run.boss_time + 1.0
			await physics_frame
			_check(hud.threat_label.text.contains("OVERTIME") and hud.threat_label.text.contains("SOUTH GATE"), "Gold Crest overtime gate guidance")
			run.elapsed = run.boss_time + 90.0
			await physics_frame
			_check(hud.threat_label.text.contains("+90 s"), "Gold Crest overtime timer")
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
			_check(not threat_rect.intersects(shrine_prompt.get_global_rect()), path + " shrine prompt remains separate")
		current_scene.queue_free()
		paused = false
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Difficulty failures: ", failures)
	quit(1 if failures else 0)

