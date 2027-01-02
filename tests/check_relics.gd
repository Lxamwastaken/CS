extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_relics.gd
const Chests := preload("res://relics/relics.gd")
const Relic := preload("res://relics/relic.gd")
const Spawns := preload("res://Pursuit/pursuit_spawner.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
var loot: Chests
var player: Player
var run: RunManager
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(current_scene.scene_file_path + " " + label)

func _frames(count: int) -> void:
	for i in count:
		await physics_frame

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(1)

func _start(path: String) -> void:
	change_scene_to_file(path)
	await scene_changed
	loot = current_scene.get_node("Relics") as Chests
	loot._rng.seed = 42
	player = loot.player
	run = loot.run
	run.boss_time = 600
	(current_scene.get_node("Spawner/Timer") as Timer).stop()
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	# Measure the explicit kunai volleys without an automatic Crescent hit.
	player.get_node("CrescentAttack").process_mode = Node.PROCESS_MODE_DISABLED
	player.pickup_range = 0.0
	await _frames(12)

func _test() -> void:
	for path: String in ["res://scenes/main.tscn", "res://traversal/high_road.tscn"]:
		await _start(path)
		await _chests()
		paused = false
		await _start(path)
		await _combat()
		current_scene.queue_free()
		await process_frame
		OS.delay_msec(160)
		await process_frame
	print("Relic failures: ", failures)
	quit(1 if failures else 0)

func _visitor(at: Vector3) -> void:
	var elite := Spawns.CAST[0].instantiate() as Visitor
	elite.target = player
	elite.xp_value = 0  # Picking up the visitor’s own jade is independent of the chest.
	elite._deployed = true
	current_scene.get_node("Spawner").add_child(elite)
	elite.global_position = at
	await _frames(65)
	elite.take_damage(elite.health)
	await _frames(2)

func _chests() -> void:
	var menu := loot.choices
	run.elapsed = 59.8
	await _frames(3)
	_check(loot.chests.is_empty(), "No early chest")
	await _frames(14)
	_check(loot.chests.size() == 1, "First gold chest at 60 seconds")
	await _tap(KEY_E)
	_check(not paused, "No remote pickup")
	run.elapsed = 120.0
	if loot.course:
		await _visitor(Vector3(-5, 4.3, -15.5))
		_check(loot.chests.size() == 1, "Never overlap a shrine or spend the drop")
	await _visitor(Vector3(1, 0.1, 1))
	await _visitor(Vector3(8, 0.1, 0))
	_check(loot.chests.size() == 2, "One visitor drop per window")
	for i in range(1, 6):
		run.elapsed = 60 + 90 * i
		await _frames(3)
		_check(loot.chests.size() == i + 2, "90 second cadence")
	await _visitor(Vector3(8, 0.1, 0))
	_check(loot.chests.size() == 8, "Six sites plus two visitor drops")
	player.add_xp(1)
	for i in 8:
		if loot.chests.is_empty():
			break
		var at := loot.chests[0].position
		var ground := loot.course.height_at(at) if loot.course else 0.0
		_check(absf(at.y - ground) < 0.01, "Chest meets the surface")
		player.position = at + Vector3.UP * 0.08
		player.velocity = Vector3.ZERO
		await _frames(3)
		_check(not paused and loot.prompt.visible, "Walking over a chest is optional")
		await _tap(KEY_E)
		_check(paused and menu.choosing_relic and menu.pending == 0, "Open exactly one relic hand")
		if not menu.choosing_relic:
			return
		var names: Array[String] = []
		for card: Control in menu.buttons.get_children():
			var title := str(card.get("title"))
			_check(not names.has(title), "Distinct choices")
			names.append(title)
		_check(names.size() == 3, "Three cards")
		if i == 0:
			player.add_xp(player.xp_for_levels(5))
			_check(menu.choosing_relic and menu.pending == 5, "Boss XP waits behind a relic")
		await _tap(KEY_SPACE)
		_check(paused and menu.choosing_relic and not menu.reveal.visible, "Skip without picking a relic")
		await _tap(KEY_2)
		if i == 0:
			for pick in 5:
				_check(paused and not menu.choosing_relic and menu.pending == 5 - pick, "Preserve boss picks")
				await _tap(KEY_1)
		_check(not paused and player.level == 6 and player.xp == 1, "A relic costs no level or jade")
		var ranks := loot.effects.ranks
		_check(ranks.max() <= 3 and ranks.reduce(func(a, b): return a + b) == i + 1, "One rank per chest")
		_check(loot.inventory.get_child_count() == 6 - ranks.count(0), "One HUD icon per relic")
	print(current_scene.name, " ranks ", loot.effects.ranks)
	_check(loot.chests.is_empty(), "No duplicate opens")
	player.take_damage(player.health)
	current_scene.get_node("CanvasLayer").restart_button.pressed.emit()
	await scene_changed
	var fresh := current_scene.get_node("Relics") as Chests
	_check(fresh.effects.ranks.max() == 0 and fresh.chests.is_empty(), "Retry clears relics")

func _foe(at: Vector3) -> Enemy:
	var foe := preload("res://enemies/enemy.tscn").instantiate() as Enemy
	foe.max_health = 200
	foe.position = at
	current_scene.add_child(foe)
	return foe

func _combat() -> void:
	var fx := loot.effects
	var start := Vector3(12, 0.02, 1)
	player.position = start
	var a := _foe(start + Vector3.RIGHT * 2.0)
	var b := _foe(start + Vector3.RIGHT * 3.7)
	var c := _foe(start + Vector3.RIGHT * 6.0)
	var d := _foe(start + Vector3.BACK * 2.2)
	await _frames(65)
	fx.equip(Relic.FEATHER)
	player.auto_attack._attack()
	_check(a.health == 190 and b.health == 190 and c.health == 200 and d.health == 200, "Pierce one foe in line")
	fx.equip(Relic.STORM)
	player.apply_upgrade(preload("res://upgrades/Sweep.tres"))
	player.auto_attack._attack()
	_check(player.auto_attack.targets == 2 and a.health == 180 and d.health == 190, "Sweep still adds one")
	_check(b.health == 175 and c.health == 195, "One arc per volley, two hops")
	fx.equip(Relic.ORBIT)
	await _frames(45)
	_check(fx.blades.size() == 3 and a.health < 180, "Orbiting blades hit on contact")
	fx.equip(Relic.EARTH)
	var hp := b.health
	await _tap(KEY_SPACE)
	await _frames(65)
	_check(b.health < hp, "High landing causes a shockwave")
	fx.equip(Relic.CLOAK)
	a.target = player
	_key(KEY_W, true)
	await _tap(KEY_SHIFT)
	_key(KEY_W, false)
	_check(is_instance_valid(a.lure) and a.target == player, "Slide attracts nearby enemies to a decoy")
	await _frames(130)
	_check(not is_instance_valid(a.lure) and a.target == player, "Enemy resumes pursuit")
	fx.equip(Relic.CHAIN)
	hp = c.health
	player.auto_attack.volley.assign([c, b])
	b.take_damage(b.health)
	await _frames(3)
	_check(c.health == hp - 5, "Nearby kill explodes once")
	player.auto_attack._attack()
	_check(c.health == hp - 15, "Losing one target in flight preserves the rest of the volley")
	await _frames(20)
	hp = c.health
	# Two close impacts and one across the target share one visual batch.
	for x in [-1.0, -0.5, 1.5]:
		fx.blasts.append(c.global_position + Vector3.RIGHT * x)
	await _frames(2)
	_check(c.health == hp - 15 and fx.art._rims.size() == 2, "Three hits, two distinct ground rings")
	await _frames(20)
	_check(fx.art._rims.is_empty(), "Retire all the rings when their mesh fades")
