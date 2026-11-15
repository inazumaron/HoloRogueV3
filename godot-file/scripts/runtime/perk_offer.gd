class_name PerkOffer
extends RefCounted
## Picks the perks shown on a level-up.
## Rules (game_design.md section 9): 3 options; at least 1 already-levelled perk if possible;
## levelled perks weigh more; maxed perks leave the pool; generic perks enter at low weight once
## a perk is maxed, or whenever needed to fill the offer; perks shown earlier in this level-up
## weigh less on rerolls.
## TODO: with collabs active, guarantee at least 1 perk from the main character's pool.


static func rollOptions(run: RunState, settings: PerkOfferSettings, shown_ids: Dictionary, rng: RandomNumberGenerator) -> Array[PerkData]:
	var real_pool: Array[PerkData] = []
	var any_maxed := false
	for perk in run.character.main_perks:
		if run.isPerkMaxed(perk):
			any_maxed = true
		else:
			real_pool.append(perk)

	var generic_pool: Array[PerkData] = []
	for perk in settings.generic_perks:
		if perk.required_stat == &"" or run.stats.hasStat(perk.required_stat):
			generic_pool.append(perk)

	var candidates: Array[PerkData] = real_pool.duplicate()
	if any_maxed or real_pool.size() < settings.options_per_offer:
		candidates.append_array(generic_pool)

	var weights: Array[float] = []
	for perk in candidates:
		weights.append(_weightFor(perk, run, settings, shown_ids))

	var options: Array[PerkData] = []
	# Guarantee: at least one perk the player already levelled, if there is one.
	var levelled_indices: Array[int] = []
	for i in candidates.size():
		if not candidates[i].is_generic and run.getPerkLevel(candidates[i]) > 0:
			levelled_indices.append(i)
	if not levelled_indices.is_empty():
		var sub_weights: Array[float] = []
		for i in levelled_indices:
			sub_weights.append(weights[i])
		var picked := levelled_indices[_pickIndex(sub_weights, rng)]
		options.append(candidates[picked])
		candidates.remove_at(picked)
		weights.remove_at(picked)

	while options.size() < settings.options_per_offer and not candidates.is_empty():
		var index := _pickIndex(weights, rng)
		options.append(candidates[index])
		candidates.remove_at(index)
		weights.remove_at(index)

	_shuffle(options, rng)
	return options


static func _weightFor(perk: PerkData, run: RunState, settings: PerkOfferSettings, shown_ids: Dictionary) -> float:
	var weight := settings.unseen_weight
	if perk.is_generic:
		weight = settings.generic_weight
	elif run.getPerkLevel(perk) > 0:
		weight = settings.levelled_weight
	if shown_ids.has(perk.id):
		weight *= settings.shown_weight_factor
	return weight


static func _pickIndex(weights: Array[float], rng: RandomNumberGenerator) -> int:
	var total := 0.0
	for w in weights:
		total += w
	if total <= 0.0:
		return rng.randi_range(0, weights.size() - 1)
	var roll := rng.randf() * total
	for i in weights.size():
		roll -= weights[i]
		if roll <= 0.0:
			return i
	return weights.size() - 1


static func _shuffle(items: Array[PerkData], rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp := items[i]
		items[i] = items[j]
		items[j] = temp
