extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/measure_vale_opening.gd -- --layout-seed=42
## Repeat with --vale-swarms. Same input schedule and first-slot pick policy.
## Add --focus-crescent to collect the blade and spend available picks on it.
const KEYS := [KEY_W, KEY_D, KEY_S, KEY_A]
var hits := 0
var last_hp := 100
var first_hit := -1.0
var last_hit := 0.0
var longest := 0.0
var run: RunManager

func _initialize() -> void:
	_run.call_deferred()

func _key(code: Key, down: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = down
	Input.parse_input_event(key)
	Input.flush_buffered_events()

func _health(hp: int, _maximum: int) -> void:
	if hp < last_hp:
		hits += 1
		if first_hit < 0:
			first_hit = run.elapsed
		longest = maxf(longest, run.elapsed - last_hit)
		last_hit = run.elapsed
	last_hp = hp

func _run() -> void:
	seed(42)
	change_scene_to_file("res://traversal/sunfall_vale.tscn")
	await scene_changed
	run = current_scene.get_node("RunManager")
	var player: Player = current_scene.get_node("Player")
	var waves = current_scene.get_node("Spawner")
	var menu = current_scene.get_node("level_up")
	player.health_changed.connect(_health)
	var limit := 90 if "--short" in OS.get_cmdline_user_args() else 300
	var focus := "--focus-crescent" in OS.get_cmdline_user_args()
	var step := 0
	var peak := 0
	var times := PackedInt64Array()
	var held := KEY_NONE
	var window := 30
	while run.running and run.elapsed < limit and step < 18010:
		if paused:
			if not menu.visible or menu.pending <= 0:
				break
			var before: int = menu.pending
			var choice := KEY_4 if focus and menu.buttons.get_child_count() == 4 else KEY_1
			_key(choice, true)
			_key(choice, false)
			if menu.pending >= before:
				quit(1)
				return
			await process_frame
			continue
		if focus and step in [58, 60]:
			_key(KEY_E, step == 58)
		if step % 180 == 0:
			if held != KEY_NONE:
				_key(held, false)
			held = KEYS[(step / 180) % 4]
			_key(held, true)
		var start := Time.get_ticks_usec()
		await process_frame
		times.append(Time.get_ticks_usec() - start)
		step += 1
		peak = maxi(peak, get_node_count_in_group("enemies"))
		if run.elapsed >= window:
			print("OPEN t=", window, " arrivals=", waves._arrivals, " peak=", peak, " hits=", hits, " level=", player.level)
			window += 30
	_key(held, false)
	_key(KEY_E, false)
	print("LOADOUT crescent=", player.crescent.equipped, " damage=", player.crescent.damage,
			" cooldown=", player.crescent.cooldown, " sources=", run.damage_by_source)
	times.sort()
	print("OPEN end=%.2f hp=%d hits=%d first=%.2f longest=%.2f arrivals=%d peak=%d level=%d gold=%d p95_us=%d" % [
		run.elapsed, player.health, hits, first_hit, maxf(longest, run.elapsed - last_hit),
		waves._arrivals, peak, player.level, run.gold, times[int(times.size() * 0.95)]])
	var ok := (run.elapsed >= limit or player.health == 0) and player.crescent.equipped == focus
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(160)
	await process_frame
	quit(0 if ok else 1)
