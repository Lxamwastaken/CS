extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_vale_ui.gd -- --layout-seed=118
var failures := 0
const TYPE := preload("res://ui/type/ValeCut.ttf")

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, context: String) -> void:
	if not ok:
		failures += 1
		push_error(context)

func _layout(layer: CanvasLayer) -> void:
	for tick in 4:
		await process_frame
	var box := layer.get_node("Center/Box") as Control
	_check(root.get_visible_rect().grow(1).encloses(box.get_global_rect()), str(layer.name, " overflow ", box.get_global_rect()))
	for node in box.find_children("*", "Control", true, false):
		if (node is Label or node is Button) and node.is_visible_in_tree():
			_check(node.get_theme_font("font") == TYPE, str(node.name, " font ", node.get_theme_font("font").get_font_name()))
	print(layer.name, " ", box.get_global_rect())

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	change_scene_to_file("res://ui/menu/title.tscn")
	await scene_changed
	var menu = current_scene.get_node("Menu")
	await _layout(menu)
	menu.help.pressed.emit()
	await _layout(menu)
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	menu = current_scene.get_node("PauseMenu")
	menu.show()
	menu._show_home()
	await _layout(menu)
	menu.hide()
	var run: RunManager = current_scene.get_node("RunManager")
	var choices = current_scene.get_node("level_up")
	for item in choices.pool:
		run.charm_counts[item] = 14
	run.charm_counts[choices.EDGE] = 12
	run.charm_counts[choices.TEMPO] = 6
	for source in ["Kunai", "Chain Reaction", "Razor Feather", "Storm Pendant", "Crescent", "Tollman Wave"]:
		run.record_damage(source, 12345)
	var effects = current_scene.get_node("Relics/Effects")
	for id in 3:
		effects.equip(id)
	var results = current_scene.get_node("CanvasLayer")
	results._show(true)
	await _layout(results)
	_check(results.restart_button.has_focus(), "Keyboard retry")
	_check(current_scene.get_node("hud/Interact").get_theme_font("font") == TYPE, "Prompt font")
	print("Vale UI failures: ", failures)
	quit(int(failures > 0))
