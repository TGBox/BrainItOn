@tool
class_name Ball
extends RigidBody2D

## Ball the player has to move; the stripe makes its rotation visible.

@export_range(8.0, 80.0) var radius: float = 22.0:
	set(value):
		radius = value
		_refresh()

@export var color: Color = Color(0.9, 0.36, 0.22)

var _collision: CollisionShape2D


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.shape = CircleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color, true, -1.0, true)
	draw_line(Vector2(-radius * 0.6, 0.0), Vector2(radius * 0.6, 0.0), Color.WHITE, 3.0, true)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as CircleShape2D).radius = radius
	queue_redraw()
