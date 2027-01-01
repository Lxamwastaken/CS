extends CanvasLayer

@onready var bar: ProgressBar = $XpBar
@onready var stone: TextureRect = $XpBar/Stone
@onready var clock: Label = $ClockFace/Clock
@onready var level_label: Label = $LevelLabel
@onready var remaining_label: Label = $RemainingLabel
@onready var threat_label: Label = $ThreatLabel
@onready var power_label: Label = $PowerLabel
@onready var health_bar: ProgressBar = $HealthBar
@onready var health_text: Label = $HealthBar/HealthText
@onready var player := get_tree().get_first_node_in_group("player") as Player
var run: RunManager
var _pulse: Tween
var _second := -1

func _ready() -> void:
	player.xp_changed.connect(_on_xp_changed)
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health, player.max_health)
	_on_xp_changed(player.xp, player.xp_needed, player.level)
	run = get_tree().get_first_node_in_group("run_manager") as RunManager
	$Gold.visible = run.gold_enabled
	if run.gold_enabled:
		run.gold_changed.connect(_show_gold)
		_show_gold(run.gold)
	remaining_label.visible = false
	threat_label.text = ""
	power_label.text = ""

func _show_gold(total: int) -> void:
	$Gold.text = "%d Gold" % total

func _on_xp_changed(current: int, needed: int, level: int) -> void:
	if not level_label.text.is_empty():
		if _pulse:
			_pulse.kill()
		stone.scale = Vector2.ONE * 1.25
		_pulse = create_tween()
		_pulse.tween_property(stone, "scale", Vector2.ONE, 0.23).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bar.max_value = needed
	bar.value = current
	level_label.text = "Lv. %d   %d / %d XP" % [level, current, needed]

func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	health_text.text = "%d / %d HP" % [current, maximum]
	if current > 0 and current * 4 <= maximum:
		health_text.text += "   LOW"
	if player.recovering:
		health_text.text += "   +%d/s" % Player.RECOVERY_RATE

func _update_threat() -> void:
	var waves := $"../Spawner"
	if run.encore:
		var phase := "ENCORE" if run.encore_round == 0 else "ENDLESS %d" % run.encore_round
		var seconds := ceili(run.encore_duration - run.encore_elapsed)
		threat_label.text = phase + ("  /  %d s" % seconds if seconds > 0 else "  /  CLEAR THE WAVE")
	elif run.frenzy:
		threat_label.text = "FRENZY  /  %d LEFT" % (run.frenzy_total - run.frenzy_spawned)
	elif waves.boss_spawned:
		threat_label.text = "BOSS ACTIVE"
	elif waves.gate_required and run.elapsed >= run.boss_time:
		var overtime := ceili(run.elapsed - run.boss_time)
		threat_label.text = "OVERTIME  /  SOUTH GATE  /  +%d s" % overtime
	elif run.elapsed >= run.boss_time - 30.0:
		threat_label.text = "NEXT  /  BOSS IN %d s" % ceili(run.boss_time - run.elapsed)
	elif run.elapsed >= 90.0:
		threat_label.text = "THREAT RISING  /  TANKS JOIN THE WAVE"
	elif run.elapsed >= 45.0:
		threat_label.text = "THREAT RISING  /  FAST ENEMIES JOIN THE WAVE"
	else:
		threat_label.text = "THREAT  /  FIRST WAVE"

func _process(_delta: float) -> void:
	_update_threat()
	var keeper = player.get_node_or_null("KeeperPower")
	power_label.text = keeper.hud_text() if keeper else ""
	if int(run.elapsed) != _second:
		_second = int(run.elapsed)
		clock.text = run.clock_text()
	if run.frenzy:
		remaining_label.visible = true
		var left := run.frenzy_total - run.frenzy_spawned + get_tree().get_node_count_in_group("enemies")
		remaining_label.text = "Frenzy   /   %d left" % left
	elif run.encore:
		remaining_label.visible = false
	elif $"../Spawner".boss_spawned:
		var boss := get_tree().get_first_node_in_group(&"final_boss") as Enemy
		remaining_label.visible = is_instance_valid(boss)
		if boss:
			remaining_label.text = "Boss    %d / %d HP" % [boss.health, boss.max_health]

