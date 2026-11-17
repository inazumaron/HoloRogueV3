class_name Player
extends CharacterBody2D
## The playable character: WASD movement, mouse aim, weapon input.

signal died

var run: RunState
var sprite: SheetSprite
var weapon: Weapon
var invuln_left := 0.0
var hurt_anim_left := 0.0
var slow_zones: Dictionary = {}  # zone node -> speed multiplier while inside it


func setup(run_state: RunState) -> void:
	run = run_state


func _ready() -> void:
	var character := run.character
	collision_layer = PhysicsLayers.Player
	# Enemies block the player too; walking into them shoves them by weight (Pushing).
	collision_mask = PhysicsLayers.Walls | PhysicsLayers.Obstacles | PhysicsLayers.Enemies
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = character.collision_radius
	shape.shape = circle
	add_child(shape)

	sprite = SheetSprite.new()
	sprite.setupSheet(character.sheet)
	add_child(sprite)
	sprite.playFacing(&"idle")

	if character.weapon != null and character.weapon.weapon_script != null:
		weapon = character.weapon.weapon_script.new()
		weapon.setup(self, character.weapon, run.stats)
		add_child(weapon)
		weapon.enemy_killed.connect(_onEnemyKilled)


func isAlive() -> bool:
	return not run.isDead()


func _physics_process(delta: float) -> void:
	if not isAlive():
		return
	invuln_left = maxf(0.0, invuln_left - delta)
	hurt_anim_left = maxf(0.0, hurt_anim_left - delta)
	sprite.visible = invuln_left <= 0.0 or fmod(invuln_left, 0.12) > 0.05

	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = input * run.stats.getValue(&"move_speed") * getSlowFactor()
	var intended := velocity
	move_and_slide()
	Pushing.pushBumped(self, intended, run.character.weight, run.rules.push_strength)

	# Moving straight up or down keeps the current facing.
	if input.x > 0.01:
		sprite.facing_right = true
	elif input.x < -0.01:
		sprite.facing_right = false

	if hurt_anim_left > 0.0:
		sprite.playFacing(&"hurt")
	elif input != Vector2.ZERO:
		sprite.playFacing(&"move")
	else:
		sprite.playFacing(&"idle")

	if weapon != null:
		var aim := get_global_mouse_position()
		weapon.updateAim(aim)
		if Input.is_action_just_pressed(&"attack"):
			weapon.pressAttack(aim)
		elif Input.is_action_pressed(&"attack"):
			weapon.holdAttack(aim, delta)
		if Input.is_action_just_released(&"attack"):
			weapon.releaseAttack(aim)


func takeDamage(amount: float) -> void:
	if invuln_left > 0.0 or not isAlive():
		return
	var character := run.character
	run.takeDamage(amount)
	invuln_left = character.hurt_invuln_time
	hurt_anim_left = character.hurt_anim_time
	sprite.shake(character.hurt_shake_strength, character.hurt_shake_time)
	if run.isDead():
		sprite.visible = true
		sprite.playFacing(&"hurt")
		died.emit()


## Ground that slows movement (swamps). Overlapping zones use the strongest slow.
func enterSlowZone(zone: Node, multiplier: float) -> void:
	slow_zones[zone] = multiplier


func exitSlowZone(zone: Node) -> void:
	slow_zones.erase(zone)


func getSlowFactor() -> float:
	var factor := 1.0
	for zone in slow_zones:
		factor = minf(factor, slow_zones[zone])
	return factor


func _onEnemyKilled(_enemy: Node2D) -> void:
	pass  # Hook for on-kill perks and collab passives.
