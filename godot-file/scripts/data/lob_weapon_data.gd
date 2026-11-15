class_name LobWeaponData
extends WeaponData
## Mid-range lobber: throws at the cursor, clamped between range_min and range_max (range_max is
## in WeaponData). Flies over obstacles and deals area damage where it lands.
## Plain click weapon: holding the button keeps throwing when ready.

@export var projectile: ProjectileData

@export_group("Stats")
## Closest a throw can land, from the wielder's feet.
@export var range_min := 60.0
## Radius of the blast where it lands.
@export var aoe_radius := 48.0

@export_group("Visual")
## Item shown in hand while the throw is ready (hidden during cooldown).
@export var held_texture: Texture2D
@export var held_frames: Array[Rect2] = []
@export var held_fps := 8.0
@export var held_scale := 1.0
## How far from the hold point the held item sits, toward the cursor.
@export var hold_distance := 8.0

@export_group("Range indicator")
@export var show_range_rings := true
@export var range_ring_color := Color(1, 1, 1, 0.18)
@export var target_color := Color(1, 0.55, 0.15, 0.3)
## Multiplies the target's alpha while the weapon is on cooldown.
@export var cooldown_alpha := 0.4


func getStatBases() -> Dictionary:
	var stats := super.getStatBases()
	stats[&"range_min"] = range_min
	stats[&"aoe_radius"] = aoe_radius
	if projectile != null:
		stats[&"projectile_speed"] = projectile.speed
	return stats
