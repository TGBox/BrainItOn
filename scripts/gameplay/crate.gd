@tool
class_name Crate
extends RigidBody2D

## Movable box that can be the target of a goal.

@export var size: Vector2 = Vector2(64.0, 64.0):
	set(value):
		size = value
		_refresh()

@export var color: Color = Color(0.78, 0.56, 0.3)

var _collision: CollisionShape2D


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()


func _draw() -> void:
	var rect: Rect2 = Rect2(-size / 2.0, size)
	var dark: Color = color.darkened(0.35)
	draw_rect(rect, color)
	draw_line(rect.position, rect.end, dark, 4.0, true)
	draw_rect(rect.grow(-2.0), dark, false, 4.0)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
