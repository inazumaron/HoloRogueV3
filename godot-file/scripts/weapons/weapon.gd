class_name Weapon
extends Node2D
## Base for every weapon. One input interface: press, hold, release, aim.
## Weapons without their own hold behavior treat holding as "keep attacking when ready".

## Fired for every hit a default attack lands. Hook for on-hit passives (for example Flare's ignite).
signal hit_landed(target: Node2D, damage: float)
## Fired when a default attack kills. Hook for on-kill passives (for example Calliope's kill boost).
signal enemy_killed(target: Node2D)

var wielder: Node2D
var data: WeaponData
var stats: StatBlock
var cooldown_left := 0.0
var aim_position := Vector2.ZERO


func setup(wielder_node: Node2D, weapon_data: WeaponData, stat_block: StatBlock) -> void:
	wielder = wielder_node
	data = weapon_data
	stats = stat_block


func _process(delta: float) -> void:
	cooldown_left = maxf(0.0, cooldown_left - delta)


func updateAim(world_position: Vector2) -> void:
	aim_position = world_position


func pressAttack(world_position: Vector2) -> void:
	aim_position = world_position
	tryAttack()


func holdAttack(world_position: Vector2, _delta: float) -> void:
	aim_position = world_position
	tryAttack()


func releaseAttack(world_position: Vector2) -> void:
	aim_position = world_position


func isReady() -> bool:
	return cooldown_left <= 0.0


func tryAttack() -> void:
	if not isReady():
		return
	cooldown_left = 1.0 / maxf(0.01, stats.getValue(&"attack_rate"))
	performAttack()


## Override in each weapon base.
func performAttack() -> void:
	pass


## Every damaging hit from this weapon goes through here, melee swings and projectiles alike, so
## on-hit effects and on-hit/on-kill signals behave the same for all weapon types.
## Returns true if the hit killed the target.
func dealHit(target: Enemy, damage: float, knockback: Vector2, extra_effects: Array[HitEffect] = []) -> bool:
	if target == null or not target.isAlive():
		return false
	var killed := target.takeDamage(damage, knockback)
	for effect in data.hit_effects:
		effect.applyHit(target, damage, self)
	for effect in extra_effects:
		effect.applyHit(target, damage, self)
	hit_landed.emit(target, damage)
	if killed:
		enemy_killed.emit(target)
	return killed


## Where spawned things (projectiles, placed entities) go: the wielder's room layer.
func getSpawnParent() -> Node:
	return wielder.get_parent()


func getAimAngle() -> float:
	return (aim_position - global_position).angle()
