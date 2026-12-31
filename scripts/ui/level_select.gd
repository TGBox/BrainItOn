class_name LevelSelect
extends Control

## Grid with one button per level showing its stars or its locked state.

signal level_selected(index: int)
signal back_pressed

const BUTTON_SIZE: Vector2 = Vector2(150.0, 112.0)
const STAR_RADIUS: float = 12.0

@onready var _grid: GridContainer = %Grid
@onready var _hint_label: Label = %HintLabel


func _ready() -> void:
	(%BackButton as Button).pressed.connect(back_pressed.emit)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		back_pressed.emit()


func open(progress: Progress) -> void:
	for button: Node in _grid.get_children():
		_grid.remove_child(button)
		button.queue_free()
	var has_locked: bool = false
	for index: int in progress.level_ids.size():
		var is_unlocked: bool = progress.is_unlocked(index)
		has_locked = has_locked or not is_unlocked
		_grid.add_child(_create_button(index, is_unlocked, progress.get_stars(progress.level_ids[index])))
	_hint_label.visible = has_locked
	show()
	(_grid.get_child(progress.get_next_index()) as Button).grab_focus()


func _create_button(index: int, is_unlocked: bool, stars: int) -> Button:
	var button: Button = Button.new()
	button.custom_minimum_size = BUTTON_SIZE
	button.disabled = not is_unlocked
	button.pressed.connect(level_selected.emit.bind(index))

	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)

	var number: Label = Label.new()
	number.text = str(index + 1)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 34)
	box.add_child(number)

	if is_unlocked:
		var row: StarRow = StarRow.new()
		row.radius = STAR_RADIUS
		row.stars = stars
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(row)
	else:
		number.modulate.a = 0.4
		var locked: Label = Label.new()
		locked.text = "gesperrt"
		locked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		locked.modulate.a = 0.6
		box.add_child(locked)
	return button
