class_name PerkData
extends Resource
## A perk with up to 3 levels. Generic perks never max out and repeat their last level.

@export var id: StringName
@export var display_name := ""
@export var is_generic := false
## Generic perks are only offered when the character has this stat (empty = always).
@export var required_stat: StringName
@export var levels: Array[PerkLevel] = []


func maxLevel() -> int:
	return levels.size()


func getLevelData(level_index: int) -> PerkLevel:
	return levels[mini(level_index, levels.size() - 1)]
