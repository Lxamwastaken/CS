extends "res://ui/charm.gd"

const Relic := preload("res://relics/relic.gd")
const BONE := Color("#f3deba")
const BRASS := Color("#d89b5c")
const PLATE := [Vector2(8,76), Vector2(74,12), Vector2(326,12), Vector2(392,76),
		Vector2(374,548), Vector2(334,580), Vector2(66,580), Vector2(26,548)]
var title: String
var detail: String
var badge: Texture2D
var rank_text: String

func setup_relic(id: int, rank: int, index: int) -> void:
	_setup_tag(index)
	title = Relic.NAMES[id]
	detail = Relic.describe(id, rank)
	badge = Relic.icon(id)
	rank_text = "RANK  " + Relic.RANKS[rank - 1]
	accessibility_name = "%d. %s. %s. %s" % [key, title, rank_text, detail]

func icon_center() -> Vector2:
	return global_position + Vector2(200, 227 - 22 * _lift)

func _draw() -> void:
	# Keep the existing tag hitboxes, focus lift and number keys.
	var offset := Vector2.DOWN * (30 - 22 * _lift)
	var paint := BRASS if has_focus() else Color("#756254")
	draw_set_transform(offset)
	draw_colored_polygon(PLATE, Color("#251b21"))
	draw_set_transform(offset + Vector2.UP * 8)
	draw_colored_polygon(PLATE, paint)
	draw_set_transform(offset + Vector2(7,-1), 0, Vector2(0.965,0.972))
	draw_colored_polygon(PLATE, Color("#183633") if has_focus() else Color("#152326"))
	draw_set_transform(offset)
	for x in [52, 348]:
		var p := Vector2(x, 78)
		draw_colored_polygon([p+Vector2(-7,-4), p+Vector2(2,-9), p+Vector2(9,0),
				p+Vector2(1,8), p+Vector2(-8,5)], paint)
	draw_texture_rect(badge, Rect2(64, 80, 272, 234), false)
	draw_string(TYPE, Vector2(28, 355), title, HORIZONTAL_ALIGNMENT_CENTER, 344, 38, BONE)
	draw_string(TYPE, Vector2(30, 394), rank_text, HORIZONTAL_ALIGNMENT_CENTER, 340, 21, BRASS)
	draw_multiline_string(get_theme_default_font(), Vector2(30, 428), detail,
			HORIZONTAL_ALIGNMENT_CENTER, 340, 24, -1, Color("#bccebf"))
	draw_line(Vector2(78,521), Vector2(156,521), paint, 2)
	draw_line(Vector2(244,521), Vector2(322,521), paint, 2)
	draw_string(TYPE, Vector2(175,533), str(key), HORIZONTAL_ALIGNMENT_CENTER, 50, 32, BRASS if has_focus() else BONE)
