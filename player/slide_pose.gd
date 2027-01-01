extends Node
## Blend over the Thief's fresh locomotion pose, before kunai sample the wrist.
## Local angles in degrees. The right heel leads, with the left leg tucked in.
const POSE := {
	"Spine": Vector3(20, 9, 7),
	"Chest": Vector3(13, 12, 4),
	"Neck": Vector3(-13, -9, -6),
	"Head": Vector3(-23, -12, -3),
	"Thigh_R": Vector3(96, -8, 0),
	"Shin_R": Vector3(-16, 0, 0),
	"Foot_R": Vector3(-7, -9, 0),
	"Toe_R": Vector3.ZERO,
	"Thigh_L": Vector3(140, 36, 0),
	"Shin_L": Vector3(-109, 0, 0),
	"Foot_L": Vector3(-31, -10, 0),
	"Toe_L": Vector3.ZERO,
	"Clavicle_L": Vector3.ZERO,
	"UpperArm_L": Vector3(-87, 0, -25),
	"Forearm_L": Vector3(16, 0, -5),
	"Hand_L": Vector3(-36, 0, 0),
	"Scarf1": Vector3(-69, -20, -6),
	"Scarf2": Vector3(-37, 2, 3),
}
const THROW_ARM := {
	"Clavicle_R": Vector3.ZERO,
	"UpperArm_R": Vector3(-2, 0, 32),
	"Forearm_R": Vector3(65, 18, 0),
	"Hand_R": Vector3.ZERO,
}

@onready var player := get_parent() as Player
@onready var rig := player.thief.get_node("Skeleton3D") as Skeleton3D
@onready var hips := rig.find_bone("Hips")
@onready var boots := [rig.find_bone("Foot_L"), rig.find_bone("Foot_R")]
@onready var course := get_tree().get_first_node_in_group(&"course") as HighRoad
var pose: Dictionary[int, Quaternion] = {}
var arm: Dictionary[int, Quaternion] = {}
var blend := 0.0
var tilt := Quaternion.IDENTITY

func _ready() -> void:
	process_priority = 1
	for bone: String in POSE:
		pose[rig.find_bone(bone)] = Quaternion.from_euler(POSE[bone] * (PI / 180.0))
	for bone: String in THROW_ARM:
		arm[rig.find_bone(bone)] = Quaternion.from_euler(THROW_ARM[bone] * (PI / 180.0))

func _process(delta: float) -> void:
	var grounded := player.is_on_floor()
	var sliding := player.sliding and grounded
	if not sliding and blend <= 0.0:
		return
	if player.thief.get("action") != "":
		blend = 0.0
		return
	var up := Vector3.UP
	if grounded:
		up = rig.global_basis.inverse() * player.get_floor_normal()
		if course and up.z < 0.0:
			# The leading boot reaches the flat takeoff stripe before the hips.
			var heel := player.global_position - rig.global_basis.z * 0.72
			var rise := course.height_at(heel) - course.height_at(player.global_position)
			up.z = clampf(up.y * rise / 0.72, up.z, 0.0)
			up = up.normalized()
	if sliding:
		tilt = Quaternion(Vector3.UP, up.normalized())
	var recovery := 0.12 if grounded else 0.07
	blend = move_toward(blend, 1.0 if sliding else 0.0, delta / (0.09 if sliding else recovery))
	var weight := smoothstep(0.0, 1.0, blend)
	var seat := tilt * Vector3(0.0, 0.13, 0.10)
	rig.set_bone_pose_position(hips, rig.get_bone_pose_position(hips).lerp(seat, weight))
	rig.set_bone_pose_rotation(hips, rig.get_bone_pose_rotation(hips).slerp(tilt, weight))
	_apply(pose, weight)
	if grounded and weight > 0.0:
		_keep_boots_above_floor(up)
	# Leave the throwing arm free through the release.
	var clip := player.thief.get("overlay") as Animation
	if clip:
		var age := float(player.thief.get("age"))
		weight *= 1.0 - smoothstep(0.0, 0.053, age) * smoothstep(0.0, 0.098, clip.length - age)
	_apply(arm, weight)

func _apply(rotations: Dictionary[int, Quaternion], weight: float) -> void:
	for bone: int in rotations:
		var source := rig.get_bone_pose_rotation(bone)
		rig.set_bone_pose_rotation(bone, source.slerp(rotations[bone], weight).normalized())

func _keep_boots_above_floor(normal: Vector3) -> void:
	# Blending straight legs with a running stride can push a boot through the floor.
	var lift := 0.0
	for foot: int in boots:
		var ankle := rig.get_bone_global_pose(foot)
		lift = maxf(lift, 0.11 - normal.dot(ankle.origin))
		var toe := ankle * Vector3(0, -0.06, -0.13)
		lift = maxf(lift, 0.045 - normal.dot(toe))
	if lift > 0.0:
		rig.set_bone_pose_position(hips, rig.get_bone_pose_position(hips) + normal * lift)
