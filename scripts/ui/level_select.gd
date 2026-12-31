class_name LevelSelect
extends Control

## Grid with one button per level showing its stars or its locked state.

signal level_selected(index: int)
signal back_pressed

const BUTTON_SIZE: Vector2 = Vector2(100.0, 88.0)
const STAR_RADIUS: float = 9.0
const LOCK_SIZE: Vector2 = Vector2(18.0, 22.0)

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
	box.add_theme_constant_override("separation", 0)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(box)

	var number: Label = Label.new()
	number.text = str(index + 1)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 32)
	box.add_child(number)

	if is_unlocked:
		var row: StarRow = StarRow.new()
		row.radius = STAR_RADIUS
		row.stars = stars
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(row)
	else:
		number.modulate.a = 0.4
		var lock: Control = Control.new()
		lock.custom_minimum_size = LOCK_SIZE
		lock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.draw.connect(_draw_lock.bind(lock))
		box.add_child(lock)
	return button


func _draw_lock(lock: Control) -> void:
	var color: Color = Color(Sketch.INK, 0.4)
	lock.draw_arc(Vector2(LOCK_SIZE.x / 2.0, 9.0), 6.0, PI, TAU, 12, color, 3.0, true)
	lock.draw_rect(Rect2(0.0, 9.0, LOCK_SIZE.x, LOCK_SIZE.y - 9.0), color)
