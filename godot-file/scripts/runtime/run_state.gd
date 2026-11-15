class_name RunState
extends RefCounted
## Everything that changes during a run. Authored data stays in the Resources it points to.

signal hp_changed(current: float, maximum: float)
signal exp_changed(current: float, needed: float, level: int)
signal coins_changed(coins: int)

var character: CharacterData
var rules: RunRules
var stats := StatBlock.new()
var current_hp := 0.0
var level := 1
var exp_points := 0.0
var coins := 0
var level_number := 1  # map level within the run, 1 to 10
var grid: LevelGrid  # null when a level is played on its own (main.tscn)
var perk_levels: Dictionary = {}  # perk id (StringName) -> levels taken
var pending_level_ups := 0
var rerolls_this_level := 0


func _init(character_data: CharacterData, run_rules: RunRules) -> void:
	character = character_data
	rules = run_rules
	stats.setBases(character.getStatBases())
	if character.weapon != null:
		stats.setBases(character.weapon.getStatBases())
	current_hp = getMaxHp()


func getMaxHp() -> float:
	return stats.getValue(&"max_hp")


func isDead() -> bool:
	return current_hp <= 0.0


func takeDamage(amount: float) -> void:
	current_hp = maxf(0.0, current_hp - amount)
	hp_changed.emit(current_hp, getMaxHp())


func heal(amount: float) -> void:
	current_hp = minf(getMaxHp(), current_hp + amount)
	hp_changed.emit(current_hp, getMaxHp())


func expToNextLevel() -> float:
	return rules.exp_base * pow(rules.exp_growth, level - 1)


func addExp(amount: float) -> void:
	exp_points += amount
	while exp_points >= expToNextLevel():
		exp_points -= expToNextLevel()
		level += 1
		pending_level_ups += 1
	exp_changed.emit(exp_points, expToNextLevel(), level)


func addCoins(amount: int) -> void:
	coins += amount
	coins_changed.emit(coins)


func getPerkLevel(perk: PerkData) -> int:
	return perk_levels.get(perk.id, 0)


func isPerkMaxed(perk: PerkData) -> bool:
	return not perk.is_generic and getPerkLevel(perk) >= perk.maxLevel()


func applyPerk(perk: PerkData) -> void:
	var old_max_hp := getMaxHp()
	var taken := getPerkLevel(perk)
	stats.addModifiers(perk.getLevelData(taken).modifiers)
	perk_levels[perk.id] = taken + 1
	# Max hp gains also fill the new hp.
	var gained := getMaxHp() - old_max_hp
	if gained > 0.0:
		current_hp += gained
	hp_changed.emit(current_hp, getMaxHp())
