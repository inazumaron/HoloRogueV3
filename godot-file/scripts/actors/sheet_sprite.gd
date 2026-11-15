class_name SheetSprite
extends AnimatedSprite2D
## AnimatedSprite2D driven by a SpriteSheetData, with facing and a damage shake.
## Sheets with "<name>_right"/"<name>_left" animations use those; others flip horizontally.

var sheet: SpriteSheetData
var facing_right := true
var shake_time_left := 0.0
var shake_strength := 0.0
var base_offset := Vector2.ZERO


func setupSheet(sheet_data: SpriteSheetData, sprite_scale: float = 1.0) -> void:
	sheet = sheet_data
	sprite_frames = sheet.getSpriteFrames()
	base_offset = sheet.layout.draw_offset
	offset = base_offset
	scale = Vector2.ONE * sprite_scale


func _process(delta: float) -> void:
	if shake_time_left > 0.0:
		shake_time_left -= delta
		if shake_time_left <= 0.0:
			offset = base_offset
		else:
			offset = base_offset + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength


func shake(strength: float, time: float) -> void:
	shake_strength = strength
	shake_time_left = time


func hasAnim(anim_name: StringName) -> bool:
	return sprite_frames.has_animation(anim_name) \
		or sprite_frames.has_animation(StringName(anim_name + "_right"))


## Plays a directional version if the sheet has one, otherwise flips the base animation.
func playFacing(anim_name: StringName) -> void:
	var directional := StringName(anim_name + ("_right" if facing_right else "_left"))
	if sprite_frames.has_animation(directional):
		flip_h = false
		if animation != directional or not is_playing():
			play(directional)
		return
	if sprite_frames.has_animation(anim_name):
		flip_h = facing_right == sheet.faces_left
		if animation != anim_name or not is_playing():
			play(anim_name)


func getAnimDuration(anim_name: StringName) -> float:
	if not sprite_frames.has_animation(anim_name):
		return 0.0
	var fps := sprite_frames.get_animation_speed(anim_name)
	return sprite_frames.get_frame_count(anim_name) / maxf(fps, 0.01)
