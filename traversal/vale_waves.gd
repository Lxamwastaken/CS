extends "res://Pursuit/pursuit_spawner.gd"
## Opt-in Sunfall comparison. Preserve normal entry selection and scaling.
var experiment := "--vale-swarms" in OS.get_cmdline_user_args()

func _spawn_interval() -> float:
	var normal := super._spawn_interval()
	if not experiment or boss_spawned or run.frenzy or run.encore:
		return normal
	if run.elapsed < 30.0 or run.elapsed >= 300.0:
		return normal
	var phase := fmod(run.elapsed, 30.0)
	if phase < 10.0:
		# Stop adding extra pressure when a previous pack is still alive.
		if get_tree().get_node_count_in_group(&"enemies") < 40:
			return normal / 3.0
	elif phase < 20.0:
		return normal * 2.0
	return normal
