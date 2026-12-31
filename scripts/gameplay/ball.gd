@tool
class_name Ball
extends RigidBody2D

## Ball the player has to move; the face makes its rotation visible.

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
	Sketch.draw_ball(self, Vector2.ZERO, radius, color)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as CircleShape2D).radius = radius
	queue_redraw()
