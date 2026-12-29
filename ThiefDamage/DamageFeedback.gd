extends ColorRect
## Instance beside HealthBar in hud.tscn. Reads the existing player signal.
## The HUD is still responsible for the actual HP number and red fill.
## A lower HP signal is the only event that starts an effect.

const Flinch = preload("res://ThiefDamage/ThiefFlinch.gd")
const FLINCH_SECONDS: float = 0.14
const EDGE_SECONDS: float = 0.3
const HOLD_SECONDS: float = 0.07
const DRAIN_SECONDS: float = 0.35

@export_range(0.0, 0.6, 0.01) var edge_strength: float = 0.34
@export_range(0.0, 1.4, 0.05) var flinch_strength: float = 1.0
@export var show_lost_hp: bool = true
@export var sound_enabled: bool = true
@export_range(-40.0, 0.0, 0.5) var sound_db: float = -4.0
@export var bar_path: NodePath = ^"../HealthBar"

@onready var _audio: AudioStreamPlayer = $HurtSound
var _previous: int
var _bar: ProgressBar
var _strip: ColorRect
var _rig_effect: Flinch
var _visual: Node
var _timer_reference: Timer
var _age: float = DRAIN_SECONDS
var _to: float
var _from: float
var _right: float

func _ready() -> void:
	hide()
	set_process(false)
	# Siblings can still be entering the tree. Wait until Player.health is initialized.
	_bind.call_deferred()

func _bind() -> void:
	if not is_inside_tree():
		return
	var actor: Node = get_tree().get_first_node_in_group(&"player")
	if actor == null or not actor.has_signal(&"health_changed") or not ("health" in actor):
		push_warning("DamageFeedback needs the player group and health_changed. Run the main scene with F5.")
		return
	_previous = int(actor.get(&"health"))
	_bar = get_node_or_null(bar_path) as ProgressBar
	if _bar != null and show_lost_hp:
		_strip = ColorRect.new()
		_strip.name = "LostHP"
		_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_strip.color = Color("fff4d9")
		_strip.hide()
		_bar.add_child(_strip)
		_bar.move_child(_strip, 0) # Above the bar fill, below its clasp and end notch.
	elif show_lost_hp:
		push_warning("DamageFeedback: set Bar Path to the ProgressBar named HealthBar.")
	if flinch_strength > 0.0:
		_install_flinch(actor)
	actor.connect(&"health_changed", _on_health_changed)

func _install_flinch(actor: Node) -> void:
	for node: Node in actor.find_children("*", "Skeleton3D", true, false):
		var rig: Skeleton3D = node as Skeleton3D
		if rig.find_bone("Chest") < 0 or rig.find_bone("Spine") < 0 or rig.find_bone("Scarf1") < 0:
			continue
		_rig_effect = Flinch.new()
		_rig_effect.name = "ThiefDamagePose"
		_rig_effect.active = false
		rig.add_child(_rig_effect)
		_visual = rig.get_parent()
		# The supplied Thief already watches InvulnTimer to play its own Hit.
		# Detach only the visual's optional reference. Never stop or modify the timer.
		if _visual.has_method("hit") and _visual.has_method("_sample") and "hurt_timer" in _visual:
			var watched: Timer = _visual.get(&"hurt_timer") as Timer
			if watched != null and watched.name == &"InvulnTimer" and actor.is_ancestor_of(watched):
				_timer_reference = watched
				_visual.set(&"hurt_timer", null)
		return
	push_warning("DamageFeedback: no Thief rig under Player. HUD and audio still work.")

func _on_health_changed(current: int, maximum: int) -> void:
	var before: int = _previous
	_previous = current
	# A capped maximum, healing or an unchanged notification must not count as a hit.
	before = mini(before, maximum)
	if current >= before or maximum <= 0:
		if current > before or maximum <= 0:
			_right = 0.0
			if is_instance_valid(_strip):
				_strip.hide()
		return
	_age = 0.0
	_to = clampf(float(current) / maximum, 0.0, 1.0)
	_from = maxf(_right, clampf(float(before) / maximum, 0.0, 1.0))
	if sound_enabled:
		_audio.volume_db = sound_db
		_audio.play()
	if is_instance_valid(_strip):
		_strip.visible = show_lost_hp
	visible = edge_strength > 0.0
	_refresh()
	set_process(true)

func _process(delta: float) -> void:
	_age += delta
	_refresh()
	if _age >= DRAIN_SECONDS:
		_right = 0.0
		set_process(false)

func _refresh() -> void:
	if visible:
		self_modulate.a = edge_strength * (1.0 - smoothstep(0.0, EDGE_SECONDS, _age))
		if _age >= EDGE_SECONDS:
			hide()
	if is_instance_valid(_rig_effect) and (_age <= FLINCH_SECONDS or _rig_effect.active):
		_rig_effect.pose(clampf(_age / FLINCH_SECONDS, 0.075, 1.0), flinch_strength)
	if is_instance_valid(_strip) and _strip.visible:
		_right = lerpf(_from, _to, smoothstep(HOLD_SECONDS, DRAIN_SECONDS, _age))
		var left: float = roundf(_bar.size.x * _to)
		var width: float = roundf(_bar.size.x * _right) - left
		_strip.position = Vector2(left, 0.0)
		_strip.size = Vector2(maxf(width, 0.0), _bar.size.y)
		if _age >= DRAIN_SECONDS or width <= 0.0:
			_strip.hide()

func _exit_tree() -> void:
	if is_instance_valid(_visual) and is_instance_valid(_timer_reference) and _visual.get(&"hurt_timer") == null:
		_visual.set(&"hurt_timer", _timer_reference)
	if is_instance_valid(_rig_effect):
		_rig_effect.active = false
		_rig_effect.queue_free()
	if is_instance_valid(_strip):
		_strip.queue_free()
