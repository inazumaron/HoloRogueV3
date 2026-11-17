class_name EnemyProjectile
extends Node2D
## A straight shot fired by an enemy at the player. Like the player's Projectile, the node sits on
## the ground (walls and obstacles stop it there) and the sprite flies `height` above it.

var data: ProjectileData
var target: Player
var direction := Vector2.RIGHT
var speed := 0.0
var damage := 0.0
var range_left := 0.0
var height := 0.0
var sprite: AnimatedSprite2D


func launch(projectile_data: ProjectileData, player: Player, ground_position: Vector2, launch_height: float,
		launch_direction: Vector2, launch_speed: float, launch_damage: float, max_range: float) -> void:
	data = projectile_data
	target = player
	global_position = ground_position
	height = launch_height
	direction = launch_direction.normalized()
	speed = launch_speed
	damage = launch_damage
	range_left = max_range
	sprite = RegionFrames.makeSprite(data.texture, data.frames, data.fps, true)
	sprite.scale = Vector2.ONE * data.texture_scale
	sprite.position = Vector2(0, -height)
	sprite.rotation = direction.angle() - deg_to_rad(data.art_angle_degrees)
	add_child(sprite)


func _physics_process(delta: float) -> void:
	var travel := minf(speed * delta, range_left)
	var from := global_position
	var to := from + direction * travel

	var mask := PhysicsLayers.Walls
	if data.stopped_by_obstacles:
		mask |= PhysicsLayers.Obstacles
	var query := PhysicsRayQueryParameters2D.create(from, to, mask)
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	var end := to if hit.is_empty() else (hit.position as Vector2)

	# Player hit: closest point of this step's path to the player's feet.
	if is_instance_valid(target) and target.isAlive():
		var closest := Geometry2D.get_closest_point_to_segment(target.global_position, from, end)
		if closest.distance_to(target.global_position) <= target.run.character.collision_radius + data.hit_radius:
			target.takeDamage(damage)
			_finish(closest)
			return
	if not hit.is_empty():
		_finish(end)
		return
	global_position = to
	range_left -= travel
	if range_left <= 0.0:
		queue_free()


func _finish(at: Vector2) -> void:
	RegionFrames.spawnImpact(get_parent(), data, at, 0.0)
	queue_free()
