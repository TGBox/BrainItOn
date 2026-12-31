@tool
class_name Gate
extends AnimatableBody2D

## Solid bar that slides away as soon as its pressure plate is pressed.

@export var size: Vector2 = Vector2(20.0, 120.0):
	set(value):
		size = value
		_refresh()

@export var travel: Vector2 = Vector2(0.0, -130.0):
	set(value):
		travel = value
		queue_redraw()

@export var plate: PressurePlate
@export_range(0.1, 5.0) var open_seconds: float = 0.6
@export var color: Color = Color(0.85, 0.35, 0.3)

var _collision: CollisionShape2D


func _ready() -> void:
	_collision = CollisionShape2D.new()
	_collision.shape = RectangleShape2D.new()
	add_child(_collision, false, Node.INTERNAL_MODE_BACK)
	_refresh()
	if not Engine.is_editor_hint() and plate != null:
		plate.pressed.connect(_open)


func _draw() -> void:
	Sketch.draw_box(self, Rect2(-size / 2.0, size), color)
	if Engine.is_editor_hint():
		draw_rect(Rect2(travel - size / 2.0, size), color.darkened(0.3), false, 2.0)


func _open() -> void:
	color = PressurePlate.PRESSED_COLOR
	queue_redraw()
	var tween: Tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", position + travel, open_seconds).set_trans(Tween.TRANS_SINE)


func _refresh() -> void:
	if _collision != null:
		(_collision.shape as RectangleShape2D).size = size
	queue_redraw()
