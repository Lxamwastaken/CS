extends CanvasLayer

@onready var bar: ProgressBar = $XpBar
@onready var level_label: Label = $LevelLabel
@onready var remaining_label: Label = $RemainingLabel
@onready var health_bar: ProgressBar = $HealthBar
@onready var health_text: Label = $HealthBar/HealthText
var run: RunManager

func _ready() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	player.xp_changed.connect(_on_xp_changed)
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health, player.max_health)
	_on_xp_changed(player.xp, player.xp_needed, player.level)   # show the starting state
	run = get_tree().get_first_node_in_group("run_manager") as RunManager
	remaining_label.visible = false

func _on_xp_changed(current: int, needed: int, level: int) -> void:
	bar.max_value = needed
	bar.value = current
	level_label.text = "Level " + str(level)

func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	health_text.text = "%d / %d HP" % [current, maximum]

	if current > 0 and current * 4 <= maximum:
		health_text.text += "   LOW"

func _process(_delta: float) -> void:
	if run == null or not run.frenzy:
		return
	remaining_label.visible = true
	var left: int = (run.frenzy_total - run.frenzy_spawned) + get_tree().get_node_count_in_group("enemies")
	remaining_label.text = "Remaining: " + str(left)
