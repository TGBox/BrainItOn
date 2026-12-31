extends Control

## Squared notebook paper behind menus and levels.

const CELL: float = 40.0
const PAPER_COLOR: Color = Color(0.98, 0.97, 0.93)
const LINE_COLOR: Color = Color(0.55, 0.7, 0.85, 0.28)
const MARGIN_COLOR: Color = Color(0.9, 0.4, 0.4, 0.35)
const MARGIN_X: float = 1240.0


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), PAPER_COLOR)
	var lines: PackedVector2Array = PackedVector2Array()
	for column: int in int(size.x / CELL) + 1:
		lines.append_array([Vector2(column * CELL, 0.0), Vector2(column * CELL, size.y)])
	for row: int in int(size.y / CELL) + 1:
		lines.append_array([Vector2(0.0, row * CELL), Vector2(size.x, row * CELL)])
	draw_multiline(lines, LINE_COLOR, 1.0)
	draw_line(Vector2(MARGIN_X, 0.0), Vector2(MARGIN_X, size.y), MARGIN_COLOR, 2.0)
