class_name LevelMap
extends RefCounted
## Room layout for one level: rooms on a grid, adjacent rooms are connected by doors.
## The boss room is the dead end farthest from the start.

enum RoomKind { Start, Normal, Boss }  # TODO(naming): enum value names

const Directions: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]  # TODO(naming)


class RoomInfo:
	var coord := Vector2i.ZERO
	var kind := RoomKind.Normal
	var cleared := false
	var visited := false


var rooms: Dictionary = {}  # Vector2i -> RoomInfo
var start_coord := Vector2i.ZERO
var boss_coord := Vector2i.ZERO


func generate(room_count: int, rng: RandomNumberGenerator) -> void:
	rooms.clear()
	_addRoom(start_coord, RoomKind.Start).cleared = true
	room_count = maxi(room_count, 2)

	# Grow outward, preferring cells with a single neighbor so the map branches like Isaac's.
	var attempts := 0
	while rooms.size() < room_count and attempts < 2000:
		attempts += 1
		var keys := rooms.keys()
		var from: Vector2i = keys[rng.randi_range(0, keys.size() - 1)]
		var cell: Vector2i = from + Directions[rng.randi_range(0, 3)]
		if rooms.has(cell):
			continue
		if attempts < 1500 and countNeighbors(cell) > 1:
			continue
		_addRoom(cell, RoomKind.Normal)

	var distances := _distancesFrom(start_coord)
	var best := Vector2i.ZERO
	var best_distance := -1
	var best_is_dead_end := false
	for cell in rooms:
		if cell == start_coord:
			continue
		var dead_end := countNeighbors(cell) == 1
		var d: int = distances[cell]
		if (dead_end and not best_is_dead_end) or (dead_end == best_is_dead_end and d > best_distance):
			best = cell
			best_distance = d
			best_is_dead_end = dead_end
	boss_coord = best
	rooms[boss_coord].kind = RoomKind.Boss


func getRoom(cell: Vector2i) -> RoomInfo:
	return rooms.get(cell)


func countNeighbors(cell: Vector2i) -> int:
	var count := 0
	for dir in Directions:
		if rooms.has(cell + dir):
			count += 1
	return count


func getDoorDirections(cell: Vector2i) -> Array[Vector2i]:
	var dirs: Array[Vector2i] = []
	for dir in Directions:
		if rooms.has(cell + dir):
			dirs.append(dir)
	return dirs


func _addRoom(cell: Vector2i, kind: RoomKind) -> RoomInfo:
	var info := RoomInfo.new()
	info.coord = cell
	info.kind = kind
	rooms[cell] = info
	return info


func _distancesFrom(origin: Vector2i) -> Dictionary:
	var distances := {origin: 0}
	var queue: Array[Vector2i] = [origin]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for dir in Directions:
			var next: Vector2i = cell + dir
			if rooms.has(next) and not distances.has(next):
				distances[next] = distances[cell] + 1
				queue.append(next)
	return distances
