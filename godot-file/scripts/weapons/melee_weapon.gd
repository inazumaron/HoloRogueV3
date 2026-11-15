class_name MeleeWeapon
extends Weapon
## Generic melee base: an arc swing toward the cursor that hits every enemy inside it.
## Brawler, Tank and Nuker are tuning differences in WeaponData.

var visual: Sprite2D
var swing_side := 1.0
var swing_tween: Tween
var slash_time_left := 0.0
var slash_angle := 0.0


func setup(wielder_node: Node2D, weapon_data: WeaponData, stat_block: StatBlock) -> void:
	super.setup(wielder_node, weapon_data, stat_block)
	position = data.hold_offset
	if data.texture != null:
		visual = Sprite2D.new()
		visual.texture = data.texture
		visual.centered = false
		visual.offset = -data.grip_point
		visual.scale = Vector2.ONE * data.texture_scale
		add_child(visual)


func _process(delta: float) -> void:
	super._process(delta)
	if slash_time_left > 0.0:
		slash_time_left = maxf(0.0, slash_time_left - delta)
		queue_redraw()
	if visual != null and (swing_tween == null or not swing_tween.is_running()):
		# Resting pose: held behind the swing start, pointing toward the cursor.
		var rest := getAimAngle() - swing_side * deg_to_rad(data.arc_degrees) * 0.5
		visual.rotation = _artRotationFor(rest)


func performAttack() -> void:
	var aim_angle := getAimAngle()
	var half_arc := deg_to_rad(data.arc_degrees) * 0.5
	var reach := stats.getValue(&"range_max")
	var damage := stats.getValue(&"damage")

	_playSwing(aim_angle, half_arc)
	slash_angle = aim_angle
	slash_time_left = data.swing_duration * 1.5
	queue_redraw()

	var origin := global_position
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null or not enemy.isAlive():
			continue
		var to_enemy := enemy.getHitCenter() - origin
		if to_enemy.length() > reach + enemy.getRadius():
			continue
		if absf(angle_difference(aim_angle, to_enemy.angle())) > half_arc:
			continue
		var killed := enemy.takeDamage(damage, to_enemy.normalized() * data.knockback)
		hit_landed.emit(enemy, damage)
		if killed:
			enemy_killed.emit(enemy)


func _playSwing(aim_angle: float, half_arc: float) -> void:
	if visual == null:
		return
	var from := aim_angle - swing_side * half_arc
	var to := aim_angle + swing_side * half_arc
	swing_side = -swing_side
	if swing_tween != null:
		swing_tween.kill()
	visual.rotation = _artRotationFor(from)
	swing_tween = create_tween()
	swing_tween.tween_property(visual, "rotation", _artRotationFor(to), data.swing_duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _artRotationFor(angle: float) -> float:
	return angle - deg_to_rad(data.art_angle_degrees)


func _draw() -> void:
	if slash_time_left <= 0.0:
		return
	var reach := stats.getValue(&"range_max")
	var half_arc := deg_to_rad(data.arc_degrees) * 0.5
	var fade := slash_time_left / (data.swing_duration * 1.5)
	var color := data.slash_color
	color.a *= fade
	var points := PackedVector2Array([Vector2.ZERO])
	var steps := 16
	for i in steps + 1:
		var a := slash_angle - half_arc + (2.0 * half_arc) * float(i) / steps
		points.append(Vector2.from_angle(a) * reach)
	draw_colored_polygon(points, color)
