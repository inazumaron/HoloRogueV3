class_name WeaponData
extends Resource
## Authored weapon definition. The weapon script decides behavior; numbers live here.

@export var display_name := ""
## Script implementing the weapon. Must extend Weapon (for example MeleeWeapon).
@export var weapon_script: Script

@export_group("Stats")
## Stats listed in getStatBases() are the ones perks can modify for this weapon.
@export var damage := 10.0
## Attacks per second.
@export var attack_rate := 1.0
## Melee: reach in pixels from the wielder.
@export var range_max := 100.0

@export_group("Melee")
@export var arc_degrees := 120.0
@export var swing_duration := 0.2
@export var knockback := 0.0

@export_group("Visual")
@export var texture: Texture2D
@export var texture_scale := 1.0
## Point in the texture (pixels) held by the wielder; the weapon rotates around it.
@export var grip_point := Vector2.ZERO
## Where the grip sits relative to the wielder's feet.
@export var hold_offset := Vector2(0, -20)
## Direction the weapon art points in, in degrees (-90 = straight up).
@export var art_angle_degrees := -90.0
@export var slash_color := Color(1, 1, 1, 0.35)


## Stats this weapon actually has. Generic perks check this before entering the pool.
func getStatBases() -> Dictionary:
	return {&"damage": damage, &"attack_rate": attack_rate, &"range_max": range_max}
