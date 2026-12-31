class_name Level
extends Node2D

## Connects drawing, drawn shapes and the goal of a single level.

signal shape_count_changed(count: int)
signal completed

@export var task_text: String = "Bring den Ball in den Behälter."

var shape_count: int = 0

@onready var _draw_controller: DrawController = $DrawController
@onready var _shapes: Node2D = $Shapes
@onready var _goal_zone: GoalZone = $Bucket/GoalZone


func _ready() -> void:
	_draw_controller.stroke_finished.connect(_on_stroke_finished)
	_goal_zone.reached.connect(_on_goal_reached)


## Pieces that touch or fill drawn shapes become part of them; the rest are new shapes.
func _on_stroke_finished(pieces: Array[PackedVector2Array]) -> void:
	var has_new_shape: bool = false
	for piece: PackedVector2Array in pieces:
		var joined: Array[DrawnShape] = []
		for shape: DrawnShape in _shapes.get_children():
			if shape.is_joined_by(piece):
				joined.append(shape)
		if joined.is_empty():
			_shapes.add_child(DrawnShape.create(piece))
			has_new_shape = true
			continue
		joined.sort_custom(func(a: DrawnShape, b: DrawnShape) -> bool: return a.mass > b.mass)
		joined[0].add_stroke(piece)
		for i: int in range(1, joined.size()):
			joined[0].absorb(joined[i])
	if has_new_shape:
		shape_count += 1
		shape_count_changed.emit(shape_count)


func _on_goal_reached() -> void:
	_draw_controller.enabled = false
	completed.emit()
