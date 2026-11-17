class_name ShiodrenEnemy
extends Enemy
## Witch-cat caster. Keeps its distance; when in position it chants (spell circle on the ground)
## for attack_windup seconds, then shoots an orb at the player or summons enemies next to itself.

var cast: ShiodrenData
var circle: AnimatedSprite2D
var summons: Array[Enemy] = []


func _ready() -> void:
	super._ready()
	cast = data as ShiodrenData
	if cast.circle_texture != null:
		circle = RegionFrames.makeSprite(cast.circle_texture, cast.circle_frames, cast.circle_fps, true)
		circle.scale = Vector2.ONE * cast.circle_scale
		circle.z_index = -1  # on the ground, under the caster
		circle.visible = false
		add_child(circle)


func _physics_process(delta: float) -> void:
	if circle != null and state != State.WindingUp:
		circle.visible = false
	super._physics_process(delta)


func _updateChase() -> void:
	if target == null or not target.isAlive():
		velocity = Vector2.ZERO
		sprite.playFacing(&"idle")
		return
	if _keepDistance(cast.preferred_distance, cast.distance_band):
		_enterState(State.WindingUp)
		_startAttack()


func _startAttack() -> void:
	velocity = Vector2.ZERO
	sprite.playFacing(&"idle")
	if circle != null:
		circle.visible = true


func _performAttack() -> void:
	if circle != null:
		circle.visible = false
	summons.assign(summons.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and e.isAlive()))
	var can_summon := room != null and not cast.summon_options.is_empty() and summons.size() < cast.max_summons_alive
	if can_summon and randf() < cast.summon_chance:
		_summon()
	else:
		_shoot()


func _shoot() -> void:
	if cast.projectile == null or target == null:
		return
	var shot := EnemyProjectile.new()
	get_parent().add_child(shot)
	shot.launch(cast.projectile, target, global_position, cast.projectile_height,
		target.global_position - global_position, cast.projectile_speed, cast.projectile_damage, cast.projectile_range)


func _summon() -> void:
	var room_left := cast.max_summons_alive - summons.size()
	for i in mini(cast.summon_count, room_left):
		var option: EnemyData = cast.summon_options[randi_range(0, cast.summon_options.size() - 1)]
		var spot := room.findSpotNear(global_position, cast.summon_min_distance, cast.summon_max_distance, option.collision_radius)
		summons.append(room.spawnEnemy(option, spot))
