class_name LobIndicator
extends Node2D
## Floor guide for lob weapons: faint rings at min and max range, and the blast circle where the
## next throw will land. Origin sits on the wielder's feet.

var weapon: LobWeapon


func _draw() -> void:
	if weapon == null or weapon.lob == null:
		return
	var lob := weapon.lob
	var stats := weapon.stats
	var range_min := stats.getValue(&"range_min")
	var range_max := maxf(range_min, stats.getValue(&"range_max"))
	var radius := stats.getValue(&"aoe_radius")

	if lob.show_range_rings:
		draw_arc(Vector2.ZERO, range_max, 0.0, TAU, 64, lob.range_ring_color, 1.5)
		if range_min > 0.0:
			_drawDashedCircle(range_min, lob.range_ring_color)

	var target := to_local(weapon.getTargetPoint())
	var fill := lob.target_color
	if not weapon.isReady():
		fill.a *= lob.cooldown_alpha
	var edge := fill
	edge.a = minf(1.0, fill.a * 2.5)
	draw_circle(target, radius, fill)
	draw_arc(target, radius, 0.0, TAU, 40, edge, 1.5)


func _drawDashedCircle(radius: float, color: Color) -> void:
	var dashes := 24
	for i in dashes:
		var a0 := TAU * i / dashes
		draw_arc(Vector2.ZERO, radius, a0, a0 + TAU / dashes * 0.5, 4, color, 1.5)
