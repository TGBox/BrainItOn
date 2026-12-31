extends RefCounted

## Unit tests for the stroke geometry helpers.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_short_stroke_is_rejected() -> bool:
	var points: PackedVector2Array = StrokeProcessor.process(PackedVector2Array([Vector2.ZERO, Vector2(5.0, 0.0)]))
	return (
		_assert_true(points.is_empty(), "Short stroke must be rejected")
		and _assert_true(StrokeProcessor.process(PackedVector2Array()).is_empty(), "Empty stroke must be rejected")
	)


func test_straight_line_becomes_one_segment() -> bool:
	var points: PackedVector2Array = StrokeProcessor.process(PackedVector2Array([Vector2.ZERO, Vector2(33.0, 0.0), Vector2(200.0, 0.0)]))
	return _assert_true(points == PackedVector2Array([Vector2.ZERO, Vector2(200.0, 0.0)]), "Straight line must keep only its ends")


func test_resample_keeps_spacing_across_corners() -> bool:
	var points: PackedVector2Array = StrokeProcessor.resample(PackedVector2Array([Vector2.ZERO, Vector2(15.0, 0.0), Vector2(15.0, 15.0)]), 10.0)
	return _assert_true(points == PackedVector2Array([Vector2.ZERO, Vector2(10.0, 0.0), Vector2(15.0, 5.0), Vector2(15.0, 15.0)]), "Spacing must carry over at corners")


func test_simplify_keeps_corner() -> bool:
	var points: PackedVector2Array = StrokeProcessor.simplify(PackedVector2Array([Vector2.ZERO, Vector2(50.0, 0.2), Vector2(100.0, 0.0), Vector2(100.0, 100.0)]), 1.0)
	return _assert_true(points == PackedVector2Array([Vector2.ZERO, Vector2(100.0, 0.0), Vector2(100.0, 100.0)]), "Corner must stay and noise must go")


func test_almost_closed_loop_is_closed() -> bool:
	var loop: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		loop.append(Vector2.from_angle(TAU * i / 24.0) * 50.0)
	var points: PackedVector2Array = StrokeProcessor.process(loop)
	return _assert_true(points[0] == points[points.size() - 1], "Small gap must be closed")
