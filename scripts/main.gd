extends Node2D

## Loads levels and shows task, live values and result in the German HUD.

@export var levels: Array[PackedScene] = []

var _level: Level
var _level_index: int = 0

@onready var _task_label: Label = $HUD/MarginContainer/VBoxContainer/TaskLabel
@onready var _stats_label: Label = $HUD/MarginContainer/VBoxContainer/StatsLabel
@onready var _pause_label: Label = $HUD/PauseLabel
@onready var _result_panel: PanelContainer = $HUD/ResultPanel
@onready var _star_row: StarRow = $HUD/ResultPanel/VBoxContainer/StarRow
@onready var _details_label: Label = $HUD/ResultPanel/VBoxContainer/DetailsLabel


func _ready() -> void:
	GameManager.pause_toggled.connect(_on_pause_toggled)
	_load_level()


func _process(_delta: float) -> void:
	_stats_label.text = "Zeit: %s (Stern bis %d s)   Formen: %d (Stern bis %d)" % [
		_format_seconds(_level.elapsed), _level.time_limit, _level.shape_count, _level.max_shapes,
	]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_load_level()
	elif event.is_action_pressed("next_level"):
		_level_index = (_level_index + 1) % levels.size()
		_load_level()


func _load_level() -> void:
	if _level != null:
		remove_child(_level)
		_level.queue_free()
	_level = levels[_level_index].instantiate() as Level
	_level.completed.connect(_on_level_completed)
	add_child(_level)
	_task_label.text = "Level %d: %s" % [_level_index + 1, _level.task_text]
	_result_panel.hide()


func _on_level_completed(result: LevelResult) -> void:
	_star_row.stars = result.get_stars()
	_details_label.text = "Gelöst: ja\nZeit: %s (%s)\nFormen: %d (%s)" % [
		_format_seconds(result.seconds), _describe(result.has_time_star, "höchstens %d s" % _level.time_limit),
		result.shape_count, _describe(result.has_shape_star, "höchstens %d" % _level.max_shapes),
	]
	_result_panel.show()


func _on_pause_toggled(paused: bool) -> void:
	_pause_label.visible = paused


func _describe(has_star: bool, limit: String) -> String:
	return "Stern erhalten" if has_star else "kein Stern, " + limit


func _format_seconds(seconds: float) -> String:
	return ("%.1f s" % seconds).replace(".", ",")
