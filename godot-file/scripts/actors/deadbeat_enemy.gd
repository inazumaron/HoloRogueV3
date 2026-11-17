class_name DeadbeatEnemy
extends Enemy
## Fast skull that flies over obstacles. Up close it charges and bursts, hitting the player if
## they are inside burst_radius when the burst happens.

var burst: DeadbeatData


func _ready() -> void:
	super._ready()
	burst = data as DeadbeatData


func _startAttack() -> void:
	sprite.playFacing(&"attack")
	if burst.show_telegraph and data.attack_windup > 0.0:
		Telegraph.spawn(get_parent(), global_position, burst.burst_radius, data.attack_windup)


func _performAttack() -> void:
	if target != null and target.isAlive():
		var reach := burst.burst_radius + target.run.character.collision_radius
		if global_position.distance_to(target.global_position) <= reach:
			target.takeDamage(data.attack_damage)
	if burst.self_damage > 0.0:
		takeDamage(burst.self_damage)
