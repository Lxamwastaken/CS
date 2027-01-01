extends "res://systems/spawner.gd"
## Use the same timer, difficulty scaling, enemy cap and endgame as the regular run.

const CAST: Array[PackedScene] = [
	preload("res://Pursuit/Slipjaw.tscn"),
	preload("res://Pursuit/Tollman.tscn"),
	preload("res://Pursuit/Pallbearer.tscn")
]
const KINDS := ["Slipjaw", "Tollman", "Pallbearer"]
const NORMAL := preload("res://enemies/enemy.tscn")
const TANK := preload("res://enemies/enemy_tank.tscn")
const LONG_POUNCE := preload("res://Pursuit/LongPounce.tscn")

@export var solo_opening := true
@export var first_visitor := 0.0
@export var intro_spacing := 4.25

@export_group("Mixed waves")
## Offer every Nth normal slot to a visitor. Zero keeps all normals.
@export_range(0, 20, 1, "or_greater") var replace_every_nth_normal := 4
## Offer every Nth tank slot to a visitor. Zero keeps all tanks.
@export_range(0, 20, 1, "or_greater") var replace_every_nth_tank := 2
## Minimum seconds between visitors after the three introductions.
@export_range(0.0, 20.0, 0.1, "or_greater") var later_spacing := 1.5
@export var long_pounces := false

var _normals := 0
var _tanks := 0
var _due := 0.0
var _offered := 0
var _last := -1
var _last_pounce := -INF

func _ready() -> void:
	_due = first_visitor
	super._ready()

func _spawn_one() -> void:
	# Let each move play once without losing the Thief in a regular mob.
	if solo_opening and not run.frenzy and not boss_spawned:
		if _offered < CAST.size():
			if run.elapsed < _due or get_tree().has_group(&"pursuit_visitors"):
				return
		elif _offered == CAST.size() and run.elapsed < _due:
			return
	super._spawn_one()

func _replacement_slot(entry: SpawnEntry) -> bool:
	if entry.scene == NORMAL:
		_normals += 1
		return replace_every_nth_normal > 0 and _normals % replace_every_nth_normal == 0
	if entry.scene == TANK:
		_tanks += 1
		return replace_every_nth_tank > 0 and _tanks % replace_every_nth_tank == 0
	return false

func _pick_entry() -> SpawnEntry:
	var finale := run.frenzy or boss_spawned
	var blocked := run.elapsed < _due or get_tree().get_node_count_in_group(&"pursuit_visitors") >= 2
	# Use an existing wave slot, including during frenzy. The landing locks
	# before takeoff even when a player is outrunning the whole wave.
	if long_pounces and run.elapsed >= 120.0 and not blocked and not get_tree().has_group(&"kind_Slipjaw"):
		var spacing := 2.0 if finale else 8.0
		if run.elapsed - _last_pounce >= spacing:
			_last_pounce = run.elapsed
			_last = 0
			_due = run.elapsed + later_spacing
			var leap := SpawnEntry.new()
			leap.scene = LONG_POUNCE
			leap.id = KINDS[0]
			return leap
	if finale:
		return super._pick_entry()
	var pick := _offered
	if pick < CAST.size():
		if blocked or get_tree().has_group("kind_" + KINDS[pick]):
			return super._pick_entry()
	else:
		# Roll once. A blocked replacement keeps the original enemy, never a backlog.
		var base := super._pick_entry()
		if not _replacement_slot(base) or blocked:
			return base
		var choices: Array[int] = []
		for i in CAST.size():
			if i != _last and not get_tree().has_group("kind_" + KINDS[i]):
				choices.append(i)
		if choices.is_empty():
			return base
		pick = choices.pick_random()
	var entry := SpawnEntry.new()
	entry.scene = CAST[pick]
	entry.id = KINDS[pick]
	_last = pick
	_offered += 1
	_due = run.elapsed + (intro_spacing if _offered <= CAST.size() else later_spacing)
	return entry
