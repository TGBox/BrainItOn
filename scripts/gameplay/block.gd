@tool
class_name Block
extends StaticBody2D

## Solid rectangle for building levels; size, color and surface are set in the inspector.

enum Surface { NORMAL, ICE, BOUNCY }

const ICE_COLOR: Color = Color(0.68, 0.87, 0.95)
const BOUNCY_COLOR: Color = Color(0.95, 0.55, 0.7)
const BOUNCE: float = 0.75

@export var size: Vector2 = Vector2(200.0, 24.0):
	set(value):
		size = value
		_refresh()

@export var color: Color = Color(0.62, 0.67, 0.75):
	set(value):
		color = value
		queue_redraw()

## Ice has no friction, a bouncy block throws bodies back up.
@export var surface: Surface = Surface.NORMAL:
	set(value):
		surface = value
		_refresh()

var _collision: CollisionShape2D


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()


func _draw() -> void:
	Sketch.draw_box(self, Rect2(-size / 2.0, size), _get_surface_color())


func _get_surface_color() -> Color:
	match surface:
		Surface.ICE:
			return ICE_COLOR
		Surface.BOUNCY:
			return BOUNCY_COLOR
		_:
			return color


func _refresh() -> void:
	if surface != Surface.NORMAL:
		physics_material_override = PhysicsMaterial.new()
		physics_material_override.friction = 0.0 if surface == Surface.ICE else 0.6
		physics_material_override.bounce = BOUNCE if surface == Surface.BOUNCY else 0.0
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
