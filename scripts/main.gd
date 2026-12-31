extends Node2D

## Loads the current level and shows its state in the German HUD.

@export var level_scene: PackedScene

var _level: Level
var _is_completed: bool = false

@onready var _status_label: Label = $HUD/MarginContainer/StatusLabel
@onready var _result_label: Label = $HUD/ResultLabel


func _ready() -> void:
	GameManager.pause_toggled.connect(_on_pause_toggled)
	_load_level()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_load_level()


func _load_level() -> void:
	if _level != null:
		remove_child(_level)
		_level.queue_free()
	_is_completed = false
	_level = level_scene.instantiate() as Level
	_level.shape_count_changed.connect(_on_shape_count_changed)
	_level.completed.connect(_on_level_completed)
	add_child(_level)
	_update_hud()


func _on_shape_count_changed(_count: int) -> void:
	_update_hud()


func _on_level_completed() -> void:
	_is_completed = true
	_update_hud()


func _on_pause_toggled(_paused: bool) -> void:
	_update_hud()


func _update_hud() -> void:
	_status_label.text = "%s\nFormen: %d\nMalen: linke Maustaste | Neustart: R | Pause: Esc | Vollbild: F11" % [
		_level.task_text, _level.shape_count,
	]
	_result_label.visible = _is_completed or GameManager.state.is_paused
	_result_label.text = "Pause" if GameManager.state.is_paused else "Geschafft!\nR für Neustart"
