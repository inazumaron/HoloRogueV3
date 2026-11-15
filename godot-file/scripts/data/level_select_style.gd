class_name LevelSelectStyle
extends Resource
## Look of the level select table: card layout, camera angle and highlight colors.
## World units: a card is about 1 wide.

@export_group("Cards")
@export var card_size := Vector2(1.0, 1.36)
@export var column_spacing := 1.2
@export var row_spacing := 1.6
## How far a card rises off the table when clicked / hovered.
@export var selected_lift := 0.12
@export var hover_lift := 0.06
@export var name_font_size := 48
@export var name_pixel_size := 0.004

@export_group("Camera")
## Degrees below horizontal the camera looks down at the table (90 = straight down).
@export var camera_pitch_degrees := 52.0
@export var camera_distance := 4.6
@export var camera_fov := 50.0
## How many rows past the current one the camera centers on.
@export var focus_rows_ahead := 0.55
## Rows the mouse wheel moves the view per notch.
@export var scroll_rows_per_notch := 0.5
## How quickly the camera glides to its target (higher = snappier).
@export var camera_follow_speed := 6.0
## Columns drawn on each side of the player. Columns wrap, so past the 7 real ones the
## cards repeat, which makes the table look endless.
@export var visible_columns_each_side := 5

@export_group("Colors")
@export var background_color := Color(0.07, 0.06, 0.05)
@export var table_color := Color(0.33, 0.27, 0.2)
@export var selected_color := Color(1, 1, 1)
@export var opens_color := Color(0.35, 0.85, 1.0)
@export var available_color := Color(0.55, 0.55, 0.6)
## Brightness of cards further ahead that are not lit up.
@export_range(0.0, 1.0) var future_brightness := 0.65
