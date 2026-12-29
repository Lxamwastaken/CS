extends Node3D
## Instance this scene under AutoAttack. Call land(in_range, hit_count) after take_damage,
## immediately before the existing HitSound pitch and play lines. Visuals only.

const Poses := preload("res://ThrowingKnives/ThrowPoses.gd")
const AIR := [
	preload("res://ThrowingKnives/sounds/Side.wav"),
	preload("res://ThrowingKnives/sounds/High.wav")
]
const MIX := [0, 1, 1, 0, 1, 0, 0, 1]
const KnifeArt := preload("res://ThrowingKnives/KnifeArt.gd")
const Blade := preload("res://ThrowingKnives/Blade.gd")
const Flinch := preload("res://ThrowingKnives/Flinch.gd")
const Shatter := preload("res://ThrowingKnives/Shatter.gd")
const TAPS := [
	preload("res://ThrowingKnives/sounds/StrikeA.wav"),
	preload("res://ThrowingKnives/sounds/StrikeB.wav"),
	preload("res://ThrowingKnives/sounds/StrikeC.wav")
]
const CRACK := preload("res://ThrowingKnives/sounds/Split.wav")
const MAX_FLIGHTS := 4
const MAX_SHATTERS := 6

@export_group("Kunai")
## Mixed changes the lead throw over time and uses both poses within Sweep.
@export_enum("Mixed", "Horizontal", "Vertical") var throw_style: int = 0
## Use the final part of each existing cooldown. Zero gives a contact effect only.
@export_range(0.0, 0.2, 0.005, "suffix:s") var flight_seconds := 0.165
@export_range(0.5, 2.0, 0.05) var knife_size := 0.65
@export_group("Enemy reaction")
@export_range(0.0, 0.25, 0.005, "suffix:s") var flash_seconds := 0.075
@export_range(0.0, 2.0, 0.05) var recoil := 1.0
@export var break_on_kill := true
@export_group("Sound")
@export var use_throw_sounds := true
@export_range(-30.0, 6.0, 0.5, "suffix:dB") var throw_volume_db := 0.0
@export var use_impact_sounds := true

@onready var _attack := get_parent() as Node3D
@onready var _timer := get_node_or_null("../Timer") as Timer
@onready var _audio := get_node_or_null("../HitSound") as AudioStreamPlayer3D
@onready var _air: AudioStreamPlayer3D = $ReleaseSound
var _poses: Array[Animation] = []
var _actor: Node3D
var _relay: Node
var _cast_ready := false
var _winding := false
var _held: Blade
var _aim: Node3D
var _hand: Skeleton3D
var _grip := -1
var _old_shards := false
var _old_stream: AudioStream
var _flash: StandardMaterial3D
var _shapes: Array[ArrayMesh] = []
var _cache: Dictionary = {}
var _flights: Array[Blade] = []
var _marks: Array[Node3D] = []
var _launch := Vector3.ZERO
var _primed := false
var _duration := 0.0
var _tap := 0
var _sequence := 0
var _breaks: Array[Shatter] = []

func _ready() -> void:
	# All descendants live in world space, even as the player moves or turns.
	top_level = true
	global_transform = Transform3D.IDENTITY
	process_priority = 10
	_relay = get_node_or_null("../VesselAttack")
	if _relay and "visual_path" in _relay:
		var path: NodePath = _relay.get("visual_path")
		_actor = _relay.get_node_or_null(path) as Node3D
	if not _actor:
		_actor = get_node_or_null("../../Pivot/Thief") as Node3D
	if _actor:
		_cast_ready = (_relay != null and _relay.has_method("can_prime")
				and _actor.has_method("_layer") and _actor.has_method("_attack_speed")
				and "right_hand" in _actor and "windup" in _actor and "action" in _actor
				and "overlay" in _actor and "age" in _actor and "anticipates" in _actor)
		if "show_shards" in _actor:
			_old_shards = bool(_actor.get("show_shards"))
			_actor.set("show_shards", false)
		_hand = _skeleton(_actor)
		if _hand:
			_grip = _hand.find_bone(&"Grip_R")
			var animator := _actor.get_node_or_null("AnimationPlayer") as AnimationPlayer
			if _cast_ready and animator and animator.has_animation("Cast"):
				var cast := animator.get_animation("Cast")
				_poses.append(Poses.make(_hand, cast, false))
				_poses.append(Poses.make(_hand, cast, true))
	if _audio:
		_old_stream = _audio.stream
		_air.bus = _audio.bus
		_air.unit_size = _audio.unit_size
		_air.max_distance = _audio.max_distance
		_air.attenuation_model = _audio.attenuation_model
	_shapes = KnifeArt.build()
	_flash = StandardMaterial3D.new()
	_flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash.albedo_color = Color(1.0, 0.925, 0.735, 0.64)
	_flash.render_priority = 1

func _exit_tree() -> void:
	if is_instance_valid(_actor) and "show_shards" in _actor:
		_actor.set("show_shards", _old_shards)
	if is_instance_valid(_audio) and (_audio.stream in TAPS or _audio.stream == CRACK):
		_audio.stream = _old_stream

func _skeleton(actor: Node3D) -> Skeleton3D:
	# Fast, tank and boss scenes hide the inherited enemy rig.
	for node: Node in actor.find_children("*", "Skeleton3D", true, false):
		var rig := node as Skeleton3D
		if rig.is_visible_in_tree():
			return rig
	return null

func _wrist() -> Vector3:
	if is_instance_valid(_hand) and _grip >= 0:
		return _hand.global_transform * _hand.get_bone_global_pose(_grip).origin
	return _attack.global_position + Vector3.UP * 1.05

func _contact(mark: Node3D, rig: Skeleton3D) -> Vector3:
	if rig:
		var bone := rig.find_bone(&"Torso")
		if bone >= 0:
			var middle := rig.global_transform * rig.get_bone_global_pose(bone).origin
			var depth := clampf((middle.y - mark.global_position.y) * 0.226, 0.16, 0.53)
			return middle - _wrist().direction_to(middle) * depth
	return mark.global_position + Vector3.UP * 0.85

func _upright(slot: int) -> bool:
	if throw_style != 0:
		return throw_style == 2
	return (int(MIX[_sequence % MIX.size()]) + slot) % 2 == 1

func _throw_sound() -> void:
	if not use_throw_sounds or _flights.is_empty():
		return
	# One release sound for the entire hand motion. Land uses the existing HitSound.
	_air.global_position = _launch
	_air.volume_db = throw_volume_db + (_audio.volume_db if _audio else 0.0)
	_air.stream = AIR[int(_flights[0].upright)]
	_air.pitch_scale = maxf(1.0, 0.142 / maxf(0.082, _duration)) * (0.972 + 0.022 * ((_sequence * 3) % 4))
	_air.play()

func _new_knife(slot: int = 0) -> Blade:
	var knife := Blade.new()
	add_child(knife)
	var cant := 0.024 * float((_sequence * 5 + slot * 3) % 7 - 3)
	knife.setup(_shapes, knife_size, _upright(slot), cant)
	return knife

func _stow() -> void:
	if is_instance_valid(_held):
		_held.hide()
		_held.queue_free()
	_held = null
	_aim = null

func _clear_preview() -> void:
	_stow()
	for knife: Blade in _flights:
		knife.hide()
		knife.queue_free()
	_flights.clear()
	_marks.clear()
	_primed = false

func _nearest(count: int) -> Array[Node3D]:
	var marks: Array[Node3D] = []
	if count <= 0:
		return marks
	var radius := float(_attack.get("attack_range"))
	var start := _attack.global_position
	# One bounded nearest-neighbor pass for artwork. The gameplay list is never edited.
	for node: Node in get_tree().get_nodes_in_group(&"enemies"):
		var unit := node as Node3D
		if not unit or unit.is_queued_for_deletion():
			continue
		var d := start.distance_squared_to(unit.global_position)
		if d >= radius * radius:
			continue
		var slot := 0
		while slot < marks.size() and start.distance_squared_to(marks[slot].global_position) <= d:
			slot += 1
		if slot < count:
			marks.insert(slot, unit)
			if marks.size() > count:
				marks.pop_back()
	return marks

func _prime(duration: float) -> void:
	_duration = duration
	_launch = _wrist()
	var count := mini(MAX_FLIGHTS, int(_attack.get("targets")))
	_marks = _nearest(count)
	_primed = not _marks.is_empty()
	for unit: Node3D in _marks:
		if is_instance_valid(_held):
			_flights.append(_held)
			_held = null
		else:
			_flights.append(_new_knife(_flights.size()))
		if break_on_kill:
			Shatter.prepare(_skeleton(unit), _cache)
	_stow()
	_throw_sound()

func _wind_up(left: float, lead: float) -> void:
	# The red-scarf Thief normally reaches the Cast release pose ON timeout.
	# Start that visual layer early, then hold its release key through the flight.
	# The original fire() call handles follow-through, equipment and late targets.
	if not _cast_ready or not is_instance_valid(_actor) or not is_instance_valid(_relay):
		return
	if (lead <= 0.0 or left <= 0.0 or _timer.paused or _timer.is_stopped()
			or int(_actor.get("right_hand")) != 0 or _actor.get("action") != ""
			or not bool(_actor.get("anticipates"))):
		_winding = false
		return
	const RELEASE := 0.1333
	var speed := float(_actor.call("_attack_speed", "Cast"))
	if _timer.wait_time > 0.47:
		speed *= 0.78
	var elapsed := RELEASE - (left - lead) * speed
	if elapsed < 0.0:
		_winding = false
		return
	if not _winding:
		if left <= lead or int(_attack.get("targets")) < 1 or not bool(_relay.call("can_prime")):
			return
		var nearby := _nearest(1)
		if nearby.is_empty():
			return
		_aim = nearby[0]
		_held = _new_knife()
		_actor.call("_layer", "Cast", elapsed, speed)
		if not _poses.is_empty():
			_actor.set("overlay", _poses[int(_held.upright)])
		_winding = true
	var clip := _actor.get("overlay") as Animation
	if clip and clip.resource_name == "Cast":
		_actor.set("windup", true)
		var follow := minf(0.068, maxf(0.0, lead - left) * 0.47)
		_actor.set("age", minf(float(_actor.get("age")), RELEASE + follow))
		if is_instance_valid(_held) and is_instance_valid(_aim) and _aim.is_inside_tree() and not _aim.is_queued_for_deletion():
			_held.hold(_wrist(), _actor.global_basis.orthonormalized(), clampf(elapsed / RELEASE, 0.0, 1.0))
		elif _held:
			_stow()
	elif _held:
		_stow()

func _process(delta: float) -> void:
	if not _timer or not _attack or not "targets" in _attack or not "attack_range" in _attack:
		return
	var lead := minf(flight_seconds, _timer.wait_time * 0.54)
	var left := _timer.time_left
	if is_instance_valid(_actor) and "action" in _actor and _actor.get("action") == "Death":
		_winding = false
		if _held or _primed:
			_clear_preview()
		return
	_wind_up(left, lead)
	if not _winding and _held:
		_stow()
	if lead <= 0.0 or _timer.is_stopped() or _timer.paused or left > lead or left <= 0.0:
		if _primed:
			_clear_preview()
		return
	if not _primed:
		# An enemy may first enter range during the flight window.
		_prime(minf(lead, left + delta))
		if not _primed:
			return
	var progress := clampf(1.0 - left / maxf(_duration, 0.001), 0.0, 1.0)
	var radius := float(_attack.get("attack_range"))
	for i: int in _marks.size():
		var unit := _marks[i]
		if not is_instance_valid(unit) or unit.is_queued_for_deletion() or not unit.is_inside_tree():
			_flights[i].hide()
			continue
		if _attack.global_position.distance_squared_to(unit.global_position) >= radius * radius:
			_flights[i].hide()
			continue
		_flights[i].show()
		_flights[i].fly(_launch, _contact(unit, _skeleton(unit)), progress)

func _pieces(rig: Skeleton3D, away: Vector3, phase: float) -> void:
	for i: int in range(_breaks.size() - 1, -1, -1):
		if not is_instance_valid(_breaks[i]) or _breaks[i].is_queued_for_deletion():
			_breaks.remove_at(i)
	if _breaks.size() >= MAX_SHATTERS:
		return
	var broken := Shatter.new()
	add_child(broken)
	broken.scatter(rig, _cache, away, phase)
	_breaks.append(broken)

func land(victims: Array, count: int) -> void:
	# The caller has applied damage synchronously. queue_free() leaves one frame
	# to copy a lethal pose. Never wait here and never call take_damage again.
	# Continue the same release after VesselAttack.fire() resets the default Cast.
	if _winding and not _poses.is_empty() and is_instance_valid(_actor) and _actor.get("action") == "":
		var current := _actor.get("overlay") as Animation
		if current and current.resource_name == "Cast":
			_actor.set("overlay", _poses[int(_upright(0))])
			_actor.set("age", 0.1333 + minf(0.068, _duration * 0.47))
	var flying := _flights.duplicate()
	var forecast := _marks.duplicate()
	_flights.clear()
	_marks.clear()
	_primed = false
	_winding = false
	_stow()
	var lethal := false
	var wrist := _wrist()
	for i: int in mini(count, victims.size()):
		if not is_instance_valid(victims[i]):
			continue
		var unit := victims[i] as Node3D
		if not unit or not unit.is_inside_tree():
			continue
		var dead := unit.is_queued_for_deletion() or ("health" in unit and int(unit.get("health")) <= 0)
		lethal = lethal or dead
		var rig := _skeleton(unit)
		var point := _contact(unit, rig)
		var away := unit.global_position - _attack.global_position
		away.y = 0.0
		away = Vector3.FORWARD if away.is_zero_approx() else away.normalized()
		var phase := float((_sequence + i * 3) % 7 - 3) * 0.105
		if i < MAX_FLIGHTS:
			var incoming := wrist.direction_to(point)
			var slot := forecast.find(unit)
			var blade: Blade
			if slot >= 0:
				blade = flying[slot]
				flying.remove_at(slot)
				forecast.remove_at(slot)
				blade.show()
			else:
				blade = _new_knife(i)
			blade.strike(point, away if incoming.is_zero_approx() else incoming, _shapes, phase, dead)
		if not rig:
			continue
		if dead:
			if break_on_kill:
				_pieces(rig, away, phase)
		elif recoil > 0.0 or flash_seconds > 0.0:
			var reaction := rig.get_node_or_null("BladeFlinch") as Flinch
			if not reaction:
				reaction = Flinch.new()
				reaction.name = "BladeFlinch"
				rig.add_child(reaction)
			reaction.play(away, _flash, flash_seconds, recoil)
	for unused: Blade in flying:
		unused.hide()
		unused.queue_free()
	_sequence += 1
	if _audio and use_impact_sounds and count > 0:
		_audio.stream = CRACK if lethal else TAPS[_tap]
		if not lethal:
			_tap = (_tap + 1) % TAPS.size()
	elif _audio and not use_impact_sounds and (_audio.stream in TAPS or _audio.stream == CRACK):
		_audio.stream = _old_stream
