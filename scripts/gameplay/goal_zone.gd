class_name GoalZone
extends Area2D

## Reports success once a ball has stayed inside for the required time.

signal reached

@export var hold_seconds: float = 1.0

var _held: float = 0.0
var _is_done: bool = false


func _physics_process(delta: float) -> void:
	if _is_done:
		return
	var has_ball: bool = get_overlapping_bodies().any(func(body: Node2D) -> bool: return body is Ball)
	_held = _held + delta if has_ball else 0.0
	if _held >= hold_seconds:
		_is_done = true
		reached.emit()
