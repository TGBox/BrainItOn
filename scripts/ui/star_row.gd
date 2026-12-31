class_name StarRow
extends Control

## Draws the earned and missed stars side by side.

const EARNED_COLOR: Color = Color(0.95, 0.7, 0.15)
const MISSED_COLOR: Color = Color(0.8, 0.79, 0.75)

@export var radius: float = 26.0:
	set(value):
		radius = value
		_update_size()

var stars: int = 0:
	set(value):
		stars = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_size()


func _draw() -> void:
	for i: int in LevelResult.MAX_STARS:
		var center: Vector2 = size / 2.0 + Vector2((i - (LevelResult.MAX_STARS - 1) / 2.0) * _get_spacing(), 0.0)
		var points: PackedVector2Array = PackedVector2Array()
		for corner: int in 10:
			var distance: float = radius if corner % 2 == 0 else radius * 0.45
			points.append(center + Vector2.from_angle(-PI / 2.0 + corner * PI / 5.0) * distance)
		draw_colored_polygon(points, EARNED_COLOR if i < stars else MISSED_COLOR)


func _update_size() -> void:
	custom_minimum_size = Vector2(_get_spacing() * LevelResult.MAX_STARS, radius * 2.0)
	queue_redraw()


func _get_spacing() -> float:
	return radius * 2.6
