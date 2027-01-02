extends RefCounted

enum { FEATHER, STORM, ORBIT, CHAIN, EARTH, CLOAK }
const NAMES := ["Razor Feather", "Storm Pendant", "Orbiting Blades", "Chain Reaction", "Earthbreaker", "Phantom Cloak"]
const RANKS := ["I", "II", "III"]
const ICONS := preload("res://relics/icons.svg")

static func icon(id: int) -> AtlasTexture:
	var image := AtlasTexture.new()
	image.atlas = ICONS
	image.region = Rect2(id * 512, 0, 512, 440)
	return image

static func _paired(ranks: Array[int]) -> bool:
	return ranks[FEATHER] >= 2 and ranks[STORM] >= 2

static func pierce_budget(ranks: Array[int]) -> int:
	return mini(4, ranks[FEATHER] + int(_paired(ranks)))

static func arc_budget(ranks: Array[int]) -> int:
	return mini(4, 1 + ranks[STORM] + int(_paired(ranks)))

static func landing_radius(ranks: Array[int]) -> float:
	return 3.0 + ranks[EARTH] + int(ranks[EARTH] > 0 and ranks[CLOAK] > 0)

static func can_upgrade(id: int, ranks: Array[int]) -> bool:
	return ranks[id] < RANKS.size() and (id != STORM or arc_budget(ranks) < 4)

static func describe(id: int, ranks: Array[int]) -> String:
	var rank := ranks[id]
	match id:
		FEATHER:
			var count := pierce_budget(ranks)
			return "Each kunai pierces\n%d more %s in line" % [count, "foe" if count == 1 else "foes"]
		STORM: return "Lightning arcs to %d foes\nper volley at half damage" % arc_budget(ranks)
		ORBIT: return "%d blades circle you\nand cut nearby foes" % (rank + 2)
		CHAIN: return "Fallen foes burst for\n%d%% of kunai damage" % (25 + 25 * rank)
		EARTH: return "Land a high jump to hit\nfoes within %d metres" % int(landing_radius(ranks))
		CLOAK: return "Slide to lure mobs for %ds\nOnce every 6 seconds" % (1 + rank)
	return ""
