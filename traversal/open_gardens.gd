extends "res://traversal/course.gd"

func _init() -> void:
	super(90)

func _profile(_x: float, _z: float) -> float:
	return 0.0

func _build() -> void:
	# Ground already supplies the entire flat floor. Avoid a second collision mesh.
	pass
