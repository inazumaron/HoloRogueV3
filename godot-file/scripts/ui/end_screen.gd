class_name EndScreen
extends CanvasLayer
## Win or lose screen: retry with the same character, or go back to character select.

signal retry_pressed
signal character_select_pressed

var title_label: Label
var detail_label: Label


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 16)
	center.add_child(box)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override(&"font_size", 40)
	box.add_child(title_label)

	detail_label = Label.new()
	detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(detail_label)

	var retry := Button.new()
	retry.text = "Retry"
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	box.add_child(retry)

	var select := Button.new()
	select.text = "Character select"
	select.pressed.connect(func() -> void: character_select_pressed.emit())
	box.add_child(select)


func showResult(title: String, detail: String) -> void:
	title_label.text = title
	detail_label.text = detail
	visible = true
	get_tree().paused = true
