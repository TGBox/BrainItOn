class_name InkGrid
extends RefCounted

## Tracks which area drawn lines cover, so mass follows the visible ink.

const CELL_SIZE: float = 3.0
const STAMP_SPACING: float = 3.0

var _cells: Dictionary[Vector2i, bool] = {}


## Marks everything within the radius of the line; returns the number of new cells.
func stamp(points: PackedVector2Array, radius: float) -> int:
	var before: int = _cells.size()
	for cell: Vector2i in _cells_along(points, radius):
		_cells[cell] = true
	return _cells.size() - before


func touches(points: PackedVector2Array, radius: float) -> bool:
	for cell: Vector2i in _cells_along(points, radius):
		if _cells.has(cell):
			return true
	return false


## True when the point lies in a hole that is closed on all sides.
func encloses(point: Vector2) -> bool:
	return not _find_hole(_to_cell(point)).is_empty()


## True when the whole line stays on the ink (plus margin) or inside closed holes.
func covers(points: PackedVector2Array, margin: float) -> bool:
	var holes: Dictionary[Vector2i, bool] = {}
	for point: Vector2 in StrokeProcessor.resample(points, STAMP_SPACING):
		var cell: Vector2i = _to_cell(point)
		if holes.has(cell) or touches(PackedVector2Array([point]), margin):
			continue
		var hole: Dictionary[Vector2i, bool] = _find_hole(cell)
		if hole.is_empty():
			return false
		holes.merge(hole)
	return true


func get_area() -> float:
	return _cells.size() * CELL_SIZE * CELL_SIZE


func get_centroid() -> Vector2:
	var sum: Vector2 = Vector2.ZERO
	for cell: Vector2i in _cells:
		sum += _to_center(cell)
	return sum / maxf(_cells.size(), 1.0)


## Mean squared distance to the centroid; times mass this is the moment of inertia.
func get_mean_square_radius() -> float:
	var centroid: Vector2 = get_centroid()
	var sum: float = 0.0
	for cell: Vector2i in _cells:
		sum += centroid.distance_squared_to(_to_center(cell))
	return sum / maxf(_cells.size(), 1.0)


## Returns all empty cells connected to the start, or nothing when the area is open.
func _find_hole(start: Vector2i) -> Dictionary[Vector2i, bool]:
	var visited: Dictionary[Vector2i, bool] = {}
	if _cells.is_empty() or _cells.has(start):
		return visited
	var bounds: Rect2i = Rect2i(_cells.keys()[0], Vector2i.ONE)
	for cell: Vector2i in _cells:
		bounds = bounds.expand(cell).expand(cell + Vector2i.ONE)
	var pending: Array[Vector2i] = [start]
	visited[start] = true
	while not pending.is_empty():
		var cell: Vector2i = pending.pop_back()
		if not bounds.has_point(cell):
			visited.clear()
			return visited
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if not _cells.has(next) and not visited.has(next):
				visited[next] = true
				pending.append(next)
	return visited


func _cells_along(points: PackedVector2Array, radius: float) -> Dictionary[Vector2i, bool]:
	var result: Dictionary[Vector2i, bool] = {}
	var reach: Vector2 = Vector2(radius, radius)
	for point: Vector2 in StrokeProcessor.resample(points, STAMP_SPACING):
		var first: Vector2i = _to_cell(point - reach)
		var last: Vector2i = _to_cell(point + reach)
		for x: int in range(first.x, last.x + 1):
			for y: int in range(first.y, last.y + 1):
				var cell: Vector2i = Vector2i(x, y)
				if _to_center(cell).distance_to(point) <= radius:
					result[cell] = true
	return result


func _to_cell(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL_SIZE).floor())


func _to_center(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * CELL_SIZE
