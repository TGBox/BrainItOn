@tool
extends Node2D

## Draws the container as one piece; its collision blocks stay invisible.

@export var color: Color = Color(0.4, 0.72, 0.5)


func _draw() -> void:
	Sketch.draw_bucket(self, Vector2.ZERO, color)
