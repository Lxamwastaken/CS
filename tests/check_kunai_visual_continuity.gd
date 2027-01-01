extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_kunai_visual_continuity.gd
## Visual-only regression. Damage, target selection and timer cadence are not modified.
## Full-project run: compare active visual continuity at each requested interval and crowd size.

const Blade := preload("res://ThrowingKnives/Blade.gd")
const KnifeArt := preload("res://ThrowingKnives/KnifeArt.gd")
const INTERVALS_MS := [250, 100, 92, 50, 20, 10]
const CROWD_COUNTS := [100, 250, 500]
const SAMPLE_FRAMES := 180
const FLIGHT_MIN := 0.080
var _failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var root := Node3D.new()
	root.name = "KunaiContinuityFixture"
	get_root().add_child(root)
	var shapes := KnifeArt.build()
	for crowd_count in CROWD_COUNTS:
		var crowd: Array[Node3D] = []
		for index in crowd_count:
			var target := Node3D.new()
			target.position = Vector3(cos(index * TAU / crowd_count), 0.0, sin(index * TAU / crowd_count)) * 14.0
			root.add_child(target)
			crowd.append(target)
		for interval_ms in INTERVALS_MS:
			for old in root.get_tree().get_nodes_in_group("kunai_visual"):
				if is_instance_valid(old):
					old.queue_free()
			await process_frame
			var interval := float(interval_ms) / 1000.0
			var elapsed := 0.0
			var next_attack := 0.0
			var last_attack := -INF
			var peak_active := 0
			var continuity_samples := 0
			for frame in SAMPLE_FRAMES:
				elapsed += 1.0 / 60.0
				while elapsed + 0.0001 >= next_attack:
					for slot in 4:
						var blade := Blade.new()
						root.add_child(blade)
						blade.setup(shapes, 0.65, slot % 2 == 0, 0.0)
						blade.launch_flight(Vector3.ZERO, Vector3(3.0 + slot, 0.85, 0.0), FLIGHT_MIN)
					last_attack = elapsed
					next_attack += interval
				await process_frame
				var active := root.get_tree().get_nodes_in_group("kunai_visual").size()
				peak_active = maxi(peak_active, active)
				if elapsed - last_attack < FLIGHT_MIN - (1.0 / 60.0) + 0.001:
					continuity_samples += 1
					if active <= 0:
						_failures += 1
						push_error("visual gap crowd=%d interval_ms=%d frame=%d" % [crowd_count, interval_ms, frame])
			print("KUNAI_VISUAL crowd=%d interval_ms=%d continuity_samples=%d peak_active=%d" % [
				crowd_count, interval_ms, continuity_samples, peak_active])
		for target in crowd:
			if is_instance_valid(target):
				target.queue_free()
		await process_frame
	root.queue_free()
	print("KUNAI_VISUAL_RESULT failures=%d" % _failures)
	quit(1 if _failures > 0 else 0)
