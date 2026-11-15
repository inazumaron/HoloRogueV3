class_name LevelSelect
extends Control
## Level select grid drawn as cards lying on a table, seen at an angle (a small 3D scene).
## The row being chosen sits near the bottom of the screen; later rows recede up the table and
## the camera moves up as the run progresses. Rows already played are not drawn. The mouse wheel
## looks further ahead or back.
## Clicking one of the 3 pickable cards starts that level at once. Hovering one lights up the
## cards it opens in the next row. Cards show terrain only.

signal level_chosen(column: int)


## One card on the table.
class Card:
	var row := 0
	var column := 0
	var root: Node3D  # lifted when selected/hovered
	var face: StandardMaterial3D
	var name_bar: StandardMaterial3D
	var border: MeshInstance3D
	var border_material: StandardMaterial3D


var run: RunState
var grid: LevelGrid
var style: LevelSelectStyle
# Columns here are unbounded grid positions (see LevelGrid), so -1 is a real column.
var has_chosen := false  # a card was clicked; the level is starting
var chosen_column := 0
var has_hover := false
var hovered := Vector2i.ZERO  # (row, column)
var cards: Dictionary = {}  # Vector2i(row, column) -> Card, only the cards that are drawn
var camera: Camera3D
var view_row := 0.0  # row the camera is looking at (scrollable)
var view_column := 0.0  # column the camera is centered on
var table: MeshInstance3D
var hint_label: Label
var title_label: Label


func setup(run_state: RunState, select_style: LevelSelectStyle) -> void:
	run = run_state
	grid = run.grid
	style = select_style if select_style != null else LevelSelectStyle.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if style == null:
		style = LevelSelectStyle.new()

	# 3D table in a viewport filling the screen.
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	add_child(container)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.physics_object_picking = true
	viewport.msaa_3d = Viewport.MSAA_4X
	container.add_child(viewport)
	_buildTable(viewport)

	# Dark fade behind the title so it reads over the far cards.
	var fade := TextureRect.new()
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0, 0, 0, 0.85))
	gradient.set_color(1, Color(0, 0, 0, 0))
	var fade_tex := GradientTexture2D.new()
	fade_tex.gradient = gradient
	fade_tex.fill_from = Vector2(0, 0)
	fade_tex.fill_to = Vector2(0, 1)
	fade.texture = fade_tex
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.stretch_mode = TextureRect.STRETCH_SCALE
	fade.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	fade.offset_bottom = 90
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)

	# 2D overlay: title, run info, start button.
	var overlay := VBoxContainer.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_theme_constant_override(&"separation", 2)
	add_child(overlay)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override(&"font_size", 24)
	title_label.add_theme_constant_override(&"outline_size", 6)
	title_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	title_label.text = "Choose level %d of %d" % [grid.currentRow() + 1, grid.rows]
	overlay.add_child(title_label)

	var info := Label.new()
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_font_size_override(&"font_size", 13)
	info.add_theme_constant_override(&"outline_size", 4)
	info.add_theme_color_override(&"font_outline_color", Color.BLACK)
	info.text = "%s   Lv %d   HP %d / %d   %d coins" % [run.character.display_name, run.level,
		ceili(run.current_hp), ceili(run.getMaxHp()), run.coins]
	overlay.add_child(info)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(spacer)

	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override(&"font_size", 14)
	hint_label.add_theme_constant_override(&"outline_size", 4)
	hint_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	hint_label.text = "Click a card to start level %d" % (grid.currentRow() + 1)
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hint_label)
	var bottom_gap := Control.new()
	bottom_gap.custom_minimum_size = Vector2(0, 12)
	bottom_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(bottom_gap)

	# Start on the row just played, then glide up (and sideways) to the new position.
	var row_now := grid.currentRow()
	view_row = maxf(0.0, row_now - 1)
	view_column = grid.picks[row_now - 2] if row_now >= 2 else grid.start_column
	_placeCamera(1.0)
	view_row = row_now
	view_column = grid.currentColumn()
	_refresh()


func _buildTable(viewport: SubViewport) -> void:
	var world := Node3D.new()
	viewport.add_child(world)

	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = style.background_color
	world.add_child(env)

	camera = Camera3D.new()
	camera.fov = style.camera_fov
	world.add_child(camera)

	# Table top, long enough for every row and wider than the drawn columns.
	var span := style.visible_columns_each_side
	var center := grid.currentColumn()
	table = MeshInstance3D.new()
	var table_mesh := PlaneMesh.new()
	var length := (grid.rows + 6) * style.row_spacing
	table_mesh.size = Vector2((span * 2 + 12) * style.column_spacing, length)
	table.mesh = table_mesh
	table.material_override = _flat(style.table_color)
	table.position = Vector3(center * style.column_spacing, -0.02, -length * 0.5 + 3.0 * style.row_spacing)
	world.add_child(table)

	# A window of columns around the player; columns wrap, so the edges repeat the grid.
	# Rows already played are skipped; on the row being chosen only the 3 pickable cards are drawn.
	var row_now := grid.currentRow()
	for row in range(row_now, grid.rows):
		for column in range(center - span, center + span + 1):
			if row == row_now and not grid.isAvailable(row, column):
				continue
			cards[Vector2i(row, column)] = _makeCard(world, row, column)


func _makeCard(world: Node3D, row: int, column: int) -> Card:
	var card := Card.new()
	card.row = row
	card.column = column
	var terrain := grid.getCell(row, column)

	card.root = Node3D.new()
	card.root.position = _cardPosition(row, column)
	world.add_child(card.root)

	# Border: a slightly larger flat quad under the card.
	card.border = MeshInstance3D.new()
	var border_mesh := PlaneMesh.new()
	border_mesh.size = style.card_size + Vector2(0.1, 0.1)
	card.border.mesh = border_mesh
	card.border_material = _flat(Color.WHITE)
	card.border.material_override = card.border_material
	card.border.position.y = -0.005
	card.root.add_child(card.border)

	# Face with the terrain card art (region of the shared card sheet).
	var face := MeshInstance3D.new()
	var face_mesh := PlaneMesh.new()
	face_mesh.size = style.card_size
	face.mesh = face_mesh
	card.face = _flat(Color.WHITE)
	if terrain.card_texture != null:
		var tex_size := Vector2(terrain.card_texture.get_size())
		card.face.albedo_texture = terrain.card_texture
		card.face.uv1_scale = Vector3(terrain.card_region.size.x / tex_size.x, terrain.card_region.size.y / tex_size.y, 1)
		card.face.uv1_offset = Vector3(terrain.card_region.position.x / tex_size.x, terrain.card_region.position.y / tex_size.y, 0)
		card.face.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	face.material_override = card.face
	card.root.add_child(face)

	# Name bar across the bottom of the card.
	var bar := MeshInstance3D.new()
	var bar_mesh := PlaneMesh.new()
	bar_mesh.size = Vector2(style.card_size.x, style.card_size.y * 0.16)
	bar.mesh = bar_mesh
	card.name_bar = _flat(Color(0.05, 0.05, 0.05))
	bar.material_override = card.name_bar
	bar.position = Vector3(0, 0.004, style.card_size.y * 0.42)
	card.root.add_child(bar)
	var name_label := Label3D.new()
	name_label.text = terrain.display_name
	name_label.font_size = style.name_font_size
	name_label.pixel_size = style.name_pixel_size
	name_label.outline_size = 0
	name_label.rotation_degrees.x = -90
	name_label.position = Vector3(0, 0.008, style.card_size.y * 0.42)
	card.root.add_child(name_label)

	# Click/hover target.
	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(style.card_size.x, 0.05, style.card_size.y)
	shape.shape = box
	area.add_child(shape)
	card.root.add_child(area)
	area.input_event.connect(func(_cam: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _idx: int) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_onCardPressed(row, column))
	area.mouse_entered.connect(func() -> void:
		has_hover = true
		hovered = Vector2i(row, column)
		_refresh())
	area.mouse_exited.connect(func() -> void:
		if has_hover and hovered == Vector2i(row, column):
			has_hover = false
			_refresh())
	return card


func _flat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	return material


## Row 0 sits nearest the camera's start; later rows go away from it (up the screen).
## Columns are unbounded, so positions stay continuous however far the player drifts sideways.
func _cardPosition(row: int, column: int) -> Vector3:
	return Vector3(column * style.column_spacing, 0, -row * style.row_spacing)


func _process(delta: float) -> void:
	_placeCamera(clampf(style.camera_follow_speed * delta, 0.0, 1.0))


func _placeCamera(blend: float) -> void:
	var focus := Vector3(view_column * style.column_spacing, 0, -(view_row + style.focus_rows_ahead) * style.row_spacing)
	var pitch := deg_to_rad(style.camera_pitch_degrees)
	var target := focus + Vector3(0, sin(pitch), cos(pitch)) * style.camera_distance
	camera.position = camera.position.lerp(target, blend)
	camera.rotation = Vector3(-pitch, 0, 0)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var notch := 0.0
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			notch = 1.0
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			notch = -1.0
		if notch != 0.0:
			view_row = clampf(view_row + notch * style.scroll_rows_per_notch, grid.currentRow(), grid.rows - 1)


## Clicking a pickable card starts its level right away.
func _onCardPressed(row: int, column: int) -> void:
	if has_chosen or not grid.isAvailable(row, column):
		return
	has_chosen = true
	chosen_column = column
	_refresh()
	hint_label.text = "Starting level %d: %s" % [row + 1, grid.getCell(row, column).display_name]
	level_chosen.emit(column)


## Recolors and lifts every drawn card for the hovered or chosen card.
func _refresh() -> void:
	var row_now := grid.currentRow()
	# Which card's next-row options to light up: the chosen card, else the hovered pickable one.
	var opens: Array[int] = []
	if has_chosen:
		opens = grid.nextColumnsFrom(chosen_column)
	elif has_hover and grid.isAvailable(hovered.x, hovered.y):
		opens = grid.nextColumnsFrom(hovered.y)

	for key in cards:
		var row: int = key.x
		var column: int = key.y
		var card: Card = cards[key]
		var border_color := Color(0, 0, 0, 0)
		var brightness := 1.0
		var lift := 0.0
		if row == row_now:
			# Only pickable cards are drawn on this row.
			border_color = style.available_color
			if (has_chosen and column == chosen_column) or (not has_chosen and has_hover and hovered == key):
				border_color = style.selected_color
				lift = style.selected_lift if has_chosen else style.hover_lift
		elif row == row_now + 1 and opens.has(column):
			border_color = style.opens_color
		else:
			brightness = style.future_brightness
		card.face.albedo_color = Color(brightness, brightness, brightness)
		card.border.visible = border_color.a > 0.0
		card.border_material.albedo_color = border_color
		card.root.position.y = lift
