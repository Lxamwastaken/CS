extends "res://enemies/enemy.gd"
## Each visitor is still an Enemy for targeting, hits, shatter, XP and run accounting.
## Its body is off the hurtbox layer. Only the advertised attack can hurt the player.

const WarningMark := preload("res://Pursuit/warning_mark.gd")
const Impact := preload("res://Pursuit/impact.gd")
const BUSY := &"pursuit_attack"
enum Species { SLIPJAW, TOLLMAN, PALLBEARER }
enum State { HUNT, ATTACK, RECOVER }
const ACTIONS: Array[StringName] = [&"Pounce", &"Toll", &"Unseal"]
const RANGE := [6.4, 5.1, 6.8]
const IMPACT := [0.77, 1.12, 0.94]
const REST := [0.86, 1.26, 1.12]
const TAKEOFF := 0.26
const WAVE_TIME := WarningMark.WAVE_TIME
const CLEARANCE := 0.58
const SEALS := [Species.PALLBEARER, Species.SLIPJAW, Species.TOLLMAN]

@export var species: Species
@export var opening_pounce := 0.0
@export_range(0, 500, 1, "or_greater") var opening_hp: int = 0
@export_range(1, 100, 1, "or_greater") var attack_damage: int = 25
@onready var _limit := course.half_extent - 1.75 if course else 28.25
@onready var anim: AnimationPlayer = $Pivot/Model/AnimationPlayer
@onready var cue: AudioStreamPlayer3D = $Cue

var state := State.HUNT
var crowned := false
var attack_tempo := 1.0
var pattern: Species
var _next_seal := 0
var age := 0.0
var origin := Vector3.ZERO
var aim := Vector3.ZERO
var _deployed := false
var _mark: WarningMark
var _fx: Impact
var _sampled := false
var _previous_distance := 0.0
var _duration := 0.0

func _ready() -> void:
	# The spawner already applied its growth curve. Raise only the opening floor.
	# High Road's faster timer can fit one more throw before impact.
	# Give that opening one extra base hit without multiplying late HP.
	var minimum := opening_hp
	if target is Player and (target as Player).quick_start:
		minimum += 10
	max_health = maxi(max_health, minimum)
	super._ready()
	if crowned:
		cue.pitch_scale = attack_tempo
	add_to_group(&"pursuit_visitors")
	died.connect(_cancel)
	# Keep the pose, floor graphics and damage on the same paused physics clock.
	anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	anim.play(&"Advance")
	anim.advance(0.0)

func _deploy(player: Player) -> void:
	# The base spawner has already assigned a valid fallback position.
	# Try to introduce the threat in view, even after a camera turn.
	var camera := get_viewport().get_camera_3d()
	if camera:
		var forward := -camera.global_basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var turn: float = [-0.28, 0.33, -0.19][species]
		for angle: float in [turn, -turn, 0.0, 0.66, -0.66]:
			var spot := player.global_position + forward.rotated(Vector3.UP, angle) * 11.3
			if course and not spot.is_equal_approx(course.inside_rim(spot, 1.75)):
				continue
			if absf(spot.x) <= _limit and absf(spot.z) <= _limit:
				spot.y = 0.02 + (course.height_at(spot) if course else 0.0)
				global_position = spot
				reset_physics_interpolation()
				break
	_deployed = true

func _physics_process(delta: float) -> void:
	if health <= 0 or is_queued_for_deletion():
		return
	if global_position.y < kill_y:
		_cancel()
		_fell_off()
		return
	var player := target as Player
	if not is_instance_valid(player) or not player.is_inside_tree() or player.health <= 0:
		_cancel()
		return
	if not _deployed:
		_deploy(player)
	if _entering(delta):
		return
	var diff := player.global_position - global_position
	diff.y = 0.0
	if state == State.HUNT:
		if diff.length_squared() > 0.0001:
			pivot.look_at(pivot.global_position + diff, Vector3.UP)
		if diff.length() <= maxf(RANGE[species], opening_pounce) and is_on_floor() and not get_tree().has_group(BUSY):
			_start_attack(player)
		else:
			var travel := minf(speed, maxf(diff.length() - 1.1, 0.0) / delta)
			_ground_move(diff.normalized() * travel, delta)
			var loop := &"Advance" if travel > 0.1 else &"Idle"
			if anim.current_animation != loop:
				anim.play(loop, 0.08)
			anim.advance(delta)
			return
	if state == State.ATTACK:
		# Advance pose, warnings, damage and recovery together. Chase speed is unchanged.
		_attack_tick(player, delta * attack_tempo)
	else:
		age += delta * attack_tempo
		anim.advance(delta)
		if age >= REST[species]:
			state = State.HUNT

func _ground_move(planar: Vector3, delta: float) -> void:
	velocity = Vector3(planar.x, -1.0 if is_on_floor() else velocity.y - fall_acceleration * delta, planar.z)
	move_and_slide()

func warning_active() -> bool:
	return state == State.ATTACK and not _sampled

func _start_attack(player: Player) -> void:
	state = State.ATTACK
	age = 0.0
	_sampled = false
	add_to_group(BUSY)
	velocity = Vector3.ZERO
	origin = global_position
	aim = player.global_position
	aim.y = origin.y
	var offset := aim - origin
	_previous_distance = offset.length()
	# The south keeper casts three floor patterns with the same Unseal motion.
	# Only the real Slipjaw moves its body to the marked landing.
	pattern = species
	if crowned and species == Species.PALLBEARER:
		pattern = SEALS[_next_seal]
		_next_seal = (_next_seal + 1) % SEALS.size()
	if species == Species.SLIPJAW:
		# One prediction, then no homing. A reversal or a jump is always possible.
		var lead := Vector3(player.velocity.x, 0, player.velocity.z) * 0.34
		aim = origin + (offset + lead).limit_length(maxf(7.6, opening_pounce))
		# The deployment margin leaves both walls of a corner out of reach.
		# Keep the landing circle inside the court, flush against the wall.
		var edge := course.half_extent - WarningMark.LANDING if course and opening_pounce > 0.0 else _limit
		opening_pounce = 0.0
		aim.x = clampf(aim.x, -edge, edge)
		aim.z = clampf(aim.z, -edge, edge)
		if course:
			aim = course.inside_rim(aim, course.half_extent - edge)
		if origin.distance_squared_to(aim) > 0.001:
			pivot.look_at(pivot.global_position + aim - origin, Vector3.UP)
	elif pattern == Species.PALLBEARER:
		# Offset the fork so one lane covers the old position and the other cuts
		# across the strafe. Its centre gap stays open throughout the strike.
		var side := 1.0 if player.velocity.dot(pivot.global_basis.x) >= 0 else -1.0
		pivot.rotate_y(-side * asin(minf(0.89, WarningMark.LANE_OFFSET / maxf(0.01, offset.length()))))
	_mark = WarningMark.new()
	add_child(_mark)
	_mark.top_level = true
	var centre := aim if pattern == Species.SLIPJAW else origin
	_mark.global_transform = Transform3D(pivot.global_basis, Vector3(centre.x, 0.058, centre.z))
	if course:
		_mark.global_position.y += course.height_at(centre)
	_mark.reset_physics_interpolation()
	_mark.draw_warning(pattern, 0.0, IMPACT[species])
	_fx = Impact.new()
	add_child(_fx)
	_fx.bind_attack(pattern, _mark.global_transform, $Pivot/Model)
	var action := ACTIONS[species]
	_duration = anim.get_animation(action).length
	anim.play(action)
	anim.advance(0.0)
	cue.play()

func _attack_tick(player: Player, delta: float) -> void:
	var before := age
	age += delta
	var beat: float = IMPACT[species]
	anim.advance(delta)
	if species == Species.SLIPJAW and age > TAKEOFF:
		var f := smoothstep(TAKEOFF, beat, age)
		# The animation supplies the height. Only move the body across the floor.
		global_position = origin.lerp(aim, f)
		if course:
			global_position.y = course.height_at(global_position) + 0.02
	_mark.draw_warning(pattern, age, beat)
	var pos := player.global_position
	pos.y = origin.y
	if pattern == Species.TOLLMAN:
		# Sweep the entire interval. A low frame rate cannot skip over a target.
		var now := pos.distance_to(origin)
		if not _sampled and age >= beat and before < beat + WAVE_TIME:
			var old_radius := WarningMark.wave_radius(before - beat)
			var new_radius := WarningMark.wave_radius(age - beat)
			if _previous_distance >= old_radius - WarningMark.BAND and now <= new_radius + WarningMark.BAND:
				_sampled = true
				_hit_if_grounded(player)
		_previous_distance = now
	elif not _sampled and age >= beat:
		_sampled = true
		if pattern == Species.SLIPJAW:
			if pos.distance_to(aim) <= WarningMark.LANDING:
				_hit_if_grounded(player)
		elif WarningMark.in_lane(_mark.to_local(pos)):
			_hit_if_grounded(player)
	_fx.present(age - beat)
	if age >= _duration:
		# The animation ends before the far edge of the wave. Keep the
		# marker and the same hit test alive through that part of recovery.
		if anim.current_animation != &"Idle":
			anim.play(&"Idle", 0.08)
		if pattern == Species.TOLLMAN and age < beat + WAVE_TIME:
			return
		if pattern != Species.TOLLMAN:
			_fx.settle()
			_fx = null
		_cancel()
		state = State.RECOVER
		age = maxf(0.0, age - _duration) if pattern == Species.TOLLMAN else 0.0

func _hit_if_grounded(player: Player) -> void:
	var ground := course.height_at(player.global_position) if course else origin.y
	if player.health > 0 and player.invuln_timer.is_stopped() and player.global_position.y - ground < CLEARANCE:
		_fx.connect_hit(player.global_position, age - IMPACT[species])
		player.take_damage(attack_damage, ["Slipjaw", "Tollman", "Pallbearer"][species])

func _cancel() -> void:
	if is_instance_valid(_fx):
		_fx.hide()
		_fx.queue_free()
		_fx = null
	if is_in_group(BUSY):
		remove_from_group(BUSY)
	if is_instance_valid(_mark):
		_mark.hide()
		_mark.queue_free()
		_mark = null
	if health <= 0 and is_instance_valid(cue):
		cue.stop()
