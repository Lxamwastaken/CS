class_name Gem
extends Area3D

@export var xp_value: int = 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		print("collected ", xp_value, " xp")    # temporary
		queue_free()                                 # remove the gem
