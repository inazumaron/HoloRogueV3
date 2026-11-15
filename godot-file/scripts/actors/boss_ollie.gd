class_name BossOllie
extends Enemy
## Ollie as a boss (placeholder kit): chases, then either a telegraphed spin swing around herself
## or a telegraphed leap that lands on where the player was.

enum BossState { Chase, SwingWindup, LeapWindup, LeapAir, Recover }  # TODO(naming): enum value names

var boss_data: OllieBossData
var boss_state := BossState.Chase
var boss_time := 0.0
var chase_duration := 1.5
var leap_from := Vector2.ZERO
var leap_to := Vector2.ZERO
var weapon_sprite: Sprite2D
var room_bounds := Rect2()


func _ready() -> void:
	super._ready()
	boss_data = data as OllieBossData
	add_to_group(&"bosses")
	if boss_data.weapon_texture != null:
		weapon_sprite = Sprite2D.new()
		weapon_sprite.texture = boss_data.weapon_texture
		weapon_sprite.centered = false
		weapon_sprite.offset = -boss_data.weapon_grip_point
		weapon_sprite.scale = Vector2.ONE * boss_data.weapon_scale
		weapon_sprite.position = boss_data.weapon_hold_offset
		weapon_sprite.rotation = deg_to_rad(30)
		add_child(weapon_sprite)
	_startChase()


func _physics_process(delta: float) -> void:
	if state == State.Dead:
		return
	if state == State.Spawning:
		super._physics_process(delta)
		return
	boss_time += delta
	match boss_state:
		BossState.Chase:
			_updateChase()
			if state == State.WindingUp:
				# Close enough for a basic hit: use the spin swing instead.
				_enterState(State.Chasing)
				_startSwing()
			elif boss_time >= chase_duration:
				if _distanceToTarget() <= boss_data.swing_radius or randf() > boss_data.leap_chance:
					_startSwing()
				else:
					_startLeap()
		BossState.SwingWindup:
			velocity = Vector2.ZERO
			if boss_time >= boss_data.swing_telegraph_time:
				if _distanceToTarget() <= boss_data.swing_radius:
					target.takeDamage(boss_data.swing_damage)
				_spinWeapon()
				_startRecover()
		BossState.LeapWindup:
			velocity = Vector2.ZERO
			if boss_time >= boss_data.leap_telegraph_time - boss_data.leap_air_time:
				boss_state = BossState.LeapAir
				boss_time = 0.0
				collision_mask = PhysicsLayers.Walls
		BossState.LeapAir:
			var t := clampf(boss_time / boss_data.leap_air_time, 0.0, 1.0)
			global_position = leap_from.lerp(leap_to, t)
			sprite.offset.y = sprite.base_offset.y - sin(t * PI) * 40.0
			velocity = Vector2.ZERO
			if t >= 1.0:
				sprite.offset = sprite.base_offset
				collision_mask = PhysicsLayers.Walls | PhysicsLayers.Obstacles | PhysicsLayers.Player
				if target.global_position.distance_to(global_position) <= boss_data.leap_radius:
					target.takeDamage(boss_data.leap_damage)
				_startRecover()
			return
		BossState.Recover:
			velocity = Vector2.ZERO
			sprite.playFacing(&"idle")
			if boss_time >= boss_data.recover_time:
				_startChase()
	_applyKnockback(delta)
	move_and_slide()


func _startChase() -> void:
	boss_state = BossState.Chase
	boss_time = 0.0
	chase_duration = randf_range(boss_data.chase_time_min, boss_data.chase_time_max)


func _startSwing() -> void:
	boss_state = BossState.SwingWindup
	boss_time = 0.0
	sprite.playFacing(&"idle")
	Telegraph.spawn(get_parent(), global_position, boss_data.swing_radius, boss_data.swing_telegraph_time)


func _startLeap() -> void:
	boss_state = BossState.LeapWindup
	boss_time = 0.0
	leap_from = global_position
	var to_target := target.global_position - global_position
	leap_to = global_position + to_target.limit_length(boss_data.leap_max_distance)
	if room_bounds.has_area():
		leap_to = leap_to.clamp(room_bounds.position, room_bounds.end)
	sprite.facing_right = to_target.x >= 0.0
	sprite.playFacing(&"idle")
	Telegraph.spawn(get_parent(), leap_to, boss_data.leap_radius, boss_data.leap_telegraph_time)


func _startRecover() -> void:
	boss_state = BossState.Recover
	boss_time = 0.0


func _spinWeapon() -> void:
	if weapon_sprite == null:
		return
	var tween := create_tween()
	var start := weapon_sprite.rotation
	tween.tween_property(weapon_sprite, "rotation", start + TAU, 0.25)
