class_name EnemyData
extends Resource
## Authored enemy definition.

enum Tier { Early, Mid, Late }  # TODO(naming): enum value names

@export var display_name := ""
## Script implementing the behavior. Must extend Enemy.
@export var behavior_script: Script
@export var tier: Tier = Tier.Early
@export var difficulty_rating := 1.0
@export var sheet: SpriteSheetData
@export var sprite_scale := 1.0
@export var collision_radius := 10.0
## Height above the feet where weapons aim and straight shots test hits. 0 = collision_radius.
@export var hit_center_height := 0.0
## Fliers ignore obstacles.
@export var flies := false
## How hard this enemy is to shove and how easily it passes a shove on (see Pushing).
@export var weight := 3.0

@export_group("Room spawning")
## How often this enemy is picked compared to others of the same tier.
@export var spawn_weight := 1.0
## Most of this enemy a room starts with. 0 = no limit.
@export var max_per_room := 0

@export_group("Stats")
@export var max_hp := 20.0
@export var move_speed := 60.0
@export var attack_damage := 5.0
@export var attack_range := 24.0
@export var attack_windup := 0.4
@export var attack_cooldown := 1.0
@export var exp_value := 1.0

@export_group("Feel")
## Time the hurt animation stops the enemy. 0 = never stunned.
@export var hurt_stun_time := 0.15
## 0 = full knockback, 1 = immune.
@export var knockback_resist := 0.0
@export var knockback_decay := 900.0
@export var hurt_shake_strength := 2.0
@export var hurt_shake_time := 0.15
