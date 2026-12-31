@tool
extends Block

## Block with a bullseye that has to be touched.


func _draw() -> void:
	super()
	var radius: float = minf(size.x, size.y) * 0.36
	for ring: int in 3:
		draw_circle(Vector2.ZERO, radius * (3 - ring) / 3.0, Color.WHITE if ring % 2 == 0 else Color(0.9, 0.36, 0.22), true, -1.0, true)
