class_name RangedWeaponData
extends WeaponData
## Ranged weapon that fires straight projectiles. Two fire modes:
## - Charge: press starts drawing, release fires once charged (Flare's bow).
## - Click: fires on click; holding keeps firing when ready (Marine's spread shot).
## One shot can fire several projectiles spread across a cone.

enum FireMode { Charge, Click }  # TODO(naming): enum value names

@export var projectile: ProjectileData
@export var fire_mode: FireMode = FireMode.Charge

@export_group("Charge")
## Seconds of holding before a shot is ready (Charge mode). A stat, so perks can change it.
@export var charge_time := 0.35
## Releasing before this fraction of charge_time cancels the shot (1 = must be fully drawn).
@export_range(0.0, 1.0) var min_charge_to_fire := 1.0
## Fire as soon as the charge completes instead of waiting for release.
@export var auto_fire_when_charged := false

@export_group("Spread")
## Projectiles per shot. A stat, so perks can add more.
@export var projectile_count := 1
## Width of the cone the projectiles are spread evenly across, in degrees.
@export var spread_degrees := 0.0
## Random extra angle per projectile, +/- this many degrees.
@export var spread_jitter_degrees := 0.0
## Random speed change per projectile, as a fraction (0.15 = +/- 15%).
@export_range(0.0, 1.0) var speed_variance := 0.0
## Random travel distance change per projectile, as a fraction of range_max.
@export_range(0.0, 1.0) var range_variance := 0.0

@export_group("Visual")
## Sheet holding the weapon frames.
@export var texture: Texture2D
@export var frame_size := Vector2i(32, 32)
## Frame coordinates (column, row) in the sheet.
@export var idle_frame := Vector2i(0, 0)
@export var charging_frame := Vector2i(1, 0)
@export var charged_frame := Vector2i(2, 0)
## Played once per shot (empty = none), then back to idle.
@export var fire_frames: Array[Vector2i] = []
@export var fire_fps := 18.0
@export var texture_scale := 1.0
## Point inside one frame (pixels) the weapon rotates around.
@export var grip_point := Vector2(16, 16)
## Direction the weapon art points in, in degrees (0 = right).
@export var art_angle_degrees := 0.0
## How far from the hold point the weapon sits, toward the cursor.
@export var hold_distance := 10.0
## How far past the weapon's grip, toward the cursor, projectiles appear (the muzzle).
@export var muzzle_distance := 0.0
## Mirror the art vertically when aiming left, so a gun is not drawn upside down.
@export var flip_when_aiming_left := false


func getStatBases() -> Dictionary:
	var stats := super.getStatBases()
	if fire_mode == FireMode.Charge:
		stats[&"charge_time"] = charge_time
	stats[&"projectile_count"] = projectile_count
	if projectile != null:
		stats[&"projectile_speed"] = projectile.speed
	return stats
