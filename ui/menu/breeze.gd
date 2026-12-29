extends Control

# Title illustration coordinates. Keep these out of the run's random stream.
var _time := 0.0

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	for i in 12:
		var phase := fmod(_time * (0.053 + 0.011 * (i % 4)) + i * 0.37, 1.0)
		var x := 822.0 + i * 91.0 - 198.0 * phase + 39.0 * sin(phase * 11.0 + i)
		var y := 790.0 * phase + 62.0
		var p := Vector2(x, y)
		var tip := Vector2(13, 0).rotated(sin(_time * 1.6 + i) * 0.8 - 0.4)
		var side := tip.orthogonal() * (0.22 + 0.16 * cos(_time * 2.3 + i))
		var color := Color("#ffc75d")
		color.a = smoothstep(0.0, 0.12, phase) * smoothstep(0.0, 0.18, 1.0 - phase)
		draw_colored_polygon([p - tip, p + side, p + tip, p - side], color)
	for i in 8:
		var pulse := sin(_time * 2.5 + i * 4.3)
		var pos := Vector2(1283 - i * 33 + 12 * pulse, 725 + i * 17)
		var half_width := Vector2(15 + pulse * 12, 0)
		draw_line(pos - half_width, pos + half_width, Color("#fff5ce"), 3.0)
