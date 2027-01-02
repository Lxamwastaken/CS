extends "res://ui/charm.gd"

const Relic := preload("res://relics/relic.gd")
const BONE := Color("#f3deba")
const BRASS := Color("#d89b5c")
var title: String
var detail: String
var badge: Texture2D
var rank_text: String

func setup_relic(id: int, ranks: Array[int], index: int) -> void:
	_setup_tag(index)
	title = Relic.NAMES[id]
	var preview := ranks.duplicate()
	preview[id] += 1
	detail = Relic.describe(id, preview)
	badge = Relic.icon(id)
	rank_text = "RANK  " + Relic.RANKS[ranks[id]]
	accessibility_name = "%d. %s. %s. %s" % [key, title, rank_text, detail]

func _draw() -> void:
	# Keep the existing tag hitboxes, focus lift and number keys.
	var offset := Vector2.DOWN * (30 - 22 * _lift)
	var paint := BRASS if has_focus() else Color("#756254")
	draw_set_transform(offset)
	_tile(Color("#183633") if has_focus() else Color("#191820"), paint)
	draw_texture_rect(badge, Rect2(64, 80, 272, 234), false)
	draw_string(TYPE, Vector2(28, 355), title, HORIZONTAL_ALIGNMENT_CENTER, 344, 38, BONE)
	draw_string(TYPE, Vector2(30, 394), rank_text, HORIZONTAL_ALIGNMENT_CENTER, 340, 21, BRASS)
	draw_multiline_string(get_theme_default_font(), Vector2(30, 428), detail,
			HORIZONTAL_ALIGNMENT_CENTER, 340, 24, -1, Color("#bccebf"))
	draw_line(Vector2(78,521), Vector2(156,521), paint, 2)
	draw_line(Vector2(244,521), Vector2(322,521), paint, 2)
	draw_string(TYPE, Vector2(175,533), str(key), HORIZONTAL_ALIGNMENT_CENTER, 50, 32, BRASS if has_focus() else BONE)
