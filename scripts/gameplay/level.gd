class_name Level
extends Node2D

## Connects drawing, drawn shapes, goals and the star rules of a single level.

signal completed(result: LevelResult)

@export var task_text: String = "Bring den Ball in den Behälter."
@export var time_limit: float = 20.0
@export var max_shapes: int = 1

var shape_count: int = 0
var elapsed: float = 0.0

var _is_running: bool = false
var _is_completed: bool = false
var _open_goals: int = 0

@onready var _draw_controller: DrawController = $DrawController
@onready var _shapes: Node2D = $Shapes


func _ready() -> void:
	_draw_controller.stroke_started.connect(_on_stroke_started)
	_draw_controller.stroke_finished.connect(_on_stroke_finished)
	for goal: Node in get_tree().get_nodes_in_group(GoalZone.GROUP):
		if is_ancestor_of(goal):
			_open_goals += 1
			(goal as GoalZone).reached.connect(_on_goal_reached)
	for body: Node in find_children("*", "RigidBody2D", true, false):
		ImpactSound.attach(body as RigidBody2D)


func _physics_process(delta: float) -> void:
	if _is_running:
		elapsed += delta


func _on_stroke_started() -> void:
	_is_running = true


## Pieces that touch or fill drawn shapes become part of them; the rest are new shapes.
## Only strokes that stay within existing shapes are free, all others count once.
func _on_stroke_finished(pieces: Array[PackedVector2Array]) -> void:
	var is_free: bool = true
	for piece: PackedVector2Array in pieces:
		var joined: Array[DrawnShape] = []
		var is_fill: bool = false
		for shape: DrawnShape in _shapes.get_children():
			if shape.is_joined_by(piece):
				joined.append(shape)
				is_fill = is_fill or shape.is_filled_by(piece)
		is_free = is_free and is_fill
		if joined.is_empty():
			var shape: DrawnShape = DrawnShape.create(piece)
			ImpactSound.attach(shape)
			_shapes.add_child(shape)
			continue
		joined.sort_custom(func(a: DrawnShape, b: DrawnShape) -> bool: return a.mass > b.mass)
		joined[0].add_stroke(piece)
		for i: int in range(1, joined.size()):
			joined[0].absorb(joined[i])
	if not is_free:
		shape_count += 1


func _on_goal_reached() -> void:
	_open_goals -= 1
	if _is_completed:
		return
	if _open_goals > 0:
		SoundBoard.play(&"goal")
		return
	_is_completed = true
	_is_running = false
	_draw_controller.enabled = false
	completed.emit(LevelResult.new(elapsed, shape_count, time_limit, max_shapes))
