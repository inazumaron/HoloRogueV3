class_name Hud
extends CanvasLayer
## HP, exp, level, coins, minimap and the boss bar.

var run: RunState
var hp_bar: ProgressBar
var hp_label: Label
var exp_bar: ProgressBar
var level_label: Label
var coins_label: Label
var stage_label: Label
var minimap: Minimap
var boss_box: VBoxContainer
var boss_bar: ProgressBar
var boss_label: Label


func setup(run_state: RunState, map: LevelMap) -> void:
	run = run_state
	layer = 10

	var stats_box := VBoxContainer.new()
	stats_box.position = Vector2(12, 8)
	stats_box.add_theme_constant_override(&"separation", 2)
	add_child(stats_box)

	hp_bar = _makeBar(Color(0.8, 0.2, 0.25), Vector2(240, 16))
	hp_label = _makeLabel(hp_bar)
	stats_box.add_child(hp_bar)
	exp_bar = _makeBar(Color(0.35, 0.65, 0.95), Vector2(240, 8))
	stats_box.add_child(exp_bar)
	var info_row := HBoxContainer.new()
	info_row.add_theme_constant_override(&"separation", 16)
	stats_box.add_child(info_row)
	level_label = Label.new()
	coins_label = Label.new()
	info_row.add_child(level_label)
	info_row.add_child(coins_label)
	stage_label = Label.new()
	stage_label.add_theme_font_size_override(&"font_size", 12)
	stats_box.add_child(stage_label)

	var screen := get_viewport().get_visible_rect().size

	minimap = Minimap.new()
	minimap.map = map
	minimap.size = Vector2(200, 120)
	minimap.position = Vector2(screen.x - 212, 10)
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimap)

	boss_box = VBoxContainer.new()
	boss_box.size = Vector2(520, 40)
	boss_box.position = Vector2((screen.x - 520) * 0.5, screen.y - 52)
	boss_label = Label.new()
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_box.add_child(boss_label)
	boss_bar = _makeBar(Color(0.75, 0.15, 0.6), Vector2(520, 14))
	boss_box.add_child(boss_bar)
	boss_box.visible = false
	add_child(boss_box)

	run.hp_changed.connect(_onHpChanged)
	run.exp_changed.connect(_onExpChanged)
	run.coins_changed.connect(_onCoinsChanged)
	_onHpChanged(run.current_hp, run.getMaxHp())
	_onExpChanged(run.exp_points, run.expToNextLevel(), run.level)
	_onCoinsChanged(run.coins)


func setLevelInfo(text: String) -> void:
	stage_label.text = text


func setCurrentRoom(coord: Vector2i) -> void:
	minimap.setCurrent(coord)


func showBoss(boss: Enemy) -> void:
	boss_box.visible = true
	boss_label.text = boss.data.display_name
	boss_bar.max_value = boss.data.max_hp
	boss_bar.value = boss.hp
	boss.hp_changed.connect(func(current: float, _maximum: float) -> void: boss_bar.value = current)


func hideBoss() -> void:
	boss_box.visible = false


func _onHpChanged(current: float, maximum: float) -> void:
	hp_bar.max_value = maximum
	hp_bar.value = current
	hp_label.text = "HP %d / %d" % [ceili(current), ceili(maximum)]


func _onExpChanged(current: float, needed: float, level: int) -> void:
	exp_bar.max_value = needed
	exp_bar.value = current
	level_label.text = "Lv %d" % level


func _onCoinsChanged(coins: int) -> void:
	coins_label.text = "Coins %d" % coins


func _makeBar(fill_color: Color, bar_size: Vector2) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = bar_size
	bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0, 0, 0, 0.6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	bar.add_theme_stylebox_override(&"background", background)
	bar.add_theme_stylebox_override(&"fill", fill)
	return bar


func _makeLabel(bar: ProgressBar) -> Label:
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", 11)
	bar.add_child(label)
	return label
