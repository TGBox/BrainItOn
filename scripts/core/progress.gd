class_name Progress
extends RefCounted

## Best star count per level and the rule that unlocks further levels.

## This many unsolved levels are open at once, so one hard level never blocks the player.
const OPEN_UNSOLVED_LEVELS: int = 2

var level_ids: Array[String] = []

var _stars: Dictionary[String, int] = {}


func _init(p_level_ids: Array[String]) -> void:
	level_ids = p_level_ids


## Keeps the better result; returns true when the entry changed.
func record(level_id: String, stars: int) -> bool:
	if stars <= get_stars(level_id):
		return false
	_stars[level_id] = mini(stars, LevelResult.MAX_STARS)
	return true


func get_stars(level_id: String) -> int:
	return _stars.get(level_id, 0)


func get_total_stars() -> int:
	var total: int = 0
	for level_id: String in level_ids:
		total += get_stars(level_id)
	return total


func is_unlocked(index: int) -> bool:
	return index >= 0 and index < level_ids.size() and index < _count_solved() + OPEN_UNSOLVED_LEVELS


## First unsolved level, or the first level once everything is solved.
func get_next_index() -> int:
	for index: int in level_ids.size():
		if get_stars(level_ids[index]) == 0:
			return index
	return 0


func _count_solved() -> int:
	var solved: int = 0
	for level_id: String in level_ids:
		if get_stars(level_id) > 0:
			solved += 1
	return solved
