extends RefCounted

## Unit tests for decoupled GameState logic.


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func test_initial_state() -> bool:
	var state: GameState = GameState.new()
	return _assert_true(state.score == 0, "Initial score must be 0") and _assert_true(not state.is_paused, "Initial pause state must be false")


func test_score_add_and_reset() -> bool:
	var state: GameState = GameState.new()
	state.add_score(10)
	state.add_score(-5)
	var after_add: bool = _assert_true(state.score == 10, "Score must ignore negative values and sum positive ones")
	state.reset_score()
	return after_add and _assert_true(state.score == 0, "Reset must set score back to 0")


func test_pause_toggle() -> bool:
	var state: GameState = GameState.new()
	var first: bool = state.toggle_pause()
	var second: bool = state.toggle_pause()
	return _assert_true(first, "First toggle must pause") and _assert_true(not second, "Second toggle must resume")
