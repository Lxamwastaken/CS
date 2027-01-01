extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_equipment.gd
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

const Relic := preload("res://relics/relic.gd")
const PARTS := ["Back/DivineFeather", "Chest/GodsEye", "Forearm_L/TempleChain_L", "Forearm_R/TempleChain"]

func _check_parts(count: int) -> void:
	var rig := current_scene.get_node("Player/Pivot/Thief/Skeleton3D")
	for i in PARTS.size():
		_check(rig.get_node(PARTS[i]).visible == (i < count), PARTS[i])
	for path in ["Grip_R/AncientDagger", "Grip_R/TempleHook", "Halo/FracturedHalo", "Head/BrokenCrown"]:
		_check(not rig.get_node(path).visible, path)

func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var effects = current_scene.get_node("Relics/Effects")
	var thief = current_scene.get_node("Player/Pivot/Thief")
	var overlay = thief.overlay
	var before := get_node_count()
	_check_parts(0)
	effects.equip(Relic.FEATHER)
	_check_parts(1)
	effects.equip(Relic.STORM)
	_check_parts(2)
	effects.equip(Relic.CHAIN)
	effects.equip(Relic.CHAIN)
	_check_parts(4)
	_check(effects.ranks[Relic.CHAIN] == 2, "Rank still stacks")
	_check(before == get_node_count(), "No extra nodes")
	_check(thief.overlay == overlay, "No action interruption")
	root.get_node("StageCarry").capture(current_scene.get_node("Player"), current_scene.get_node("Relics"))
	change_scene_to_file("res://traversal/outer_gardens.tscn")
	await scene_changed
	_check_parts(4)
	reload_current_scene()
	await scene_changed
	_check_parts(0)
	print("Equipment failures: ", failures)
	quit(1 if failures else 0)
