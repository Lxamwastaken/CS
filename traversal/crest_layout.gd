extends Node3D
## Shared seed selection. Each landscape places its own sites.
## Set -- --layout-seed=0 through 255 to replay a specific arrangement.
const COUNT := 256

@export var region_name := "Gold Crest"

func _enter_tree() -> void:
	var layout_seed := RandomNumberGenerator.new().randi_range(0, COUNT - 1)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--layout-seed="):
			var value := arg.trim_prefix("--layout-seed=")
			if value.is_valid_int() and value.to_int() >= 0 and value.to_int() < COUNT:
				layout_seed = value.to_int()
			else:
				push_warning("Expected a layout seed from 0 to 255. Using a random layout.")
	configure(layout_seed)
	$PauseMenu/Center/Box/Header/Location.text = "%s   /   SEED %d" % [region_name.to_upper(), layout_seed]
	print(region_name, " layout seed ", layout_seed)

func configure(layout_seed: int) -> void:
	# Configure before the children build their meshes or place the first coffin.
	var shrines := $Shrines
	var loot := $Relics
	var regions: Array[PackedVector2Array] = [PackedVector2Array([Vector2(18, -37)])]
	for i in 2:
		var x := 37 if i == 0 else -37
		var side := 1 if layout_seed & (1 << i) else -1
		shrines.altar_sites[i] = Vector2(x, 6 * side)
		shrines.arrival_sites[i] = Vector2(x, -3 * side)
		shrines.cache_sites[i] = Vector2(x, -18 * side)
		var z := 20 if layout_seed & (8 << i) else 14
		regions.append(PackedVector2Array([Vector2(x, z * side)]))

	# The Pallbearer's coffin doubles as its altar. Keep the timed coffin opposite.
	var south := 1 if layout_seed & 4 else -1
	shrines.altar_sites[2] = Vector2(10 * south, 37)
	shrines.arrival_sites[2] = Vector2(10 * south, 28)
	shrines.cache_sites[2] = shrines.altar_sites[2]
	regions.append(PackedVector2Array([Vector2((-20 if layout_seed & 32 else -14) * south, 37)]))
	regions.append(PackedVector2Array([Vector2(-20 if layout_seed & 64 else -12, -37)]))
	regions.append(PackedVector2Array([Vector2(-3 if layout_seed & 128 else 2, -37)]))
	loot.regions = regions
	loot.site_rng = RandomNumberGenerator.new()
	loot.site_rng.seed = layout_seed
