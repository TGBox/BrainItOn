@tool
class_name MovingPlatform
extends AnimatableBody2D

## Platform that glides back and forth between its start and start plus travel.

@export var size: Vector2 = Vector2(160.0, 20.0):
	set(value):
		size = value
		_refresh()

@export var travel: Vector2 = Vector2(200.0, 0.0):
	set(value):
		travel = value
		queue_redraw()

## Seconds for the way there and back.
@export_range(0.5, 20.0) var period: float = 4.0
@export var color: Color = Color(0.3, 0.5, 0.75)

var _collision: CollisionShape2D
var _start: Vector2
var _time: float = 0.0


func _ready() -> void:
	_start = position
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_time = fmod(_time + delta, period)
	position = _start + travel * (1.0 - cos(TAU * _time / period)) / 2.0


func _draw() -> void:
	draw_rect(Rect2(-size / 2.0, size), color)
	if Engine.is_editor_hint():
		draw_line(Vector2.ZERO, travel, color.darkened(0.3), 2.0)
		draw_rect(Rect2(travel - size / 2.0, size), color.darkened(0.3), false, 2.0)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
