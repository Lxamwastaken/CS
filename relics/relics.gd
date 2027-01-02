extends Node3D
## Timed gold chests and two visitor drops share the same run-local inventory.
const Relic := preload("res://relics/relic.gd")
const Effects := preload("res://relics/effects.gd")
const Choices := preload("res://ui/level_up.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
const Shrines := preload("res://traversal/shrines/shrines.gd")
const SITES := [Vector2(-3, 22), Vector2(16, -1), Vector2(-16, -20),
		Vector2(14, 17), Vector2(-11, 3), Vector2(18, -14)]
const ELITE_TIMES := [120, 300]
const PRICE := 40
const REACH := 2.7

## One position per region per run. The first region supplies the opening chest.
## The original courts fall back to their six fixed sites.
@export var regions: Array[PackedVector2Array] = []
@export var opening_chest := false

@onready var shrines := get_node_or_null("../Shrines") as Shrines
@onready var run: RunManager = $"../RunManager"
@onready var player: Player = $"../Player"
@onready var choices: Choices = $"../level_up"
@onready var course := get_tree().get_first_node_in_group(&"course") as HighRoad
@onready var effects: Effects = $Effects
@onready var prompt: Label = $Guide/Nearest
@onready var inventory: HBoxContainer = $Guide/Inventory
var chests: Array[MeshInstance3D] = []
# Only timed Gold Crest coffins have a shop inventory. Opening and earned drops stay free.
var _shops: Dictionary[MeshInstance3D, int] = {}
var _sites: Array[Vector2] = []
var _due := 60.0
var _drops := 0
# Seeded routes isolate site order from the relic hand and combat RNG.
var site_rng: RandomNumberGenerator
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	choices.relic_picked.connect(_equip)
	if shrines:
		shrines.coffin_unlocked.connect(_spawn)
	run.run_won.connect(prompt.hide)
	player.died.connect(prompt.hide)
	_sites = _layout(RandomNumberGenerator.new())
	if opening_chest and not _sites.is_empty():
		_place(0, true)
	var carry = get_node_or_null("/root/StageCarry")
	if carry:
		carry.apply_relics(effects)
		_refresh_inventory()

func _layout(rng: RandomNumberGenerator) -> Array[Vector2]:
	var points: Array[Vector2] = []
	if regions.is_empty():
		points.assign(SITES)
	else:
		for region in regions:
			points.append(region[rng.randi_range(0, region.size() - 1)])
	return points

func _place(index: int, opening := false) -> void:
	var spot: Vector2 = _sites.pop_at(index)
	_due += 90.0
	var chest := _spawn(Vector3(spot.x, 0, spot.y))
	if run.gold_enabled and not opening:
		_shops[chest] = _sites.size()

func _physics_process(_delta: float) -> void:
	if not run.running or get_tree().paused:
		return
	if not run.frenzy and not _sites.is_empty() and run.elapsed >= _due:
		# Keep site and reward rolls independent of enemy spawns and charm hands.
		var options: Array[int] = []
		for i in _sites.size():
			var site: Vector2 = _sites[i]
			if site.distance_to(Vector2(player.position.x, player.position.z)) >= 10.0:
				options.append(i)
		var picker := site_rng if site_rng else _rng
		var index := 0 if options.is_empty() else options[picker.randi_range(0, options.size() - 1)]
		_place(index)
	if chests.is_empty():
		return
	var nearest := chests[0]
	var distance := INF
	var forward := Vector3.FORWARD.rotated(Vector3.UP, player.view_yaw)
	for chest in chests:
		var d := chest.position.distance_to(player.position)
		if d < distance:
			nearest = chest
			distance = d
		var seal := chest.get_node("Seal") as Node3D
		seal.rotation.y = 1.7 * run.elapsed
		seal.position.y = 1.46 + 0.12 * sin(run.elapsed * 3.0)
		# Keep the marker out of the chase camera when passing through it.
		var behind := d < 9.0 and forward.dot(chest.position - player.position) < 0.0
		chest.get_node("Beam").visible = d > 4.0 and not behind
		seal.visible = d > REACH and not behind
		var fade := 0.8 * (1.0 - smoothstep(0.8, REACH, d))
		chest.transparency = fade
		(chest.get_node("Lid") as MeshInstance3D).transparency = fade
	prompt.show()
	var paid := _shops.has(nearest)
	if distance <= REACH:
		if not _has_upgrade():
			prompt.text = "All relics at full power"
			return
		prompt.text = "Pallbearer coffin"
		if paid:
			prompt.text = "Relic coffin    /    %d Gold" % PRICE
			if run.gold < PRICE:
				prompt.text = "Relic   /   %d Gold   /   Need %d more" % [PRICE, PRICE - run.gold]
		elif run.gold_enabled:
			prompt.text += "    /    Free"
		var action := "View relics  /  %d Gold" % PRICE if paid else "Open free coffin"
		if paid and run.gold < PRICE:
			action = "Need %d more gold" % (PRICE - run.gold)
		if $"../hud".offer(action, not paid or run.gold >= PRICE):
			_open(nearest)
	else:
		var offset := (nearest.position - player.position).rotated(Vector3.UP, -player.view_yaw)
		var bearing := posmod(roundi(atan2(offset.x, -offset.z) / (PI * 0.25)), 8)
		prompt.text = "Coffin    /    %d m %s" % [ceili(distance), Shrines.DIRECTIONS[bearing]]
		if paid:
			prompt.text += "    /    %d Gold" % PRICE

func _spawn(at: Vector3) -> MeshInstance3D:
	var chest := effects.art.chest()
	add_child(chest)
	at.y = course.height_at(at) if course else 0.0
	chest.position = at
	chest.rotation.y = atan2(-at.x, -at.z)
	chest.reset_physics_interpolation()
	chests.append(chest)
	return chest

func on_enemy_defeated(enemy: Enemy) -> void:
	if not run.running:
		return
	if effects.ranks[Relic.CHAIN]:
		effects.blasts.append(enemy.global_position)
	if run.frenzy or _drops >= ELITE_TIMES.size() or run.elapsed < ELITE_TIMES[_drops]:
		return
	if not enemy is Visitor or enemy.get_parent() != $"../Spawner":
		return
	var spot := Vector2(enemy.global_position.x, enemy.global_position.z)
	# Do not let the shared E key offer two different rewards at one location.
	if shrines:
		for point: Vector2 in shrines.altar_sites + shrines.cache_sites:
			if spot.distance_to(point) < 7.0:
				return
	for point: Vector2 in _sites:
		if spot.distance_to(point) < 4.0:
			return
	for chest in chests:
		if enemy.global_position.distance_to(chest.position) < 4.0:
			return
	_drops += 1
	_spawn(enemy.global_position)

func _has_upgrade() -> bool:
	for id in effects.ranks.size():
		if Relic.can_upgrade(id, effects.ranks):
			return true
	return false

func _open(chest: MeshInstance3D) -> void:
	if not chests.has(chest) or not run.running or choices.visible:
		return
	if _shops.has(chest):
		if run.gold < PRICE:
			return
		# Rotate the catalogue by site. Reopening cannot reroll an offer.
		var offers: Array[int] = []
		for offset in effects.ranks.size():
			var id := (_shops[chest] + offset) % effects.ranks.size()
			if Relic.can_upgrade(id, effects.ranks):
				offers.append(id)
			if offers.size() == 3:
				break
		if not offers.is_empty():
			choices.offer_relics(offers, effects.ranks, PRICE, _buy.bind(chest))
		return
	var pool: Array[int] = []
	for id in effects.ranks.size():
		if Relic.can_upgrade(id, effects.ranks):
			pool.append(id)
	if pool.is_empty():
		return
	var hand: Array[int] = []
	for i in mini(3, pool.size()):
		hand.append(pool.pop_at(_rng.randi_range(0, pool.size() - 1)))
	_consume(chest)
	choices.offer_relics(hand, effects.ranks)

func _buy(chest: MeshInstance3D) -> bool:
	if not _shops.has(chest) or not run.try_spend_gold(PRICE):
		return false
	_shops.erase(chest)
	_consume(chest)
	return true

func _consume(chest: MeshInstance3D) -> void:
	chests.erase(chest)
	prompt.hide()
	chest.queue_free()

func _equip(id: int) -> void:
	effects.equip(id)
	_refresh_inventory()

func _refresh_inventory() -> void:
	for child in inventory.get_children():
		inventory.remove_child(child)
		child.queue_free()
	for slot in effects.ranks.size():
		var rank := effects.ranks[slot]
		if not rank:
			continue
		var icon := TextureRect.new()
		icon.texture = Relic.icon(slot)
		icon.custom_minimum_size = Vector2(76, 66)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.tooltip_text = Relic.NAMES[slot] + "\n" + Relic.describe(slot, effects.ranks)
		inventory.add_child(icon)
		var label := Label.new()
		label.text = Relic.RANKS[rank - 1]
		label.position = Vector2(53, 39)
		label.add_theme_font_size_override("font_size", 18)
		label.add_theme_constant_override("outline_size", 6)
		icon.add_child(label)
