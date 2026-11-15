class_name Enemy
extends CharacterBody2D
## Basic enemy: optional spawn-in, chase, wind up a melee hit, recover.
## Behavior variants extend this and override _physics_process or the state handlers.

signal died(enemy: Enemy)
signal hp_changed(current: float, maximum: float)

enum State { Spawning, Chasing, WindingUp, Recovering, Hurt, Dead }  # TODO(naming): enum value names

var data: EnemyData
var target: Player
var hp := 0.0
var state := State.Chasing
var state_time := 0.0
var knock_velocity := Vector2.ZERO
var sprite: SheetSprite


func setup(enemy_data: EnemyData, player: Player) -> void:
	data = enemy_data
	target = player
	hp = data.max_hp


func _ready() -> void:
	add_to_group(&"enemies")
	collision_layer = PhysicsLayers.Enemies
	collision_mask = PhysicsLayers.Walls | PhysicsLayers.Enemies | PhysicsLayers.Player
	if not data.flies:
		collision_mask |= PhysicsLayers.Obstacles
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = data.collision_radius
	shape.shape = circle
	add_child(shape)

	sprite = SheetSprite.new()
	sprite.setupSheet(data.sheet, data.sprite_scale)
	add_child(sprite)

	if sprite.hasAnim(&"spawn"):
		_enterState(State.Spawning)
		sprite.playFacing(&"spawn")
	else:
		_enterState(State.Chasing)


func isAlive() -> bool:
	return state != State.Dead


func getRadius() -> float:
	return data.collision_radius


## Point weapons aim at (the middle of the body, not the feet).
func getHitCenter() -> Vector2:
	var height := data.hit_center_height if data.hit_center_height > 0.0 else data.collision_radius
	return global_position + Vector2(0, -height)


## Returns true if this hit killed the enemy.
func takeDamage(amount: float, knockback: Vector2 = Vector2.ZERO) -> bool:
	if state == State.Dead or state == State.Spawning:
		return false
	hp -= amount
	hp_changed.emit(maxf(hp, 0.0), data.max_hp)
	knock_velocity += knockback * (1.0 - data.knockback_resist)
	sprite.shake(data.hurt_shake_strength, data.hurt_shake_time)
	_flash()
	if hp <= 0.0:
		_die()
		return true
	if data.hurt_stun_time > 0.0 and state != State.WindingUp:
		_enterState(State.Hurt)
		sprite.playFacing(&"hurt")
	return false


func _physics_process(delta: float) -> void:
	state_time += delta
	match state:
		State.Spawning:
			if state_time >= sprite.getAnimDuration(&"spawn"):
				_enterState(State.Chasing)
		State.Chasing:
			_updateChase()
		State.WindingUp:
			velocity = Vector2.ZERO
			if state_time >= data.attack_windup:
				if _distanceToTarget() <= data.attack_range + data.collision_radius:
					target.takeDamage(data.attack_damage)
				_enterState(State.Recovering)
		State.Recovering:
			velocity = Vector2.ZERO
			sprite.playFacing(&"idle")
			if state_time >= data.attack_cooldown:
				_enterState(State.Chasing)
		State.Hurt:
			velocity = Vector2.ZERO
			if state_time >= data.hurt_stun_time:
				_enterState(State.Chasing)
		State.Dead:
			return
	_applyKnockback(delta)
	move_and_slide()


func _updateChase() -> void:
	if target == null or not target.isAlive():
		velocity = Vector2.ZERO
		sprite.playFacing(&"idle")
		return
	var to_target := target.global_position - global_position
	if to_target.length() <= data.attack_range + data.collision_radius:
		velocity = Vector2.ZERO
		_enterState(State.WindingUp)
		sprite.playFacing(&"attack")
		return
	var dir := to_target.normalized()
	velocity = dir * data.move_speed
	if absf(dir.x) > 0.05:
		sprite.facing_right = dir.x > 0.0
	sprite.playFacing(&"move")


func _applyKnockback(delta: float) -> void:
	if knock_velocity == Vector2.ZERO:
		return
	velocity += knock_velocity
	knock_velocity = knock_velocity.move_toward(Vector2.ZERO, data.knockback_decay * delta)


func _distanceToTarget() -> float:
	if target == null:
		return INF
	return global_position.distance_to(target.global_position)


func _enterState(new_state: State) -> void:
	state = new_state
	state_time = 0.0


func _flash() -> void:
	sprite.modulate = Color(1.0, 0.45, 0.45)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)


func _die() -> void:
	_enterState(State.Dead)
	remove_from_group(&"enemies")
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2.ZERO
	died.emit(self)
	if sprite.hasAnim(&"spawn"):
		# Sink back into the ground.
		sprite.play_backwards(&"spawn")
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.6)
	tween.tween_callback(queue_free)
