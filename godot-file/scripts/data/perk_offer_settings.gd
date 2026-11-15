class_name PerkOfferSettings
extends Resource
## Weights and costs for level-up offers. Exact values are deferred; tune here.

@export var options_per_offer := 3
@export var unseen_weight := 1.0
## Perks the player already has (and has not maxed) are more likely.
@export var levelled_weight := 2.0
## Generic perks are very unlikely while real perks remain.
@export var generic_weight := 0.05
## Weight multiplier for perks already shown during this level-up (rerolls).
@export var shown_weight_factor := 0.4
@export var free_rerolls_per_level := 1
@export var reroll_base_cost := 5
@export var reroll_cost_increase := 5
@export var generic_perks: Array[PerkData] = []
