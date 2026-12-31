@tool
class_name NoDrawZone
extends Area2D

## Hatched rectangle in which drawn lines leave no ink; bodies move through freely.

const COLOR: Color = Color(0.85, 0.25, 0.25)
const HATCH_SPACING: float = 24.0

@export var size: Vector2 = Vector2(200.0, 200.0):
	set(value):
		size = value
		_refresh()

var _collision: CollisionShape2D


func _ready() -> void:
	monitoring = false
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()


func _draw() -> void:
	var half: Vector2 = size / 2.0
	draw_rect(Rect2(-half, size), Color(COLOR, 0.12))
	var offset: float = HATCH_SPACING
	while offset < size.x + size.y:
		var from: Vector2 = Vector2(minf(offset, size.x), maxf(offset - size.x, 0.0)) - half
		var to: Vector2 = Vector2(maxf(offset - size.y, 0.0), minf(offset, size.y)) - half
		draw_line(from, to, Color(COLOR, 0.3), 2.0)
		offset += HATCH_SPACING
	draw_rect(Rect2(-half, size), Color(COLOR, 0.6), false, 2.0)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
