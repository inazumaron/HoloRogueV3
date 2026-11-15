class_name RangedWeapon
extends Weapon
## Generic ranged base for straight projectiles.
## Charge mode: press starts drawing, holding charges, releasing fires once charged; releasing
## too early cancels; while held, a new draw starts as soon as the cooldown ends.
## Click mode: the base Weapon behavior (click fires, holding keeps firing when ready).
## Each shot fires projectile_count projectiles spread across a cone.

var ranged: RangedWeaponData
var visual: Sprite2D
var charging := false
var charge := 0.0
var fire_anim_time := -1.0  # < 0 = not playing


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


func isChargeMode() -> bool:
	return ranged.fire_mode == RangedWeaponData.FireMode.Charge


func _process(delta: float) -> void:
	super._process(delta)
	if charging:
		charge += delta
		if ranged.auto_fire_when_charged and isCharged():
			_fire()
	if fire_anim_time >= 0.0:
		fire_anim_time += delta
	_updateVisual()


func pressAttack(world_position: Vector2) -> void:
	if not isChargeMode():
		super.pressAttack(world_position)
		return
	aim_position = world_position
	_startCharge()


func holdAttack(world_position: Vector2, delta: float) -> void:
	if not isChargeMode():
		super.holdAttack(world_position, delta)
		return
	aim_position = world_position
	if not charging:
		_startCharge()


func releaseAttack(world_position: Vector2) -> void:
	aim_position = world_position
	if not isChargeMode() or not charging:
		return
	if charge >= getChargeTime() * ranged.min_charge_to_fire:
		_fire()
	else:
		charging = false
		charge = 0.0


## Click mode: called by the base Weapon once the cooldown allows a shot.
func performAttack() -> void:
	_spawnProjectiles()


func getChargeTime() -> float:
	return maxf(0.0, stats.getValue(&"charge_time"))


func isCharged() -> bool:
	return charging and charge >= getChargeTime()


func _startCharge() -> void:
	if charging or not isReady():
		return
	charging = true
	charge = 0.0


## Charge mode: release (or auto fire) lands here.
func _fire() -> void:
	charging = false
	charge = 0.0
	cooldown_left = 1.0 / maxf(0.01, stats.getValue(&"attack_rate"))
	_spawnProjectiles()


func _spawnProjectiles() -> void:
	if not ranged.fire_frames.is_empty():
		fire_anim_time = 0.0
	if ranged.projectile == null:
		return
	var aim := getAimAngle()
	var count := maxi(1, roundi(stats.getValue(&"projectile_count")))
	var spread := deg_to_rad(ranged.spread_degrees)
	var jitter := deg_to_rad(ranged.spread_jitter_degrees)
	var speed := stats.getValue(&"projectile_speed")
	var reach := stats.getValue(&"range_max")
	var damage := stats.getValue(&"damage")
	var muzzle := global_position + Vector2.from_angle(aim) * (ranged.hold_distance + ranged.muzzle_distance)
	# Projectiles travel on the ground under the muzzle and fly at hold height.
	var height := wielder.global_position.y - global_position.y
	for i in count:
		var t := 0.5 if count == 1 else float(i) / (count - 1)
		var angle := aim + (t - 0.5) * spread + randf_range(-jitter, jitter)
		var projectile := Projectile.new()
		getSpawnParent().add_child(projectile)
		projectile.launch(ranged.projectile, self, muzzle + Vector2(0, height), height, Vector2.from_angle(angle),
			speed * (1.0 + randf_range(-ranged.speed_variance, ranged.speed_variance)), damage,
			reach * (1.0 + randf_range(-ranged.range_variance, ranged.range_variance)))


func _updateVisual() -> void:
	if visual == null:
		return
	var angle := getAimAngle()
	visual.position = Vector2.from_angle(angle) * ranged.hold_distance
	visual.rotation = angle - deg_to_rad(ranged.art_angle_degrees)
	var flip := ranged.flip_when_aiming_left and cos(angle) < 0.0
	visual.flip_v = flip
	visual.offset = Vector2(-ranged.grip_point.x,
		-(ranged.frame_size.y - ranged.grip_point.y) if flip else -ranged.grip_point.y)

	if fire_anim_time >= 0.0:
		var index := int(fire_anim_time * ranged.fire_fps)
		if index < ranged.fire_frames.size():
			_showFrame(ranged.fire_frames[index])
			return
		fire_anim_time = -1.0
	if not charging:
		_showFrame(ranged.idle_frame)
	elif isCharged():
		_showFrame(ranged.charged_frame)
	else:
		_showFrame(ranged.charging_frame)


func _showFrame(frame: Vector2i) -> void:
	var size := Vector2(ranged.frame_size)
	visual.region_rect = Rect2(Vector2(frame) * size, size)
