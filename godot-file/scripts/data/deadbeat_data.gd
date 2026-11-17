class_name DeadbeatData
extends EnemyData
## Fast melee skull. When within attack_range it plays its attack (charge then burst); after
## attack_windup seconds the burst hits everything within burst_radius.

@export_group("Burst")
@export var burst_radius := 34.0
## Show a red telegraph circle while charging.
@export var show_telegraph := true
## Damage the deadbeat takes from its own burst (the old design had skeletons hurt themselves).
@export var self_damage := 0.0
