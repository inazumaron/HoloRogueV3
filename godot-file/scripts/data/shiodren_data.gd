class_name ShiodrenData
extends EnemyData
## Caster: keeps its distance, chants (spell circle shown) for attack_windup seconds, then either
## shoots a projectile at the player or summons enemies. attack_cooldown is the time between casts.

@export_group("Positioning")
@export var preferred_distance := 200.0
## Holds still while within +/- this of preferred_distance.
@export var distance_band := 40.0

@export_group("Shot")
@export var projectile: ProjectileData
@export var projectile_speed := 220.0
@export var projectile_damage := 10.0
@export var projectile_range := 420.0
## How high above the ground the shot flies (visual only).
@export var projectile_height := 20.0

@export_group("Summon")
## Chance a cast summons instead of shooting (when under max_summons_alive).
@export_range(0.0, 1.0) var summon_chance := 0.35
@export var summon_options: Array[EnemyData] = []
@export var summon_count := 2
## Summons from this caster still alive before it stops summoning and only shoots.
@export var max_summons_alive := 4
@export var summon_min_distance := 40.0
@export var summon_max_distance := 90.0

@export_group("Spell circle")
@export var circle_texture: Texture2D
@export var circle_frames: Array[Rect2] = []
@export var circle_fps := 8.0
@export var circle_scale := 1.2
