class_name LevelResult
extends RefCounted

## Star rules of a solved level: solved, fast enough, few enough shapes.

const MAX_STARS: int = 3

var seconds: float
var shape_count: int
var has_time_star: bool
var has_shape_star: bool


func _init(p_seconds: float, p_shape_count: int, time_limit: float, max_shapes: int) -> void:
	seconds = p_seconds
	shape_count = p_shape_count
	has_time_star = seconds <= time_limit
	has_shape_star = shape_count <= max_shapes


func get_stars() -> int:
	return 1 + int(has_time_star) + int(has_shape_star)
