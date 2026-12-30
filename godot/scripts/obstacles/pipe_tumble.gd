class_name PipeTumble
extends RefCounted
## Animación física de las piezas de tubería al usar el poder Romper Tubería.


class Piece extends RefCounted:
	var x: float
	var y: float
	var width: float
	var height: float
	var is_top_pipe: bool
	var vel_x: float
	var vel_y: float
	var rotation_deg: float = 0.0
	var rot_vel_deg_per_sec: float = 0.0

	func _init(
		p_x: float,
		p_y: float,
		p_width: float,
		p_height: float,
		p_is_top: bool,
		p_vel_x: float,
		p_vel_y: float,
		p_rot_vel: float
	) -> void:
		x = p_x
		y = p_y
		width = p_width
		height = p_height
		is_top_pipe = p_is_top
		vel_x = p_vel_x
		vel_y = p_vel_y
		rot_vel_deg_per_sec = p_rot_vel


class Pair extends RefCounted:
	var top: Piece
	var bottom: Piece
	var age: float = 0.0

	func _init(p_top: Piece, p_bottom: Piece) -> void:
		top = p_top
		bottom = p_bottom
