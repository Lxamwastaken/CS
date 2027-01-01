extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_live_frenzy.gd
## Start at the boss. Leave attacks, health, pickups, spawning and enemy AI live.
const Loot := preload("res://relics/relics.gd")
const Relic := preload("res://relics/relic.gd")
const Choices := preload("res://ui/level_up.gd")
const ROUTE := [KEY_W, KEY_D, KEY_S, KEY_A]
var failures := 0
var wins := 0
var volleys := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(current_scene.name + " " + label)

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _pick(menu: Choices) -> void:
	var before := menu.pending
	var key := KEY_NONE
	for card in menu.buttons.get_children():
		if key == KEY_NONE and card.item.stat != Upgrade.Stat.MAX_HEALTH:
			key = KEY_1 + card.get_index()
		if card.item.stat == Upgrade.Stat.DAMAGE:
			key = KEY_1 + card.get_index()
			break
	_key(key, true)
	_key(key, false)
	_check(menu.pending == before - 1, "Spend one pick per keypress")

func _test() -> void:
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn",
			"res://traversal/outer_gardens.tscn"]:
		seed(42)
		change_scene_to_file(path)
		await scene_changed
		await _fight(current_scene.get_node("Relics") as Loot)
		current_scene.queue_free()
		paused = false
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Live frenzy failures: ", failures)
	quit(1 if failures else 0)

func _fight(loot: Loot) -> void:
	var player := loot.player
	var run := loot.run
	var menu := loot.choices
	# 39 charms before the five boss picks. Six relic ranks fit the pre-boss drops.
	var build := {Upgrade.Stat.DAMAGE: 10, Upgrade.Stat.ATTACK_SPEED: 6, Upgrade.Stat.TARGET: 10,
			Upgrade.Stat.MOVE_SPEED: 5, Upgrade.Stat.ATTACK_RANGE: 4, Upgrade.Stat.MAX_HEALTH: 4}
	for charm: Upgrade in menu.pool:
		for n in build.get(charm.stat, 0):
			player.apply_upgrade(charm)
			player.level += 1
	player.xp_needed = player.level_cost(player.level)
	_check(player.level == 40 and player.max_health == 180, "Level 40 with four Tough Skin picks")
	for id in [Relic.FEATHER, Relic.ORBIT, Relic.STORM, Relic.STORM, Relic.CHAIN, Relic.CHAIN]:
		loot.effects.equip(id)
	wins = 0
	volleys = 0
	run.run_won.connect(func() -> void: wins += 1)
	player.auto_attack.volley_landed.connect(func(_hits): volleys += 1)
	run.elapsed = run.boss_time
	var tick := 0
	var boss_picks := false
	var peak := 0
	var low := player.health
	var peak_fx := 0
	var movement := KEY_NONE
	# Bounded even if a menu or a final survivor stalls the run.
	for frame in 3600:
		await physics_frame
		if not run.running:
			break
		if paused:
			if not menu.visible or menu.pending < 1:
				_check(false, "Unexpected pause")
				break
			if run.frenzy and not boss_picks:
				_check(menu.pending == 5, "Five boss picks before continuing")
				boss_picks = true
			_pick(menu)
			continue
		if not run.frenzy:
			continue
		peak = maxi(peak, get_node_count_in_group(&"enemies"))
		peak_fx = maxi(peak_fx, loot.effects.get_child_count() - loot.effects.blades.size())
		low = mini(low, player.health)
		if tick % 78 == 0:
			if movement != KEY_NONE:
				_key(movement, false)
			movement = ROUTE[int(tick / 78) % ROUTE.size()]
			_key(movement, true)
		match tick % 312:
			5: _key(KEY_SHIFT, true)
			12: _key(KEY_SHIFT, false)
			40, 196: _key(KEY_SPACE, true)
			46, 202: _key(KEY_SPACE, false)
		tick += 1
	for code in ROUTE + [KEY_SHIFT, KEY_SPACE]:
		_key(code, false)
	print(current_scene.name, " peak enemies ", peak, " volleys ", volleys, " peak effects ", peak_fx,
			" minimum HP ", low, " frenzy seconds ", snappedf(run.frenzy_elapsed, 0.01))
	_check(boss_picks and menu.pending == 0 and not menu.visible, "All picks resolved")
	_check(player.max_health == 180, "Finish with the original four Tough Skin picks")
	_check(volleys > 0 and peak > 0 and peak_fx > 0, "Live combat and relics")
	_check(run.frenzy_spawned == run.frenzy_total and not has_group(&"enemies"), "Clear every arrival")
	_check(paused and wins == 1 and not run.running and player.health > 0, "Finish alive and win once")
