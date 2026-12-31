extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/check_chest_reveal.gd
const Chests := preload("res://relics/relics.gd")
var loot: Chests
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _layouts() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var seen := {}
	var layouts := {}
	var shrine := loot.shrines
	_check(loot.regions.size() == 6, "Six timed sites")
	for i in loot.regions.size():
		var region := loot.regions[i]
		_check(region.size() == 3, "Three locations in each region")
		for spot in region:
			var at := shrine._ground(spot)
			_check(maxf(absf(at.x), absf(at.z)) < 46, "Inside the walls")
			if i == 0:
				_check(spot.y == -37, "Opening chest stays on the north terrace")
			for other in shrine.altar_sites + shrine.cache_sites + shrine.arrival_sites:
				_check(spot.distance_to(other) >= 7.0, "Keep clear of shrines and keepers at %s" % spot)
			for j in i:
				for other in loot.regions[j]:
					_check(spot.distance_to(other) >= 10.0, "Allow space between chests")
			for x in [-1, 0, 1]:
				for z in [-1, 0, 1]:
					var height := loot.course.height_at(at + Vector3(x, 0, z))
					_check(is_equal_approx(height, at.y), "Flat footprint at %s" % spot)
	for i in 1024:
		var points := loot._layout(rng)
		layouts[points] = true
		for j in points.size():
			_check(loot.regions[j].has(points[j]), "One chest per region")
			seen[points[j]] = true
	print(seen.size(), " sites in ", layouts.size(), " distinct layouts across 1024 rolls")
	_check(seen.size() == 18 and layouts.size() > 400, "All sites reachable with varying combinations")

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _tap(code: Key) -> void:
	for down in [true, false]:
		_key(code, down)
		await physics_frame
		await physics_frame

func _click() -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = Vector2(root.size) * 0.5
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func _test() -> void:
	change_scene_to_file("res://traversal/outer_gardens.tscn")
	await scene_changed
	loot = current_scene.get_node("Relics") as Chests
	loot.shrines.spawner.timer.stop()
	loot.player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	loot.player.pickup_range = 0
	_layouts()
	var hint := current_scene.get_node("Hint/Runup") as Label
	_check(hint.get_minimum_size().x <= 1080, "Opening hint fits")
	var menu := loot.choices
	var fx := menu.reveal
	var normal_tint := menu.shade.self_modulate.a
	for i in 5:
		if i > 0:
			loot.run.elapsed = 60 + i * 90
		for tick in 4:
			await physics_frame
		_check(loot.chests.size() == 1, "One available chest")
		if loot.chests.is_empty():
			break
		var body := loot.chests[0].mesh
		var cover := (loot.chests[0].get_node("Lid") as MeshInstance3D).mesh
		_check(absf(body.get_aabb().position.y) < 0.01 and body.get_aabb().size.z > 1.9, "Rest the coffin on its base")
		_check(cover.get_aabb().position.y > 0.4 and cover.get_aabb().size.z > 1.9, "Separate lid above the rim")
		loot.player.position = loot.chests[0].position + Vector3.UP * 0.04
		for tick in 4:
			await physics_frame
		await _tap(KEY_E)
		_check(paused and fx.is_visible_in_tree() and not menu.buttons.is_visible_in_tree(), "Pause behind reveal")
		var stage := fx._stage
		_check(stage.body.mesh == body and stage.lid.mesh == cover, "Open the field meshes without enemy scripts")
		_check(stage.find_world_3d() != loot.get_world_3d() and stage.eye.is_current(), "Isolate the close-up camera")
		_check(stage.transparent_bg and menu.shade.self_modulate.a < normal_tint, "Arena visible behind opening")
		_check(fx._icons.size() == 3, "Three relics in flight")
		var hand := menu.buttons.get_children()
		for j in fx._icons.size():
			_check(fx._icons[j].region == hand[j].badge.region, "Fly the actual card icons in order")
		var clock := loot.run.elapsed
		match i:
			0:
				for tick in 43:
					await process_frame
				_check(stage.fire.light_energy > 4 and stage.rim.light_energy > 0, "Light the lid as it opens")
				for tick in 22:
					await process_frame
				_check(stage.lid.basis.y.dot(Vector3.UP) < 0.1, "Lid opens during pause")
				for tick in 70:
					await process_frame
			1:
				# Skip after the left relic lands, with the other two moving.
				for tick in 100:
					if fx.elapsed >= fx.FIRST_STOP:
						break
					await process_frame
				_check(fx.elapsed >= fx.FIRST_STOP and fx.elapsed < fx.FIRST_STOP + fx.STOP_GAP, "Skip between stops")
				_check(fx.visible and paused and loot.run.elapsed == clock, "Roll stays inside the paused reveal")
				for j in hand.size():
					_check(fx._icons[j].region == hand[j].badge.region, "Rolling a relic preserves its card")
				await _tap(KEY_1)
			2:
				await _click()
			3:
				await _tap(KEY_ENTER)
			4:
				loot.player.take_damage(loot.player.health)
				for tick in 135:
					await process_frame
				_check(not menu.visible and not fx.visible and not menu.choosing_relic and not is_instance_valid(stage), "Death cancels reveal")
				break
		_check(paused and clock == loot.run.elapsed and not fx.visible, "No time spent opening")
		_check(fx._icons.is_empty() and not fx.get_node("Latch").playing, "Clear the roll and silence the latch")
		_check(not is_instance_valid(stage), "Free the close-up when the cards appear")
		_check(menu.choosing_relic and menu.buttons.is_visible_in_tree() and hand == menu.buttons.get_children(), "Same three cards, no automatic choice")
		if i == 2:
			_check(hand[1].has_focus(), "Skip click hovers the middle card without picking it")
		else:
			_check(hand[0].has_focus(), "First card ready")
		_check(menu.shade.self_modulate.a < normal_tint, "Keep the arena visible through the choices")
		var expected := Chests.Relic.NAMES.find(hand[1].title)
		var rank := loot.effects.ranks[expected]
		if i == 0:
			_key(KEY_2, true)
			_check(not paused and not menu.visible and loot.effects.ranks[expected] == rank + 1, "Equip and resume on the selection event")
			_key(KEY_2, false)
			await physics_frame
			_check(loot.run.elapsed > clock, "Clock advances on the next tick")
		elif i == 2:
			await _click()
			_check(loot.effects.ranks[expected] == rank + 1, "Second click equips the hovered card")
		elif i == 3:
			await _tap(KEY_ENTER)
		else:
			await _tap(KEY_2)
		_check(not paused and not menu.visible and not fx.visible, "One pick resumes combat without another animation")
		_check(loot.effects.ranks.reduce(func(a, b): return a + b) == i + 1, "One rank per chest")
	paused = false
	await _max_rank()
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Chest reveal failures: ", failures)
	quit(1 if failures else 0)

func _max_rank() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	loot = current_scene.get_node("Relics") as Chests
	var menu := loot.choices
	var fx := menu.reveal
	var storm := Chests.Relic.STORM
	loot.effects.equip(storm)
	loot.effects.equip(storm)
	menu.offer_relics([Chests.Relic.FEATHER, storm, Chests.Relic.ORBIT], loot.effects.ranks)
	for tick in 135:
		await process_frame
	loot.player.add_xp(loot.player.xp_for_levels(5))
	_check(menu.pending == 5 and menu.choosing_relic, "Boss choices wait behind the hand")
	await _tap(KEY_2)
	_check(paused and not fx.visible and loot.effects.ranks[storm] == 3, "Equip rank III without an intermission")
	_check(menu.pending == 5 and not menu.choosing_relic and menu.buttons.is_visible_in_tree(), "Go straight to the first boss choice")
	_check(menu.shade.self_modulate.a == 1.0, "Restore normal charm tint")
	for i in 5:
		await _tap(KEY_1)
	_check(not paused and loot.effects.ranks[storm] == 3, "Five picks resume play without another award")
	menu.offer_relics([Chests.Relic.FEATHER, Chests.Relic.CHAIN, Chests.Relic.ORBIT], loot.effects.ranks)
	for tick in 135:
		await process_frame
	await _tap(KEY_1)
	_check(not paused and not fx.visible, "No delay after a new relic")
	loot.player.take_damage(loot.player.health)
	for tick in 80:
		await process_frame
	_check(paused and not fx.visible and not menu.visible, "No delayed callback reopens play after death")
