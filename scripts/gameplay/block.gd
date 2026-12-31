@tool
class_name Block
extends StaticBody2D

## Solid rectangle for building levels; size and color are set in the inspector.

@export var size: Vector2 = Vector2(200.0, 24.0):
	set(value):
		size = value
		_refresh()

@export var color: Color = Color(0.45, 0.5, 0.58):
	set(value):
		color = value
		queue_redraw()

var _collision: CollisionShape2D


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()


func _draw() -> void:
	draw_rect(Rect2(-size / 2.0, size), color)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
