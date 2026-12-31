class_name StarRow
extends Control

## Draws the earned and missed stars side by side.

const RADIUS: float = 26.0
const SPACING: float = 68.0
const EARNED_COLOR: Color = Color(0.95, 0.7, 0.15)
const MISSED_COLOR: Color = Color(0.8, 0.79, 0.75)

var stars: int = 0:
	set(value):
		stars = value
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(SPACING * LevelResult.MAX_STARS, RADIUS * 2.0)


func _draw() -> void:
	for i: int in LevelResult.MAX_STARS:
		var center: Vector2 = size / 2.0 + Vector2((i - (LevelResult.MAX_STARS - 1) / 2.0) * SPACING, 0.0)
		var points: PackedVector2Array = PackedVector2Array()
		for corner: int in 10:
			var distance: float = RADIUS if corner % 2 == 0 else RADIUS * 0.45
			points.append(center + Vector2.from_angle(-PI / 2.0 + corner * PI / 5.0) * distance)
		draw_colored_polygon(points, EARNED_COLOR if i < stars else MISSED_COLOR)
