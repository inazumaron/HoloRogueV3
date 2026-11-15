class_name StatModifier
extends Resource
## One change to one stat. Perks, items and collabs all push these.
## Final stat = (base + sum of flat) * (1 + sum of percent).

@export var stat_name: StringName
@export var flat := 0.0
## 0.1 means +10%.
@export var percent := 0.0
