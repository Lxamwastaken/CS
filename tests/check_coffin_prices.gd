extends SceneTree
## Mapped input through the real Gold Crest prompts, cards and wallet.
const Loot := preload("res://relics/relics.gd")
var loot: Loot
var failures := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _tap(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await physics_frame
		await physics_frame

func _approach(chest: Node3D) -> void:
	loot.player.position = chest.position + Vector3.UP * 0.04
	loot.player.velocity = Vector3.ZERO
	for tick in 5:
		await physics_frame

func _free_choice() -> void:
	var before := loot.run.gold
	await _approach(loot.chests.back())
	_check(loot.prompt.text.contains("Free"), "Label earned choice")
	var hint := current_scene.get_node("hud/Interact") as Label
	_check(hint.visible and hint.text.contains("[E]  Open"), "Free coffin popup")
	await _tap(KEY_E)
	await _tap(KEY_SPACE)
	await _tap(KEY_1)
	_check(not paused and loot.run.gold == before, "Free choice resumes without charge")

func _test() -> void:
	change_scene_to_file("res://traversal/gold_crest.tscn")
	await scene_changed
	loot = current_scene.get_node("Relics") as Loot
	current_scene.get_node("Spawner").process_mode = Node.PROCESS_MODE_DISABLED
	loot.player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	var run := loot.run
	var menu := loot.choices
	var hint := current_scene.get_node("hud/Interact") as Label
	await _free_choice()
	run.elapsed = 150.0
	for tick in 4:
		await physics_frame
	var chest := loot.chests[0]
	_check(loot.prompt.text.contains("%d Gold" % Loot.PRICE), "Show price at distance")
	for i in Loot.PRICE - 1:
		run.collect_gold()
	await _approach(chest)
	await _tap(KEY_E)
	_check(loot.prompt.text.contains("Need 1 more") and not paused and loot.chests.has(chest), "Insufficient funds keep coffin")
	_check(hint.visible and hint.text.contains("Need 1 more") and not hint.text.contains("[E]"), "Show the shortfall")
	run.collect_gold()
	await _tap(KEY_E)
	_check(paused and not menu.reveal.visible and menu.buttons.get_child_count() == 3, "Inspect three known options")
	_check(menu.title.text.contains("%d Gold" % Loot.PRICE) and run.gold == Loot.PRICE, "Show cost before purchase")
	var offer: String = menu.buttons.get_child(0).title
	await _tap(KEY_ESCAPE)
	_check(not paused and run.gold == Loot.PRICE and loot.chests.has(chest), "Leave without paying")
	await _tap(KEY_E)
	var card := menu.buttons.get_child(0) as BaseButton
	_check(card.get("title") == offer, "Reopen same offer")
	var before := loot.effects.ranks.duplicate()
	await _tap(KEY_1)
	card.pressed.emit()
	_check(not paused and run.gold == 0 and loot.chests.is_empty(), "One payment consumes one coffin")
	_check(current_scene.get_node("hud/Gold").text == "0 Gold", "Refresh wallet")
	var gained := 0
	for i in before.size():
		gained += loot.effects.ranks[i] - before[i]
	_check(gained == 1, "Only one relic")
	# A duplicate input must not charge twice even if the wallet can afford it.
	run.elapsed = 240.0
	for tick in 4:
		await physics_frame
	for i in Loot.PRICE * 2:
		run.collect_gold()
	await _approach(loot.chests[0])
	await _tap(KEY_E)
	loot.player.add_xp(loot.player.xp_needed)
	var second := menu.buttons.get_child(1) as BaseButton
	second.pressed.emit()
	second.pressed.emit()
	_check(run.gold == Loot.PRICE and loot.chests.is_empty(), "No duplicate debit with spare gold")
	_check(paused and menu.pending == 1 and not menu.choosing_relic, "Pending charm survives purchase")
	await _tap(KEY_1)
	_check(not paused, "Resume after charm")
	loot.shrines.active = 2
	loot.shrines._open()
	await _free_choice()
	_check(loot.shrines.spent[2] and loot.chests.is_empty(), "Pallbearer reward stays free")
	await _capped_offers()
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	print("Coffin price failures ", failures)
	quit(1 if failures else 0)

func _capped_offers() -> void:
	var fx := loot.effects
	var menu := loot.choices
	var gold := loot.run.gold
	var chest := loot._spawn(loot.player.position)
	loot._shops[chest] = Loot.Relic.STORM
	fx.ranks.assign([2, 1, 0, 0, 0, 0])
	await _approach(chest)
	await _tap(KEY_E)
	var first = menu.buttons.get_child(0)
	_check(first.title == "Storm Pendant" and first.detail.contains("4 foes"), "Preview the bonus arc before buying")
	_check(fx.ranks[Loot.Relic.STORM] == 1, "Preview leaves ranks intact")
	await _tap(KEY_ESCAPE)
	fx.ranks[Loot.Relic.STORM] = 2
	await _tap(KEY_E)
	_check(menu.buttons.get_child_count() == 3, "Replace capped offer with another relic")
	for card in menu.buttons.get_children():
		_check(card.title != "Storm Pendant", "Do not sell an empty third rank")
	await _tap(KEY_ESCAPE)
	_check(loot.run.gold == gold, "Browsing still costs nothing")
	fx.ranks.assign([1, 2, 0, 0, 0, 0])
	await _tap(KEY_E)
	_check(menu.buttons.get_child(0).title == "Storm Pendant", "Third rank still available without the combo")
	await _tap(KEY_ESCAPE)
	loot._shops.erase(chest)
	fx.ranks.assign([3, 2, 3, 3, 3, 2])
	await _tap(KEY_E)
	await _tap(KEY_SPACE)
	_check(menu.buttons.get_child_count() == 1 and menu.buttons.get_child(0).title == "Phantom Cloak", "Last useful free choice")
	await _tap(KEY_1)
	_check(not paused and loot.run.gold == gold and fx.ranks[Loot.Relic.CLOAK] == 3, "Finish without charge")
	var spare := loot._spawn(loot.player.position)
	await _approach(spare)
	await _tap(KEY_E)
	_check(not paused and loot.chests.has(spare) and loot.prompt.text.contains("full power"), "No empty hand at cap")
