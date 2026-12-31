class_name ImpactSound
extends Node

## Child of a rigid body that makes its hard landings audible.

const MIN_CHANGE: float = 90.0
const LOUDEST_CHANGE: float = 700.0
const PAUSE_SECONDS: float = 0.09

var _body: RigidBody2D
var _last_velocity: Vector2 = Vector2.ZERO
var _pause: float = 0.0


static func attach(body: RigidBody2D) -> void:
	var sound: ImpactSound = ImpactSound.new()
	sound._body = body
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.body_entered.connect(sound._on_body_entered)
	body.add_child(sound)


func _physics_process(delta: float) -> void:
	_last_velocity = _body.linear_velocity
	_pause = maxf(_pause - delta, 0.0)


func _on_body_entered(other: Node) -> void:
	var change: float = (_body.linear_velocity - _last_velocity).length()
	if change < MIN_CHANGE or _pause > 0.0:
		return
	_pause = PAUSE_SECONDS
	var volume: float = clampf(change / LOUDEST_CHANGE, 0.12, 1.0)
	if other is Block and (other as Block).surface == Block.Surface.BOUNCY:
		SoundBoard.play(&"boing", volume)
	else:
		# Heavy bodies sound deeper.
		SoundBoard.play(&"hit", volume, clampf(1.5 - 0.12 * _body.mass, 0.65, 1.5))
