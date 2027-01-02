extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_relic_builds.gd
const Relic := preload("res://relics/relic.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var effects = current_scene.get_node("Relics/Effects")
	_check(effects.movement_landing_radius() == 3.0, "Movement resonance is off before both relics")
	effects.equip(Relic.EARTH)
	effects.equip(Relic.CLOAK)
	_check(effects.movement_landing_radius() == 5.0, "Earthbreaker and Phantom Cloak widen landing radius")
	_check(Relic.describe(Relic.EARTH, effects.ranks).contains("5 metres"), "Show cloak bonus")
	for i in 2:
		effects.equip(Relic.FEATHER)
		effects.equip(Relic.STORM)
	_check(effects._projectile_pierce_budget() == 3, "Projectile resonance adds one pierce link")
	_check(effects._projectile_arc_budget() == 4, "Projectile arc budget is capped")
	_check(Relic.describe(Relic.FEATHER, effects.ranks).contains("3 more"), "Show pierce bonus")
	_check(Relic.describe(Relic.STORM, effects.ranks).contains("4 foes"), "Show arc bonus")
	for i in 4:
		effects.equip(Relic.FEATHER)
		effects.equip(Relic.STORM)
	_check(effects._projectile_pierce_budget() == 4 and effects._projectile_arc_budget() == 4, "Repeated ranks stay bounded")
	current_scene.queue_free()
	print("Relic build failures: ", failures)
	quit(1 if failures else 0)
