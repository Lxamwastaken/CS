extends TextureRect
## Draw in whole blocks so the horizon stays sharp even with UI scaling.
func _draw() -> void:
	if name != "Garden":
		var origin := size * 0.5
		for i in 15:
			var x := (i - 7) * 9
			var h: int = 4 if i < 11 else [8, 16, 8, 4][i - 11]
			draw_rect(Rect2(origin.x + (-x - 8 if flip_h else x), origin.y - h / 2.0, 8, h), Color("#db9851"))
		return
	draw_set_transform(Vector2(0, 0), 0, Vector2(5, 5))
	# A broken aqueduct against the last light.
	for y in range(-10, 11):
		var half := floori(sqrt(110 - y * y))
		draw_rect(Rect2(45 - half, 13 + y, half * 2, 1), Color("#ffda80") if y < 2 else Color("#ec8444"))
	for x in range(3, 87):
		var crest := 12 + mini(abs(x - 24), abs(x - 67)) / 2
		var floor_y := 27 - absi(x - 45) / 8
		if crest < floor_y:
			draw_rect(Rect2(x, crest, 1, floor_y - crest), Color("#46605b"))
		if x > 10 and x < 80:
			var height := 2 + (x * 7 % 3)
			draw_rect(Rect2(x, floor_y - height, 1, height), Color("#1e3032"))
	for x in [22, 31, 40, 49, 58, 67]:
		draw_rect(Rect2(x, 16, 3, 10), Color("#18212b"))
		draw_rect(Rect2(x - 1, 15, 5, 3), Color("#18212b"))
	draw_rect(Rect2(20, 14, 52, 2), Color("#18212b"))
	draw_rect(Rect2(20, 13, 52, 1), Color("#e1ab66"))
	for x in [18, 25, 62, 71]:
		draw_rect(Rect2(x, 10, 2, 5), Color("#18212b"))
		draw_rect(Rect2(x - 1, 9, 4, 2), Color("#18212b"))
	for point in [Vector2(8, 13), Vector2(28, 5), Vector2(75, 6), Vector2(82, 15)]:
		draw_rect(Rect2(point, Vector2(1, 3)), Color("#ffda80"))
		draw_rect(Rect2(point + Vector2(-1, 1), Vector2(3, 1)), Color("#ffda80"))
