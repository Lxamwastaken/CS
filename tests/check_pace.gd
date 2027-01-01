extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_pace.gd

const Spawn := preload("res://Pursuit/pursuit_spawner.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
const LevelMenu := preload("res://ui/level_up.gd")
var failed := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
		push_error(label)

func _test() -> void:
	seed(42)
	for quick: bool in [false, true]:
		change_scene_to_file("res://traversal/high_road.tscn" if quick else "res://scenes/main.tscn")
		await scene_changed
		var p := current_scene.get_node("Player") as Player
		var s := current_scene.get_node("Spawner") as Spawn
		s.timer.stop()
		_check(is_equal_approx(p.auto_attack.timer.wait_time, 0.40 if quick else 0.48), "Starting cooldown")
		_check(is_equal_approx(s.start_wait, 1.05 if quick else 1.30), "Opening spawn interval")
		_check(p.xp_for_levels(19) == (273 if quick else 662), "Level 20 cost")
		_check(p.xp_needed == (3 if quick else 5), "First level cost")
		_check(is_equal_approx((current_scene.get_node("hud/XpBar") as Range).max_value, p.xp_needed), "HUD cost")
		if quick:
			_check_offers(current_scene.get_node("level_up") as LevelMenu)
			await _visitors(p, s)
		p.apply_upgrade(preload("res://upgrades/Sweep.tres"))
		_check(p.auto_attack.targets == 2, "Sweep still adds one target")
		p.apply_upgrade(preload("res://upgrades/Quick_Strikes.tres"))
		_check(is_equal_approx(p.auto_attack.timer.wait_time, 0.36 if quick else 0.432), "Quick Strikes stacks")
		_boss_reward(p)
		current_scene.queue_free()
		await process_frame
		OS.delay_msec(150)
		await process_frame
	print("Pacing failures: ", failed)
	quit(1 if failed else 0)

func _check_offers(menu: LevelMenu) -> void:
	var original := menu.pool.duplicate()
	for i in 90:
		var hand := menu._roll_choices(2 + i % 3)
		var attack := false
		for card in hand:
			_check(hand.count(card) == 1, "Three distinct charms")
			attack = attack or card.stat in [Upgrade.Stat.DAMAGE, Upgrade.Stat.TARGET]
		_check(attack and hand.size() == 3, "Early build choice")
	_check(original == menu.pool, "Preserve the pool")

func _boss_reward(p: Player) -> void:
	# Start partway through a level. Cross both bends in the quicker curve.
	var menu := current_scene.get_node("level_up") as LevelMenu
	for start in [1, 8, 18, 27]:
		p.level = start
		p.xp_needed = p.level_cost(start)
		p.xp = p.xp_needed - 1
		var spare := p.xp
		p.add_xp(p.xp_for_levels(5))
		_check(p.level == start + 5 and p.xp == spare and menu.pending == 5, "Five picks keep partial XP")
		for n in 5:
			_check(paused and menu.visible, "Each pick pauses the game")
			var button := menu.buttons.get_child(0) as BaseButton
			button.pressed.emit()
		_check(not paused and not menu.visible, "Resume only after final pick")

func _visitors(p: Player, s: Spawn) -> void:
	var atk := p.auto_attack
	p.pickup_range = 0.0
	for damage in [10, 20]:
		atk.damage = damage
		for i in Spawn.CAST.size():
			p.health = p.max_health
			p.invuln_timer.stop()
			atk.timer.stop()
			atk.focus = null
			atk.volley.clear()
			var unit := Spawn.CAST[i].instantiate() as Visitor
			unit.target = p
			s.add_child(unit)
			for frame in 330:
				await physics_frame
				if not is_instance_valid(unit) or p.health < p.max_health:
					break
			var hp := unit.health if is_instance_valid(unit) else 0
			print(Spawn.KINDS[i], " against ", damage, " damage, HP at impact ", hp)
			_check(hp > 0 and hp < unit.max_health and p.health == p.max_health - unit.attack_damage,
					"First attack survives focused fire")
			if is_instance_valid(unit):
				unit.queue_free()
			await process_frame
