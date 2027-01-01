extends SceneTree
## godot --headless --fixed-fps 60 --script res://Pursuit/tests/verify.gd
const SCENE := preload("res://Pursuit/Playtest.tscn")
const Spawn := preload("res://Pursuit/pursuit_spawner.gd")
const Unit := preload("res://Pursuit/visitor.gd")
const Mark := preload("res://Pursuit/warning_mark.gd")

var checks := 0
var fails := 0
var run: Node
var player: Player
var spawner: Spawn
var kinds: Array[int] = []
var arrival_times: Array[float] = []
var breaks := 0

func _initialize() -> void:
	_test.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		printerr("FAILED ",message)

func _start() -> void:
	run = SCENE.instantiate()
	root.add_child(run)
	current_scene = run
	spawner = run.get_node("Spawner")
	player = run.get_node("Player")

func _clear() -> void:
	paused = false
	# Audio mixing runs on wall time even in accelerated headless checks.
	for kind in ["AudioStreamPlayer","AudioStreamPlayer3D","AudioStreamPlayer2D"]:
		for node in run.find_children("*", kind, true, false):
			node.call("stop")
	run.process_mode = Node.PROCESS_MODE_DISABLED
	OS.delay_msec(115)
	await process_frame
	run.queue_free()
	await process_frame
	await process_frame
	for i in 8:
		OS.delay_msec(12)
		await process_frame

func _make(i: int) -> Unit:
	var enemy := Spawn.CAST[i].instantiate() as Unit
	enemy.target = player
	spawner.add_child(enemy)
	enemy.global_position = Vector3(0,0.015,-4.15)
	enemy._deployed = true
	return enemy

func _trial(i: int, mode: String) -> void:
	player.health = 100
	player.invuln_timer.stop()
	player.global_position = Vector3(0,0.01,0)
	player.velocity = Vector3.ZERO
	var unit := _make(i)
	for j in 60:
		await physics_frame
		if unit.state == Unit.State.ATTACK:
			break
	_check(unit.state == Unit.State.ATTACK, "attack started "+mode)
	var fx := unit._fx
	_check(fx.global_transform.is_equal_approx(unit._mark.global_transform),"warning and impact align")
	_check(unit.collision_layer == 0 and not player.hurtbox.overlaps_body(unit),"no passive contact")
	_check(unit.is_in_group("enemies") and unit.anim.current_animation == Unit.ACTIONS[i],"rig and target")
	if i == 2:
		_check(Mark.in_lane(unit._mark.to_local(player.global_position)),"first lane aims at the planted foot")
	if mode == "guarded":
		player.invuln_timer.start(3.0)
	if mode == "jump":
		player.global_position.y += 1.0
	if mode in ["outer","outer_jump","outer_cancel","outside","edge"]:
		var distance := 10.8
		if mode == "outside":
			distance = 13.1
		if mode == "edge":
			distance = 12.70
		player.global_position = unit.origin + Vector3.BACK * distance
		if mode == "outer_jump":
			player.global_position.y += 1.0
	if mode == "escape":
		if i == 2:
			player.global_position = unit._mark.to_global(Vector3(0,0,-4))
		else:
			player.global_position.x += 14.0 if i == 1 else 8.0
	if mode == "cancel":
		var mark := unit._mark
		unit.take_damage(999)
		_check(not mark.visible and not has_group(Unit.BUSY),"kill releases the mark")
		_check(not fx.visible and fx.is_queued_for_deletion(),"kill cancels pending effect")
		await process_frame
		_check(not is_instance_valid(unit), "dead visitor removed")
		return
	if mode == "pause":
		var start := unit.age
		paused = true
		for j in 15:
			await process_frame
		_check(is_equal_approx(start,unit.age),"no windup during pause")
		paused = false
	var hit_at := -1.0
	var outer_seen := false
	var emitted := false
	var touched := false
	var clear_gap := true
	var reaches_rim := false
	for j in 170:
		await physics_frame
		if is_instance_valid(fx):
			touched = touched or fx._touched
			if fx._time >= 0.0 and fx.visible:
				emitted = true
				if i == 2 and mode == "escape":
					for v in fx.vertices:
						if absf(v.x) < Mark.LANE_OFFSET - Mark.LANE_HALF - 0.001:
							clear_gap = false
				if i == 1 and mode == "edge" and fx._time > 1.08:
					for v in fx.vertices:
						if v.x >= Mark.WAVE_REACH:
							reaches_rim = true
		if i == 1 and not outer_seen and unit.age > 1.80 and unit.state == Unit.State.ATTACK:
			outer_seen = true
			_check(unit._mark.visible and unit.is_in_group(Unit.BUSY),"outer wave draws and holds its turn")
			_check(unit.anim.current_animation == &"Idle","ring outlives bell animation")
			if mode == "outer_cancel":
				unit.take_damage(999)
				_check(not has_group(Unit.BUSY),"kill while wave is travelling")
				for k in 40:
					await physics_frame
				_check(player.health == 100,"cancelled wave harmless")
				_check(not is_instance_valid(fx),"cancelled wave has no lingering mesh")
				return
		if player.health < 100 and hit_at < 0:
			hit_at = unit.age
		if unit.state == Unit.State.RECOVER:
			break
	_check(unit.state == Unit.State.RECOVER and not has_group(Unit.BUSY),"recovery unlocks")
	if i == 1:
		_check(outer_seen,"wave was not clipped by animation")
		_check(mode != "outer_cancel","cancellation path ran")
	var expect_hit := mode in ["direct","pause","outer","edge"]
	_check(emitted,"visible impact on both hits and misses")
	_check(touched == expect_hit,"contact sparks reserved for actual damage")
	if i == 2 and mode == "escape":
		_check(clear_gap,"all lane fragments remain outside the safe gap")
	if mode == "edge":
		_check(reaches_rim,"the crest reaches the 12.7 m rim")
	if mode == "direct":
		for j in 24:
			await physics_frame
		_check(not is_instance_valid(fx),"finished effects free their mesh")
	var expected_damage: int = [25,5,25][i] if expect_hit else 0
	_check(player.health == 100 - expected_damage,"%s %s hp %d" % [unit.name,mode,player.health])
	if mode in ["outer","edge"]:
		_check(hit_at >= 2.04 and hit_at <= 2.25,"outer crossing at the advertised time")
	if expect_hit:
		_check(hit_at >= Unit.IMPACT[i] - 0.002, "damage never before visible impact")
	unit.queue_free()
	await process_frame

func _spawned(child: Node) -> void:
	if child is Unit:
		kinds.append(child.species)
		arrival_times.append(spawner.run.elapsed)
		child.died.connect(_count_defeat)
		print("Visitor %s %.2f s" % [child.name,spawner.run.elapsed])

func _count_defeat() -> void:
	breaks += 1

# Exercise the real menu and restart path, independently of the solo test scene.
func _check_normal_run() -> void:
	seed(42)
	var title := preload("res://ui/menu/title.tscn").instantiate()
	root.add_child(title)
	current_scene = title
	await process_frame
	var begin := title.get_node("Menu/Center/Box/Home/Start") as Button
	begin.pressed.emit()
	await scene_changed
	run = current_scene
	var clock := run.get_node("RunManager") as RunManager
	var arrivals: Dictionary = {}
	var mixed := false
	for frame in 780:
		await physics_frame
		if paused:
			var menu := run.get_node("level_up") as CanvasLayer
			if not menu.visible:
				break
			var choice := menu.get_node("Center/Box/Buttons").get_child(0) as BaseButton
			choice.pressed.emit()
		var visitors := get_nodes_in_group(&"pursuit_visitors")
		for enemy: Node in visitors:
			var unit := enemy as Unit
			if not arrivals.has(unit.species):
				arrivals[unit.species] = snappedf(clock.elapsed, 0.01)
		if not visitors.is_empty() and get_node_count_in_group(&"enemies") > visitors.size():
			mixed = true
		if mixed and arrivals.size() == Spawn.CAST.size():
			break
	print("Begin run arrivals ",arrivals," mixed ",mixed)
	_check(mixed,"Begin run mixes ordinary and Pursuit enemies")
	_check(arrivals.has_all([0,1,2]),"Begin run introduces all three visitors")
	var thief := run.get_node("Player") as Player
	if thief.health > 0:
		thief.take_damage(thief.health)
	var restart := run.get_node("CanvasLayer/Center/Box/RestartButton") as Button
	restart.pressed.emit()
	await scene_changed
	run = current_scene
	for frame in 150:
		await physics_frame
		if has_group(&"pursuit_visitors"):
			break
	_check(has_group(&"pursuit_visitors"),"Try again restarts with a visitor")
	await _clear()

# Put the player on the spawn point so a single frame of early contact is observable.
func _arrivals() -> void:
	var scenes: Array[PackedScene] = []
	for entry in spawner.entries:
		scenes.append(entry.scene)
	scenes.append(spawner.boss_scene)
	scenes.append_array(Spawn.CAST)
	player.global_position = Vector3(0,0.02,0)
	var styles := {}
	for scene in scenes:
		var enemy := scene.instantiate() as Enemy
		var layer := enemy.collision_layer
		enemy.target = player
		spawner.add_child(enemy)
		enemy.global_position = player.global_position
		if enemy is Unit:
			enemy._deployed = true
		styles[enemy.arrival_style] = true
		var tag := scene.resource_path.get_file()
		var fx := enemy._arrival
		_check(enemy.is_spawning() and not enemy.pivot.visible,tag+" starts concealed")
		_check(enemy.is_in_group(&"enemies"),tag+" counts toward the cap")
		enemy.take_damage(1)
		_check(enemy.health == enemy.max_health,tag+" ignores damage during entrance")
		var posed := false
		var safe := true
		for frame in 75:
			await physics_frame
			if not enemy.is_spawning():
				break
			if frame == 5:
				var time := fx.elapsed
				paused = true
				for j in 6:
					await process_frame
				paused = false
				_check(is_equal_approx(time,fx.elapsed),tag+" pauses")
			safe = safe and enemy.collision_layer == 0 and not player.hurtbox.overlaps_body(enemy)
			safe = safe and player.auto_attack._nearest(1).is_empty() and not has_group(Unit.BUSY)
			posed = posed or (enemy.pivot.visible and fx.mesh.get_surface_count() > 0
				and not enemy.pivot.transform.is_equal_approx(fx._rest))
		_check(posed and safe,tag+" moves with a visible, harmless floor effect")
		_check(not enemy.is_spawning() and enemy.pivot.visible and enemy.collision_layer == layer,tag+" activates")
		_check(player.auto_attack._nearest(1) == [enemy],tag+" can now be targeted")
		await process_frame
		_check(not is_instance_valid(fx),tag+" frees the effect")
		for frame in 3:
			await physics_frame
		_check(player.hurtbox.overlaps_body(enemy) == (layer != 0),tag+" restores contact rules")
		enemy.queue_free()
		await process_frame
	_check(styles.size() == scenes.size(),"each enemy has a distinct entrance")

# Let the real spawner, throwing timer, enemy AI and damage checks run together.
func _opening_hits(upgrades: int) -> void:
	_start()
	spawner.timer.stop()
	for j in upgrades:
		player.apply_upgrade(preload("res://upgrades/Sharper_Hits.tres"))
	for i in Spawn.CAST.size():
		player.health = player.max_health
		player.invuln_timer.stop()
		player.auto_attack.timer.stop()
		player.auto_attack.focus = null
		player.auto_attack.volley.clear()
		spawner.run.elapsed = 1.0 + 6.0*i
		spawner._spawn_one()
		var unit := get_first_node_in_group(&"pursuit_visitors") as Unit
		_check(unit != null and unit.species == i,"opening spawn "+Spawn.KINDS[i])
		if not unit:
			break
		var initial := unit.health
		_check(initial == [60,120,80][i],Spawn.KINDS[i]+" opening HP")
		var damage := unit.attack_damage
		for tick in 330:
			await physics_frame
			if not is_instance_valid(unit) or player.health < player.max_health:
				break
		var left := unit.health if is_instance_valid(unit) else 0
		print("%s with %d damage per kunai: %d/%d HP at first hit" % [Spawn.KINDS[i],player.auto_attack.damage,left,initial])
		_check(left > 0 and left < initial and player.health == player.max_health - damage,
			Spawn.KINDS[i]+" survives focused fire through the first hit")
		if is_instance_valid(unit):
			unit.queue_free()
		await process_frame
	await _clear()


# At two minutes the normal health curve exceeds each opening minimum.
func _later_waves() -> void:
	_start()
	spawner.timer.stop()
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	for i in Spawn.CAST.size():
		spawner.run.elapsed = 120.0 + i * 6.0
		spawner._spawn_one()
		var visitor := get_first_node_in_group(&"pursuit_visitors") as Unit
		_check(visitor != null and visitor.health == [80,140,120][i],Spawn.KINDS[i]+" retains later scaling")
		if visitor:
			visitor.queue_free()
		await process_frame

	spawner.run.elapsed = spawner.run.boss_time
	await process_frame
	await process_frame
	var boss := get_first_node_in_group(&"enemies") as Enemy
	_check(spawner.boss_spawned and boss != null and boss.is_spawning(),"boss opens with an entrance")
	if boss:
		for frame in 70:
			await physics_frame
			if not boss.is_spawning():
				break
		boss.take_damage(boss.health)
		await process_frame
	_check(spawner.run.frenzy,"defeating the boss starts frenzy")
	spawner.max_enemies = 2
	spawner._on_timer_timeout()
	_check(get_node_count_in_group(&"enemies") == 2 and spawner.run.frenzy_spawned == 2,"arrivals respect the frenzy cap")
	for unit: Enemy in get_nodes_in_group(&"enemies"):
		_check(unit.is_spawning(),"frenzy enemy animates")
	await _clear()


func _test() -> void:
	await _opening_hits(0)
	await _opening_hits(2)
	await _later_waves()
	seed(42)
	_start()
	_check(spawner != null and spawner.player == player, "scene inheritance")
	_check(spawner.entries.size() == 3 and spawner.boss_scene != null, "base roster and boss still exist")
	spawner.timer.stop()
	player.set_physics_process(false)
	player.auto_attack.process_mode = Node.PROCESS_MODE_DISABLED
	player.pickup_range = 0.0
	await _arrivals()
	for i in 3:
		for mode in ["direct","escape","guarded","jump","pause","cancel"]:
			await _trial(i,mode)
	_check(player.contact_damage == 10,"ordinary contact stays at 10")
	_check(is_equal_approx(Mark.wave_radius(0.56),6.35),"old jump timing")
	_check(is_equal_approx(Mark.wave_radius(1.12),12.70),"full wave radius")
	for mode in ["outer","outer_jump","edge","outside","outer_cancel"]:
		await _trial(1,mode)
	_check(not Mark.in_lane(Vector3.ZERO) and Mark.in_lane(Vector3(-1.5,0,-3)) and Mark.in_lane(Vector3(1.5,0,-3)),"fork has two live lanes and a safe centre")
	_check(not Mark.in_lane(Vector3(1.5,0,1)) and not Mark.in_lane(Vector3(1.5,0,-9)), "fork has ends")
	player.global_position = Vector3(0,0,0)
	var first := _make(0)
	var second := _make(1)
	for j in 60:
		await physics_frame
		if has_group(Unit.BUSY) and not second.is_spawning():
			break
	_check(get_node_count_in_group(Unit.BUSY) == 1,"one windup only")
	first.queue_free()
	second.queue_free()
	await process_frame
	spawner.run.frenzy = true
	spawner.run.elapsed = spawner.run.boss_time + 1
	_check(not (spawner._pick_entry().id in Spawn.KINDS),"frenzy uses base spawn table")
	await _clear()
	seed(42)
	_start()
	spawner.child_entered_tree.connect(_spawned)
	var max_busy := 0
	var choices := 0
	var seen := {}
	var normal_wave := false
	# The main branch fires more slowly. Standing still through four heavy
	# blows is now fatal. Play the first dodge using the actual jump input.
	var jumped := false
	var cleared := false
	var hold_frames := 0
	for i in 1580:
		await process_frame
		if paused:
			var menu = run.get_node("level_up")
			if menu.visible:
				var button := menu.buttons.get_child(0) as BaseButton
				button.pressed.emit()
				choices += 1
			else:
				break
		if hold_frames > 0:
			hold_frames -= 1
			if hold_frames == 0:
				Input.action_release("jump")
		for attacker in get_nodes_in_group(Unit.BUSY):
			seen[attacker.species] = true
			if attacker.species == 0 and not jumped and attacker.age >= 0.53:
				jumped = true
				Input.action_press("jump")
				hold_frames = 15
			if attacker.species == 0 and attacker.age >= 0.77 and not cleared:
				cleared = player.global_position.y > 0.6 and player.health == 100
		if spawner.run.elapsed > 14.0 and get_node_count_in_group("enemies") > get_node_count_in_group("pursuit_visitors"):
			normal_wave = true
		max_busy = maxi(max_busy,get_node_count_in_group(Unit.BUSY))
	Input.action_release("jump")
	_check(jumped and cleared, "live input clears the first heavy blow")
	print("Simulation %.2f s, health %d, choices %d, visitors defeated %d, max windups %d" % [spawner.run.elapsed,player.health,choices,breaks,max_busy])
	_check(kinds.slice(0,3) == [0,1,2],"controlled introduction of all three")
	_check(seen.size()==3,"all signature actions started in live play")
	_check(normal_wave,"normal wave resumes")
	_check(max_busy == 1,"only one special in the live encounter")
	_check(breaks >= 1 and player.level >= 2 and choices > 0,"live attack, kill, pickup and level selection")
	await _clear()
	await _check_normal_run()
	print("Pursuit checks: %d passed, %d failed" % [checks-fails,fails])
	quit(1 if fails else 0)
