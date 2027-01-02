extends Node3D
## Crossing a shrine never starts a fight on its own.
signal coffin_unlocked(at: Vector3)

const Stonework := preload("res://traversal/shrines/stonework.gd")
const Coffin := preload("res://relics/coffin.gd")
const Visitor := preload("res://Pursuit/visitor.gd")
const Spawner := preload("res://systems/spawner.gd")
const Pursuit := preload("res://Pursuit/pursuit_spawner.gd")
const ALTARS := [Vector2(-5,-15.5), Vector2(-22,6)]
const ARRIVALS := [Vector2(4,-14), Vector2(-22,-2)]
const CACHES := [Vector2(22,11), Vector2(-25,-22)]
const DIRECTIONS := ["ahead", "ahead right", "right", "back right", "behind", "back left", "left", "ahead left"]
const DODGES := ["Leave the circle", "Jump as the wave reaches you", "Take the gap"]
const DURATION := 18.0
enum State { IDLE, HUNT, OPEN }

## Pairs in world X/Z, in the same order for each route.
@export var altar_sites := PackedVector2Array(ALTARS)
@export var arrival_sites := PackedVector2Array(ARRIVALS)
@export var cache_sites := PackedVector2Array(CACHES)
@export var keepers: Array[Visitor.Species] = [Visitor.Species.TOLLMAN, Visitor.Species.TOLLMAN]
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
var spent: Array[bool] = []
var keeper: Visitor
var altars: Array[MeshInstance3D] = []
var seals: Array[MeshInstance3D] = []
var chests: Array[MeshInstance3D] = []
var lids: Array[MeshInstance3D] = []
var expires := 0.0
var art := Stonework.new()

func _ground(spot: Vector2) -> Vector3:
	var point := Vector3(spot.x, 0, spot.y)
	point.y = course.height_at(point)
	return point

func _ready() -> void:
	spent.resize(keepers.size())
	assert(altar_sites.size() == spent.size() and arrival_sites.size() == spent.size() and cache_sites.size() == spent.size())
	for i in altar_sites.size():
		var vault := keepers[i] == Visitor.Species.PALLBEARER
		var altar := art.vault() if vault else art.shrine()
		add_child(altar)
		altar.position = _ground(altar_sites[i])
		altars.append(altar)
		var seal := art.diadem() if vault else art.seal()
		add_child(seal)
		_seat(seal, altar.position)
		seals.append(seal)
		var chest := Coffin.build() if vault else art.coffer()
		add_child(chest)
		chest.position = _ground(cache_sites[i])
		chests.append(chest)
		if vault:
			# The closed shell is scenery until the keeper dies. Only Relics
			# can offer the unlocked coffin to the shared interaction key.
			chest.position.y += 0.24
			chest.rotation.y = atan2(-chest.position.x, -chest.position.z)
			lids.append(chest.get_node("Lid"))
			continue
		chest.rotation.y = PI if i == 0 else 0.0
		chest.hide()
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
	# Keep an ongoing keeper hunt below the threat and power rows during the finale.
	prompt.position.y = 224.0 if spawner.boss_spawned or run.frenzy else 76.0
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
				_guide_keeper()
		State.OPEN:
			var chest := chests[active]
			var delta_pos := player.global_position - chest.global_position
			_point_to("Jade chest", chest.global_position)
			if Vector2(delta_pos.x, delta_pos.z).length() < 2.1 and absf(delta_pos.y) < 3.5:
				if $"../hud".offer("Claim jade chest"):
					_claim()

func _guide_keeper() -> void:
	var title := "Crowned %s    %d/%d HP" % [Pursuit.KINDS[keeper.species], keeper.health, keeper.max_health]
	if keeper.warning_active():
		prompt.text = "%s    /    %s" % [title, DODGES[keeper.pattern]]
		prompt.show()
		return
	_point_to(title, keeper.global_position)

func _offer() -> void:
	prompt.hide()
	if spawner.boss_spawned or run.frenzy or (not spawner.gate_required and run.elapsed >= run.boss_time):
		for seal in seals:
			seal.hide()
		return
	var nearest := guide_radius
	for i in altar_sites.size():
		if spent[i]:
			continue
		var distance := player.global_position.distance_to(altars[i].position)
		if distance > 4.0:
			if distance <= nearest:
				nearest = distance
				_point_to("Optional %s shrine" % Pursuit.KINDS[keepers[i]], altars[i].position)
			continue
		prompt.show()
		if (get_tree().get_node_count_in_group(&"enemies") >= spawner.max_enemies
				or get_tree().get_node_count_in_group(&"pursuit_visitors") >= 2):
			prompt.text = "Clear a pursuer to wake the shrine"
			if guide_radius > 0:
				prompt.text = "Clear a pursuer to challenge the Crowned %s" % Pursuit.KINDS[keepers[i]]
			$"../hud".offer("Clear a pursuer first", false)
			return
		var prize := "1 relic" if keepers[i] == Visitor.Species.PALLBEARER else "1 charm + Twin jade"
		prompt.text = "Crowned %s    /    %s" % [Pursuit.KINDS[keepers[i]], prize]
		if $"../hud".offer("Challenge Crowned %s" % Pursuit.KINDS[keepers[i]]):
			_wake(i)
		return

func _wake(i: int) -> void:
	active = i
	state = State.HUNT
	seals[i].hide()
	keeper = Pursuit.CAST[keepers[i]].instantiate() as Visitor
	keeper.crowned = true
	keeper.target = player
	var base_hp := 320 if keeper.species == Visitor.Species.PALLBEARER else 180
	# Snapshot the challenge on activation. Take the higher of the time
	# and level curves so a fast build never pays both multipliers.
	var timed_hp := roundi(base_hp * (1.0 + floorf(run.elapsed / 30.0) * 0.5 * spawner.health_growth_per_minute))
	var early := clampi(player.level - 4, 0, 16)
	var late := clampi(player.level - 20, 0, 20)
	keeper.max_health = maxi(timed_hp, base_hp + 90 * early + 45 * late)
	keeper.attack_damage = 15 + roundi(10.0 * early / 16.0)
	if keeper.species == Visitor.Species.PALLBEARER:
		keeper.attack_tempo = 1.35
	elif keeper.species == Visitor.Species.TOLLMAN:
		keeper.attack_tempo = lerpf(1.0, 1.25, early / 16.0)
	keeper.speed = 4.1
	keeper.position = _ground(arrival_sites[i]) + Vector3.UP * 0.02
	keeper._deployed = true
	keeper.died.connect(_open)
	add_child(keeper)
	keeper.add_to_group("kind_" + Pursuit.KINDS[keeper.species])
	keeper.reset_physics_interpolation()
	var crown := art.diadem() if keeper.species == Visitor.Species.PALLBEARER else art.crown()
	keeper.pivot.add_child(crown)
	crown.position.y = 2.38
	chime.pitch_scale = 0.82
	chime.play()

func _point_to(what: String, where: Vector3) -> void:
	var offset := (where - player.global_position).rotated(Vector3.UP, -player.view_yaw)
	var index := posmod(roundi(atan2(offset.x, -offset.z) / (PI * 0.25)), 8)
	prompt.text = "%s    /    %d m %s" % [what, ceili(offset.length()), DIRECTIONS[index]]
	prompt.show()

func _open() -> void:
	chime.pitch_scale = 1.22
	chime.play()
	if keepers[active] == Visitor.Species.PALLBEARER:
		var site := active
		spent[site] = true
		altars[site].hide()
		chests[site].hide()
		active = -1
		state = State.IDLE
		prompt.hide()
		coffin_unlocked.emit(_ground(cache_sites[site]))
		return
	state = State.OPEN
	var chest := chests[active]
	chest.show()
	_seat(seals[active], chest.position)
	var swing := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	swing.tween_property(lids[active], "rotation:x", -1.83, 0.42)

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
