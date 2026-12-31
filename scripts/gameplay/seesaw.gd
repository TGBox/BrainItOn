@tool
class_name Seesaw
extends Node2D

## Plank that tilts around a fixed pivot; the lip keeps a ball on the left end.
## The ground below stops the tilt, so place the pivot about 70 pixels above it.

const PLANK_THICKNESS: float = 16.0
const LIP_SIZE: Vector2 = Vector2(14.0, 26.0)
const PIVOT_SIZE: float = 34.0

@export var plank_length: float = 360.0:
	set(value):
		plank_length = value
		queue_redraw()

## Tilt at the start; the lip end points down.
@export_range(0.0, 45.0) var start_tilt_degrees: float = 19.5
@export var plank_mass: float = 1.0
@export var color: Color = Color(0.55, 0.42, 0.62)

var _plank: RigidBody2D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var pivot: StaticBody2D = StaticBody2D.new()
	add_child(pivot)
	_plank = RigidBody2D.new()
	_plank.mass = plank_mass
	_plank.can_sleep = false
	for rect: Rect2 in _get_rects():
		_add_rect(rect)
	_plank.rotation_degrees = -start_tilt_degrees
	add_child(_plank)

	var joint: PinJoint2D = PinJoint2D.new()
	add_child(joint)
	joint.node_a = joint.get_path_to(pivot)
	joint.node_b = joint.get_path_to(_plank)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(PIVOT_SIZE, PIVOT_SIZE * 2.0), Vector2(-PIVOT_SIZE, PIVOT_SIZE * 2.0)]), color.darkened(0.3))
	if Engine.is_editor_hint():
		draw_set_transform(Vector2.ZERO, -deg_to_rad(start_tilt_degrees))
		for rect: Rect2 in _get_rects():
			draw_rect(rect, color)


func _get_rects() -> Array[Rect2]:
	var half: Vector2 = Vector2(plank_length, PLANK_THICKNESS) / 2.0
	return [Rect2(-half, half * 2.0), Rect2(Vector2(-half.x, -half.y - LIP_SIZE.y), LIP_SIZE)]


func _add_rect(rect: Rect2) -> void:
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = RectangleShape2D.new()
	(collision.shape as RectangleShape2D).size = rect.size
	collision.position = rect.get_center()
	_plank.add_child(collision)
	var visual: Polygon2D = Polygon2D.new()
	visual.color = color
	visual.polygon = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	_plank.add_child(visual)
