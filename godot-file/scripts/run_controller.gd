class_name RunController
extends Node
## Owns one run: the RunState and level select grid shared by every level. Alternates between the
## level select screen and a Game level until the last row's level is won or the player dies.

@export var rules: RunRules
@export var perk_settings: PerkOfferSettings
@export var level_select_style: LevelSelectStyle
## The level scene (main.tscn).
@export var game_scene: PackedScene
## Used when this scene is run directly from the editor.
@export var default_character: CharacterData
@export_file("*.tscn") var character_select_scene := "res://scenes/character_select.tscn"

var character: CharacterData
var run: RunState
var rng := RandomNumberGenerator.new()
var current: Node  # the LevelSelect or Game being shown
var end_screen: EndScreen


## Replaces the current scene with a new run for the chosen character.
static func startNewRun(tree: SceneTree, run_scene: PackedScene, chosen: CharacterData) -> void:
	tree.paused = false
	var controller: RunController = run_scene.instantiate()
	controller.character = chosen
	var old := tree.current_scene
	if old != null:
		tree.root.remove_child(old)
		old.queue_free()
	tree.root.add_child(controller)
	tree.current_scene = controller


func _ready() -> void:
	rng.randomize()
	if character == null:
		character = default_character
	run = RunState.new(character, rules)
	run.grid = LevelGrid.new()
	run.grid.generate(rules.terrains, _homeTerrain(), rules.grid_rows, rules.grid_columns, rng)

	end_screen = EndScreen.new()
	add_child(end_screen)
	end_screen.retry_pressed.connect(func() -> void:
		RunController.startNewRun.call_deferred(get_tree(), load(scene_file_path), character))
	end_screen.character_select_pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file.call_deferred(character_select_scene))

	_showLevelSelect()


func _homeTerrain() -> TerrainData:
	var home_id: StringName = character.terrains[0] if not character.terrains.is_empty() else &""
	for terrain in rules.terrains:
		if terrain.id == home_id:
			return terrain
	push_warning("No terrain with id '%s' for %s's home; using the first terrain." % [home_id, character.display_name])
	return rules.terrains[0]


func _showLevelSelect() -> void:
	_clearCurrent()
	var select := LevelSelect.new()
	select.setup(run, level_select_style)
	select.level_chosen.connect(func(column: int) -> void: _startLevel.call_deferred(column))
	add_child(select)
	current = select


func _startLevel(column: int) -> void:
	var terrain := run.grid.pick(column)
	run.level_number = run.grid.currentRow()
	_clearCurrent()
	var game: Game = game_scene.instantiate()
	game.character = character
	game.terrain = terrain
	game.rules = rules
	game.perk_settings = perk_settings
	game.run = run
	game.level_completed.connect(_onLevelCompleted)
	add_child(game)
	current = game


func _onLevelCompleted() -> void:
	if run.grid.isComplete():
		end_screen.showResult("Run complete!", "%s cleared all %d levels.  Lv %d, %d coins." % [
			character.display_name, run.grid.rows, run.level, run.coins])
	else:
		_showLevelSelect.call_deferred()


func _clearCurrent() -> void:
	if current != null:
		remove_child(current)
		current.queue_free()
		current = null
