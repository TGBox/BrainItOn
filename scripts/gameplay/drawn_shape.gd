class_name DrawnShape
extends RigidBody2D

## Rigid body built from drawn lines; more covered area makes it heavier.

const LINE_RADIUS: float = 6.0
## How far a filling line may slip over the outline and still be free.
const FILL_MARGIN: float = 10.0
const MASS_PER_SQUARE_PIXEL: float = 0.00085
const MIN_MASS: float = 0.2
const LINE_COLOR: Color = Sketch.INK
const CORE_COLOR: Color = Color(0.33, 0.45, 0.75)
const CORE_WIDTH: float = 5.0
const GROUP: StringName = &"drawn_shapes"

var _ink: InkGrid = InkGrid.new()
var _lines: Array[PackedVector2Array] = []


static func create(points: PackedVector2Array) -> DrawnShape:
	var shape: DrawnShape = DrawnShape.new()
	var bounds: Rect2 = Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		bounds = bounds.expand(point)
	shape.position = bounds.get_center()
	shape.physics_material_override = PhysicsMaterial.new()
	shape.physics_material_override.friction = 0.6
	shape.center_of_mass_mode = RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM
	shape.add_to_group(GROUP)
	shape._add_line(Transform2D(0.0, -shape.position) * points)
	shape._update_mass()
	return shape


static func create_line(points: PackedVector2Array, color: Color) -> Line2D:
	var line: Line2D = Line2D.new()
	line.points = points
	line.width = LINE_RADIUS * 2.0
	line.default_color = color
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	return line


## True when the global line touches this shape or lies inside a closed part of it.
func is_joined_by(points: PackedVector2Array) -> bool:
	var local_points: PackedVector2Array = global_transform.affine_inverse() * points
	return _ink.touches(local_points, LINE_RADIUS) or _ink.encloses(local_points[0])


## True when the global line only fills or repaints this shape without extending it.
func is_filled_by(points: PackedVector2Array) -> bool:
	return _ink.covers(global_transform.affine_inverse() * points, FILL_MARGIN)


func add_stroke(points: PackedVector2Array) -> void:
	_add_line(global_transform.affine_inverse() * points)
	_update_mass()
	sleeping = false


## Takes over all lines of another shape, which is removed afterwards.
func absorb(other: DrawnShape) -> void:
	var to_local_space: Transform2D = global_transform.affine_inverse() * other.global_transform
	for line: PackedVector2Array in other._lines:
		_add_line(to_local_space * line)
	_update_mass()
	sleeping = false
	other.get_parent().remove_child(other)
	other.queue_free()


func _add_line(points: PackedVector2Array) -> void:
	_lines.append(points)
	for i: int in range(1, points.size()):
		# Lines inside an already filled area need no collision shape of their own.
		if _ink.stamp(PackedVector2Array([points[i - 1], points[i]]), LINE_RADIUS) > 0:
			_add_capsule(points[i - 1], points[i])
	# The light cores stay above the dark edges of all lines, so filled areas look like scribbles.
	add_child(create_line(points, LINE_COLOR))
	var core: Line2D = create_line(points, CORE_COLOR)
	core.width = CORE_WIDTH
	core.z_index = 1
	add_child(core)


func _add_capsule(from: Vector2, to: Vector2) -> void:
	var capsule: CapsuleShape2D = CapsuleShape2D.new()
	capsule.radius = LINE_RADIUS
	capsule.height = from.distance_to(to) + LINE_RADIUS * 2.0
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = capsule
	collision.position = (from + to) / 2.0
	collision.rotation = (to - from).angle() + PI / 2.0
	add_child(collision)


func _update_mass() -> void:
	mass = maxf(_ink.get_area() * MASS_PER_SQUARE_PIXEL, MIN_MASS)
	center_of_mass = _ink.get_centroid()
	inertia = mass * _ink.get_mean_square_radius()
