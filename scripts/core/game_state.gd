class_name GameState
extends RefCounted

## Pure game state decoupled from Godot scene nodes.

var score: int = 0
var is_paused: bool = false


func add_score(points: int) -> int:
	if points > 0:
		score += points
	return score


func reset_score() -> void:
	score = 0


func toggle_pause() -> bool:
	is_paused = not is_paused
	return is_paused
