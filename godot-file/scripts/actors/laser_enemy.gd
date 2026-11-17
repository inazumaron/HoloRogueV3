class_name LaserEnemy
extends Enemy
## Keeps its distance, charges (red aim line that tracks, then locks), then fires a beam that
## stays in place for fire_duration and hurts the player while they touch it. The charge
## animation ("attack") holds its last frame while firing. Walls (and obstacles, if set) stop it.


## Draws the aim line and the beam.
class BeamView:
	extends Node2D
	var start := Vector2.ZERO
	var end := Vector2.ZERO
	var color := Color.WHITE
	var width := 2.0
	var blink := false
	var time := 0.0

	func _process(delta: float) -> void:
		time += delta
		queue_redraw()

	func _draw() -> void:
		var c := color
		if blink:
			c.a *= 0.45 + 0.55 * absf(sin(time * 14.0))
		draw_line(start, end, c, width)


var laser: LaserEnemyData
var aim_dir := Vector2.RIGHT
var firing := false
var fire_left := 0.0
var beam_length := 0.0
var view: BeamView
var charge_effect: AnimatedSprite2D


func _ready() -> void:
	super._ready()
	laser = data as LaserEnemyData
	view = BeamView.new()
	view.z_index = 1
	view.visible = false
	add_child(view)
	if laser.charge_effect_texture != null and not laser.charge_effect_frames.is_empty():
		charge_effect = RegionFrames.makeSprite(laser.charge_effect_texture, laser.charge_effect_frames,
			laser.charge_effect_fps, true)
		charge_effect.scale = Vector2.ONE * laser.charge_effect_scale * data.sprite_scale
		charge_effect.position = data.sheet.layout.draw_offset * data.sprite_scale  # centered on the body
		charge_effect.visible = false
		add_child(charge_effect)


func _physics_process(delta: float) -> void:
	if state == State.Dead:
		return
	if state != State.WindingUp and state != State.Recovering:
		_stopFiring()
	if charge_effect != null:
		charge_effect.visible = state == State.WindingUp or firing
	match state:
		State.WindingUp:
			state_time += delta
			velocity = Vector2.ZERO
			if state_time <= data.attack_windup * laser.aim_lock_fraction and target != null:
				aim_dir = (target.global_position - global_position).normalized()
			_showLine(laser.aim_line_color, laser.aim_line_width, true)
			if state_time >= data.attack_windup:
				_enterState(State.Recovering)
				firing = true
				fire_left = laser.fire_duration
			_applyKnockback(delta)
			move_and_slide()
		State.Recovering:
			state_time += delta
			velocity = Vector2.ZERO
			if firing:
				sprite.playFacing(&"attack", false)  # hold the last charge frame
				_showLine(laser.beam_color, laser.beam_width, false)
				_hurtPlayerOnBeam()
				fire_left -= delta
				if fire_left <= 0.0:
					_stopFiring()
			elif state_time >= laser.fire_duration + data.attack_cooldown:
				_enterState(State.Chasing)
			else:
				sprite.playFacing(&"idle")
			_applyKnockback(delta)
			move_and_slide()
		_:
			super._physics_process(delta)


func _updateChase() -> void:
	if target == null or not target.isAlive():
		velocity = Vector2.ZERO
		sprite.playFacing(&"idle")
		return
	var holding := _keepDistance(laser.preferred_distance, laser.distance_band)
	if holding and _distanceToTarget() <= laser.max_fire_distance:
		_enterState(State.WindingUp)
		_startAttack()


func _startAttack() -> void:
	velocity = Vector2.ZERO
	aim_dir = (target.global_position - global_position).normalized()
	sprite.facing_right = aim_dir.x >= 0.0
	sprite.playFacing(&"attack")


## Updates the beam length (to the first wall/obstacle) and shows the line at beam height.
func _showLine(color: Color, width: float, blink: bool) -> void:
	var mask := PhysicsLayers.Walls
	if laser.beam_stopped_by_obstacles:
		mask |= PhysicsLayers.Obstacles
	var far := global_position + aim_dir * laser.beam_max_length
	var query := PhysicsRayQueryParameters2D.create(global_position, far, mask)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	beam_length = laser.beam_max_length if hit.is_empty() else global_position.distance_to(hit.position)
	var lift := Vector2(0, -laser.beam_height)
	view.start = lift
	view.end = lift + aim_dir * beam_length
	view.color = color
	view.width = width
	view.blink = blink
	view.visible = true


func _hurtPlayerOnBeam() -> void:
	if target == null or not target.isAlive():
		return
	var end := global_position + aim_dir * beam_length
	var closest := Geometry2D.get_closest_point_to_segment(target.global_position, global_position, end)
	if closest.distance_to(target.global_position) <= laser.beam_width * 0.5 + target.run.character.collision_radius:
		target.takeDamage(laser.beam_damage)  # the player's hurt invulnerability limits the rate


func _stopFiring() -> void:
	firing = false
	if view != null:
		view.visible = false


func _onDeath() -> void:
	_stopFiring()
	if charge_effect != null:
		charge_effect.visible = false
	super._onDeath()
