extends "res://systems/spawner.gd"
## Use the same timer, difficulty scaling, enemy cap and endgame as the regular run.

const CAST: Array[PackedScene] = [
	preload("res://Pursuit/Slipjaw.tscn"),
	preload("res://Pursuit/Tollman.tscn"),
	preload("res://Pursuit/Pallbearer.tscn")
]
const KINDS := ["Slipjaw", "Tollman", "Pallbearer"]

@export var solo_opening := true
@export var first_visitor := 0.0
@export var intro_spacing := 4.25
@export var later_spacing := 16.0
var _due := 0.0
var _offered := 0
var _last := -1
var _intro_end := 0.0

func _ready() -> void:
	_due = first_visitor
	super._ready()

func _spawn_one() -> void:
	# Let each move play once without losing the Thief in a regular mob.
	if solo_opening and not run.frenzy and not boss_spawned:
		if _offered < CAST.size():
			if run.elapsed < _due or get_tree().has_group(&"pursuit_visitors"):
				return
		elif run.elapsed < _intro_end:
			return
	super._spawn_one()

func _pick_entry() -> SpawnEntry:
	if run.frenzy or boss_spawned or run.elapsed < _due:
		return super._pick_entry()
	if get_tree().get_node_count_in_group(&"pursuit_visitors") >= 2:
		return super._pick_entry()
	# Learn all three tells once. Later, vary the visitor without back-to-back repeats.
	var pick := _offered
	if pick >= CAST.size():
		pick = (_last + randi_range(1, CAST.size() - 1)) % CAST.size()
	if get_tree().has_group("kind_" + KINDS[pick]):
		return super._pick_entry()
	var entry := SpawnEntry.new()
	entry.scene = CAST[pick]
	entry.id = KINDS[pick]
	_last = pick
	_offered += 1
	if _offered == CAST.size():
		_intro_end = run.elapsed + intro_spacing
	_due = run.elapsed + (intro_spacing if _offered < CAST.size() else later_spacing)
	return entry
