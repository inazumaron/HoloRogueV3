class_name GraftedData
extends EnemyData
## Big slow zombie. Within lunge_range it winds up (attack_windup), lunges at where the player was,
## then recovers for attack_cooldown. On death it collapses and releases spawn_on_death enemies.

@export_group("Lunge")
@export var lunge_range := 160.0
@export var lunge_speed := 520.0
@export var lunge_distance := 220.0
## Show a red telegraph circle where the lunge is aimed while winding up.
@export var show_telegraph := true
@export var telegraph_radius := 40.0

@export_group("Death")
## Spawned where it dies, after its death animation (placeholder: zombies).
@export var spawn_on_death: EnemyData
@export var spawn_on_death_count := 4
@export var spawn_spread := 40.0
