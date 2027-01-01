extends Node3D
## Two optional detours. Crossing a shrine never starts a fight on its own.
const Stonework := preload("res://traversal/shrines/stonework.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
const Spawner := preload("res://systems/spawner.gd")
const Pursuit := preload("res://Pursuit/pursuit_spawner.gd")
const ALTARS := [Vector2(-5,-15.5), Vector2(-22,6)]
const ARRIVALS := [Vector2(4,-14), Vector2(-22,-2)]
const CACHES := [Vector2(22,11), Vector2(-25,-22)]
const DIRECTIONS := ["ahead", "ahead right", "right", "back right", "behind", "back left", "left", "ahead left"]
const DURATION := 18.0
enum State { IDLE, HUNT, OPEN }

## Pairs in world X/Z, in the same order for each route.
@export var altar_sites := PackedVector2Array(ALTARS)
@export var arrival_sites := PackedVector2Array(ARRIVALS)
@export var cache_sites := PackedVector2Array(CACHES)
@export var west_keeper := Visitor.Species.TOLLMAN
@export var guide_radius := 0.0

@onready var player: Player = $"../Player"
@onready var spawner: Spawner = $"../Spawner"
@onready var course: HighRoad = $"../Course"
@onready var run: RunManager = $"../RunManager"
@onready var prompt: Label = $Guide/Prompt
@onready var boost: Label = $Guide/Boost
@onready var chime: AudioStreamPlayer = $Chime
var state := State.IDLE
var active := -1
var spent: Array[bool] = [false, false]
var keeper: Visitor
var altars: Array[MeshInstance3D] = []
var seals: Array[MeshInstance3D] = []
var chests: Array[MeshInstance3D] = []
var lids: Array[MeshInstance3D] = []
var expires := 0.0
var art := Stonework.new()

func _species(i: int) -> int:
	return west_keeper if i == 1 else Visitor.Species.TOLLMAN

func _ground(spot: Vector2) -> Vector3:
	var point := Vector3(spot.x, 0, spot.y)
	point.y = course.height_at(point)
	return point

func _ready() -> void:
	assert(altar_sites.size() == spent.size() and arrival_sites.size() == spent.size() and cache_sites.size() == spent.size())
	for i in altar_sites.size():
		var altar := art.shrine()
		add_child(altar)
		altar.position = _ground(altar_sites[i])
		altars.append(altar)
		var seal := art.seal()
		add_child(seal)
		_seat(seal, altar.position)
		seals.append(seal)
		var chest := art.coffer()
		add_child(chest)
		chest.position = _ground(cache_sites[i])
		chest.rotation.y = PI if i == 0 else 0.0
		chest.hide()
		chests.append(chest)
		var lid := art.lid()
		chest.add_child(lid)
		lid.position = Vector3(0,0.72,-0.55)
		lids.append(lid)

func _seat(seal: Node3D, at: Vector3) -> void:
	seal.position = at + Vector3.UP * 1.36
	seal.show()

func _process(_delta: float) -> void:
	var eye := get_viewport().get_camera_3d().get_camera_transform().origin
	var focus := player.get_global_transform_interpolated().origin + Vector3.UP * 1.15
	for i in altars.size():
		_fade(altars[i], eye, focus)
		if seals[i].visible:
			_fade(seals[i], eye, focus)
		if chests[i].visible:
			_fade(chests[i], eye, focus)
			_fade(lids[i], eye, focus)

func _fade(part: MeshInstance3D, eye: Vector3, focus: Vector3) -> void:
	# Fade before the stone or swinging lid can cover the Thief's silhouette.
	var box := part.get_aabb()
	var centre := part.global_transform * box.get_center()
	var nearest := Geometry3D.get_closest_point_to_segment(centre, eye, focus)
	var clearance := centre.distance_to(nearest) - box.size.length() * 0.5
	part.transparency = 1.0 - smoothstep(0.0, 0.52, clearance)

func _physics_process(_delta: float) -> void:
	if player.health <= 0 or not run.running:
		return
	if expires > 0:
		var remaining := expires - run.elapsed
		if remaining <= 0:
			player.auto_attack.bonus_targets = 0
			expires = 0
			boost.hide()
		else:
			boost.text = "Twin jade   +2 targets    %d s" % ceili(remaining)
	for i in seals.size():
		if seals[i].visible:
			seals[i].rotation.y = run.elapsed * 1.8
			var base := chests[i].position.y + 2.3 if active == i else altars[i].position.y + 1.36
			seals[i].position.y = base + 0.09 * sin(run.elapsed * 3.2)
	match state:
		State.IDLE:
			_offer()
		State.HUNT:
			if not is_instance_valid(keeper) or keeper.is_queued_for_deletion():
				# A removed enemy (e.g. a fall) cannot strand the route or grant loot.
				_seat(seals[active], _ground(altar_sites[active]))
				active = -1
				state = State.IDLE
				prompt.hide()
			else:
				_point_to("Crowned " + Pursuit.KINDS[keeper.species], keeper.global_position)
		State.OPEN:
			var chest := chests[active]
			var delta_pos := player.global_position - chest.global_position
			_point_to("Jade chest", chest.global_position)
			if Vector2(delta_pos.x, delta_pos.z).length() < 2.1 and absf(delta_pos.y) < 3.5:
				_claim()

func _offer() -> void:
	prompt.hide()
	if run.elapsed >= run.boss_time or run.frenzy or spawner.boss_spawned:
		for seal in seals:
			seal.hide()
		return
	for i in altar_sites.size():
		if spent[i]:
			continue
		var distance := player.global_position.distance_to(altars[i].position)
		if distance > 4.0:
			if distance <= guide_radius:
				_point_to("Optional %s shrine" % Pursuit.KINDS[_species(i)], altars[i].position)
			continue
		prompt.show()
		if (get_tree().get_node_count_in_group(&"enemies") >= spawner.max_enemies
				or get_tree().get_node_count_in_group(&"pursuit_visitors") >= 2):
			prompt.text = "Clear a pursuer to wake the shrine"
			if guide_radius > 0:
				prompt.text = "Clear a pursuer to challenge the Crowned %s" % Pursuit.KINDS[_species(i)]
			return
		prompt.text = "E    Challenge the Crowned %s    /    1 charm + Twin jade" % Pursuit.KINDS[_species(i)]
		if Input.is_action_just_pressed(&"wake_shrine"):
			_wake(i)
		return

func _wake(i: int) -> void:
	active = i
	state = State.HUNT
	seals[i].hide()
	keeper = Pursuit.CAST[_species(i)].instantiate() as Visitor
	keeper.target = player
	keeper.max_health = roundi(180 * (1.0 + floorf(run.elapsed / 30.0) * 0.5 * spawner.health_growth_per_minute))
	keeper.attack_damage = 15
	keeper.speed = 4.1
	keeper.position = _ground(arrival_sites[i]) + Vector3.UP * 0.02
	keeper._deployed = true
	keeper.died.connect(_open)
	add_child(keeper)
	keeper.add_to_group("kind_" + Pursuit.KINDS[keeper.species])
	keeper.reset_physics_interpolation()
	var crown := art.crown()
	keeper.pivot.add_child(crown)
	crown.position.y = 2.38
	chime.pitch_scale = 0.82
	chime.play()

func _point_to(what: String, where: Vector3) -> void:
	var offset := (where - player.global_position).rotated(Vector3.UP, -player.view_yaw)
	var index := posmod(roundi(atan2(offset.x, -offset.z) / (PI * 0.25)), 8)
	prompt.offset_top = 127.0 if run.frenzy else 76.0
	prompt.text = "%s    /    %d m %s" % [what, ceili(offset.length()), DIRECTIONS[index]]
	prompt.show()

func _open() -> void:
	state = State.OPEN
	var chest := chests[active]
	chest.show()
	_seat(seals[active], chest.position)
	var swing := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	swing.tween_property(lids[active], "rotation:x", -1.83, 0.42)
	chime.pitch_scale = 1.22
	chime.play()

func _claim() -> void:
	# Commit the pickup before the synchronous level-up pauses the scene.
	spent[active] = true
	seals[active].hide()
	active = -1
	state = State.IDLE
	prompt.hide()
	player.auto_attack.bonus_targets = 2
	expires = maxf(expires, run.elapsed) + DURATION
	boost.text = "Twin jade   +2 targets    %d s" % ceili(expires - run.elapsed)
	boost.show()
	# Award one full level's cost, carrying over any jade already collected.
	player.add_xp(player.xp_needed)
