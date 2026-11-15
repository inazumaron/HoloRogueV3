class_name RangedWeapon
extends Weapon
## Generic ranged base: press starts drawing, holding charges, releasing fires once charged.
## Releasing too early cancels. While held, a new draw starts as soon as the cooldown ends.

var ranged: RangedWeaponData
var visual: Sprite2D
var charging := false
var charge := 0.0


func setup(wielder_node: Node2D, weapon_data: WeaponData, stat_block: StatBlock) -> void:
	super.setup(wielder_node, weapon_data, stat_block)
	ranged = weapon_data as RangedWeaponData
	position = ranged.hold_offset
	if ranged.texture != null:
		visual = Sprite2D.new()
		visual.texture = ranged.texture
		visual.region_enabled = true
		visual.centered = false
		visual.offset = -ranged.grip_point
		visual.scale = Vector2.ONE * ranged.texture_scale
		add_child(visual)
		_showFrame(ranged.idle_frame)


func _process(delta: float) -> void:
	super._process(delta)
	if charging:
		charge += delta
		if ranged.auto_fire_when_charged and isCharged():
			_fire()
	_updateVisual()


func pressAttack(world_position: Vector2) -> void:
	aim_position = world_position
	_startCharge()


func holdAttack(world_position: Vector2, _delta: float) -> void:
	aim_position = world_position
	if not charging:
		_startCharge()


func releaseAttack(world_position: Vector2) -> void:
	aim_position = world_position
	if not charging:
		return
	if charge >= getChargeTime() * ranged.min_charge_to_fire:
		_fire()
	else:
		charging = false
		charge = 0.0


func getChargeTime() -> float:
	return maxf(0.0, stats.getValue(&"charge_time"))


func isCharged() -> bool:
	return charging and charge >= getChargeTime()


func _startCharge() -> void:
	if charging or not isReady():
		return
	charging = true
	charge = 0.0


func _fire() -> void:
	charging = false
	charge = 0.0
	cooldown_left = 1.0 / maxf(0.01, stats.getValue(&"attack_rate"))
	if ranged.projectile == null:
		return
	var dir := Vector2.from_angle(getAimAngle())
	var spawn_point := global_position + dir * ranged.hold_distance
	# The projectile travels on the ground under the hold point and flies at hold height.
	var height := wielder.global_position.y - global_position.y
	var projectile := Projectile.new()
	getSpawnParent().add_child(projectile)
	projectile.launch(ranged.projectile, self, spawn_point + Vector2(0, height), height, dir,
		stats.getValue(&"projectile_speed"), stats.getValue(&"damage"), stats.getValue(&"range_max"))


func _updateVisual() -> void:
	if visual == null:
		return
	var angle := getAimAngle()
	visual.position = Vector2.from_angle(angle) * ranged.hold_distance
	visual.rotation = angle - deg_to_rad(ranged.art_angle_degrees)
	if not charging:
		_showFrame(ranged.idle_frame)
	elif isCharged():
		_showFrame(ranged.charged_frame)
	else:
		_showFrame(ranged.charging_frame)


func _showFrame(frame: Vector2i) -> void:
	var size := Vector2(ranged.frame_size)
	visual.region_rect = Rect2(Vector2(frame) * size, size)
