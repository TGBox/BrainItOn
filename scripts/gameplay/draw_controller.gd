class_name DrawController
extends Node2D

## Records a mouse stroke, shows a preview and reports the finished line.

signal stroke_started
## A stroke that crosses a solid object or a no-draw zone arrives as several separate pieces.
signal stroke_finished(pieces: Array[PackedVector2Array])

const MAX_LENGTH: float = 10000.0
const PROBE_SPACING: float = 4.0
## Points up to this deep inside an object are moved to its edge, deeper ones are dropped.
const MAX_EDGE_SHIFT: float = 16.0
## The pencil falls silent when the mouse rests this long.
const STILL_SECONDS: float = 0.08
const EDGE_GAP: float = 0.2
const PREVIEW_COLOR: Color = Color(Sketch.INK, 0.5)

var enabled: bool = true:
	set(value):
		enabled = value
		if not enabled:
			cancel_stroke()

var _points: PackedVector2Array = PackedVector2Array()
var _length: float = 0.0
var _is_drawing: bool = false
var _still_seconds: float = 0.0
var _preview: Line2D
var _query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()


func _ready() -> void:
	var probe: CircleShape2D = CircleShape2D.new()
	probe.radius = DrawnShape.LINE_RADIUS
	_query.shape = probe
	_query.collide_with_areas = true
	_preview = DrawnShape.create_line(PackedVector2Array(), PREVIEW_COLOR)
	_preview.z_index = 1
	add_child(_preview)


func _process(delta: float) -> void:
	_still_seconds += delta
	SoundBoard.set_drawing(_is_drawing and _still_seconds < STILL_SECONDS)


func _exit_tree() -> void:
	SoundBoard.set_drawing(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		cancel_stroke()
		SoundBoard.set_drawing(false)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event.is_action_pressed("draw"):
		begin_stroke((make_input_local(event) as InputEventMouse).position)
	elif event.is_action_released("draw"):
		end_stroke()
	elif event is InputEventMouseMotion and _is_drawing:
		extend_stroke((make_input_local(event) as InputEventMouse).position)


func begin_stroke(point: Vector2) -> void:
	cancel_stroke()
	if not enabled:
		return
	_is_drawing = true
	_points.append(_clamp_to_view(point))
	stroke_started.emit()


func extend_stroke(point: Vector2) -> void:
	if not _is_drawing:
		return
	var last: Vector2 = _points[_points.size() - 1]
	var target: Vector2 = last + (_clamp_to_view(point) - last).limit_length(MAX_LENGTH - _length)
	if target.is_equal_approx(last):
		return
	_still_seconds = 0.0
	_length += last.distance_to(target)
	_points.append(target)
	_preview.points = _points


func end_stroke() -> void:
	if not _is_drawing:
		return
	var pieces: Array[PackedVector2Array] = _split_at_objects(_points)
	cancel_stroke()
	if not pieces.is_empty():
		stroke_finished.emit(pieces)


func cancel_stroke() -> void:
	_is_drawing = false
	_length = 0.0
	_points.clear()
	if _preview != null:
		_preview.points = _points


## Keeps the parts outside of solid objects and no-draw zones; drawn shapes do not count as obstacles.
func _split_at_objects(points: PackedVector2Array) -> Array[PackedVector2Array]:
	var excluded: Array[RID] = []
	for shape: Node in get_tree().get_nodes_in_group(DrawnShape.GROUP):
		excluded.append((shape as DrawnShape).get_rid())
	_query.exclude = excluded

	var sections: Array[PackedVector2Array] = []
	var current: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in StrokeProcessor.smooth(StrokeProcessor.resample(points, PROBE_SPACING)):
		var free_point: Vector2 = _move_to_edge(point)
		if not free_point.is_finite():
			continue
		if not current.is_empty() and not _is_path_free(current[current.size() - 1], free_point):
			sections.append(current)
			current = PackedVector2Array()
		current.append(free_point)
	if not current.is_empty():
		sections.append(current)

	_join_loop_ends(sections)
	var pieces: Array[PackedVector2Array] = []
	for section: PackedVector2Array in sections:
		var piece: PackedVector2Array = StrokeProcessor.process(section)
		if piece.size() >= 2:
			pieces.append(piece)
	return pieces


## A loop cut by an object stays one piece where its start and end meet.
func _join_loop_ends(sections: Array[PackedVector2Array]) -> void:
	if sections.size() < 2:
		return
	var first: PackedVector2Array = sections[0]
	var last: PackedVector2Array = sections[sections.size() - 1]
	var end: Vector2 = last[last.size() - 1]
	if end.distance_to(first[0]) <= StrokeProcessor.CLOSE_DISTANCE and _is_path_free(end, first[0]):
		last.append_array(first)
		sections[0] = last
		sections.pop_back()


## Returns the closest spot outside of objects, or Vector2.INF when too deep inside.
func _move_to_edge(point: Vector2) -> Vector2:
	var moved: Vector2 = point
	for attempt: int in 8:
		var push: Vector2 = _get_push(moved)
		if push == Vector2.ZERO:
			return moved
		moved += push + push.normalized() * EDGE_GAP
		if moved.distance_to(point) > MAX_EDGE_SHIFT:
			break
	return Vector2.INF


func _get_push(point: Vector2) -> Vector2:
	_query.transform = Transform2D(0.0, to_global(point))
	var contacts: Array[Vector2] = get_world_2d().direct_space_state.collide_shape(_query, 8)
	var push: Vector2 = Vector2.ZERO
	for i: int in range(0, contacts.size(), 2):
		var candidate: Vector2 = contacts[i + 1] - contacts[i]
		if candidate.length_squared() > push.length_squared():
			push = candidate
	return push


func _is_path_free(from: Vector2, to: Vector2) -> bool:
	var steps: int = ceili(from.distance_to(to) / PROBE_SPACING)
	for i: int in range(1, steps):
		# Rounding a corner may graze it slightly, which the physics engine resolves.
		if _get_push(from.lerp(to, float(i) / steps)).length() > 2.0:
			return false
	return true


func _clamp_to_view(point: Vector2) -> Vector2:
	var view: Rect2 = get_viewport_rect()
	return to_local(to_global(point).clamp(view.position, view.end))
