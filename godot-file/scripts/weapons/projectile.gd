class_name Projectile
extends Node2D
## A flying projectile. The node sits on the ground (for y-sorting and wall/obstacle collision)
## and draws its sprite `height` pixels above it, where it is tested against enemy hit centers,
## the same reference point melee uses.
## Hits go through the source weapon's dealHit, so weapon and projectile hit effects both apply.
## Pierce is already supported; it is 0 for current projectiles.

var data: ProjectileData
var source: Weapon
var direction := Vector2.RIGHT
var speed := 0.0
var damage := 0.0
var height := 0.0
var range_left := 0.0
var pierce_left := 0
var already_hit: Array[Enemy] = []
var sprite: AnimatedSprite2D


## ground_position: point on the floor under the spawn point. height: how far above it the sprite flies.
func launch(projectile_data: ProjectileData, source_weapon: Weapon, ground_position: Vector2, launch_height: float,
		launch_direction: Vector2, launch_speed: float, launch_damage: float, max_range: float) -> void:
	data = projectile_data
	source = source_weapon
	global_position = ground_position
	height = launch_height
	direction = launch_direction.normalized()
	speed = launch_speed
	damage = launch_damage * data.damage_multiplier
	range_left = max_range
	pierce_left = data.pierce

	sprite = RegionFrames.makeSprite(data.texture, data.frames, data.fps, true)
	sprite.scale = Vector2.ONE * data.texture_scale
	sprite.position = Vector2(0, -height)
	sprite.rotation = direction.angle() - deg_to_rad(data.art_angle_degrees)
	add_child(sprite)


func _physics_process(delta: float) -> void:
	var travel := minf(speed * delta, range_left)
	var ground_from := global_position
	var ground_to := ground_from + direction * travel
	var lift := Vector2(0, -height)

	# Earliest blocking hit (wall, or obstacle if this projectile stops at them), along the ground.
	var block_t := 2.0
	var block_point := ground_to
	var mask := PhysicsLayers.Walls
	if data.stopped_by_obstacles:
		mask |= PhysicsLayers.Obstacles
	var query := PhysicsRayQueryParameters2D.create(ground_from, ground_to, mask)
	query.hit_from_inside = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		block_point = hit.position
		block_t = 0.0 if travel <= 0.0 else ground_from.distance_to(block_point) / travel

	# Enemies along the visible path, nearest first, up to the block point.
	var enemy_hits: Array = []  # [t, enemy]
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null or not enemy.isAlive() or already_hit.has(enemy):
			continue
		var t := _segmentCircleT(ground_from + lift, ground_to + lift, enemy.getHitCenter(), enemy.getRadius() + data.hit_radius)
		if t >= 0.0 and t <= block_t:
			enemy_hits.append([t, enemy])
	enemy_hits.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])

	for entry in enemy_hits:
		var enemy: Enemy = entry[1]
		already_hit.append(enemy)
		if is_instance_valid(source):
			source.dealHit(enemy, damage, direction * data.knockback, data.effects)
		if pierce_left <= 0:
			RegionFrames.spawnImpact(get_parent(), data, enemy.global_position, 0.0)
			queue_free()
			return
		pierce_left -= 1

	if block_t <= 1.0:
		RegionFrames.spawnImpact(get_parent(), data, block_point, 0.0)
		queue_free()
		return

	global_position = ground_to
	range_left -= travel
	if range_left <= 0.0:
		queue_free()


## Fraction (0 to 1) along p0->p1 where it first touches the circle, or -1 if it never does.
static func _segmentCircleT(p0: Vector2, p1: Vector2, center: Vector2, radius: float) -> float:
	var d := p1 - p0
	var f := p0 - center
	var c := f.dot(f) - radius * radius
	if c <= 0.0:
		return 0.0
	var a := d.dot(d)
	if a <= 0.0:
		return -1.0
	var b := 2.0 * f.dot(d)
	var disc := b * b - 4.0 * a * c
	if disc < 0.0:
		return -1.0
	var t := (-b - sqrt(disc)) / (2.0 * a)
	return t if t >= 0.0 and t <= 1.0 else -1.0
