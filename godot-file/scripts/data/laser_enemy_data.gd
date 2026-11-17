class_name LaserEnemyData
extends EnemyData
## Ranged laser. Keeps its distance, charges for attack_windup seconds with a red aim line, then
## fires a beam that stays in place for fire_duration. attack_cooldown is the rest after firing.

@export_group("Positioning")
@export var preferred_distance := 240.0
@export var distance_band := 50.0
## Only starts charging when the player is within this distance.
@export var max_fire_distance := 420.0

@export_group("Laser")
## The aim follows the player until this fraction of the charge, then locks.
@export_range(0.0, 1.0) var aim_lock_fraction := 0.75
@export var fire_duration := 1.5
@export var beam_damage := 12.0
@export var beam_width := 10.0
@export var beam_max_length := 700.0
@export var beam_stopped_by_obstacles := true
## How high above the ground the beam is drawn (visual only).
@export var beam_height := 22.0
@export var beam_color := Color(0.25, 0.25, 0.27, 0.95)
@export var aim_line_color := Color(0.95, 0.15, 0.15, 0.8)
@export var aim_line_width := 2.0

@export_group("Charge effect")
## Looping effect drawn over the enemy while it charges and fires (empty = none).
@export var charge_effect_texture: Texture2D
@export var charge_effect_frames: Array[Rect2] = []
@export var charge_effect_fps := 12.0
@export var charge_effect_scale := 1.0
