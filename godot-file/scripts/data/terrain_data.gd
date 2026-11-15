class_name TerrainData
extends Resource
## Authored terrain: tiles, obstacles, enemies and boss.

## Matches CharacterData.terrains entries (a character's first terrain is their home).
@export var id: StringName
@export var display_name := ""

@export_group("Level select card")
@export var card_texture: Texture2D
@export var card_region := Rect2()
## Earliest grid row (1 = first level) this terrain's card can appear in.
@export var min_row := 1
## How often this terrain's card is drawn compared to the others.
@export var card_weight := 1.0

@export_group("Tiles")
@export var tileset_texture: Texture2D
@export var tile_size := 64
@export var floor_tiles: Array[Vector2i] = []
## Used along the top wall (the visible wall face).
@export var wall_face_tiles: Array[Vector2i] = []
## Used for the side and bottom walls.
@export var wall_top_tile := Vector2i.ZERO
@export var door_closed_color := Color(0.12, 0.16, 0.14)

@export_group("Obstacles")
@export var obstacles: Array[ObstacleData] = []
@export var obstacles_per_room_min := 2
@export var obstacles_per_room_max := 5

@export_group("Enemies")
@export var enemy_roster: Array[EnemyData] = []
@export var enemies_per_room_min := 8
@export var enemies_per_room_max := 14
@export var boss: EnemyData
