extends AudioStreamPlayer
## Dry stone steps and a short scuff from Kenney's Impact Sounds.

const STEPS := [
	preload("res://audio/foley/footstep_concrete_001.ogg"),
	preload("res://audio/foley/footstep_concrete_002.ogg"),
]
const SKID := preload("res://audio/foley/footstep_snow_002.ogg")

@onready var player := get_parent() as Player
@onready var animation: AnimationPlayer = $"../Pivot/Thief/AnimationPlayer"
var _foot := -1
var _grounded := false
var _sliding := false
var _quiet := 0.0

func _process(delta: float) -> void:
	_quiet -= delta
	var grounded := player.is_on_floor()
	if player.sliding and not _sliding:
		_play(SKID, -16.0, 1.15)
	elif grounded and not _grounded:
		_play(STEPS[0], -14.0, 0.85)
	elif grounded and not player.sliding and animation.current_animation in ["Walk", "Run", "RunBack", "Strafe_L", "Strafe_R"]:
		# The two feet plant at the start and halfway point of each Thief stride.
		var foot := int(animation.current_animation_position >= animation.current_animation_length * 0.5)
		if foot != _foot and _quiet <= 0.0:
			_play(STEPS[foot], -23.0, 1.02 + 0.09 * foot)
		_foot = foot
	else:
		_foot = -1
	_grounded = grounded
	_sliding = player.sliding

func _play(clip: AudioStream, gain: float, pitch: float) -> void:
	stream = clip
	volume_db = gain
	pitch_scale = pitch
	play()
	_quiet = 0.12
