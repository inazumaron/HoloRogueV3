class_name Telegraph
extends Node2D
## Red blinking circle marking where a big attack is about to land. Frees itself when done.

signal finished

var radius := 64.0
var duration := 1.0
var color := Color(0.9, 0.1, 0.1)
var elapsed := 0.0


static func spawn(parent: Node, world_position: Vector2, circle_radius: float, time: float) -> Telegraph:
	var telegraph := Telegraph.new()
	telegraph.radius = circle_radius
	telegraph.duration = time
	telegraph.z_index = -1
	parent.add_child(telegraph)
	telegraph.global_position = world_position
	return telegraph


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= duration:
		finished.emit()
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var progress := clampf(elapsed / duration, 0.0, 1.0)
	# Blink faster as the hit gets closer.
	var blink := 0.5 + 0.5 * sin(elapsed * lerpf(8.0, 30.0, progress))
	var fill := color
	fill.a = lerpf(0.12, 0.35, blink)
	draw_circle(Vector2.ZERO, radius, fill)
	var edge := color
	edge.a = 0.85
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, edge, 2.0)
	# Inner circle grows to show timing.
	draw_arc(Vector2.ZERO, radius * progress, 0.0, TAU, 48, edge, 1.0)
