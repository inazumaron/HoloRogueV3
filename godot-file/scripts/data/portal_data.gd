class_name PortalData
extends EnemyData
## Stationary spawner. Every spawn_interval seconds (if fewer than max_alive of its spawns are
## alive) it plays its summon animation and releases one enemy from spawn_options.

@export_group("Spawning")
@export var spawn_options: Array[EnemyData] = []
@export var spawn_interval := 4.0
## Delay before the first spawn after the room starts.
@export var first_spawn_delay := 1.5
@export var max_alive := 4
@export var spawn_min_distance := 30.0
@export var spawn_max_distance := 70.0
