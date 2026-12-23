extends CanvasLayer

@onready var bar: ProgressBar = $XpBar
@onready var level_label: Label = $LevelLabel


func _ready() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	player.xp_changed.connect(_on_xp_changed)
	_on_xp_changed(player.xp, player.xp_needed, player.level)   # show the starting state


func _on_xp_changed(current: int, needed: int, level: int) -> void:
	bar.max_value = needed
	bar.value = current
	level_label.text = "Level " + str(level)
