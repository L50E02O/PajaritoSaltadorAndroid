class_name PhysicsHelper
extends RefCounted
## Motor de física básico equivalente a Physics.kt del proyecto Android.


class BirdState extends RefCounted:
	var x: float
	var y: float
	var width: float
	var height: float
	var velocity: float
	var rotation: float

	func _init(
		p_x: float = 0.0,
		p_y: float = 0.0,
		p_width: float = 36.0,
		p_height: float = 27.0,
		p_velocity: float = 0.0,
		p_rotation: float = 0.0
	) -> void:
		x = p_x
		y = p_y
		width = p_width
		height = p_height
		velocity = p_velocity
		rotation = p_rotation


static func apply_gravity(obj: BirdState, gravity: float, delta_time: float) -> void:
	if delta_time < 0.0:
		return
	obj.velocity += gravity * delta_time


static func apply_jump(obj: BirdState, jump_force: float) -> void:
	obj.velocity = -jump_force


static func clamp_velocity(obj: BirdState, max_velocity: float) -> void:
	var limit: float = maxf(0.0, max_velocity)
	obj.velocity = clampf(obj.velocity, -limit, limit)
