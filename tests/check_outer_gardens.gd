extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_outer_gardens.gd
## Play the route with mapped keys. Only the ambient waves and jade pickups are isolated.
const Routes := preload("res://traversal/shrines/shrines.gd")
const Chests := preload("res://relics/relics.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
var player: Player
var routes: Routes
var loot: Chests
var failures := 0
var west_guided := false

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _tap(code: Key) -> void:
	_key(code, true)
	await physics_frame
	await physics_frame
	_key(code, false)
	await physics_frame

func _walk(code: Key, axis: int, target: float) -> void:
	var sign_before := signf(target - player.position[axis])
	_key(code, true)
	for tick in 650:
		await physics_frame
		if routes.prompt.visible and routes.prompt.text.contains("Slipjaw") and player.position.x < 0:
			if player.position.distance_to(routes.altars[1].position) > 20:
				west_guided = true
		if paused or (target - player.position[axis]) * sign_before <= 0:
			break
	_key(code, false)
	for tick in 12:
		await physics_frame
	_check(absf(player.position[axis] - target) < 2.5, "Reach %s on axis %d at %s" % [target, axis, player.position])

func _test() -> void:
	seed(42)
	root.set_meta("comparison_routes", true)
	change_scene_to_file("res://ui/menu/title.tscn")
	await scene_changed
	await process_frame
	var home := current_scene.get_node("Menu/Center/Box/Home") as Control
	_check(root.get_visible_rect().encloses(home.get_global_rect()), "All title choices fit")
	(home.get_node("Outer") as Button).pressed.emit()
	await scene_changed
	routes = current_scene.get_node("Shrines") as Routes
	player = routes.player
	loot = current_scene.get_node("Relics") as Chests
	routes.spawner.timer.stop()
	# Even at the wall the chase camera must stay in front of the new art.
	var lens := player.get_node("CameraPivot/Camera3D") as Camera3D
	var reach := routes.course.half_extent + lens.position.length() + absf(lens.h_offset)
	var rim := current_scene.get_node("SpillwayGardens/Rim")
	var west := rim.get_node("Arch02/SlipjawFangs") as MeshInstance3D
	var east := rim.get_node("Arch03/TollmanBell") as MeshInstance3D
	_check(west.is_visible_in_tree() and (west.global_transform * west.get_aabb()).end.x < -reach, "Fangs clear the camera")
	_check(east.is_visible_in_tree() and (east.global_transform * east.get_aabb()).position.x > reach, "Bell clears the camera")
	player.pickup_range = 0.0
	loot._rng.seed = 42
	for tick in 15:
		await physics_frame
	_check(routes.course.half_extent == 48 and loot.chests.size() == 1, "Expanded bounds and starting chest")
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	for tick in 90:
		await physics_frame
		if player.position.z < 10.8:
			break
	_key(KEY_SPACE, true)
	for tick in 45:
		await physics_frame
	_key(KEY_SPACE, false)
	_key(KEY_SHIFT, false)
	_check(player.position.z < -2, "Original jump still clears")
	await _walk(KEY_W, Vector3.AXIS_Z, -37)
	var chest_x := loot.chests[0].position.x
	if absf(chest_x - player.position.x) > 1:
		await _walk(KEY_A if chest_x < player.position.x else KEY_D, Vector3.AXIS_X, chest_x)
	print("Gold chest at ", player.position, " after ", routes.run.elapsed, " s")
	var outside := 0
	for i in 64:
		var point := routes.spawner._spawn_position()
		_check(absf(point.z) <= 46.0 and is_equal_approx(point.y, routes.course.height_at(point) + 0.02), "Spawn on the expanded course")
		if point.z < -30.0:
			outside += 1
	_check(outside > 0, "Waves follow the player beyond the old wall")
	await _tap(KEY_E)
	_check(paused and loot.choices.choosing_relic and player.level == 1, "Relic without a free level")
	await _tap(KEY_SPACE)
	await _tap(KEY_1)
	_check(not paused and loot.chests.is_empty() and loot._sites.size() == 5, "Opening consumes one timed slot")
	# Cut across the northwest bend, then cross the original south deck to the east.
	if absf(player.position.x + 3) > 1:
		await _walk(KEY_D if player.position.x < -3 else KEY_A, Vector3.AXIS_X, -3)
	_key(KEY_S, true)
	await _walk(KEY_A, Vector3.AXIS_X, -37)
	_key(KEY_S, false)
	_check(west_guided, "Identify Slipjaw while still more than 20 m away")
	await _challenge(1, Visitor.Species.SLIPJAW)
	await _walk(KEY_D, Vector3.AXIS_X, 37)
	_check(routes.prompt.visible and routes.prompt.text.contains("Tollman"), "Identify Tollman at the east bend")
	await _challenge(0, Visitor.Species.TOLLMAN)
	_check(routes.spent == [true, true, false] and player.level == 3, "Both jade detours leave the south shrine available")
	_check(routes.player.auto_attack.bonus_targets == 2, "Twin jade still applies")
	routes.run.elapsed = 149.5
	await physics_frame
	await physics_frame
	_check(loot.chests.is_empty(), "No extra chest")
	routes.run.elapsed = 150
	await physics_frame
	await physics_frame
	_check(loot.chests.size() == 1, "Second timed chest")
	player.take_damage(player.health)
	(current_scene.get_node("CanvasLayer/Center/Box/RestartButton") as Button).pressed.emit()
	await scene_changed
	_check(current_scene.scene_file_path == "res://traversal/outer_gardens.tscn", "Retry keeps map")
	await _south_shrine()
	await _corner_pounce()
	for index in 3:
		await _level_twenty(index)
	current_scene.queue_free()
	paused = false
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Outer Gardens failures: ", failures)
	quit(1 if failures else 0)

func _challenge(index: int, species: int) -> void:
	await _walk(KEY_S if index == 1 else KEY_W, Vector3.AXIS_Z, 0)
	_check(routes.prompt.visible and routes.active == -1, "Walk onto shrine without starting it")
	var limit := routes.spawner.max_enemies
	routes.spawner.max_enemies = 0
	await _tap(KEY_E)
	var name_at_gate := "Tollman" if index == 0 else "Slipjaw"
	_check(routes.active == -1 and routes.prompt.text.contains(name_at_gate), "Blocked challenge still names the keeper")
	routes.spawner.max_enemies = limit
	await physics_frame
	print(routes.prompt.text, " at ", player.position, " after ", routes.run.elapsed, " s")
	await _tap(KEY_E)
	if not is_instance_valid(routes.keeper):
		_check(false, "Wake keeper")
		return
	_check(routes.keeper.species == species and not paused, "Right miniboss without a relic prompt")
	var attacked := false
	for tick in 850:
		await physics_frame
		if routes.state == Routes.State.OPEN or paused:
			break
		if routes.keeper.state == Visitor.State.ATTACK:
			attacked = true
			if species == Visitor.Species.SLIPJAW:
				_check(routes.keeper.aim.x < -33, "Pounce aims beyond the original wall")
	_check(attacked and routes.state == Routes.State.OPEN, "Real attacks and kunai defeat the keeper")
	# Brake on the near edge of the cache before pressing E.
	await _walk(KEY_S, Vector3.AXIS_Z, 16.4)
	await _tap(KEY_E)
	_check(paused and loot.choices.pending == 1 and not loot.choices.choosing_relic, "One shrine pick")
	await _tap(KEY_1)

func _south_shrine() -> void:
	routes = current_scene.get_node("Shrines") as Routes
	player = routes.player
	loot = current_scene.get_node("Relics") as Chests
	routes.spawner.timer.stop()
	player.pickup_range = 0.0
	for tick in 20:
		await physics_frame
	_key(KEY_D, true)
	await _walk(KEY_S, Vector3.AXIS_Z, 37)
	_key(KEY_D, false)
	await _walk(KEY_D if player.position.x < 10 else KEY_A, Vector3.AXIS_X, 10)
	_check(routes.active == -1 and routes.prompt.text.contains("1 relic"), "South shrine is optional")
	await _tap(KEY_E)
	if not is_instance_valid(routes.keeper):
		_check(false, "Wake the south keeper")
		return
	routes.keeper.queue_free()
	for tick in 4:
		await physics_frame
	_check(routes.active == -1 and not routes.spent[2] and loot.chests.size() == 1, "No reward for a despawn")
	await _tap(KEY_E)
	await _tap(KEY_E)
	_check(not paused and routes.active == 2 and loot.chests.size() == 1, "No early coffin")
	_check(routes.keeper.max_health == 320, "Crowned Pallbearer opening health")
	var order: Array[int] = []
	var minimum := player.health
	var crossed_wave := false
	var cues: Array[int] = []
	var first_cast := -1
	var first_hit := -1
	for tick in 1200:
		await physics_frame
		var keeper := routes.keeper
		if not is_instance_valid(keeper) or paused:
			break
		if first_hit < 0 and player.health < player.max_health:
			first_hit = tick
		minimum = mini(minimum, player.health)
		if keeper.state != Visitor.State.ATTACK:
			continue
		if first_cast < 0:
			first_cast = tick
		if order.is_empty() or order.back() != keeper.pattern:
			order.append(keeper.pattern)
		if cues.size() < order.size() and routes.prompt.text.contains(Routes.DODGES[keeper.pattern]):
			cues.append(keeper.pattern)
			_check(routes.prompt.get_minimum_size().x <= 1160, "Dodge cue fits the prompt")
		# Take the first hit. Strafe out of the marks and jump later forks and waves.
		if keeper.pattern == Visitor.Species.PALLBEARER and order.size() > 1:
			_key(KEY_SPACE, keeper.age > 0.50 and keeper.age < 1.10)
		if keeper.pattern == Visitor.Species.SLIPJAW:
			_key(KEY_A, keeper.age < 0.30)
		if keeper.pattern == Visitor.Species.TOLLMAN:
			_key(KEY_SPACE, keeper.age > 1.12 and keeper.age < 1.68)
			crossed_wave = crossed_wave or not keeper.warning_active()
	_key(KEY_A, false)
	_key(KEY_SPACE, false)
	_check(first_hit - first_cast in range(40, 44), "First impact follows a 0.70 s windup at 60 Hz")
	_check(order.size() >= 7 and crossed_wave and minimum == 85, "Survive two cycles with one hit")
	for i in order.size():
		_check(order[i] == Visitor.SEALS[i % 3], "Repeat the three seals in order")
	_check(cues == order, "Each cast shows the matching dodge")
	_check(routes.spent == [false, false, true] and not has_group(Visitor.BUSY), "Unlock once and release attack slot")
	_check(loot.chests.size() == 2 and loot._due == 150 and loot._drops == 0, "Preserve timed and visitor drops")
	for tick in 45:
		await physics_frame
	await _walk(KEY_D, Vector3.AXIS_X, 10)
	await _tap(KEY_E)
	_check(paused and loot.choices.choosing_relic and loot.choices.pending == 0, "Open a relic hand without a charm")
	await _tap(KEY_SPACE)
	await _tap(KEY_1)
	await _tap(KEY_E)
	_check(not paused and loot.chests.size() == 1 and loot.effects.ranks.count(1) == 1, "Equip one relic")
	_check(routes.active == -1 and player.level == 1 and player.auto_attack.bonus_targets == 0, "No farming or Twin jade")

func _corner_pounce() -> void:
	var edge := routes.course.half_extent - 0.51
	player.position = routes._ground(Vector2(edge, edge)) + Vector3.UP * 0.02
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	routes.run.elapsed = 120.0
	routes.spawner._spawn_one()
	var hp := player.health
	var warned := false
	for tick in 100:
		await physics_frame
		var leaper := get_first_node_in_group(Visitor.BUSY) as Visitor
		if leaper and leaper.warning_active():
			warned = leaper.origin.distance_to(leaper.aim) > 8.0
		if player.health < hp:
			break
		hp = player.health
	_check(warned and player.health == hp - 25, "The opening pounce reaches the corner after warning")

func _level_twenty(index: int) -> void:
	seed(42)
	change_scene_to_file("res://traversal/outer_gardens.tscn")
	await scene_changed
	loot = current_scene.get_node("Relics") as Chests
	player = loot.player
	routes = loot.shrines
	routes.spawner.timer.stop()
	var build := {Upgrade.Stat.DAMAGE: 7, Upgrade.Stat.ATTACK_SPEED: 4,
			Upgrade.Stat.PICKUP_RANGE: 1, Upgrade.Stat.TARGET: 7}
	for charm: Upgrade in loot.choices.pool:
		for n in build.get(charm.stat, 0):
			player.apply_upgrade(charm)
			player.level += 1
	player.xp_needed = player.level_cost(player.level)
	player.pickup_range = 0.0
	player.position = routes.altars[index].position + Vector3.UP * 0.02
	routes.run.elapsed = 180.0
	for tick in 8:
		await physics_frame
	await _tap(KEY_E)
	var foe := routes.keeper
	if not is_instance_valid(foe):
		_check(false, "Wake keeper at level 20")
		return
	var hp := 1760 if index == 2 else 1620
	_check(player.level == 20 and foe.max_health == hp and foe.attack_damage == 25, "Level 20 keeper stats")
	var jumps := 0
	var jumping := false
	for tick in 900:
		await physics_frame
		if paused or not is_instance_valid(foe):
			break
		var impact: float = Visitor.IMPACT[foe.species]
		if foe.pattern == Visitor.Species.TOLLMAN:
			var distance := foe.origin.distance_to(player.position)
			impact += distance * Visitor.WAVE_TIME / Visitor.WarningMark.WAVE_REACH
		var jump := foe.warning_active() and foe.age >= impact - 0.34
		if jump != jumping:
			if jump:
				jumps += 1
				var cue := routes.prompt.text
				_check(cue.contains(Routes.DODGES[foe.pattern]) and cue.contains("/%d HP" % hp), "Show HP and dodge cue")
			_key(KEY_SPACE, jump)
			jumping = jump
	_key(KEY_SPACE, false)
	print("Level 20 shrine ", index, " jumps ", jumps, " HP ", player.health)
	_check(jumps >= 4 and player.health == player.max_health, "Repeated attacks are avoidable")
	_check(routes.spent[index] or routes.state == Routes.State.OPEN, "Kunai unlock the reward")
	paused = false
