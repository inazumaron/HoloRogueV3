class_name LevelUpMenu
extends CanvasLayer
## Pauses the game and offers perks until every pending level-up is spent.

signal finished

var run: RunState
var settings: PerkOfferSettings
var rng: RandomNumberGenerator
var shown_ids: Dictionary = {}
var options: Array[PerkData] = []

var title_label: Label
var option_row: HBoxContainer
var reroll_button: Button


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 16)
	panel.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 12)
	margin.add_child(box)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override(&"font_size", 24)
	box.add_child(title_label)

	option_row = HBoxContainer.new()
	option_row.add_theme_constant_override(&"separation", 12)
	box.add_child(option_row)

	reroll_button = Button.new()
	reroll_button.pressed.connect(_onReroll)
	box.add_child(reroll_button)


func open(run_state: RunState, offer_settings: PerkOfferSettings, random: RandomNumberGenerator) -> void:
	run = run_state
	settings = offer_settings
	rng = random
	get_tree().paused = true
	visible = true
	shown_ids.clear()
	_roll()


func _roll() -> void:
	options = PerkOffer.rollOptions(run, settings, shown_ids, rng)
	for perk in options:
		shown_ids[perk.id] = true
	title_label.text = "Level up!  (Lv %d)" % (run.level - run.pending_level_ups + 1)
	for child in option_row.get_children():
		child.queue_free()
	for perk in options:
		option_row.add_child(_makeOptionButton(perk))
	_updateRerollButton()


func _makeOptionButton(perk: PerkData) -> Button:
	var taken := run.getPerkLevel(perk)
	var level_text := "Generic" if perk.is_generic else "Lv %d -> %d" % [taken, taken + 1]
	var button := Button.new()
	button.custom_minimum_size = Vector2(240, 150)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.text = "%s\n%s\n\n%s" % [perk.display_name, level_text, perk.getLevelData(taken).description]
	button.pressed.connect(_onChoose.bind(perk))
	return button


func _rerollCost() -> int:
	var paid_rerolls := run.rerolls_this_level - settings.free_rerolls_per_level
	if paid_rerolls < 0:
		return 0
	return settings.reroll_base_cost + settings.reroll_cost_increase * paid_rerolls


func _updateRerollButton() -> void:
	var cost := _rerollCost()
	reroll_button.text = "Reroll (free)" if cost == 0 else "Reroll (%d coins)" % cost
	reroll_button.disabled = run.coins < cost


func _onReroll() -> void:
	var cost := _rerollCost()
	if run.coins < cost:
		return
	run.addCoins(-cost)
	run.rerolls_this_level += 1
	_roll()


func _onChoose(perk: PerkData) -> void:
	run.applyPerk(perk)
	run.pending_level_ups -= 1
	if run.pending_level_ups > 0:
		shown_ids.clear()
		_roll()
		return
	visible = false
	get_tree().paused = false
	finished.emit()
