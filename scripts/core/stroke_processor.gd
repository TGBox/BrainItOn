class_name StrokeProcessor
extends RefCounted

## Pure geometry helpers turning raw mouse points into a clean polyline.

const MIN_LENGTH: float = 16.0
const SAMPLE_SPACING: float = 6.0
const SIMPLIFY_TOLERANCE: float = 0.8
const CLOSE_DISTANCE: float = 18.0
const CLOSE_MIN_LENGTH: float = 90.0


## Returns the cleaned polyline, or an empty array when the stroke is too short.
static func process(raw_points: PackedVector2Array) -> PackedVector2Array:
	if polyline_length(raw_points) < MIN_LENGTH:
		return PackedVector2Array()
	var points: PackedVector2Array = simplify(smooth(resample(raw_points, SAMPLE_SPACING)), SIMPLIFY_TOLERANCE)
	return close_if_near(points)


static func polyline_length(points: PackedVector2Array) -> float:
	var length: float = 0.0
	for i: int in range(1, points.size()):
		length += points[i - 1].distance_to(points[i])
	return length


## Places points at an even spacing along the line and keeps both end points.
static func resample(points: PackedVector2Array, spacing: float) -> PackedVector2Array:
	if points.size() < 2 or spacing <= 0.0:
		return points.duplicate()
	var result: PackedVector2Array = [points[0]]
	var until_next: float = spacing
	for i: int in range(1, points.size()):
		var start: Vector2 = points[i - 1]
		var segment_length: float = start.distance_to(points[i])
		var walked: float = until_next
		while walked <= segment_length:
			result.append(start.lerp(points[i], walked / segment_length))
			walked += spacing
		until_next = walked - segment_length
	var last: Vector2 = points[points.size() - 1]
	if result[result.size() - 1].distance_to(last) > 0.01:
		result.append(last)
	return result


## Evens out mouse jitter with a three-point average; end points stay fixed.
static func smooth(points: PackedVector2Array) -> PackedVector2Array:
	var result: PackedVector2Array = points.duplicate()
	for i: int in range(1, points.size() - 1):
		result[i] = (points[i - 1] + points[i] * 2.0 + points[i + 1]) / 4.0
	return result


## Ramer-Douglas-Peucker: drops points that deviate less than the tolerance.
static func simplify(points: PackedVector2Array, tolerance: float) -> PackedVector2Array:
	if points.size() < 3:
		return points.duplicate()
	var keep: PackedByteArray = PackedByteArray()
	keep.resize(points.size())
	keep[0] = 1
	keep[points.size() - 1] = 1
	var pending: Array[Vector2i] = [Vector2i(0, points.size() - 1)]
	while not pending.is_empty():
		var section: Vector2i = pending.pop_back()
		var farthest: int = -1
		var farthest_distance: float = tolerance
		for i: int in range(section.x + 1, section.y):
			var nearest: Vector2 = Geometry2D.get_closest_point_to_segment(points[i], points[section.x], points[section.y])
			var distance: float = points[i].distance_to(nearest)
			if distance > farthest_distance:
				farthest = i
				farthest_distance = distance
		if farthest >= 0:
			keep[farthest] = 1
			pending.append(Vector2i(section.x, farthest))
			pending.append(Vector2i(farthest, section.y))
	var result: PackedVector2Array = PackedVector2Array()
	for i: int in points.size():
		if keep[i] == 1:
			result.append(points[i])
	return result


## Joins the ends of an almost closed loop so circles do not have a gap.
static func close_if_near(points: PackedVector2Array) -> PackedVector2Array:
	var result: PackedVector2Array = points.duplicate()
	if points.size() < 4 or polyline_length(points) < CLOSE_MIN_LENGTH:
		return result
	var gap: float = points[0].distance_to(points[points.size() - 1])
	if gap > 0.01 and gap <= CLOSE_DISTANCE:
		result.append(points[0])
	return result
