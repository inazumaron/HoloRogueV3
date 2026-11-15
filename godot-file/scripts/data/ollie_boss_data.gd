class_name OllieBossData
extends EnemyData
## Extra numbers for Ollie's boss attacks.

@export_group("Ollie attacks")
@export var weapon_texture: Texture2D
@export var weapon_scale := 0.8
@export var weapon_grip_point := Vector2(29, 86)
## Where the grip sits relative to Ollie's feet.
@export var weapon_hold_offset := Vector2(0, -12)
@export var chase_time_min := 1.0
@export var chase_time_max := 2.5
## Chance to leap instead of swing when the player is out of swing range.
@export var leap_chance := 0.6
@export var swing_radius := 130.0
@export var swing_telegraph_time := 0.9
@export var swing_damage := 20.0
@export var leap_radius := 100.0
@export var leap_telegraph_time := 1.1
@export var leap_air_time := 0.35
@export var leap_max_distance := 420.0
@export var leap_damage := 25.0
@export var recover_time := 0.8
