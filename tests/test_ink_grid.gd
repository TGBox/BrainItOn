extends RefCounted

## Unit tests for the covered-area tracking of drawn shapes.

const RADIUS: float = 6.0


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func _square() -> PackedVector2Array:
	return PackedVector2Array([Vector2.ZERO, Vector2(100.0, 0.0), Vector2(100.0, 100.0), Vector2(0.0, 100.0), Vector2.ZERO])


func test_area_matches_line_width() -> bool:
	var grid: InkGrid = InkGrid.new()
	grid.stamp(PackedVector2Array([Vector2.ZERO, Vector2(300.0, 0.0)]), RADIUS)
	return _assert_true(absf(grid.get_area() - 3700.0) < 400.0, "Area must be about length times width, got %f" % grid.get_area())


func test_repeated_line_adds_nothing() -> bool:
	var grid: InkGrid = InkGrid.new()
	grid.stamp(_square(), RADIUS)
	return _assert_true(grid.stamp(_square(), RADIUS) == 0, "Same line must not add area")


func test_encloses_only_closed_holes() -> bool:
	var closed: InkGrid = InkGrid.new()
	closed.stamp(_square(), RADIUS)
	var open: InkGrid = InkGrid.new()
	open.stamp(_square().slice(0, 4), RADIUS)
	return (
		_assert_true(closed.encloses(Vector2(50.0, 50.0)), "Inside of a square is enclosed")
		and _assert_true(not closed.encloses(Vector2(200.0, 50.0)), "Outside is not enclosed")
		and _assert_true(not open.encloses(Vector2(50.0, 50.0)), "Open shape encloses nothing")
	)


func test_centroid_of_square() -> bool:
	var grid: InkGrid = InkGrid.new()
	grid.stamp(_square(), RADIUS)
	return _assert_true(grid.get_centroid().distance_to(Vector2(50.0, 50.0)) < 2.0, "Centroid must be the middle")
