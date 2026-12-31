@tool
class_name WindZone
extends Area2D

## Area that pushes every loose body in one direction, no matter how heavy it is.

const COLOR: Color = Color(0.3, 0.62, 0.8)
const STREAK_LENGTH: float = 34.0
const STREAK_SPACING: float = 44.0
## Drawn speed of the streaks per unit of force.
const STREAK_SPEED: float = 0.12

@export var size: Vector2 = Vector2(200.0, 200.0):
	set(value):
		size = value
		_refresh()

## Acceleration in pixels per second squared; gravity pulls down with 980.
@export var force: Vector2 = Vector2(600.0, 0.0):
	set(value):
		force = value
		_refresh()

var _collision: CollisionShape2D
var _shift: float = 0.0


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	collision_layer = 0
	gravity_space_override = Area2D.SPACE_OVERRIDE_COMBINE
	_refresh()


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		_shift += force.length() * STREAK_SPEED * delta
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-size / 2.0, size), Color(COLOR, 0.13))
	var along: Vector2 = force.normalized()
	var length: float = absf(size.dot(along.abs()))
	var width: float = absf(size.dot(along.orthogonal().abs()))
	draw_set_transform(Vector2.ZERO, along.angle())
	var bounds: Rect2 = Rect2(-size / 2.0, size).grow(1.0)
	var row: int = 0
	var across: float = -width / 2.0 + STREAK_SPACING / 2.0
	while across < width / 2.0:
		var start: float = fposmod(_shift + row * 57.0, STREAK_LENGTH * 3.0) - STREAK_LENGTH * 2.0
		while start < length:
			var from: float = clampf(start, 0.0, length) - length / 2.0
			var to: float = clampf(start + STREAK_LENGTH, 0.0, length) - length / 2.0
			var is_visible_part: bool = bounds.has_point(Vector2(from, across).rotated(along.angle())) and bounds.has_point(Vector2(to, across).rotated(along.angle()))
			if to - from > 8.0 and is_visible_part:
				draw_line(Vector2(from, across), Vector2(to, across), Color(COLOR, 0.65), 3.0, true)
				draw_polyline(PackedVector2Array([Vector2(to - 8.0, across - 6.0), Vector2(to, across), Vector2(to - 8.0, across + 6.0)]), Color(COLOR, 0.65), 3.0, true)
			start += STREAK_LENGTH * 3.0
		across += STREAK_SPACING
		row += 1


func _refresh() -> void:
	gravity_direction = force.normalized()
	gravity = force.length()
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
