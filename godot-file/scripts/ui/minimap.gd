class_name Minimap
extends Control
## Small room map: visited rooms filled, rooms next to visited ones outlined, boss room in red.

var map: LevelMap
var current := Vector2i.ZERO
var cell_size := Vector2(18, 12)
var gap := 4.0


func setCurrent(coord: Vector2i) -> void:
	current = coord
	queue_redraw()


func _draw() -> void:
	if map == null:
		return
	var min_cell := Vector2i.ZERO
	var max_cell := Vector2i.ZERO
	for cell in map.rooms:
		min_cell = Vector2i(mini(min_cell.x, cell.x), mini(min_cell.y, cell.y))
		max_cell = Vector2i(maxi(max_cell.x, cell.x), maxi(max_cell.y, cell.y))
	var step := cell_size + Vector2(gap, gap)
	var total := Vector2(max_cell - min_cell + Vector2i.ONE) * step
	var origin := Vector2(size.x - total.x, 0.0)
	draw_rect(Rect2(origin - Vector2(6, 6), total + Vector2(8, 8)), Color(0, 0, 0, 0.45))

	for cell in map.rooms:
		var room: LevelMap.RoomInfo = map.rooms[cell]
		if not _isKnown(cell):
			continue
		var rect := Rect2(origin + Vector2(cell - min_cell) * step, cell_size)
		var color := Color(0.55, 0.6, 0.58)
		if room.kind == LevelMap.RoomKind.Boss:
			color = Color(0.85, 0.2, 0.2)
		if cell == current:
			color = Color.WHITE
		if room.visited or cell == current:
			draw_rect(rect, color)
		else:
			draw_rect(rect, color, false, 2.0)


func _isKnown(cell: Vector2i) -> bool:
	if map.rooms[cell].visited:
		return true
	for dir in LevelMap.Directions:
		var other: LevelMap.RoomInfo = map.rooms.get(cell + dir)
		if other != null and other.visited:
			return true
	return false
