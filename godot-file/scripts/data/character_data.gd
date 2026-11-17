class_name CharacterData
extends Resource
## Authored playable character (the same art is reused for bosses).

@export var display_name := ""
@export var tags: Array[StringName] = []
@export var terrains: Array[StringName] = []
@export var sheet: SpriteSheetData
@export var weapon: WeaponData

@export_group("Base stats")
@export var max_hp := 100.0
@export var move_speed := 200.0

@export_group("Body")
@export var collision_radius := 12.0
## How hard this character is to shove and how easily it shoves others (see Pushing).
@export var weight := 3.0
@export var hurt_invuln_time := 0.6
@export var hurt_anim_time := 0.3
@export var hurt_shake_strength := 3.0
@export var hurt_shake_time := 0.2

@export_group("Perks")
@export var main_perks: Array[PerkData] = []
@export var collab_perks: Array[PerkData] = []


func getStatBases() -> Dictionary:
	return {&"max_hp": max_hp, &"move_speed": move_speed}
