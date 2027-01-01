class_name RunManager
extends Node

signal run_won
signal frenzy_started
signal gold_changed(total: int)

@export var gold_enabled := false
var gold := 0

@export var boss_time: float = 480.0

var elapsed: float = 0.0
var frenzy_elapsed: float = 0.0
var running: bool = true
var frenzy: bool = false

@export var frenzy_total: int = 300        # enemies spawned during the frenzy
var frenzy_spawned: int = 0
var encore := false
# Round zero is the original encore. A fresh stage starts before it.
var encore_round := -1
var encore_elapsed := 0.0
@export var encore_duration: float = 60.0

var damage_by_source: Dictionary[String, int] = {}
var death_cause := ""
var prior_route := ""
var prior_seconds := 0.0

func _ready() -> void:
	var carry = get_node_or_null("/root/StageCarry")
	if carry and not carry.previous_result.is_empty():
		var prior: Dictionary = carry.previous_result
		damage_by_source.assign(prior.damage)
		prior_route = prior.route
		prior_seconds = prior.seconds
		carry.previous_result = {}

func record_damage(source: String, amount: int) -> void:
	damage_by_source[source] = damage_by_source.get(source, 0) + amount

func damage_report() -> String:
	var sources := damage_by_source.keys()
	sources.sort_custom(func(a, b): return damage_by_source[a] > damage_by_source[b])
	var total := 0
	var entries := PackedStringArray()
	for source in sources:
		total += damage_by_source[source]
		entries.append("%s %d" % [source, damage_by_source[source]])
	var lines := PackedStringArray()
	for i in range(0, entries.size(), 4):
		lines.append("    /    ".join(entries.slice(i, i + 4)))
	return "Damage dealt  %d" % total + ("" if lines.is_empty() else "\n" + "\n".join(lines))

func _enter_tree() -> void:
	add_to_group("run_manager")


func collect_gold() -> void:
	if running and gold_enabled:
		gold += 1
		gold_changed.emit(gold)


func try_spend_gold(price: int) -> bool:
	if not running or not gold_enabled or price <= 0 or gold < price:
		return false
	gold -= price
	gold_changed.emit(gold)
	return true


func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	if encore:
		encore_elapsed += delta
		if encore_elapsed >= encore_duration and get_tree().get_nodes_in_group("enemies").size() == 0:
			running = false
			encore = false
			run_won.emit()
		return
	if frenzy:
		frenzy_elapsed += delta
		if frenzy_spawned >= frenzy_total and get_tree().get_nodes_in_group("enemies").size() == 0:
			running = false
			run_won.emit()


func start_frenzy() -> void:
	frenzy = true
	frenzy_started.emit()

func continue_after_victory() -> void:
	if running or encore or not death_cause.is_empty():
		return
	frenzy = false
	encore_round += 1
	encore = true
	encore_elapsed = 0.0
	running = true

func clock_text() -> String:
	return "%02d:%02d" % [floori(elapsed / 60.0), int(elapsed) % 60]
