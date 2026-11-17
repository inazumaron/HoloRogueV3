class_name SheetAnimation
extends Resource
## One animation cut from a sprite sheet row.

@export var anim_name: StringName
## 0 = first row of the sheet.
@export var row := 0
## 0 = first column.
@export var first_frame := 0
@export var frame_count := 1
## Explicit (column, row) cells, for animations that span several rows. When set, it replaces
## row / first_frame / frame_count.
@export var frame_list: Array[Vector2i] = []
@export var fps := 8.0
@export var loop := true
