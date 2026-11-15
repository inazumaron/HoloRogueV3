class_name SheetLayout
extends Resource
## How a sprite sheet is cut into animations. Shared by every sheet drawn in the same format.

@export var frame_size := Vector2i(64, 64)
@export var animations: Array[SheetAnimation] = []
## Moves the sprite so the feet sit on the body's origin.
@export var draw_offset := Vector2.ZERO
