class_name Game
extends Node2D
## Runs one level: builds the map, moves the player between rooms, handles exp and level-ups.
## Only the current room exists in the scene.
## Inside a run, RunController sets `run` and listens for level_completed. Played on its own
## (running main.tscn), it makes its own RunState and shows a "Level cleared" screen instead.

## Boss beaten and its level-up taken.
signal level_completed

@export var character: CharacterData
@export var terrain: TerrainData
@export var rules: RunRules
@export var perk_settings: PerkOfferSettings
## Paths, not PackedScenes, because those scenes already reference this one.
@export_file("*.tscn") var character_select_scene := "res://scenes/character_select.tscn"
@export_file("*.tscn") var run_scene := "res://scenes/run.tscn"

var rng := RandomNumberGenerator.new()
var run: RunState  # set by RunController before adding; created here when played on its own
var map := LevelMap.new()
var tile_set: TileSet
var player: Player
var room: Room
var current_coord := Vector2i.ZERO
var camera: Camera2D
var hud: Hud
var level_up_menu: LevelUpMenu
var end_screen: EndScreen
var transitioning := false
var game_over := false  # level won or player dead; stops doors and level-up popups
var level_won := false


func _ready() -> void:
	rng.randomize()
	if run == null:
		run = RunState.new(character, rules)
	run.rerolls_this_level = 0
	map.generate(rules.room_count, rng)
	tile_set = _buildTileSet()

	camera = Camera2D.new()
	add_child(camera)

	player = Player.new()
	player.name = "Player"
	player.setup(run)
	player.died.connect(_onPlayerDied)

	hud = Hud.new()
	add_child(hud)
	hud.setup(run, map)
	var total_levels := run.grid.rows if run.grid != null else 1
	hud.setLevelInfo("Level %d/%d  -  %s" % [run.level_number, total_levels, terrain.display_name])

	level_up_menu = LevelUpMenu.new()
	add_child(level_up_menu)
	level_up_menu.finished.connect(_onLevelUpFinished)

	end_screen = EndScreen.new()
	add_child(end_screen)
	end_screen.retry_pressed.connect(func() -> void:
		RunController.startNewRun.call_deferred(get_tree(), load(run_scene), character))
	end_screen.character_select_pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file.call_deferred(character_select_scene))

	_enterRoom(map.start_coord, Vector2i.ZERO)


func _enterRoom(coord: Vector2i, entry_side: Vector2i) -> void:
	if room != null:
		room.entities.remove_child(player)
		remove_child(room)
		room.queue_free()
	hud.hideBoss()

	current_coord = coord
	var info := map.getRoom(coord)
	info.visited = true

	room = Room.new()
	room.name = "Room"
	room.level_number = run.level_number
	room.build(terrain, rules, tile_set, info, map.getDoorDirections(coord), rng, player)
	add_child(room)
	# Position before entering the tree, or the player's old spot can overlap a door trigger here.
	player.position = room.getEntryPosition(entry_side)
	room.entities.add_child(player)
	camera.position = room.size_px * 0.5
	# Magnify so the room fills the window; the window size itself stays the same.
	var view := get_viewport().get_visible_rect().size
	camera.zoom = Vector2.ONE * minf(view.x / room.size_px.x, view.y / room.size_px.y)

	room.door_entered.connect(_onDoorEntered)
	room.enemy_died.connect(_onEnemyDied)
	room.cleared.connect(_onRoomCleared.bind(info))
	room.activate()

	for boss in get_tree().get_nodes_in_group(&"bosses"):
		if room.is_ancestor_of(boss):
			hud.showBoss(boss)
	hud.setCurrentRoom(coord)


func _onDoorEntered(direction: Vector2i) -> void:
	if transitioning or game_over:
		return
	transitioning = true
	_goThroughDoor.call_deferred(direction)


func _goThroughDoor(direction: Vector2i) -> void:
	_enterRoom(current_coord + direction, -direction)
	transitioning = false


func _onEnemyDied(enemy: Enemy) -> void:
	run.addExp(enemy.data.exp_value)
	if run.pending_level_ups > 0 and not level_up_menu.visible and not game_over:
		_openLevelUp.call_deferred()


func _openLevelUp() -> void:
	if game_over or level_up_menu.visible or run.pending_level_ups <= 0:
		return
	level_up_menu.open(run, perk_settings, rng)


func _onLevelUpFinished() -> void:
	pass


func _onRoomCleared(info: LevelMap.RoomInfo) -> void:
	match info.kind:
		LevelMap.RoomKind.Normal:
			run.addCoins(rng.randi_range(rules.coins_per_room_min, rules.coins_per_room_max))
		LevelMap.RoomKind.Boss:
			game_over = true
			await get_tree().create_timer(1.2).timeout
			if not player.isAlive():
				return
			if level_up_menu.visible:
				await level_up_menu.finished
			# Every boss grants a guaranteed level-up (game_design.md section 9).
			run.addExp(run.expToNextLevel() - run.exp_points)
			if run.pending_level_ups > 0:
				level_up_menu.open(run, perk_settings, rng)
				await level_up_menu.finished
			level_won = true
			if level_completed.get_connections().is_empty():
				end_screen.showResult("Level cleared!", "%s defeated %s.  Lv %d, %d coins." % [
					character.display_name, terrain.boss.display_name, run.level, run.coins])
			else:
				level_completed.emit()


func _onPlayerDied() -> void:
	if game_over:
		return
	game_over = true
	await get_tree().create_timer(1.0).timeout
	end_screen.showResult("Defeated", "Reached Lv %d." % run.level)


func _buildTileSet() -> TileSet:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(terrain.tile_size, terrain.tile_size)
	var source := TileSetAtlasSource.new()
	source.texture = terrain.tileset_texture
	source.texture_region_size = tiles.tile_size
	tiles.add_source(source, 0)
	var coords: Array[Vector2i] = []
	coords.append_array(terrain.floor_tiles)
	coords.append_array(terrain.wall_face_tiles)
	coords.append(terrain.wall_top_tile)
	for coord in coords:
		if not source.has_tile(coord):
			source.create_tile(coord)
	return tiles
