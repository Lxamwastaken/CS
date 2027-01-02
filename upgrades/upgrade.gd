class_name Upgrade
extends Resource

enum Stat { DAMAGE, ATTACK_SPEED, MOVE_SPEED, MAX_HEALTH, PICKUP_RANGE, ATTACK_RANGE, TARGET,
	CRESCENT_DAMAGE, CRESCENT_COOLDOWN }
enum Mode { ADD, MULTIPLY }

@export var display_name: String = ""
@export var illustration: Texture2D
@export_multiline var description: String = ""
@export var stat: Stat = Stat.DAMAGE
@export var mode: Mode = Mode.ADD
@export var amount: float = 0.0
