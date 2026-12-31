extends RefCounted

## Unit tests for the star rules.


func _stars(seconds: float, shape_count: int) -> int:
	return LevelResult.new(seconds, shape_count, 20.0, 2).get_stars()


func _assert_equal(actual: int, expected: int) -> bool:
	if actual != expected:
		push_error("Assertion fehlgeschlagen: %d statt %d Sterne" % [actual, expected])
	return actual == expected


func test_all_stars_at_the_limits() -> bool:
	return _assert_equal(_stars(20.0, 2), 3)


func test_too_slow_loses_one_star() -> bool:
	return _assert_equal(_stars(20.1, 1), 2)


func test_too_many_shapes_loses_one_star() -> bool:
	return _assert_equal(_stars(5.0, 3), 2)


func test_solved_always_gives_one_star() -> bool:
	return _assert_equal(_stars(99.0, 9), 1)
