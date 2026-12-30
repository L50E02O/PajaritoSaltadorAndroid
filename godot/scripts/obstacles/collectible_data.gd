class_name CollectibleData
extends RefCounted
## Modelo de datos de un coleccionable reductor de cooldown (compatible con pooling).

var x: float = 0.0
var y: float = 0.0
var radius: float = 10.8
var collected: bool = false
var animation_phase: float = 0.0


func _init(
	p_x: float = 0.0,
	p_y: float = 0.0,
	p_radius: float = 10.8,
	p_collected: bool = false,
	p_animation_phase: float = 0.0
) -> void:
	configure(p_x, p_y, p_radius, p_collected, p_animation_phase)


func configure(
	p_x: float,
	p_y: float,
	p_radius: float,
	p_collected: bool = false,
	p_animation_phase: float = 0.0
) -> void:
	x = p_x
	y = p_y
	radius = p_radius
	collected = p_collected
	animation_phase = p_animation_phase
