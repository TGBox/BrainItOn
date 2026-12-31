@tool
class_name Spinner
extends AnimatableBody2D

## Bar that turns steadily around its center.

const HUB_RADIUS: float = 11.0

@export var size: Vector2 = Vector2(180.0, 18.0):
	set(value):
		size = value
		_refresh()

## Seconds per turn; negative values turn counterclockwise.
@export_range(-20.0, 20.0) var period: float = 4.0
@export var color: Color = Color(0.95, 0.75, 0.3)

var _collision: CollisionShape2D


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()


func _physics_process(delta: float) -> void:
	if not Engine.is_editor_hint() and period != 0.0:
		rotation += TAU * delta / period


func _draw() -> void:
	Sketch.draw_box(self, Rect2(-size / 2.0, size), color)
	draw_circle(Vector2.ZERO, HUB_RADIUS, Sketch.INK, true, -1.0, true)
	draw_circle(Vector2.ZERO, HUB_RADIUS * 0.4, Color.WHITE, true, -1.0, true)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
