extends "res://ui/charm.gd"

const Relic := preload("res://relics/relic.gd")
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

func _draw_face() -> void:
	draw_texture_rect(badge, Rect2(72, 100, 256, 220), false)
	draw_string(TYPE, Vector2(28, 355), title, HORIZONTAL_ALIGNMENT_CENTER, 344, 38, INK)
	# Leave the ends of the painted divider framing the rank.
	draw_rect(Rect2(136, 374, 128, 24), Color("#fff3ce"))
	draw_string(TYPE, Vector2(30, 394), rank_text, HORIZONTAL_ALIGNMENT_CENTER, 340, 21, RED)
	draw_multiline_string(get_theme_default_font(), Vector2(30, 428), detail,
			HORIZONTAL_ALIGNMENT_CENTER, 340, 24, -1, JADE)
