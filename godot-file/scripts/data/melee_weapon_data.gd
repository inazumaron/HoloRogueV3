class_name MeleeWeaponData
extends WeaponData
## Generic melee tuning. Brawler, Tank and Nuker are different numbers here.

@export_group("Melee")
@export var arc_degrees := 120.0
@export var swing_duration := 0.2
@export var knockback := 0.0

@export_group("Visual")
@export var texture: Texture2D
@export var texture_scale := 1.0
## Point in the texture (pixels) held by the wielder; the weapon rotates around it.
@export var grip_point := Vector2.ZERO
## Direction the weapon art points in, in degrees (-90 = straight up).
@export var art_angle_degrees := -90.0
@export var slash_color := Color(1, 1, 1, 0.35)
