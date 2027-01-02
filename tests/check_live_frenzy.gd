extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_live_frenzy.gd
## Start at the boss. Leave attacks, health, pickups, spawning and enemy AI live.
## Append -- --vale-only --layout-seed=118 for the paired Sunfall gate replay.
const Loot := preload("res://relics/relics.gd")
const Relic := preload("res://relics/relic.gd")
const Choices := preload("res://ui/level_up.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
const GARDENS := "res://traversal/outer_gardens.tscn"
const CREST := "res://traversal/gold_crest.tscn"
const VALE := "res://traversal/sunfall_vale.tscn"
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
	if "--vale-only" in OS.get_cmdline_user_args():
		await _gate_pair(VALE)
		print("Vale frenzy failures: ", failures)
		quit(int(failures > 0))
		return
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn", GARDENS]:
		seed(42)
		change_scene_to_file(path)
		await scene_changed
		await _fight(current_scene.get_node("Relics") as Loot)
		await _clear()
	await _gate_pair(CREST)
	for dodge in [false, true]:
		seed(42)
		change_scene_to_file(GARDENS)
		await scene_changed
		await _pounces(current_scene.get_node("Relics") as Loot, dodge)
		await _clear()
	print("Live frenzy failures: ", failures)
	quit(1 if failures else 0)

func _gate_pair(path: String) -> void:
	# Same gate, gear and turns. Compare reacting to pounces with regular jumps.
	for jump_often in [false, true]:
		seed(42)
		change_scene_to_file(path)
		await scene_changed
		await _fight(current_scene.get_node("Relics") as Loot, jump_often)
		await _clear()

func _clear() -> void:
	current_scene.queue_free()
	paused = false
	await process_frame
	OS.delay_msec(160)
	await process_frame

func _jump_window(foe: Visitor) -> bool:
	return is_instance_valid(foe) and foe.pattern == Visitor.Species.SLIPJAW and foe.age >= 0.39 and foe.age < 0.88

func _pounces(loot: Loot, dodge: bool) -> void:
	# Same south terrace, seed and gear. Only the response to the mark changes.
	var player := loot.player
	var run := loot.run
	var build := {Upgrade.Stat.DAMAGE: 18, Upgrade.Stat.ATTACK_SPEED: 7, Upgrade.Stat.TARGET: 18}
	for charm: Upgrade in loot.choices.pool:
		for n in build.get(charm.stat, 0):
			player.apply_upgrade(charm)
			player.level += 1
	player.xp_needed = player.level_cost(player.level)
	loot.effects.equip(Relic.FEATHER)
	loot.effects.equip(Relic.STORM)
	player.position = loot.shrines.altars[2].position + Vector3.UP * 0.02
	var waves := loot.shrines.spawner
	waves.boss_spawned = true
	run.elapsed = run.boss_time
	run.start_frenzy()
	waves.timer.start(waves.frenzy_wait)
	var jumping := false
	var reached := false
	for frame in 1800:
		await physics_frame
		if not run.running:
			break
		if paused:
			_pick(loot.choices)
			continue
		var foe := get_first_node_in_group(Visitor.BUSY) as Visitor
		var jump := false
		if foe:
			reached = reached or foe.origin.distance_to(foe.aim) > player.auto_attack.attack_range
			jump = dodge and _jump_window(foe)
		if jump != jumping:
			_key(KEY_SPACE, jump)
			jumping = jump
	_key(KEY_SPACE, false)
	print("South terrace jumps ", dodge, " HP ", player.health, " arrivals ", run.frenzy_spawned)
	_check(reached and not run.running, "Long pounce reaches the build and the run ends")
	if dodge:
		_check(player.health > 0 and run.frenzy_spawned == 300 and not has_group(&"enemies"), "Jump to clear")
	else:
		_check(player.health == 0, "Stationary throws alone cannot clear the frenzy")

func _fight(loot: Loot, jump_often := false) -> void:
	var player := loot.player
	var run := loot.run
	var menu := loot.choices
	# 39 charms before the five boss picks. Six relic ranks fit the pre-boss drops.
	player.get_node("CrescentAttack").equipped = true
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
	var gated := current_scene.scene_file_path in [CREST, VALE]
	if gated:
		player.position = current_scene.get_node("BossGate").position + Vector3.UP * 0.04
		for frame in 6:
			await physics_frame
		_key(KEY_E, true)
		await physics_frame
		await physics_frame
		_key(KEY_E, false)
		_check(get_node_count_in_group("final_boss") == 1, "Gate summons one boss")
	var tick := 0
	var boss_picks := false
	var peak := 0
	var low := player.health
	var peak_fx := 0
	var movement := KEY_NONE
	var gardens := gated or current_scene.scene_file_path == GARDENS
	var jumping := false
	# Bounded even if a menu or a final survivor stalls the run.
	# The south gate route can spend over 40 seconds on the boss alone.
	var limit := 5400 if gated else 3600
	for frame in limit:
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
		if run.frenzy:
			peak = maxi(peak, get_node_count_in_group(&"enemies"))
			peak_fx = maxi(peak_fx, loot.effects.get_child_count() - loot.effects.blades.size())
		elif not gardens:
			continue
		# Long pounces start during the boss fight in Outer Gardens.
		if gardens:
			var jump := _jump_window(get_first_node_in_group(Visitor.BUSY) as Visitor) or (jump_often and tick % 46 < 5)
			if jump != jumping:
				_key(KEY_SPACE, jump)
				jumping = jump
		low = mini(low, player.health)
		if tick % 78 == 0:
			if movement != KEY_NONE:
				_key(movement, false)
			movement = ROUTE[int(tick / 78) % ROUTE.size()]
			_key(movement, true)
		match tick % 312:
			5: _key(KEY_SHIFT, true)
			12: _key(KEY_SHIFT, false)
			40, 196 when not gardens: _key(KEY_SPACE, true)
			46, 202 when not gardens: _key(KEY_SPACE, false)
		tick += 1
	for code in ROUTE + [KEY_SHIFT, KEY_SPACE]:
		_key(code, false)
	print(current_scene.name, " regular jumps ", jump_often, " wins ", wins,
			" final HP ", player.health, " cause ", run.death_cause,
			" spawned ", run.frenzy_spawned, " alive ", get_node_count_in_group(&"enemies"))
	print(current_scene.name, " peak enemies ", peak, " volleys ", volleys, " peak effects ", peak_fx,
			" minimum HP ", low, " frenzy seconds ", snappedf(run.frenzy_elapsed, 0.01))
	_check(boss_picks and menu.pending == 0 and not menu.visible, "All picks resolved")
	_check(player.max_health == 180, "Finish with the original four Tough Skin picks")
	_check(volleys > 0 and peak > 0 and peak_fx > 0, "Live combat and relics")
	if current_scene.scene_file_path == CREST and not jump_often and player.health == 0:
		_check(run.frenzy_spawned == run.frenzy_total, "Reach the last batch before defeat")
		_check(not run.running and paused and wins == 0 and current_scene.get_node("CanvasLayer").visible, "Defeat ends cleanly")
		print("Gate reactive route ended in defeat")
		return
	_check(run.frenzy_spawned == run.frenzy_total and not has_group(&"enemies"), "Clear every arrival")
	_check(paused and wins == 1 and not run.running and player.health > 0, "Finish alive and win once")
