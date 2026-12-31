class_name Confetti
extends CPUParticles2D

## Burst of colored paper scraps for a solved level.

const COLORS: Array[Color] = [
	Color(0.9, 0.36, 0.22), Color(0.95, 0.7, 0.15), Color(0.4, 0.72, 0.5), Color(0.33, 0.45, 0.75), Color(0.95, 0.55, 0.7),
]


func _ready() -> void:
	emitting = false
	one_shot = true
	explosiveness = 0.9
	amount = 90
	lifetime = 2.6
	direction = Vector2.UP
	spread = 70.0
	gravity = Vector2(0.0, 620.0)
	initial_velocity_min = 260.0
	initial_velocity_max = 720.0
	angular_velocity_min = -360.0
	angular_velocity_max = 360.0
	angle_max = 360.0
	scale_amount_min = 6.0
	scale_amount_max = 13.0
	var ramp: Gradient = Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array(range(COLORS.size()).map(func(i: int) -> float: return float(i) / COLORS.size()))
	ramp.colors = PackedColorArray(COLORS)
	color_initial_ramp = ramp


func burst() -> void:
	restart()
	emitting = true
