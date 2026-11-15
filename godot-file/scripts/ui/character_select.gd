class_name CharacterSelect
extends Control
## Start screen: pick a character, then a run starts with them (level select grid first).

@export var characters: Array[CharacterData] = []
@export var run_scene: PackedScene

var buttons: Array[Button] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var background := ColorRect.new()
	background.color = Color(0.08, 0.1, 0.1)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 24)
	center.add_child(box)

	var title := Label.new()
	title.text = "Choose your character"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override(&"font_size", 32)
	box.add_child(title)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 24)
	box.add_child(row)

	for character in characters:
		var button := Button.new()
		button.custom_minimum_size = Vector2(200, 240)
		button.icon = _portraitFor(character)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		var weapon_name := character.weapon.display_name if character.weapon != null else "-"
		button.text = "%s\n%s" % [character.display_name, weapon_name]
		button.pressed.connect(_onPicked.bind(character))
		row.add_child(button)
		buttons.append(button)


## First idle frame of the character's sheet.
func _portraitFor(character: CharacterData) -> Texture2D:
	var sheet := character.sheet
	if sheet == null or sheet.texture == null:
		return null
	var frames := sheet.getSpriteFrames()
	for anim_name in [&"idle_right", &"idle"]:
		if frames.has_animation(anim_name):
			return frames.get_frame_texture(anim_name, 0)
	return sheet.texture


func _onPicked(character: CharacterData) -> void:
	for button in buttons:
		button.disabled = true
	RunController.startNewRun.call_deferred(get_tree(), run_scene, character)
