extends CanvasLayer
var run: RunManager
var player: Player
@onready var message: Label = $Center/Box/Message
@onready var restart_button: Button = $Center/Box/RestartButton


func _ready() -> void:
	visible = false
	player = get_tree().get_first_node_in_group("player") as Player
	player.died.connect(_on_died)
	run = get_tree().get_first_node_in_group("run_manager") as RunManager
	run.run_won.connect(_on_won)
	restart_button.pressed.connect(_on_restart)


func _on_died() -> void:
	print("died at ", snappedf(run.elapsed, 1.0), "s, level ", player.level, ", enemies ", get_tree().get_nodes_in_group("enemies").size())
	_show("You died")


func _on_won() -> void:
	_show("You survived")


func _show(text: String) -> void:
	message.text = text
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()                  # reload the scene
