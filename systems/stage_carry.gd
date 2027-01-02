extends Node

var previous_result: Dictionary = {}
var active := false
var _applied_player := false
var _applied_relics := false
var _applied_power := false
var damage := 10
var has_crescent := false
var crescent_damage := 0
var crescent_cooldown := 0.0
var attack_interval := 0.48
var move_speed := 9.0
var max_health := 100
var health := 100
var pickup_range := 6.0
var attack_range := 8.0
var targets := 1
var level := 1
var xp := 0
var xp_needed := 5
var relic_ranks: Array[int] = []
var keeper_power := 0
var unlocks = preload("res://systems/unlocks.gd").new()
var selected_character := 0
var jump_speed := 15.6

func capture(player: Player, relics: Node) -> void:
	active = true
	_applied_player = false
	_applied_relics = false
	_applied_power = false
	damage = player.auto_attack.damage
	has_crescent = player.crescent.equipped
	crescent_damage = player.crescent.damage
	crescent_cooldown = player.crescent.cooldown
	attack_interval = player.auto_attack.timer.wait_time
	move_speed = player.speed
	jump_speed = player.jump_impulse
	max_health = player.max_health
	health = player.health
	pickup_range = player.pickup_range
	attack_range = player.auto_attack.attack_range
	targets = player.auto_attack.targets
	level = player.level
	xp = player.xp
	xp_needed = player.xp_needed
	var effects = relics.get_node_or_null("Effects") if relics else null
	relic_ranks.clear()
	if effects:
		relic_ranks.assign(effects.ranks)
	var power = player.get_node_or_null("KeeperPower")
	keeper_power = int(power.equipped_power) if power else 0

func apply_player(player: Player) -> void:
	if not active:
		apply_character_profile(player)
		return
	if _applied_player:
		return
	player.auto_attack.damage = damage
	player.crescent.equipped = has_crescent
	player.crescent.damage = crescent_damage
	player.crescent.cooldown = crescent_cooldown
	player.auto_attack.timer.wait_time = attack_interval
	player.speed = move_speed
	player.jump_impulse = jump_speed
	player.max_health = max_health
	player.health = mini(health, max_health)
	player.pickup_range = pickup_range
	player.auto_attack.attack_range = attack_range
	player.auto_attack.targets = targets
	player.level = level
	player.xp = xp
	player.xp_needed = xp_needed
	player.health_changed.emit(player.health, player.max_health)
	player.xp_changed.emit(player.xp, player.xp_needed, player.level)
	_applied_player = true
	_finish_if_ready()

func apply_relics(effects: Node) -> void:
	if not active or _applied_relics:
		return
	for id in relic_ranks.size():
		for rank in range(relic_ranks[id]):
			effects.equip(id)
	_applied_relics = true
	_finish_if_ready()

func apply_power(power: Node) -> void:
	if not active or _applied_power:
		return
	if keeper_power > 0:
		power.equip_power(keeper_power)
	_applied_power = true
	_finish_if_ready()

func _finish_if_ready() -> void:
	if _applied_player and _applied_relics and _applied_power:
		active = false

func select_character(id: int) -> void:
	selected_character = id if id == 1 or (id == 2 and unlocks.lookout) else 0

func apply_character_profile(player: Player) -> void:
	if selected_character == 2 and unlocks.lookout:
		player.auto_attack.attack_range += 4.0
		player.auto_attack.timer.wait_time *= 1.25
		return
	if selected_character != 1:
		return
	player.speed = 11.5
	player.jump_impulse = 17.4
	player.max_health = 85
	player.health = 85
	player.auto_attack.damage = 8
	player.auto_attack.attack_range = 9.0
	player.health_changed.emit(player.health, player.max_health)
