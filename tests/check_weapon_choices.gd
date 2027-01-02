extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_weapon_choices.gd -- --layout-seed=118
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, description: String) -> void:
	if not ok:
		failures += 1
		push_error(description)

func _key(code: Key) -> void:
	for down in [true, false]:
		var input := InputEventKey.new()
		input.keycode = code
		input.physical_keycode = code
		input.pressed = down
		Input.parse_input_event(input)
		Input.flush_buffered_events()
		await physics_frame
		await physics_frame

func _run() -> void:
	seed(42)
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	var player := current_scene.get_node("Player") as Player
	var menu = current_scene.get_node("level_up")
	var weapon := player.crescent
	var knives := player.auto_attack
	current_scene.get_node("Spawner").timer.stop()
	for i in 64:
		var hand: Array = menu._roll_choices(10)
		_check(not hand.has(menu.EDGE) and not hand.has(menu.TEMPO), "No cards for a missing weapon")
	player.position = current_scene.get_node("CrescentPickup").position
	await _key(KEY_E)
	_check(weapon.equipped, "Equipped")
	player.add_xp(player.xp_needed)
	await process_frame
	var slot := -1
	var starter := false
	for card in menu.buttons.get_children():
		if card.item == menu.EDGE:
			slot = card.get_index()
			_check(card.before == "8" and card.after == "13", "Damage preview")
		if card.item.stat in [Upgrade.Stat.TARGET, Upgrade.Stat.DAMAGE]:
			starter = true
	_check(slot == 3 and starter and menu.buttons.get_child_count() == 4, "Choose which weapon to focus")
	_check(root.get_visible_rect().encloses(menu.buttons.get_global_rect()), "Four cards fit")
	if slot < 0:
		quit(1)
		return
	await _key(KEY_1 + slot)
	_check(not paused and weapon.damage == 13 and knives.damage == 10, "Moon Edge affects Crescent alone")
	_check(current_scene.get_node("RunManager").charm_counts.get(menu.EDGE, 0) == 1, "One results entry")
	for item in menu.pool:
		if item.stat in [Upgrade.Stat.DAMAGE, Upgrade.Stat.TARGET, Upgrade.Stat.ATTACK_SPEED, Upgrade.Stat.ATTACK_RANGE]:
			player.apply_upgrade(item)
	_check(knives.damage == 15 and knives.targets == 2 and weapon.damage == 13 and weapon.cooldown == 1.15 and weapon.attack_range == 10, "Kunai upgrades stay separate")
	var interval := knives.timer.wait_time
	player.add_xp(player.xp_needed)
	await process_frame
	_check(menu.buttons.get_child(3).item == menu.TEMPO, "Next pick offers Moon Tempo")
	await _key(KEY_4)
	_check(not paused and is_equal_approx(weapon.cooldown, 1.035) and knives.timer.wait_time == interval, "Tempo changes only Crescent")
	for i in 128:
		seed(i)
		menu.crescent_choices = false
		var original: Array = menu._roll_choices(10)
		seed(i)
		menu.crescent_choices = true
		var hand: Array = menu._roll_choices(10)
		_check(hand.slice(0, 3) == original, "Pickup preserves starter draws")
		for card in hand:
			_check(hand.count(card) == 1, "Distinct cards")
	for rank in 5:
		player.apply_upgrade(menu.TEMPO)
	_check(is_equal_approx(weapon.cooldown, 0.68) and knives.timer.wait_time == interval, "Cooldown stops at the return time")
	for i in 2:
		player.add_xp(player.xp_needed)
		await process_frame
		_check(menu.buttons.get_child(3).item == menu.EDGE, "No dead cooldown choices")
		await _key(KEY_4)
	root.get_node("StageCarry").capture(player, current_scene.get_node("Relics"))
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	weapon = current_scene.get_node("Player/CrescentAttack")
	_check(weapon.equipped and weapon.damage == 23 and is_equal_approx(weapon.cooldown, 0.68), "Weapon stats carry")
	print("Weapon choice failures: ", failures)
	quit(int(failures > 0))
