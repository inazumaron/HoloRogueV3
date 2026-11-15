class_name WeaponData
extends Resource
## Fields every weapon has. Weapon types extend this (MeleeWeaponData, RangedWeaponData).

@export var display_name := ""
## Script implementing the weapon. Must extend Weapon (for example MeleeWeapon, RangedWeapon).
@export var weapon_script: Script

@export_group("Stats")
## Stats listed in getStatBases() are the ones perks can modify for this weapon.
@export var damage := 10.0
## Attacks per second.
@export var attack_rate := 1.0
## Melee: reach from the wielder. Ranged: how far projectiles travel.
@export var range_max := 100.0

@export_group("Hits")
## Applied to every hit this weapon lands, including its projectiles.
@export var hit_effects: Array[HitEffect] = []

@export_group("Visual")
## Where the weapon is held relative to the wielder's feet.
@export var hold_offset := Vector2(0, -20)


## Stats this weapon actually has. Generic perks check this before entering the pool.
func getStatBases() -> Dictionary:
	return {&"damage": damage, &"attack_rate": attack_rate, &"range_max": range_max}
