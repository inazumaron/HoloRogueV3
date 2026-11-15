class_name LevelGrid
extends RefCounted
## The run's level select grid (game_design.md section 4): one card per row, rows played in order.
## Columns wrap around: column `columns` is column 0 again, so the grid has no side edges and the
## player can drift sideways forever. Positions are stored unbounded (they can be negative or past
## `columns`); getCell maps them onto the real columns.
## From the player's position, only the 3 nearest cards of the next row can be picked (same
## position or one either side). Level 1 starts at start_column. The last row is always the
## character's home terrain.

var rows := 10
var columns := 7
var cells: Array = []  # rows x columns of TerrainData
var picks: Array[int] = []  # unbounded column picked in each finished row
var start_column := 3  # unbounded position before level 1


func generate(terrains: Array[TerrainData], home: TerrainData, row_count: int, column_count: int, rng: RandomNumberGenerator) -> void:
	rows = maxi(1, row_count)
	columns = maxi(1, column_count)
	start_column = columns / 2
	cells.clear()
	picks.clear()
	for row in rows:
		var line: Array[TerrainData] = []
		for column in columns:
			if row == rows - 1 and home != null:
				line.append(home)
			else:
				line.append(_pickTerrain(terrains, row + 1, rng))
		cells.append(line)


## Any unbounded column works; it wraps onto the real columns.
func getCell(row: int, column: int) -> TerrainData:
	return cells[row][posmod(column, columns)]


## Row being chosen now (0-based). Equals `rows` once the run's last level is picked.
func currentRow() -> int:
	return picks.size()


func isComplete() -> bool:
	return picks.size() >= rows


## Where the player stands: the last pick, or start_column before level 1.
func currentColumn() -> int:
	return picks[picks.size() - 1] if not picks.is_empty() else start_column


func isAvailable(row: int, column: int) -> bool:
	if isComplete() or row != currentRow():
		return false
	return absi(column - currentColumn()) <= 1


## The (up to 3) unbounded columns that can be picked now.
func availableColumns() -> Array[int]:
	if isComplete():
		return []
	return nextColumnsFrom(currentColumn())


## Unbounded columns of the next row that standing on `column` opens up.
func nextColumnsFrom(column: int) -> Array[int]:
	return [column - 1, column, column + 1]


func pick(column: int) -> TerrainData:
	assert(isAvailable(currentRow(), column), "column %d is not available in row %d" % [column, currentRow()])
	var terrain := getCell(currentRow(), column)
	picks.append(column)
	return terrain


func _pickTerrain(terrains: Array[TerrainData], row_number: int, rng: RandomNumberGenerator) -> TerrainData:
	var allowed: Array[TerrainData] = []
	var total := 0.0
	for terrain in terrains:
		if terrain.min_row <= row_number:
			allowed.append(terrain)
			total += terrain.card_weight
	if allowed.is_empty():
		return terrains[rng.randi_range(0, terrains.size() - 1)]
	var roll := rng.randf() * total
	for terrain in allowed:
		roll -= terrain.card_weight
		if roll <= 0.0:
			return terrain
	return allowed[allowed.size() - 1]
