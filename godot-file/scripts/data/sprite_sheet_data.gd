class_name SpriteSheetData
extends Resource
## A sprite sheet texture plus the layout used to cut it.

@export var texture: Texture2D
@export var layout: SheetLayout
## Set when the art faces left by default (only used for sheets without _right/_left animations).
@export var faces_left := false

var _cached_frames: SpriteFrames


func getSpriteFrames() -> SpriteFrames:
	if _cached_frames == null:
		_cached_frames = _buildSpriteFrames()
	return _cached_frames


func _buildSpriteFrames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var size := layout.frame_size
	for anim in layout.animations:
		frames.add_animation(anim.anim_name)
		frames.set_animation_speed(anim.anim_name, anim.fps)
		frames.set_animation_loop(anim.anim_name, anim.loop)
		var cells: Array[Vector2i] = anim.frame_list.duplicate()
		if cells.is_empty():
			for i in anim.frame_count:
				cells.append(Vector2i(anim.first_frame + i, anim.row))
		for cell in cells:
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(Vector2(cell * size), Vector2(size))
			frames.add_frame(anim.anim_name, atlas)
	return frames
