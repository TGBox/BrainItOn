extends Control

## Decorative sketches of the game objects around the main menu.

const FLOOR_Y: float = 640.0


func _draw() -> void:
	Sketch.draw_box(self, Rect2(-10.0, FLOOR_Y, size.x + 20.0, size.y), Color(0.62, 0.67, 0.75))
	Sketch.draw_bucket(self, Vector2(1060.0, FLOOR_Y), Color(0.4, 0.72, 0.5))
	Sketch.draw_ball(self, Vector2(1060.0, FLOOR_Y - 44.0), 28.0, Color(0.9, 0.36, 0.22))
	Sketch.draw_crate(self, Rect2(110.0, FLOOR_Y - 80.0, 80.0, 80.0), Color(0.86, 0.66, 0.4))
	Sketch.draw_crate(self, Rect2(200.0, FLOOR_Y - 80.0, 80.0, 80.0), Color(0.86, 0.66, 0.4))
	Sketch.draw_crate(self, Rect2(155.0, FLOOR_Y - 160.0, 80.0, 80.0), Color(0.86, 0.66, 0.4))
	Sketch.draw_ball(self, Vector2(195.0, FLOOR_Y - 188.0), 28.0, Color(0.95, 0.75, 0.3))
	# A drawn arc that seems to lead the ball into the bucket.
	var path: PackedVector2Array = PackedVector2Array()
	for i: int in 41:
		var t: float = i / 40.0
		path.append(Vector2(lerpf(250.0, 1050.0, t), 420.0 - sin(t * PI) * 330.0 + t * 60.0))
	for i: int in range(0, path.size() - 1, 2):
		draw_line(path[i], path[i + 1], Color(Sketch.INK, 0.35), 5.0, true)
