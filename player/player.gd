class_name Player
extends CharacterBody3D

const JUMP_BUFFER := 0.12
const FLOOR_GRACE := 0.08
const SLIDE_TIME := 0.35
const MAX_TRAVERSAL_SPEED := 31.0
const WALL_JUMP_COOLDOWN := 0.16
const BUNNY_HOP_BOOST := 1.12
const RECOVERY_DELAY := 5.0
const RECOVERY_RATE := 2
const SlidePose := preload("res://player/slide_pose.gd")

@export var speed: float = 9.0
@export var fall_acceleration: float = 62.0
@export var jump_impulse: float = 15.6
@export var slide_multiplier: float = 1.6
@export var sensitivity: float = 0.003
@export var max_health: int = 100
@export var contact_damage: int = 10
@export var pickup_range: float = 6.0
@export var quick_start := false

@onready var health: int = max_health
@onready var hurtbox: Area3D = $Hurtbox
@onready var invuln_timer: Timer = $Hurtbox/InvulnTimer
@onready var pivot: Node3D = $Pivot
@onready var thief: Node3D = $Pivot/Thief
@onready var auto_attack: AutoAttack = $AutoAttack
@onready var pickup: AudioStreamPlayer = $Pickup
@onready var _run := get_tree().get_first_node_in_group(&"run_manager") as RunManager

signal health_changed(current: int, maximum: int)
signal died

var view_yaw := 0.0
var sliding := false
var _slide_left := 0.0
var _slide_buffer := 0.0
var _jump_buffer := 0.0
var _floor_grace := 0.0
var _slide_direction := Vector3.ZERO
var _bank_speed := 0.0
var _slide_launch_speed := 0.0
var _wall_jump_cooldown := 0.0
var _wall_lock_normal := Vector3.ZERO
var _default_floor_snap := 0.0
var recovering := false
var _recovery_time := 0.0

func _ready() -> void:
	add_child(SlidePose.new())
	_default_floor_snap = floor_snap_length
	xp_needed = level_cost(level)
	if quick_start:
		auto_attack.timer.wait_time = 0.40
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _enter_tree() -> void:
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		view_yaw = wrapf(view_yaw - event.screen_relative.x * sensitivity, -PI, PI)

func _physics_process(delta: float) -> void:
	_check_contact()
	if health <= 0:
		return
	_recover(delta)
	if is_on_floor() and velocity.y <= 0.0:
		floor_snap_length = _default_floor_snap
	_wall_jump_cooldown = maxf(0.0, _wall_jump_cooldown - delta)
	var axes := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish := Vector3(axes.x, 0.0, axes.y).rotated(Vector3.UP, view_yaw)
	var planar := Vector3(velocity.x, 0.0, velocity.z)
	_jump_buffer = JUMP_BUFFER if Input.is_action_just_pressed("jump") else _jump_buffer - delta
	_slide_buffer = JUMP_BUFFER if Input.is_action_just_pressed("slide") else _slide_buffer - delta
	_floor_grace = FLOOR_GRACE if is_on_floor() else _floor_grace - delta

	var slope := get_floor_normal() if is_on_floor() else Vector3.UP
	var carve := Input.is_action_pressed("slide") and slope.dot(wish) > 0.10
	if is_on_floor() and (_slide_buffer > 0.0 or carve) and not sliding and not wish.is_zero_approx():
		_slide_buffer = 0.0
		_slide_left = SLIDE_TIME
		_bank_speed = maxf(0.0, planar.dot(wish)) if carve else 0.0
		_slide_launch_speed = planar.length()
		_slide_direction = wish.normalized()
		sliding = true

	if sliding:
		var carried_speed := planar.length()
		_slide_launch_speed = maxf(_slide_launch_speed, maxf(carried_speed, _bank_speed))
		# A small amount of steering, with no invulnerability or stacking speed.
		_slide_direction = _slide_direction.move_toward(wish, 2.5 * delta).normalized()
		var drive := lerpf(1.04, slide_multiplier, _slide_left / SLIDE_TIME)
		var descent := slope.dot(_slide_direction)
		if carve and descent > 0.10:
			# Hold speed briefly over the lip so the last jump input still counts.
			_slide_left = maxf(_slide_left, 0.19)
			_bank_speed = minf(speed * 2.25, maxf(_bank_speed, speed * drive) + 56.0 * descent * delta)
		# Releasing Shift and pressing jump together should spend the bank on takeoff.
		elif _jump_buffer <= 0.0 and (descent < -0.05 or not Input.is_action_pressed("slide")):
			_bank_speed = 0.0
		if _jump_buffer > 0.0:
			_bank_speed = maxf(_bank_speed, carried_speed)
		planar = _slide_direction * maxf(speed * drive, _bank_speed)
		_slide_left -= delta
		sliding = _slide_left > 0.0 and is_on_floor()
	elif is_on_floor():
		var acceleration := 118.0 if planar.dot(wish) >= 0.0 else 175.0
		if _jump_buffer > 0.0 and planar.length() >= speed * 0.98:
			# A clean landing jump rewards the timing with a small, capped burst.
			planar = _steer_air(planar, wish, delta) * BUNNY_HOP_BOOST
		else:
			planar = planar.move_toward(wish * speed, acceleration * delta)
	else:
		planar = _steer_air(planar, wish, delta)
	if _jump_buffer > 0.0 and _slide_launch_speed > 0.0:
		planar = _slide_direction * maxf(planar.length(), _slide_launch_speed)

	var wall_jumped := false
	if _jump_buffer > 0.0 and is_on_wall() and _wall_jump_cooldown <= 0.0:
		var normal := get_wall_normal()
		if not is_on_floor() and normal.y < 0.7 and (_wall_lock_normal.is_zero_approx() or normal.dot(_wall_lock_normal) < 0.75):
			var tangent := planar - normal * planar.dot(normal)
			planar = (normal * maxf(speed * 1.15, 10.0) + tangent).limit_length(MAX_TRAVERSAL_SPEED)
			velocity.y = jump_impulse * 0.92
			_jump_buffer = 0.0
			_wall_jump_cooldown = WALL_JUMP_COOLDOWN
			_wall_lock_normal = normal
			wall_jumped = true
			floor_snap_length = 0.0
	if not is_on_wall():
		_wall_lock_normal = Vector3.ZERO

	if not wall_jumped and _jump_buffer > 0.0 and (_floor_grace > 0.0 or _slide_left > 0.0 or _bank_speed > 0.0):
		_jump_buffer = 0.0
		_floor_grace = 0.0
		velocity.y = jump_impulse
		sliding = false
		_slide_launch_speed = 0.0
	elif not is_on_floor() and not wall_jumped:
		var rising := velocity.y > 0.0 and Input.is_action_pressed("jump")
		velocity.y -= (43.0 if rising else fall_acceleration) * delta

	# One cap applies to sprinting, slides, hops, wall jumps and Swift Feet.
	planar = planar.limit_length(MAX_TRAVERSAL_SPEED)
	velocity.x = planar.x
	velocity.z = planar.z
	move_and_slide()
	_face_throw(delta)

func _steer_air(planar: Vector3, wish: Vector3, delta: float) -> Vector3:
	if wish.is_zero_approx():
		return planar.move_toward(Vector3.ZERO, 1.8 * delta)
	var pace := maxf(speed, planar.length() - 2.4 * delta)
	return planar.move_toward(wish * pace, 42.0 * delta)

func _face_throw(delta: float) -> void:
	# The throwing shoulder tracks a target independently of the camera.
	var facing := view_yaw
	var mark := auto_attack.focus
	if sliding:
		facing = atan2(-_slide_direction.x, -_slide_direction.z)
	elif is_instance_valid(mark) and not mark.is_queued_for_deletion():
		var aim := mark.global_position - global_position
		if aim.x * aim.x + aim.z * aim.z > 0.36:
			facing = atan2(-aim.x, -aim.z)
	pivot.rotation.y = rotate_toward(pivot.rotation.y, facing, 17.0 * delta)

func _check_contact() -> void:
	if not invuln_timer.is_stopped():
		return
	for body in hurtbox.get_overlapping_bodies():
		if body is Enemy and not body.is_queued_for_deletion():
			take_damage(contact_damage)
			return


func _recover(delta: float) -> void:
	if health >= max_health or (_run and not _run.running):
		return
	_recovery_time += delta
	# Keep partial points between ticks. Ignore rounding noise at whole HP.
	var points := floori(_recovery_time * RECOVERY_RATE + 0.000001)
	if points <= 0:
		return
	_recovery_time -= float(points) / RECOVERY_RATE
	health = mini(max_health, health + points)
	recovering = health < max_health
	health_changed.emit(health, max_health)


func take_damage(amount: int) -> void:
	if amount <= 0 or health <= 0 or (_run and not _run.running):
		return
	_recovery_time = -RECOVERY_DELAY
	recovering = false
	health = maxi(0, health - amount)                # subtract, but never go below 0 (maxi)
	health_changed.emit(health, max_health)
	invuln_timer.start()        # begin the cooldown
	if health == 0:
		if _run:
			_run.running = false
		died.emit()


signal xp_changed(current: int, needed: int, level: int)
signal leveled_up(level: int)

var xp: int = 0
var level: int = 1
var xp_needed: int = 5


func level_cost(from_level: int) -> int:
	if not quick_start:
		return 5 if from_level == 1 else 5 + 3 * from_level
	# First picks cost 3, 4 and 5 jade. Slow down as the build comes online
	# so the dense late waves don't interrupt play every few seconds.
	return 2 + from_level + maxi(0, from_level - 10) + 4 * maxi(0, from_level - 20)

func add_xp(amount: int) -> void:
	if health <= 0 or (_run and not _run.running):
		return
	pickup.pitch_scale = 1.06 + 0.24 * float(xp) / xp_needed
	pickup.play()
	xp += amount
	while xp >= xp_needed:
		xp -= xp_needed                # spend the XP this level cost
		level += 1
		xp_needed = level_cost(level)
		leveled_up.emit(level)
	xp_changed.emit(xp, xp_needed, level)



func _apply_to(current: float, upgrade: Upgrade) -> float:
	if upgrade.mode == Upgrade.Mode.ADD:
		return current + upgrade.amount
	return current * upgrade.amount                          # the multiply case


func apply_upgrade(upgrade: Upgrade) -> void:
	match upgrade.stat:
		Upgrade.Stat.DAMAGE:
			auto_attack.damage = int(_apply_to(auto_attack.damage, upgrade))
		Upgrade.Stat.ATTACK_SPEED:
			auto_attack.timer.wait_time = _apply_to(auto_attack.timer.wait_time, upgrade)
		Upgrade.Stat.MOVE_SPEED:
			speed = _apply_to(speed, upgrade)
		Upgrade.Stat.MAX_HEALTH:
			var old_max: int = max_health
			max_health = int(_apply_to(max_health, upgrade))
			health += max_health - old_max
			health_changed.emit(health, max_health)
		Upgrade.Stat.PICKUP_RANGE:
			pickup_range = _apply_to(pickup_range, upgrade)                         # same pattern as move speed
		Upgrade.Stat.ATTACK_RANGE:
			auto_attack.attack_range = _apply_to(auto_attack.attack_range, upgrade)  
		Upgrade.Stat.TARGET:
			auto_attack.targets = int(_apply_to(auto_attack.targets, upgrade))

func xp_for_levels(count: int) -> int:
	if count <= 0:
		return 0
	# Award complete levels without spending progress from other drops.
	var total: int = xp_needed
	for k in range(1, count):
		total += level_cost(level + k)
	return total
