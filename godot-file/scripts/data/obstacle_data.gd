class_name ObstacleData
extends Resource
## A placeable piece cut from a tileset.
## Solid: blocks movement; collision matches the art size.
## Damage (vines): no collision; hurts the player on stepping in (once per entry).
## Slow (swamp): no collision; slows the player and walking enemies while inside. Fliers ignore it.

enum Kind { Solid, Damage, Slow }  # TODO(naming): enum value names

@export var texture: Texture2D
@export var region := Rect2()
@export var weight := 1.0
@export var kind: Kind = Kind.Solid
## Size in the room compared to the art (2 = twice as wide and tall). Footprint scales with it.
@export var display_scale := 1.0

@export_group("Hazard")
## Damage kind: damage dealt to the player each time they step onto it.
@export var contact_damage := 8.0
## Slow kind: movement speed multiplier while inside (0.5 = half speed).
@export_range(0.0, 1.0) var slow_multiplier := 0.5
## Hazards only count from this fraction of the art inward, so brushing the edge is safe.
@export_range(0.1, 1.0) var hazard_area_scale := 0.8
