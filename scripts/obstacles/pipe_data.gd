class_name PipeData
extends RefCounted
## Modelo de datos de una tubería reutilizable (compatible con pooling).

var x: float = 0.0
var y: float = 0.0
var width: float = 54.0
var height: float = 200.0
var passed: bool = false
var pair_id: int = 0


func _init(
	p_x: float = 0.0,
	p_y: float = 0.0,
	p_width: float = 54.0,
	p_height: float = 200.0,
	p_passed: bool = false,
	p_pair_id: int = 0
) -> void:
	configure(p_x, p_y, p_width, p_height, p_passed, p_pair_id)


func configure(
	p_x: float,
	p_y: float,
	p_width: float,
	p_height: float,
	p_passed: bool,
	p_pair_id: int
) -> void:
	x = p_x
	y = p_y
	width = p_width
	height = p_height
	passed = p_passed
	pair_id = p_pair_id


func is_top_pipe() -> bool:
	return y == 0.0
