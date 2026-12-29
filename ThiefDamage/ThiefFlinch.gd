extends SkeletonModifier3D
## Adds a pose after the Thief's movement, attack and cape animations.
## The skeleton restores its animated pose after each modifier pass.

var _spine: int
var _chest: int
var _neck: int
var _shoulder: int
var _cloth: int
var _weight: float = 0.0
var _cloth_weight: float = 0.0

func _ready() -> void:
	var rig: Skeleton3D = get_skeleton()
	_spine = rig.find_bone("Spine")
	_chest = rig.find_bone("Chest")
	_neck = rig.find_bone("Neck")
	_shoulder = rig.find_bone("Clavicle_R")
	_cloth = rig.find_bone("Scarf1")

# Snap into the hit and release. Let the scarf settle a few frames later.
func pose(t: float, amount: float) -> void:
	_weight = amount * smoothstep(0.0, 0.24, t) * (1.0 - smoothstep(0.24, 0.94, t))
	_cloth_weight = amount * smoothstep(0.12, 0.46, t) * (1.0 - smoothstep(0.46, 1.0, t))
	active = t < 1.0 and amount > 0.0

func _process_modification_with_delta(_delta: float) -> void:
	var rig: Skeleton3D = get_skeleton()
	_bend(rig, _spine, Vector3(-6, 2, -3), _weight)
	_bend(rig, _chest, Vector3(-8, 6, -4), _weight)
	_bend(rig, _neck, Vector3(5, -3, 2), _weight)
	_bend(rig, _shoulder, Vector3(1, -6, -7), _weight)
	_bend(rig, _cloth, Vector3(-10, 1, 5), _cloth_weight)

func _bend(rig: Skeleton3D, index: int, degrees: Vector3, amount: float) -> void:
	if index < 0 or amount <= 0.0:
		return
	var offset: Quaternion = Quaternion.from_euler(degrees * (PI / 180.0) * amount)
	var animated: Quaternion = rig.get_bone_pose_rotation(index)
	rig.set_bone_pose_rotation(index, (animated * offset).normalized())
