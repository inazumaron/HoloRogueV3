class_name RegionFrames
## Builds animations from a list of texture regions (for projectiles, held items, impacts).


static func makeSprite(texture: Texture2D, regions: Array[Rect2], fps: float, loop: bool) -> AnimatedSprite2D:
	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", fps)
	frames.set_animation_loop(&"default", loop)
	for region in regions:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = region
		frames.add_frame(&"default", atlas)
	if regions.is_empty():
		frames.add_frame(&"default", texture)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.play(&"default")
	return sprite


## Plays the projectile's impact animation once at a ground point, then frees it.
## area_radius > 0 scales the art to that size when the data asks for it.
static func spawnImpact(parent: Node, data: ProjectileData, ground_position: Vector2, area_radius: float) -> void:
	if data.impact_frames.is_empty() or parent == null:
		return
	var sprite := makeSprite(data.texture, data.impact_frames, data.impact_fps, false)
	var art_width := data.impact_frames[0].size.x
	if data.impact_fits_area and area_radius > 0.0 and art_width > 0.0:
		sprite.scale = Vector2.ONE * (area_radius * 2.0 / art_width)
	else:
		sprite.scale = Vector2.ONE * data.texture_scale
	sprite.z_index = 1
	parent.add_child(sprite)
	sprite.global_position = ground_position
	sprite.animation_finished.connect(sprite.queue_free)
