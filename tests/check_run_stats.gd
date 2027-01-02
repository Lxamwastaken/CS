extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_run_stats.gd
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _pick_sweep() -> void:
	var choices = current_scene.get_node("level_up")
	choices.pending = 1
	choices.show()
	choices._on_picked(preload("res://upgrades/Sweep.tres"))

class Target extends Enemy:
	var arriving := true

	func _ready() -> void:
		health = 12

	func is_spawning() -> bool:
		return arriving

	func _show_damage(_amount: int) -> void:
		pass

	func _drop_gem() -> void:
		pass

func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var run = get_first_node_in_group("run_manager")
	var screen = current_scene.get_node("CanvasLayer")
	var initial: int = screen.player.auto_attack.targets
	_pick_sweep()
	_pick_sweep()
	_check(screen.player.auto_attack.targets == initial + 2, "Sweep adds one")
	var target := Target.new()
	var pivot := Node3D.new()
	pivot.name = "Pivot"
	target.add_child(pivot)
	current_scene.add_child(target)
	target.take_damage(99, "Kunai")
	_check(run.damage_by_source.is_empty(), "Arrival ignored")
	target.arriving = false
	target.take_damage(5, "Kunai")
	target.take_damage(30, "Crescent")
	target.take_damage(30, "Kunai")
	_check(run.damage_by_source == {"Kunai": 5, "Crescent": 7}, "Effective damage only")
	current_scene.get_node("Relics/Effects").equip(0)
	run.elapsed = 65.0
	run.running = false
	run.run_won.emit()
	_check(screen.get_node("Center/Box/Report").text.contains("Razor Feather"), "Relic discovery")
	screen.next_stage_button.grab_focus()
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.pressed = true
	root.push_input(key)
	key = key.duplicate()
	key.pressed = false
	root.push_input(key)
	await scene_changed
	run = get_first_node_in_group("run_manager")
	_check(run.damage_report().contains("Damage dealt  12") and run.prior_seconds == 65.0, "Totals carry")
	_pick_sweep()
	current_scene.get_node("Player").take_damage(1000, "Boss pulse")
	screen = current_scene.get_node("CanvasLayer")
	_check(screen.player.auto_attack.targets == initial + 3, "Carry without reapplying")
	_check(screen.charms.get_child_count() == 1 and screen.charms.get_child(0).get_child(1).text.ends_with("×3"), "Cumulative Sweep count")
	_check(screen.summary.text.contains("Boss pulse"), "Death source")
	_check(screen.get_node("Center/Box/Location/Place").text == "SPILLWAY GARDENS  →  OUTER GARDENS", "Route")
	screen._on_restart()
	await scene_changed
	run = get_first_node_in_group("run_manager")
	screen = current_scene.get_node("CanvasLayer")
	_check(run.charm_counts.is_empty() and screen.player.auto_attack.targets == initial, "Fresh retry upgrades")
	_check(run.damage_by_source.is_empty() and run.prior_route.is_empty() and run.death_cause.is_empty(), "Retry reset")
	change_scene_to_file("res://traversal/gold_crest.tscn")
	await scene_changed
	screen = current_scene.get_node("CanvasLayer")
	var layout: int = current_scene.get_node("Relics").site_rng.seed
	_check(screen._route() == "Gold Crest  /  Layout seed %d" % layout, "Layout seed")
	print("Run statistics failures: ", failures)
	quit(1 if failures else 0)
