class_name DamageNumber
extends Label3D

func play(amount: int) -> void:
	text = str(amount)

	var tween: Tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(self, "position:y", position.y + 1.5, 0.6)
	tween.tween_property(self, "modulate:a", 0.0, 0.6)
	tween.tween_property(self, "outline_modulate:a", 0.0, 0.6)

	tween.finished.connect(queue_free)
	
