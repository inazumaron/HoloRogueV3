class_name Room
extends Node2D
## One room: floor and walls from the terrain tileset, doors to neighbors, obstacles, enemies.
## Doors stay locked until every enemy in the room is dead.

signal door_entered(direction: Vector2i)
signal enemy_died(enemy: Enemy)
signal cleared

var terrain: TerrainData
var rules: RunRules
var info: LevelMap.RoomInfo
var door_dirs: Array[Vector2i] = []
var rng: RandomNumberGenerator
var player: Player
var level_number := 1  # map level in the run; drives enemy tier blending

var entities: Node2D  # y-sorted layer for the player, enemies and obstacles
var size_px := Vector2.ZERO
var interior := Rect2()
var obstacle_rects: Array[Rect2] = []  # solid obstacles only
var hazard_rects: Array[Rect2] = []  # vines, swamps (walkable)
var door_barriers: Array[StaticBody2D] = []
var door_visuals: Array[ColorRect] = []
var alive_enemies := 0
var locked := false
var door_arm_left := 0.0  # doors ignore the player briefly after entering


func build(terrain_data: TerrainData, run_rules: RunRules, tile_set: TileSet, room_info: LevelMap.RoomInfo,
		doors: Array[Vector2i], random: RandomNumberGenerator, player_node: Player) -> void:
	terrain = terrain_data
	rules = run_rules
	info = room_info
	door_dirs = doors
	rng = random
	player = player_node

	var tile := float(terrain.tile_size)
	size_px = Vector2(rules.room_size_tiles) * tile
	interior = Rect2(Vector2(tile, tile), size_px - Vector2(tile, tile) * 2.0)

	_buildTiles(tile_set)
	_buildWalls()

	entities = Node2D.new()
	entities.name = "Entities"
	entities.y_sort_enabled = true
	add_child(entities)

	for dir in door_dirs:
		_buildDoor(dir)

	if info.kind != LevelMap.RoomKind.Start:
		_placeObstacles()


## Call after the player has been added to `entities` and positioned.
func activate() -> void:
	door_arm_left = rules.door_arm_time
	if info.cleared:
		_setLocked(false)
		return
	match info.kind:
		LevelMap.RoomKind.Normal:
			_spawnEnemies()
		LevelMap.RoomKind.Boss:
			_spawnBoss()
	_setLocked(alive_enemies > 0)
	if alive_enemies == 0:
		_markCleared()


## Where the player stands after walking in through the door on `side`.
func getEntryPosition(side: Vector2i) -> Vector2:
	if side == Vector2i.ZERO:
		return size_px * 0.5
	var tile := float(terrain.tile_size)
	return _doorCenter(side) - Vector2(side) * tile * 1.4


func _buildTiles(tile_set: TileSet) -> void:
	var layer := TileMapLayer.new()
	layer.name = "Tiles"
	layer.tile_set = tile_set
	layer.z_index = -10
	add_child(layer)
	var w := rules.room_size_tiles.x
	var h := rules.room_size_tiles.y
	for y in h:
		for x in w:
			var cell := Vector2i(x, y)
			var atlas: Vector2i
			if y == 0 and not _isDoorCell(cell):
				atlas = terrain.wall_face_tiles[(x * 7 + info.coord.x * 3) % terrain.wall_face_tiles.size()]
			elif (x == 0 or y == h - 1 or x == w - 1) and not _isDoorCell(cell):
				atlas = terrain.wall_top_tile
			else:
				atlas = terrain.floor_tiles[rng.randi_range(0, terrain.floor_tiles.size() - 1)]
			layer.set_cell(cell, 0, atlas)


func _buildWalls() -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	body.collision_layer = PhysicsLayers.Walls
	body.collision_mask = 0
	add_child(body)
	var tile := float(terrain.tile_size)
	var w := rules.room_size_tiles.x
	var h := rules.room_size_tiles.y
	for y in h:
		for x in w:
			var is_edge := x == 0 or y == 0 or x == w - 1 or y == h - 1
			if not is_edge or _isDoorCell(Vector2i(x, y)):
				continue
			var shape := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			rect.size = Vector2(tile, tile)
			shape.shape = rect
			shape.position = (Vector2(x, y) + Vector2(0.5, 0.5)) * tile
			body.add_child(shape)


func _isDoorCell(cell: Vector2i) -> bool:
	for dir in door_dirs:
		if _doorCells(dir).has(cell):
			return true
	return false


func _doorCells(dir: Vector2i) -> Array[Vector2i]:
	var w := rules.room_size_tiles.x
	var h := rules.room_size_tiles.y
	var count := rules.door_width_tiles
	var cells: Array[Vector2i] = []
	for i in count:
		match dir:
			Vector2i.UP:
				cells.append(Vector2i((w - count) / 2 + i, 0))
			Vector2i.DOWN:
				cells.append(Vector2i((w - count) / 2 + i, h - 1))
			Vector2i.LEFT:
				cells.append(Vector2i(0, (h - count) / 2 + i))
			Vector2i.RIGHT:
				cells.append(Vector2i(w - 1, (h - count) / 2 + i))
	return cells


func _doorRect(dir: Vector2i) -> Rect2:
	var tile := float(terrain.tile_size)
	var cells := _doorCells(dir)
	var rect := Rect2(Vector2(cells[0]) * tile, Vector2(tile, tile))
	for cell in cells:
		rect = rect.merge(Rect2(Vector2(cell) * tile, Vector2(tile, tile)))
	return rect


func _doorCenter(dir: Vector2i) -> Vector2:
	return _doorRect(dir).get_center()


func _buildDoor(dir: Vector2i) -> void:
	var rect := _doorRect(dir)

	var barrier := StaticBody2D.new()
	barrier.collision_layer = PhysicsLayers.Walls
	barrier.collision_mask = 0
	var barrier_shape := CollisionShape2D.new()
	var barrier_rect := RectangleShape2D.new()
	barrier_rect.size = rect.size
	barrier_shape.shape = barrier_rect
	barrier.position = rect.get_center()
	barrier.add_child(barrier_shape)
	add_child(barrier)
	door_barriers.append(barrier)

	var visual := ColorRect.new()
	visual.color = terrain.door_closed_color
	visual.position = rect.position
	visual.size = rect.size
	visual.z_index = -5
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(visual)
	door_visuals.append(visual)

	# Trigger sits in the outer half of the doorway.
	var trigger := Area2D.new()
	trigger.collision_layer = 0
	trigger.collision_mask = PhysicsLayers.Player
	var trigger_shape := CollisionShape2D.new()
	var trigger_rect := RectangleShape2D.new()
	trigger_rect.size = rect.size * (Vector2.ONE - Vector2(absi(dir.x), absi(dir.y)) * 0.5)
	trigger_shape.shape = trigger_rect
	trigger.position = rect.get_center() + Vector2(dir) * float(terrain.tile_size) * 0.25
	trigger.add_child(trigger_shape)
	add_child(trigger)
	trigger.body_entered.connect(_onDoorBodyEntered.bind(dir))


func _physics_process(delta: float) -> void:
	door_arm_left = maxf(0.0, door_arm_left - delta)


func _onDoorBodyEntered(body: Node2D, dir: Vector2i) -> void:
	if body == player and not locked and door_arm_left <= 0.0:
		door_entered.emit(dir)


func _setLocked(value: bool) -> void:
	locked = value
	for barrier in door_barriers:
		for child in barrier.get_children():
			(child as CollisionShape2D).set_deferred(&"disabled", not value)
	for visual in door_visuals:
		visual.visible = value


func _placeObstacles() -> void:
	if terrain.obstacles.is_empty():
		return
	var count := rng.randi_range(terrain.obstacles_per_room_min, terrain.obstacles_per_room_max)
	var weights: Array[float] = []
	for obstacle in terrain.obstacles:
		weights.append(obstacle.weight)
	for i in count:
		var obstacle: ObstacleData = terrain.obstacles[_pickWeighted(weights)]
		var size := obstacle.region.size * obstacle.display_scale
		for attempt in 30:
			var top_left := Vector2(
				rng.randf_range(interior.position.x + 8.0, interior.end.x - size.x - 8.0),
				rng.randf_range(interior.position.y + 8.0, interior.end.y - size.y - 8.0))
			var rect := Rect2(top_left, size)
			if _obstacleSpotFree(rect):
				_addObstacle(obstacle, rect)
				break


func _obstacleSpotFree(rect: Rect2) -> bool:
	var clearance := rules.obstacle_clearance
	for other in obstacle_rects + hazard_rects:
		if rect.grow(24.0).intersects(other):
			return false
	if rect.grow(clearance).has_point(size_px * 0.5):
		return false
	for dir in door_dirs:
		if rect.grow(clearance).has_point(getEntryPosition(dir)):
			return false
	return true


func _addObstacle(obstacle: ObstacleData, rect: Rect2) -> void:
	if obstacle.kind != ObstacleData.Kind.Solid:
		_addHazard(obstacle, rect)
		return
	obstacle_rects.append(rect)
	var body := StaticBody2D.new()
	body.collision_layer = PhysicsLayers.Obstacles
	body.collision_mask = 0
	# Origin at the bottom center so it y-sorts with characters.
	body.position = Vector2(rect.get_center().x, rect.end.y)
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.position = Vector2(0, -rect.size.y * 0.5)
	body.add_child(shape)
	var sprite := Sprite2D.new()
	sprite.texture = obstacle.texture
	sprite.region_enabled = true
	sprite.region_rect = obstacle.region
	sprite.centered = false
	sprite.scale = rect.size / obstacle.region.size  # art stretched to the placed footprint
	sprite.offset = Vector2(-obstacle.region.size.x * 0.5, -obstacle.region.size.y)
	body.add_child(sprite)
	entities.add_child(body)


## Vines and swamps: flat on the ground, no collision, an Area2D that reacts to what enters.
func _addHazard(hazard: ObstacleData, rect: Rect2) -> void:
	hazard_rects.append(rect)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = PhysicsLayers.Player | PhysicsLayers.Enemies
	area.position = rect.get_center()
	area.z_index = -6  # drawn on the floor, under everything standing on it
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size * hazard.hazard_area_scale
	shape.shape = box
	area.add_child(shape)
	var sprite := Sprite2D.new()
	sprite.texture = hazard.texture
	sprite.region_enabled = true
	sprite.region_rect = hazard.region
	sprite.scale = rect.size / hazard.region.size  # art stretched to the placed footprint
	area.add_child(sprite)
	add_child(area)
	area.body_entered.connect(_onHazardEntered.bind(hazard, area))
	area.body_exited.connect(_onHazardExited.bind(area))


func _onHazardEntered(body: Node2D, hazard: ObstacleData, area: Area2D) -> void:
	match hazard.kind:
		ObstacleData.Kind.Damage:
			if body == player:
				player.takeDamage(hazard.contact_damage)
		ObstacleData.Kind.Slow:
			if body.has_method(&"enterSlowZone"):
				body.enterSlowZone(area, hazard.slow_multiplier)


func _onHazardExited(body: Node2D, area: Area2D) -> void:
	if body.has_method(&"exitSlowZone"):
		body.exitSlowZone(area)


func _spawnEnemies() -> void:
	var count := rng.randi_range(terrain.enemies_per_room_min, terrain.enemies_per_room_max)
	var placed := {}  # EnemyData -> how many this room started with
	for i in count:
		var enemy_data := _pickEnemy(placed)
		if enemy_data == null:
			return
		placed[enemy_data] = placed.get(enemy_data, 0) + 1
		var spot := _findSpawnSpot(enemy_data.collision_radius, enemy_data.hit_center_height * 2.0)
		spawnEnemy(enemy_data, spot)


func _spawnBoss() -> void:
	if terrain.boss == null:
		return
	var spot := size_px * 0.5
	if player.global_position.distance_to(spot) < rules.min_spawn_distance:
		spot = _findSpawnSpot(terrain.boss.collision_radius, terrain.boss.hit_center_height * 2.0)
	var boss := spawnEnemy(terrain.boss, spot)
	if boss is BossOllie:
		(boss as BossOllie).room_bounds = interior.grow(-32.0)


## Adds an enemy to this room. It counts toward clearing the room, so summoned and death-spawned
## enemies keep the doors locked until they die too.
func spawnEnemy(enemy_data: EnemyData, spot: Vector2) -> Enemy:
	var enemy: Enemy = enemy_data.behavior_script.new()
	enemy.setup(enemy_data, player)
	enemy.room = self
	enemy.position = spot
	enemy.died.connect(_onEnemyDied)
	entities.add_child(enemy)
	alive_enemies += 1
	if locked == false and not info.cleared:
		_setLocked(true)
	return enemy


## A free spot between min_distance and max_distance from `center`, inside the room and off obstacles.
func findSpotNear(center: Vector2, min_distance: float, max_distance: float, radius: float) -> Vector2:
	var area := interior.grow(-radius - 4.0)
	var fallback := center.clamp(area.position, area.end)
	for attempt in 30:
		var spot := center + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(min_distance, max_distance)
		if not area.has_point(spot):
			continue
		var blocked := false
		for rect in obstacle_rects:
			if rect.grow(radius + 2.0).has_point(spot):
				blocked = true
				break
		if not blocked:
			return spot
	return fallback


## Tier is picked by the level's blend weights, then an enemy from that tier by spawn_weight.
## Enemies that already hit their max_per_room in `placed` are skipped.
func _pickEnemy(placed: Dictionary = {}) -> EnemyData:
	if terrain.enemy_roster.is_empty():
		return null
	var tier_weights := rules.getTierWeights(level_number)
	var by_tier: Array = [[], [], []]
	for enemy_data in terrain.enemy_roster:
		if enemy_data.max_per_room > 0 and placed.get(enemy_data, 0) >= enemy_data.max_per_room:
			continue
		by_tier[enemy_data.tier].append(enemy_data)
	var weights: Array[float] = []
	for t in 3:
		var w: float = [tier_weights.x, tier_weights.y, tier_weights.z][t]
		weights.append(w if not by_tier[t].is_empty() else 0.0)
	var options: Array = by_tier[_pickWeighted(weights)]
	if options.is_empty():
		return null
	var option_weights: Array[float] = []
	for enemy_data in options:
		option_weights.append(enemy_data.spawn_weight)
	return options[_pickWeighted(option_weights)]


## body_height: how far the enemy's art reaches above its feet; keeps tall enemies from
## spawning with their top half inside the top wall.
func _findSpawnSpot(radius: float, body_height: float = 0.0) -> Vector2:
	var area := interior.grow(-radius - 4.0)
	var extra_top := maxf(0.0, body_height - (radius + 4.0))
	area.position.y += extra_top
	area.size.y = maxf(1.0, area.size.y - extra_top)
	var best := area.get_center()
	for attempt in 40:
		var spot := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		if spot.distance_to(player.global_position) < rules.min_spawn_distance:
			continue
		var blocked := false
		for rect in obstacle_rects:
			if rect.grow(radius + 2.0).has_point(spot):
				blocked = true
				break
		if not blocked:
			return spot
		best = spot
	return best


func _pickWeighted(weights: Array[float]) -> int:
	var total := 0.0
	for w in weights:
		total += w
	if total <= 0.0:
		return rng.randi_range(0, weights.size() - 1)
	var roll := rng.randf() * total
	for i in weights.size():
		roll -= weights[i]
		if roll <= 0.0:
			return i
	return weights.size() - 1


func _onEnemyDied(enemy: Enemy) -> void:
	alive_enemies -= 1
	enemy_died.emit(enemy)
	if alive_enemies <= 0:
		_markCleared()


func _markCleared() -> void:
	if info.cleared and not locked:
		return
	info.cleared = true
	_setLocked(false)
	cleared.emit()
