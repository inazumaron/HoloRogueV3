class_name SheetAnimation
extends Resource
## One animation cut from a sprite sheet row.

@export var anim_name: StringName
## 0 = first row of the sheet.
@export var row := 0
## 0 = first column.
@export var first_frame := 0
@export var frame_count := 1
@export var fps := 8.0
@export var loop := true
