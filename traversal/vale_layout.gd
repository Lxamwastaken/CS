extends "res://traversal/crest_layout.gd"

func configure(layout_seed: int) -> void:
	# Configure before Player restores any carried weapon.
	$Player/CrescentAttack.equipped = false
	# Keep the opening coffin and move each keeper's whole encounter together.
	var loot := $Relics
	var shrines := $Shrines
	for i in 3:
		var side := 1 if layout_seed & (1 << i) else -1
		var offset := Vector2(0, 3 * side) if i < 2 else Vector2(4 * side, 0)
		shrines.altar_sites[i] += offset
		shrines.arrival_sites[i] += offset
		shrines.cache_sites[i] += offset
	for i in range(1, loot.regions.size()):
		var region: PackedVector2Array = loot.regions[i]
		loot.regions[i] = PackedVector2Array([region[(layout_seed >> (i + 2)) & 1]])
	loot.site_rng = RandomNumberGenerator.new()
	loot.site_rng.seed = layout_seed
