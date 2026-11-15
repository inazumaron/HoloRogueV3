class_name StatBlock
extends RefCounted
## Runtime stats: authored base values plus every modifier pushed by perks, items and collabs.
## Final stat = (base + sum of flat) * (1 + sum of percent).  [Leaning in the design doc]

signal stats_changed

var base_values: Dictionary = {}  # StringName -> float
var modifiers: Array[StatModifier] = []


func setBases(values: Dictionary) -> void:
	for key in values:
		base_values[StringName(key)] = float(values[key])
	stats_changed.emit()


func hasStat(stat_name: StringName) -> bool:
	return base_values.has(stat_name)


func addModifiers(new_modifiers: Array[StatModifier]) -> void:
	modifiers.append_array(new_modifiers)
	stats_changed.emit()


func getValue(stat_name: StringName) -> float:
	var flat_total: float = base_values.get(stat_name, 0.0)
	var percent_total := 0.0
	for modifier in modifiers:
		if modifier.stat_name == stat_name:
			flat_total += modifier.flat
			percent_total += modifier.percent
	return flat_total * maxf(0.0, 1.0 + percent_total)
