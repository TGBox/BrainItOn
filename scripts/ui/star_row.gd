class_name StarRow
extends Control

## Draws the earned and missed stars side by side.

const EARNED_COLOR: Color = Color(0.95, 0.7, 0.15)
const MISSED_COLOR: Color = Color(0.87, 0.86, 0.82)
const POP_SECONDS: float = 0.35

@export var radius: float = 26.0:
	set(value):
		radius = value
		_update_size()

var stars: int = 0:
	set(value):
		stars = value
		_shown = value
		queue_redraw()

## Number of revealed stars while the animation runs; the fraction is the growing star.
var _shown: float = 0.0:
	set(value):
		if floorf(value) > floorf(_shown) and _tween != null and _tween.is_running():
			SoundBoard.play(&"star", 0.8, 1.0 + 0.2 * floorf(_shown))
		_shown = value
		queue_redraw()

var _tween: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_size()


## Reveals the earned stars one after another.
func play(count: int) -> void:
	stars = count
	_shown = 0.0
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(0.35)
	_tween.tween_property(self, "_shown", float(count), POP_SECONDS * count)


func _draw() -> void:
	for i: int in LevelResult.MAX_STARS:
		var center: Vector2 = size / 2.0 + Vector2((i - (LevelResult.MAX_STARS - 1) / 2.0) * _get_spacing(), 0.0)
		_draw_star(center, 1.0, MISSED_COLOR)
		var growth: float = clampf(_shown - i, 0.0, 1.0)
		if growth > 0.0:
			# Overshoots a little before it settles.
			_draw_star(center, growth + 0.5 * sin(growth * PI), EARNED_COLOR)


func _draw_star(center: Vector2, star_scale: float, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for corner: int in 10:
		var distance: float = radius * star_scale * (1.0 if corner % 2 == 0 else 0.5)
		points.append(center + Vector2.from_angle(-PI / 2.0 + corner * PI / 5.0) * distance)
	draw_colored_polygon(points, color)
	points.append_array([points[0], points[1]])
	draw_polyline(points, Sketch.INK, maxf(radius * 0.1, 1.5), true)


func _update_size() -> void:
	custom_minimum_size = Vector2(_get_spacing() * LevelResult.MAX_STARS, radius * 2.0)
	queue_redraw()


func _get_spacing() -> float:
	return radius * 2.6
