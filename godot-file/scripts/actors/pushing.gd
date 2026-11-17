class_name Pushing
## Weight-based shoving between the player and enemies.
## A body moving at speed S into another shoves it at S * share, where
## share = min(1, pusher_weight / (pusher_weight + pushed_weight) * push_strength).
## Heavier pushers move lighter bodies almost at full speed; equal weights slow the pusher down;
## a shoved enemy passes the shove on to enemies behind it, weaker each step.


static func share(pusher_weight: float, pushed_weight: float, push_strength: float) -> float:
	var total := pusher_weight + pushed_weight
	if total <= 0.0:
		return 0.0
	return minf(1.0, pusher_weight / total * push_strength)


## After `body` moved with `motion` (its intended velocity), shove every enemy it bumped into.
static func pushBumped(body: CharacterBody2D, motion: Vector2, pusher_weight: float, push_strength: float) -> void:
	if motion == Vector2.ZERO:
		return
	for i in body.get_slide_collision_count():
		var hit := body.get_slide_collision(i)
		var enemy := hit.get_collider() as Enemy
		if enemy == null or not enemy.isAlive():
			continue
		var dir := -hit.get_normal()
		var along := motion.dot(dir)
		if along <= 0.0:
			continue
		enemy.receivePush(dir * along * share(pusher_weight, enemy.data.weight, push_strength))
