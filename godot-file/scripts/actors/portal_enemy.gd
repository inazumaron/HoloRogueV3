class_name PortalEnemy
extends Enemy
## Stationary deadbeat portal. Never moves; summons one enemy every spawn_interval while fewer
## than max_alive of its spawns are alive. Plays "summon" while summoning and "hurt" when hit.

var portal: PortalData
var spawn_timer := 0.0
var summoning := false
var spawned: Array[Enemy] = []


func _ready() -> void:
	super._ready()
	portal = data as PortalData
	spawn_timer = portal.first_spawn_delay


func _physics_process(delta: float) -> void:
	if state == State.Dead:
		return
	if state == State.Spawning:
		super._physics_process(delta)
		return
	velocity = Vector2.ZERO
	if summoning:
		if not sprite.isPlayingAnim(&"summon"):
			summoning = false
			_release()
		return
	if not sprite.isPlayingAnim(&"hurt"):
		sprite.playFacing(&"idle")
	spawned.assign(spawned.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and e.isAlive()))
	spawn_timer -= delta
	if spawn_timer <= 0.0 and spawned.size() < portal.max_alive and room != null and not portal.spawn_options.is_empty():
		spawn_timer = portal.spawn_interval
		summoning = true
		sprite.play(&"summon")


func takeDamage(amount: float, knockback: Vector2 = Vector2.ZERO) -> bool:
	var killed := super.takeDamage(amount, Vector2.ZERO)
	if not killed and not summoning and sprite.hasAnim(&"hurt"):
		sprite.play(&"hurt")
	return killed


func _release() -> void:
	var option: EnemyData = portal.spawn_options[randi_range(0, portal.spawn_options.size() - 1)]
	var spot := room.findSpotNear(global_position, portal.spawn_min_distance, portal.spawn_max_distance, option.collision_radius)
	spawned.append(room.spawnEnemy(option, spot))
