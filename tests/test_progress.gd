extends RefCounted

## Unit tests for stars, unlocking and the save file.

const PATH: String = "user://test_progress.cfg"


func _assert_true(condition: bool, message: String) -> bool:
	if not condition:
		push_error("Assertion fehlgeschlagen: %s" % message)
		return false
	return true


func _new_progress() -> Progress:
	return Progress.new(["a", "b", "c", "d"])


func test_best_result_is_kept() -> bool:
	var progress: Progress = _new_progress()
	progress.record("a", 3)
	var changed: bool = progress.record("a", 1)
	return _assert_true(not changed and progress.get_stars("a") == 3, "Worse result must not replace the best one")


func test_two_unsolved_levels_are_open() -> bool:
	var progress: Progress = _new_progress()
	var at_start: bool = progress.is_unlocked(1) and not progress.is_unlocked(2)
	progress.record("b", 1)
	return (
		_assert_true(at_start, "Two levels are open at the start")
		and _assert_true(progress.is_unlocked(2) and not progress.is_unlocked(3), "Each solved level opens one more")
		and _assert_true(progress.get_next_index() == 0, "First unsolved level comes next")
	)


func test_index_outside_of_list_is_locked() -> bool:
	var progress: Progress = _new_progress()
	for level_id: String in progress.level_ids:
		progress.record(level_id, 1)
	return _assert_true(progress.is_unlocked(3) and not progress.is_unlocked(4) and not progress.is_unlocked(-1), "Only existing levels open")


func test_progress_survives_saving() -> bool:
	var progress: Progress = _new_progress()
	progress.record("a", 2)
	progress.record("c", 3)
	SaveGame.new(PATH).save(progress)
	var loaded: Progress = _new_progress()
	SaveGame.new(PATH).load_into(loaded)
	DirAccess.remove_absolute(PATH)
	return _assert_true(loaded.get_stars("a") == 2 and loaded.get_stars("c") == 3 and loaded.get_total_stars() == 5, "Saved stars must come back")


func test_missing_file_starts_fresh() -> bool:
	var progress: Progress = _new_progress()
	SaveGame.new("user://does_not_exist.cfg").load_into(progress)
	return _assert_true(progress.get_total_stars() == 0, "Missing file means no stars")
