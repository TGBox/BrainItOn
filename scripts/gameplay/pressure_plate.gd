@tool
class_name PressurePlate
extends Area2D

## Scale that reacts once enough weight lies on it and then stays pressed.
## The position marks the ground below the plate.

signal pressed

const HEIGHT: float = 14.0
const SENSOR_HEIGHT: float = 26.0
const IDLE_COLOR: Color = Color(0.85, 0.35, 0.3)
const PRESSED_COLOR: Color = Color(0.4, 0.75, 0.45)

@export var width: float = 140.0:
	set(value):
		width = value
		queue_redraw()

## A ball weighs 1, a filled disc with a radius of 50 pixels nearly 7.
@export var required_mass: float = 2.0

var is_pressed: bool = false

var _load: float = 0.0


func _ready() -> void:
	collision_layer = 0
	if Engine.is_editor_hint():
		return
	var base: StaticBody2D = StaticBody2D.new()
	_add_rect(base, Rect2(-width / 2.0, -HEIGHT, width, HEIGHT))
	add_child(base)
	_add_rect(self, Rect2(-width / 2.0, -HEIGHT - SENSOR_HEIGHT, width, SENSOR_HEIGHT))


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or is_pressed:
		return
	var weight: float = 0.0
	for body: Node2D in get_overlapping_bodies():
		if body is RigidBody2D:
			weight += (body as RigidBody2D).mass
	if not is_equal_approx(weight, _load):
		_load = weight
		queue_redraw()
	if weight >= required_mass:
		is_pressed = true
		SoundBoard.play(&"plate")
		pressed.emit()


func _draw() -> void:
	var rect: Rect2 = Rect2(-width / 2.0, -HEIGHT, width, HEIGHT)
	Sketch.draw_box(self, rect, PRESSED_COLOR if is_pressed else IDLE_COLOR)
	# The bar shows how much of the needed weight is already there.
	var bar: Rect2 = Rect2(-width / 2.0, 6.0, width, 10.0)
	draw_rect(bar, Color.WHITE)
	var share: float = 1.0 if is_pressed else clampf(_load / required_mass, 0.0, 1.0)
	draw_rect(Rect2(bar.position, Vector2(width * share, bar.size.y)), PRESSED_COLOR)
	draw_rect(bar, Sketch.INK, false, 2.0)


func _add_rect(parent: CollisionObject2D, rect: Rect2) -> void:
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = RectangleShape2D.new()
	(collision.shape as RectangleShape2D).size = rect.size
	collision.position = rect.get_center()
	parent.add_child(collision)
