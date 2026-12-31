class_name CooldownArc
extends Control
## Arco circular de progreso para duración activa (dorado) o cooldown (gris), equivalente a CooldownArcView.kt.

var fraction: float = 0.0
var is_active_mode: bool = false


func set_progress(p_fraction: float, p_is_active: bool) -> void:
	var clamped: float = clampf(p_fraction, 0.0, 1.0)
	if not is_equal_approx(clamped, fraction) or p_is_active != is_active_mode:
		fraction = clamped
		is_active_mode = p_is_active
		queue_redraw()


func _draw() -> void:
	if fraction <= 0.0:
		return
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5 - 4.0
	if radius <= 2.0:
		return

	# Pista translúcida completa
	draw_arc(center, radius, 0.0, TAU, 48, GameConstants.COLOR_ARC_TRACK, 4.0, true)

	# Arco horario desde -90 grados
	var start_angle: float = -PI * 0.5
	var end_angle: float = start_angle + TAU * fraction
	var arc_color: Color = GameConstants.COLOR_ARC_ACTIVE if is_active_mode else GameConstants.COLOR_ARC_COOLDOWN
	draw_arc(center, radius, start_angle, end_angle, 48, arc_color, 4.0, true)
