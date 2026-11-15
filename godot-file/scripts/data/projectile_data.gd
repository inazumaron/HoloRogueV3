class_name ProjectileData
extends Resource
## Authored projectile, shared by straight shots (Projectile) and lobs (LobProjectile).

@export_group("Flight")
## Base speed in pixels per second (the wielder's projectile_speed stat starts from this).
@export var speed := 600.0
## Extra radius added to enemy hit circles when testing hits (straight shots).
@export var hit_radius := 3.0
## Enemies passed through before the projectile is used up. 0 = stops at the first enemy.
@export var pierce := 0
## Obstacles stop the projectile. Lobs ignore this and always fly over cover.
@export var stopped_by_obstacles := true
## Peak height of a lob's arc, in pixels.
@export var arc_height := 60.0
## Lobs: shortest time in the air, so very close throws still read as a throw.
## Otherwise air time = distance / speed (lower speed = longer air time).
@export var min_flight_time := 0.15

@export_group("Damage")
## Multiplies the weapon's damage stat.
@export var damage_multiplier := 1.0
## Straight shots push along their path; area hits push away from the center.
@export var knockback := 0.0
## Applied on every hit, on top of the weapon's own hit effects.
@export var effects: Array[HitEffect] = []

@export_group("Visual")
@export var texture: Texture2D
## Animation frames (regions of the texture). One frame = still image.
@export var frames: Array[Rect2] = []
@export var fps := 10.0
@export var texture_scale := 1.0
## Direction the art points in, in degrees (0 = right).
@export var art_angle_degrees := 0.0

@export_group("Impact visual")
## Played where the projectile lands or hits. Empty = nothing.
@export var impact_frames: Array[Rect2] = []
@export var impact_fps := 14.0
## Scale the impact art so its width matches the area of effect.
@export var impact_fits_area := true
