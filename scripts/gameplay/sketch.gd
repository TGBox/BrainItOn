class_name Sketch
extends RefCounted

## Shared drawing helpers and colors of the notebook look.

const INK: Color = Color(0.16, 0.2, 0.32)
const OUTLINE_WIDTH: float = 3.0
const HATCH_SPACING: float = 14.0


## Outlined box with a crayon hatching; the outline stays inside of the rectangle.
static func draw_box(canvas: CanvasItem, rect: Rect2, color: Color, corner_radius: int = 5) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(corner_radius)
	canvas.draw_style_box(box, rect)
	draw_hatching(canvas, rect.grow(-OUTLINE_WIDTH), Color(color.darkened(0.35), 0.35), HATCH_SPACING, 2.0)
	box = box.duplicate() as StyleBoxFlat
	box.draw_center = false
	box.border_color = INK
	box.set_border_width_all(int(OUTLINE_WIDTH))
	canvas.draw_style_box(box, rect)


## Diagonal lines from the lower left to the upper right.
static func draw_hatching(canvas: CanvasItem, rect: Rect2, color: Color, spacing: float, width: float) -> void:
	var lines: PackedVector2Array = PackedVector2Array()
	var offset: float = spacing
	while offset < rect.size.x + rect.size.y:
		lines.append(rect.position + Vector2(minf(offset, rect.size.x), maxf(offset - rect.size.x, 0.0)))
		lines.append(rect.position + Vector2(maxf(offset - rect.size.y, 0.0), minf(offset, rect.size.y)))
		offset += spacing
	if not lines.is_empty():
		canvas.draw_multiline(lines, color, width)


static func draw_outlined_polygon(canvas: CanvasItem, points: PackedVector2Array, color: Color) -> void:
	canvas.draw_colored_polygon(points, color)
	var outline: PackedVector2Array = points.duplicate()
	outline.append(points[0])
	outline.append(points[1])
	canvas.draw_polyline(outline, INK, OUTLINE_WIDTH, true)


## Ball with a face that shows its rotation.
static func draw_ball(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	canvas.draw_circle(center, radius, INK, true, -1.0, true)
	canvas.draw_circle(center, radius - OUTLINE_WIDTH, color, true, -1.0, true)
	canvas.draw_arc(center, radius * 0.7, PI * 1.1, PI * 1.45, 8, Color(1.0, 1.0, 1.0, 0.6), radius * 0.14, true)
	for side: float in [-1.0, 1.0]:
		canvas.draw_circle(center + Vector2(side * 0.3, -0.12) * radius, radius * 0.12, INK, true, -1.0, true)
	canvas.draw_arc(center + Vector2(0.0, radius * 0.08), radius * 0.38, PI * 0.15, PI * 0.85, 10, INK, radius * 0.11, true)


static func draw_crate(canvas: CanvasItem, rect: Rect2, color: Color) -> void:
	draw_box(canvas, rect, color, 3)
	var inner: Rect2 = rect.grow(-minf(9.0, minf(rect.size.x, rect.size.y) * 0.25))
	var dark: Color = color.darkened(0.45)
	canvas.draw_line(inner.position, inner.end, dark, OUTLINE_WIDTH, true)
	canvas.draw_rect(inner, dark, false, 2.0)


## Open container with thick walls; the origin is the middle of its bottom edge.
static func draw_bucket(canvas: CanvasItem, origin: Vector2, color: Color) -> void:
	var outline: PackedVector2Array = [
		Vector2(-76.0, -100.0), Vector2(-60.0, -100.0), Vector2(-60.0, -16.0), Vector2(60.0, -16.0),
		Vector2(60.0, -100.0), Vector2(76.0, -100.0), Vector2(76.0, 0.0), Vector2(-76.0, 0.0),
	]
	draw_outlined_polygon(canvas, Transform2D(0.0, origin) * outline, color)
