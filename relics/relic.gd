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

static func describe(id: int, rank: int) -> String:
	match id:
		FEATHER: return "Each kunai pierces\n%d more %s in line" % [rank, "foe" if rank == 1 else "foes"]
		STORM: return "Lightning arcs to %d foes\nper volley at half damage" % (rank + 1)
		ORBIT: return "%d blades circle you\nand cut nearby foes" % (rank + 2)
		CHAIN: return "Fallen foes burst for\n%d%% of kunai damage" % (25 + 25 * rank)
		EARTH: return "Land a high jump to hit\nfoes within %d metres" % (3 + rank)
		CLOAK: return "Slide to lure mobs for %ds\nOnce every 6 seconds" % (1 + rank)
	return ""
