class_name LobWeapon
extends Weapon
## Generic mid-range lob base. Throws at the cursor, clamped between range_min and range_max.
## Shows the reachable band and the blast area under the player (LobIndicator).

var lob: LobWeaponData
var held: AnimatedSprite2D
var indicator: LobIndicator


func setup(wielder_node: Node2D, weapon_data: WeaponData, stat_block: StatBlock) -> void:
	super.setup(wielder_node, weapon_data, stat_block)
	lob = weapon_data as LobWeaponData
	position = lob.hold_offset

	indicator = LobIndicator.new()
	indicator.weapon = self
	indicator.position = -lob.hold_offset  # draw around the feet
	indicator.z_index = -1  # under characters, over the floor
	add_child(indicator)

	if lob.held_texture != null:
		held = RegionFrames.makeSprite(lob.held_texture, lob.held_frames, lob.held_fps, true)
		held.scale = Vector2.ONE * lob.held_scale
		add_child(held)


func _process(delta: float) -> void:
	super._process(delta)
	if held != null:
		var dir := Vector2.from_angle(getAimAngle())
		held.position = dir * lob.hold_distance
		held.flip_h = dir.x < 0.0
		held.visible = isReady()
	indicator.queue_redraw()


## Ground point the next throw will land on: the cursor, pulled into the min/max band.
func getTargetPoint() -> Vector2:
	var origin := wielder.global_position
	var offset := aim_position - origin
	var distance := offset.length()
	var dir := offset / distance if distance > 0.001 else Vector2.RIGHT
	var range_min := stats.getValue(&"range_min")
	var range_max := maxf(range_min, stats.getValue(&"range_max"))
	return origin + dir * clampf(distance, range_min, range_max)


func performAttack() -> void:
	if lob.projectile == null:
		return
	var hand := global_position + (held.position if held != null else Vector2.ZERO)
	var ground_start := Vector2(hand.x, wielder.global_position.y)
	var bomb := LobProjectile.new()
	getSpawnParent().add_child(bomb)
	bomb.launch(lob.projectile, self, ground_start, ground_start.y - hand.y, getTargetPoint(),
		stats.getValue(&"projectile_speed"), stats.getValue(&"damage"), stats.getValue(&"aoe_radius"))
