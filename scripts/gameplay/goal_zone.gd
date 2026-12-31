class_name GoalZone
extends Area2D

## Reports success once the target was inside (or outside) for the required time.

signal reached

enum Mode { INSIDE, OUTSIDE }

const GROUP: StringName = &"goals"

@export var mode: Mode = Mode.INSIDE
## Body to watch; without one every ball counts.
@export var target: RigidBody2D
## Use 0 to react to the first touch.
@export var hold_seconds: float = 1.0

var _held: float = 0.0
var _is_done: bool = false


func _init() -> void:
	add_to_group(GROUP)


func _physics_process(delta: float) -> void:
	if _is_done:
		return
	var is_inside: bool = get_overlapping_bodies().any(_is_target)
	if is_inside != (mode == Mode.INSIDE):
		_held = 0.0
		return
	_held += delta
	if _held >= hold_seconds:
		_is_done = true
		reached.emit()


func _is_target(body: Node2D) -> bool:
	return body == target if target != null else body is Ball
