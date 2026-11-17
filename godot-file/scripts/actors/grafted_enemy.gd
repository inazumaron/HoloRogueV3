class_name GraftedEnemy
extends Enemy
## Grafted zombie: slow, faces down or up (sheet has *_down / *_up animations). Winds up, lunges
## at where the player was, recovers. Dies with a collapse animation, then releases zombies;
## the room only counts it as dead after they appear, so doors stay locked.

var grafted: GraftedData
var facing_up := false
var lunge_target := Vector2.ZERO
var lunge_dir := Vector2.ZERO
var lunge_left := 0.0
var lunge_hit := false


func _ready() -> void:
	super._ready()
	grafted = data as GraftedData


func _physics_process(delta: float) -> void:
	if state == State.Dead:
		return
	if state == State.WindingUp:
		state_time += delta
		velocity = Vector2.ZERO
		if state_time >= data.attack_windup:
			_beginLunge()
		_applyKnockback(delta)
		move_and_slide()
		return
	if state == State.Recovering:
		state_time += delta
		if lunge_left > 0.0:
			velocity = lunge_dir * grafted.lunge_speed
			var before := global_position
			move_and_slide()
			var moved := global_position.distance_to(before)
			lunge_left -= maxf(moved, 0.0)
			_checkLungeHit()
			if moved < grafted.lunge_speed * delta * 0.25:
				lunge_left = 0.0  # ran into something
			return
		velocity = Vector2.ZERO
		if not sprite.isPlayingAnim(_dirAnim(&"attack")):
			sprite.play(_dirAnim(&"idle"))
		if state_time >= data.attack_cooldown:
			_enterState(State.Chasing)
		_applyKnockback(delta)
		move_and_slide()
		return
	super._physics_process(delta)


func _updateChase() -> void:
	if target == null or not target.isAlive():
		velocity = Vector2.ZERO
		sprite.play(_dirAnim(&"idle"))
		return
	var to_target := target.global_position - global_position
	facing_up = to_target.y < 0.0
	if to_target.length() <= grafted.lunge_range:
		velocity = Vector2.ZERO
		_enterState(State.WindingUp)
		_startAttack()
		return
	velocity = to_target.normalized() * data.move_speed
	_playDir(&"move")


func _startAttack() -> void:
	lunge_target = target.global_position
	facing_up = lunge_target.y < global_position.y
	sprite.play(_dirAnim(&"attack"))
	sprite.pause()  # hold the wind-up frame; the lunge plays the rest
	if grafted.show_telegraph and data.attack_windup > 0.0:
		Telegraph.spawn(get_parent(), lunge_target, grafted.telegraph_radius, data.attack_windup)


func _beginLunge() -> void:
	lunge_dir = (lunge_target - global_position).normalized()
	lunge_left = minf(grafted.lunge_distance, global_position.distance_to(lunge_target) + grafted.telegraph_radius)
	lunge_hit = false
	sprite.play(_dirAnim(&"attack"))
	_enterState(State.Recovering)


func _checkLungeHit() -> void:
	if lunge_hit or target == null or not target.isAlive():
		return
	var reach := data.collision_radius + target.run.character.collision_radius + 4.0
	if global_position.distance_to(target.global_position) <= reach:
		lunge_hit = true
		target.takeDamage(data.attack_damage)


func _onDeath() -> void:
	sprite.play(&"death")
	await sprite.animation_finished
	if room != null and grafted.spawn_on_death != null:
		for i in grafted.spawn_on_death_count:
			var angle := TAU * i / grafted.spawn_on_death_count
			var spot := room.findSpotNear(global_position + Vector2.from_angle(angle) * grafted.spawn_spread * 0.5,
				0.0, grafted.spawn_spread * 0.5, grafted.spawn_on_death.collision_radius)
			room.spawnEnemy(grafted.spawn_on_death, spot)
	died.emit(self)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)


func _dirAnim(base: StringName) -> StringName:
	return StringName(base + ("_up" if facing_up else "_down"))


func _playDir(base: StringName) -> void:
	var anim := _dirAnim(base)
	if sprite.animation != anim or not sprite.is_playing():
		sprite.play(anim)
