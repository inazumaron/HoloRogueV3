class_name RangedWeaponData
extends WeaponData
## Ranged weapon fired by press-hold-release: press starts drawing, release fires once charged.

@export var projectile: ProjectileData

@export_group("Charge")
## Seconds of holding before a shot is ready. Exposed as a stat so perks can change it.
@export var charge_time := 0.35
## Releasing before this fraction of charge_time cancels the shot (1 = must be fully drawn).
@export_range(0.0, 1.0) var min_charge_to_fire := 1.0
## Fire as soon as the charge completes instead of waiting for release.
@export var auto_fire_when_charged := false

@export_group("Visual")
## Sheet holding the weapon frames.
@export var texture: Texture2D
@export var frame_size := Vector2i(32, 32)
## Frame coordinates (column, row) in the sheet.
@export var idle_frame := Vector2i(0, 0)
@export var charging_frame := Vector2i(1, 0)
@export var charged_frame := Vector2i(2, 0)
@export var texture_scale := 1.0
## Point inside one frame (pixels) the weapon rotates around.
@export var grip_point := Vector2(16, 16)
## Direction the weapon art points in, in degrees (0 = right).
@export var art_angle_degrees := 0.0
## How far from the hold point the weapon sits, toward the cursor.
@export var hold_distance := 10.0


func getStatBases() -> Dictionary:
	var stats := super.getStatBases()
	stats[&"charge_time"] = charge_time
	if projectile != null:
		stats[&"projectile_speed"] = projectile.speed
	return stats
