class_name GameView
extends Node2D

## Runs one level with its HUD, pause menu and result panel.

signal level_completed(result: LevelResult)
signal next_requested
signal select_requested
signal settings_requested

var _level: Level
var _level_scene: PackedScene
var _number: int = 0

@onready var _hud: CanvasLayer = $HUD
@onready var _task_label: Label = %TaskLabel
@onready var _stats_label: Label = %StatsLabel
@onready var _pause_panel: Control = %PausePanel
@onready var _resume_button: Button = %ResumeButton
@onready var _result_panel: Control = %ResultPanel
@onready var _star_row: StarRow = %StarRow
@onready var _details_label: Label = %DetailsLabel
@onready var _confetti: Confetti = %Confetti
@onready var _next_button: Button = %NextButton
@onready var _retry_button: Button = %RetryButton


func _ready() -> void:
	# Stays active while the tree is paused; only the level itself stops.
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.pause_toggled.connect(_on_pause_toggled)
	(%PauseButton as Button).pressed.connect(_toggle_pause)
	_resume_button.pressed.connect(_toggle_pause)
	(%RestartButton as Button).pressed.connect(restart)
	_retry_button.pressed.connect(restart)
	_next_button.pressed.connect(next_requested.emit)
	(%PauseSelectButton as Button).pressed.connect(select_requested.emit)
	(%SettingsButton as Button).pressed.connect(settings_requested.emit)
	(%ResultSelectButton as Button).pressed.connect(select_requested.emit)
	close()


func _process(_delta: float) -> void:
	if _level == null:
		return
	_stats_label.text = "Zeit: %s (Stern bis %d s)   Formen: %d (Stern bis %d)" % [
		_format_seconds(_level.elapsed), _level.time_limit, _level.shape_count, _level.max_shapes,
	]


func _unhandled_input(event: InputEvent) -> void:
	if _level == null:
		return
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart"):
		restart()
	elif event.is_action_pressed("next_level"):
		next_requested.emit()


func open(level_scene: PackedScene, number: int) -> void:
	_level_scene = level_scene
	_number = number
	restart()
	_hud.show()


func restart() -> void:
	_remove_level()
	_level = _level_scene.instantiate() as Level
	_level.process_mode = Node.PROCESS_MODE_PAUSABLE
	_level.completed.connect(_on_level_completed)
	add_child(_level)
	_task_label.text = "Level %d: %s" % [_number, _level.task_text]


func close() -> void:
	_remove_level()
	_hud.hide()


func focus_pause_menu() -> void:
	if _pause_panel.visible:
		_resume_button.grab_focus()


func show_next_button(is_available: bool) -> void:
	_next_button.visible = is_available
	(_next_button if is_available else _retry_button).grab_focus()


func _remove_level() -> void:
	if GameManager.state.is_paused:
		GameManager.toggle_pause()
	_result_panel.hide()
	if _level != null:
		remove_child(_level)
		_level.queue_free()
		_level = null


func _toggle_pause() -> void:
	if not _result_panel.visible:
		GameManager.toggle_pause()


func _on_level_completed(result: LevelResult) -> void:
	SoundBoard.play(&"win")
	_confetti.burst()
	_star_row.play(result.get_stars())
	_details_label.text = "Gelöst: ja\nZeit: %s (%s)\nFormen: %d (%s)" % [
		_format_seconds(result.seconds), _describe(result.has_time_star, "höchstens %d s" % _level.time_limit),
		result.shape_count, _describe(result.has_shape_star, "höchstens %d" % _level.max_shapes),
	]
	_result_panel.show()
	level_completed.emit(result)


func _on_pause_toggled(paused: bool) -> void:
	_pause_panel.visible = paused
	if paused:
		_resume_button.grab_focus()


func _describe(has_star: bool, limit: String) -> String:
	return "Stern erhalten" if has_star else "kein Stern, " + limit


func _format_seconds(seconds: float) -> String:
	return ("%.1f s" % seconds).replace(".", ",")
