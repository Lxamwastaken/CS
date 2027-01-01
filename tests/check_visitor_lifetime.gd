extends SceneTree

const Tollman := preload("res://Pursuit/Tollman.tscn")

func _initialize() -> void:
	_test.call_deferred()

func _test() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var player = current_scene.get_node("Player")
	var power = player.get_node("KeeperPower")
	var initial: int = power.get_incoming_connections().size()
	for i in 1000:
		var visitor = Tollman.instantiate()
		visitor.target = player
		current_scene.add_child(visitor)
		power._process(0.0)
		var count: int = visitor.died.get_connections().size()
		power._process(0.0)
		if visitor.died.get_connections().size() != count:
			push_error("Duplicate visitor subscription")
			quit(1)
			return
		if i == 999:
			visitor.died.emit()
		visitor.free()
	var retained = power.get("_watched")
	var slots: int = retained.size() if retained is Array else 0
	print("Visitor slots after 1000 removals: ", slots)
	var ok: bool = slots == 0 and power.get_incoming_connections().size() == initial and power.hud_text().contains("TOLLMAN WAVE")
	quit(0 if ok else 1)
