class_name LobProjectile
extends Node2D
## A thrown projectile on an arc. Deals no damage in flight and passes over obstacles; on landing
## it hits every enemy inside the blast radius through the source weapon's dealHit.
## The node sits on the ground point under the projectile; the sprite is lifted by its height.

var data: ProjectileData
var source: Weapon
var ground_start := Vector2.ZERO
var ground_target := Vector2.ZERO
var start_height := 0.0
var duration := 0.5
var elapsed := 0.0
var damage := 0.0
var radius := 0.0
var sprite: AnimatedSprite2D


func launch(projectile_data: ProjectileData, source_weapon: Weapon, start: Vector2, launch_height: float,
		target: Vector2, speed: float, launch_damage: float, blast_radius: float) -> void:
	data = projectile_data
	source = source_weapon
	ground_start = start
	ground_target = target
	start_height = launch_height
	duration = maxf(data.min_flight_time, start.distance_to(target) / maxf(speed, 1.0))
	damage = launch_damage * data.damage_multiplier
	radius = blast_radius
	global_position = start

	sprite = RegionFrames.makeSprite(data.texture, data.frames, data.fps, true)
	sprite.scale = Vector2.ONE * data.texture_scale
	add_child(sprite)
	_place(0.0)


func _physics_process(delta: float) -> void:
	elapsed += delta
	var t := minf(elapsed / duration, 1.0)
	_place(t)
	if t >= 1.0:
		_land()


func _place(t: float) -> void:
	global_position = ground_start.lerp(ground_target, t)
	var height := lerpf(start_height, 0.0, t) + 4.0 * data.arc_height * t * (1.0 - t)
	sprite.position = Vector2(0, -height)
	# Point the art along the on-screen direction of travel.
	var ground_velocity := (ground_target - ground_start) / duration
	var height_velocity := (-start_height + 4.0 * data.arc_height * (1.0 - 2.0 * t)) / duration
	var screen_velocity := ground_velocity - Vector2(0, height_velocity)
	if screen_velocity.length_squared() > 0.01:
		sprite.rotation = screen_velocity.angle() - deg_to_rad(data.art_angle_degrees)


func _land() -> void:
	if is_instance_valid(source):
		for node in get_tree().get_nodes_in_group(&"enemies"):
			var enemy := node as Enemy
			if enemy == null or not enemy.isAlive():
				continue
			var offset := enemy.global_position - ground_target
			if offset.length() > radius + enemy.getRadius():
				continue
			var push := offset.normalized() * data.knockback if offset.length() > 0.01 else Vector2.ZERO
			source.dealHit(enemy, damage, push, data.effects)
	RegionFrames.spawnImpact(get_parent(), data, ground_target, radius)
	queue_free()
