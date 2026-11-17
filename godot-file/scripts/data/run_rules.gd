class_name RunRules
extends Resource
## Run-wide numbers: map size, exp curve, rewards, tier blending.

@export_group("Level select grid")
## Levels per run. The last row is always the character's home terrain.
@export var grid_rows := 10
## Different cards per row. Columns wrap around, so the grid has no side edges; from a card
## you can move to the 3 nearest cards of the next row.
@export var grid_columns := 7
## Terrains that can appear on the grid.
@export var terrains: Array[TerrainData] = []

@export_group("Map")
@export var room_count := 6
@export var room_size_tiles := Vector2i(18, 10)
@export var door_width_tiles := 2
## Enemies never spawn closer than this to the player.
@export var min_spawn_distance := 220.0
## Obstacles keep this many pixels clear around doors and the room center.
@export var obstacle_clearance := 96.0
## Seconds after entering a room before its doors react to the player.
@export var door_arm_time := 0.2

@export_group("Pushing")
## Scales every shove. A body moving at speed S into another shoves it at
## S * min(1, my_weight / (my_weight + their_weight) * push_strength).
@export var push_strength := 1.2

@export_group("Progression")
@export var exp_base := 40.0
@export var exp_growth := 1.2
@export var coins_per_room_min := 3
@export var coins_per_room_max := 6

@export_group("Enemy tiers")
## One entry per level number (index 0 = level 1). x = early, y = mid, z = late weight.
@export var tier_weights_by_level: Array[Vector3] = []


## PLAYTEST: when on, every level uses playtest_tier_weights so mid and late enemies appear from
## level 1. Turn off to go back to tier_weights_by_level.
@export var playtest_all_tiers := false
@export var playtest_tier_weights := Vector3(0.5, 0.35, 0.15)


func getTierWeights(level_number: int) -> Vector3:
	if playtest_all_tiers:
		return playtest_tier_weights
	if tier_weights_by_level.is_empty():
		return Vector3(1, 0, 0)
	return tier_weights_by_level[clampi(level_number - 1, 0, tier_weights_by_level.size() - 1)]
