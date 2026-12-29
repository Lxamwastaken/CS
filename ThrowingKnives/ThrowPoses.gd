extends RefCounted
## Build two private upper-body variations using the Thief's Cast track order.
## The original Animation resource and all locomotion tracks remain untouched.

static func _rotation(rig: Skeleton3D, clip: Animation, tracks: Dictionary, bone: int, time: float) -> Quaternion:
	if bone < 0:
		return Quaternion.IDENTITY
	var index := int(tracks.get(rig.get_bone_name(bone), -1))
	var local := rig.get_bone_rest(bone).basis.orthonormalized().get_rotation_quaternion()
	if index >= 0:
		local = clip.rotation_track_interpolate(index, time)
	return (_rotation(rig, clip, tracks, rig.get_bone_parent(bone), time) * local).normalized()

static func _aim(rig: Skeleton3D, clip: Animation, tracks: Dictionary, name: StringName,
		end: StringName, pull: Vector3, draw: Vector3, release: Vector3, follow: Vector3) -> void:
	var bone := rig.find_bone(name)
	var child := rig.find_bone(end)
	if bone < 0 or child < 0 or not tracks.has(name) or rig.get_bone_parent(child) != bone:
		return
	var index := int(tracks[name])
	var axis := rig.get_bone_rest(child).origin.normalized()
	if axis.is_zero_approx():
		return
	for k: int in clip.track_get_key_count(index):
		var time := clip.track_get_key_time(index, k)
		var weight := smoothstep(0.0, 0.067, time) * (1.0 - smoothstep(0.199, 0.347, time))
		if weight < 0.0001:
			continue
		var parent := _rotation(rig, clip, tracks, rig.get_bone_parent(bone), time)
		var local: Quaternion = clip.track_get_key_value(index, k)
		var aim := pull.lerp(draw, smoothstep(0.066, 0.10, time))
		aim = aim.lerp(release, smoothstep(0.10, 0.133, time))
		aim = aim.lerp(follow, smoothstep(0.133, 0.203, time))
		var before := (local * axis).normalized()
		var after := (parent.inverse() * aim.normalized()).normalized()
		var adjusted := (Quaternion(before, after) * local).normalized()
		clip.track_set_key_value(index, k, local.slerp(adjusted, weight).normalized())

static func make(rig: Skeleton3D, source: Animation, high: bool) -> Animation:
	var clip := source.duplicate() as Animation
	clip.resource_name = "Cast"
	var tracks: Dictionary = {}
	for i: int in clip.get_track_count():
		var path := clip.track_get_path(i)
		if clip.track_get_type(i) == Animation.TYPE_ROTATION_3D and path.get_subname_count() > 0:
			tracks[path.get_subname(0)] = i
	if high:
		_aim(rig, clip, tracks, &"UpperArm_R", &"Forearm_R", Vector3(.63,.48,.54),
			Vector3(.51,.63,-.53), Vector3(.26,.28,-.95), Vector3(.02,.00,-1))
		_aim(rig, clip, tracks, &"Forearm_R", &"Hand_R", Vector3(.20,.97,-.12),
			Vector3(.12,.84,-.53), Vector3(-.07,.22,-.97), Vector3(-.23,-.32,-.92))
	else:
		_aim(rig, clip, tracks, &"UpperArm_R", &"Forearm_R", Vector3(.79,-.43,.44),
			Vector3(.96,-.32,-.09), Vector3(.68,-.36,-.66), Vector3(.22,-.23,-.94))
		_aim(rig, clip, tracks, &"Forearm_R", &"Hand_R", Vector3(.73,-.18,-.63),
			Vector3(.46,-.10,-.91), Vector3(-.04,-.14,-.99), Vector3(-.48,-.10,-.87))
	if tracks.has(&"Fingers_R"):
		var index := int(tracks[&"Fingers_R"])
		for k: int in clip.track_get_key_count(index):
			var t := clip.track_get_key_time(index, k)
			var grip := smoothstep(0.0, 0.03, t) * (1.0 - smoothstep(0.106, 0.161, t))
			var q: Quaternion = clip.track_get_key_value(index, k)
			clip.track_set_key_value(index, k, q.slerp(Quaternion(Vector3.BACK, -0.93), grip))
	return clip
