class_name Player
extends CharacterBody3D


# How fast the player moves in meters per second.
@export var speed: float = 9.0
# The downward acceleration when in the air, in meters per second squared.
@export var fall_acceleration: float = 75.0
# Vertical impulse applied to the character upon jumping in meters per second.
@export var jump_impulse: float = 20.0
@export var sensitivity: float = 0.003
@export var max_health: int = 100
@export var contact_damage: int = 10
@onready var health: int = max_health
@onready var hurtbox: Area3D = $Hurtbox
@onready var invuln_timer: Timer = $Hurtbox/InvulnTimer

@export var pickup_range: float = 6.0

signal health_changed(current: int, maximum: int)
signal died

var target_velocity: Vector3 = Vector3.ZERO

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _enter_tree() -> void:
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		rotate_y(-motion.relative.x * sensitivity)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	var direction: Vector3 = Vector3.ZERO
	_check_contact()

	if Input.is_action_pressed("move_right"):
		direction.x += 1
	if Input.is_action_pressed("move_left"):
		direction.x -= 1
	if Input.is_action_pressed("move_back"):
		direction.z += 1
	if Input.is_action_pressed("move_forward"):
		direction.z -= 1
		
	if direction != Vector3.ZERO:
		direction = direction.normalized()
		direction = direction.rotated(Vector3.UP, rotation.y)
		# Setting the basis property will affect the rotation of the node.

	# Ground Velocity
	target_velocity.x = direction.x * speed
	target_velocity.z = direction.z * speed

	# Vertical Velocity
	if not is_on_floor(): # If in the air, fall towards the floor. Literally gravity
		target_velocity.y = target_velocity.y - (fall_acceleration * delta)
	# Jumping.
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		target_velocity.y = jump_impulse
		
	# Moving the Character
	velocity = target_velocity
	move_and_slide()
	
func _check_contact() -> void:
	if not invuln_timer.is_stopped():
		return
	for body in hurtbox.get_overlapping_bodies():
		if body is Enemy: 
			take_damage(contact_damage)
			return


func take_damage(amount: int) -> void:
	health = maxi(0, health - amount)                # subtract, but never go below 0 (maxi)
	health_changed.emit(health, max_health)
	print("health: ", health)     # temporary, no UI until M4
	invuln_timer.start()        # begin the cooldown
	if health == 0:
		died.emit()


signal xp_changed(current: int, needed: int, level: int)
signal leveled_up(level: int)

var xp: int = 0
var level: int = 1
var xp_needed: int = 5


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_needed:
		xp -= xp_needed                # spend the XP this level cost
		level += 1
		xp_needed = 5 + level * 3        # your XP curve: the next level costs more
		leveled_up.emit(level)
	xp_changed.emit(xp, xp_needed, level)

@onready var auto_attack: AutoAttack = $AutoAttack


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
	var total: int = xp_needed - xp
	for k in range(1, count):
		total += 5 + (level + k) * 3
	return total
