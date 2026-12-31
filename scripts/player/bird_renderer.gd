class_name BirdRenderer
extends Node2D
## Renderiza el pájaro, aleteo, rotación, estado de muerte y auras de superpoderes (fiel a GameView.drawBird).

var bird: PhysicsHelper.BirdState
var wing_phase: float = 0.0
var is_dying: bool = false
var death_animation_time: float = 0.0
var invincibility_active: bool = false
var speed_active: bool = false


func sync_state(
	p_bird: PhysicsHelper.BirdState,
	p_wing_phase: float,
	p_is_dying: bool,
	p_death_time: float,
	p_invincible: bool,
	p_speed: bool
) -> void:
	bird = p_bird
	wing_phase = p_wing_phase
	is_dying = p_is_dying
	death_animation_time = p_death_time
	invincibility_active = p_invincible
	speed_active = p_speed
	queue_redraw()


func _draw() -> void:
	if bird == null:
		return

	var center := Vector2(bird.x + bird.width * 0.5, bird.y + bird.height * 0.5)
	var body_radius: float = bird.width * 0.3

	# Aura de invencibilidad (dorada con anillo exterior)
	if invincibility_active and not is_dying:
		draw_circle(center, body_radius + bird.width * 0.35, Color(1.0, 215.0 / 255.0, 0.0, 0.28))
		draw_circle(center, body_radius + bird.width * 0.22, Color(1.0, 215.0 / 255.0, 0.0, 0.45))
		draw_arc(center, body_radius + bird.width * 0.25, 0.0, TAU, 36, GameConstants.COLOR_SHIELD, 3.0)

	# Aura de modo velocidad (naranja translúcido)
	if speed_active and not is_dying:
		draw_circle(center, body_radius + bird.width * 0.20, GameConstants.COLOR_SPEED_GLOW)

	# Transformación de cuerpo del pájaro (posición + rotación)
	draw_set_transform(center, bird.rotation, Vector2.ONE)

	# Cuerpo principal
	var body_color: Color = GameConstants.COLOR_BIRD_BODY_DYING if is_dying else GameConstants.COLOR_BIRD_BODY
	draw_circle(Vector2.ZERO, body_radius, body_color)
	draw_arc(Vector2.ZERO, body_radius, 0.0, TAU, 28, Color.BLACK, 1.5)

	# Ala animada
	var wing_angle: float = -0.3 + sin(wing_phase) * 0.5
	var wing_color: Color = GameConstants.COLOR_BIRD_WING_DYING if is_dying else GameConstants.COLOR_BIRD_WING
	var wing_origin := Vector2(-body_radius * 0.35, body_radius * 0.1)
	var wing_w: float = body_radius * 0.7
	var wing_h: float = body_radius * 0.42
	var cos_a: float = cos(wing_angle)
	var sin_a: float = sin(wing_angle)
	var wing_pts := PackedVector2Array()
	for i: int in range(12):
		var a: float = (TAU * float(i)) / 12.0
		var lx: float = cos(a) * wing_w
		var ly: float = sin(a) * wing_h
		wing_pts.append(wing_origin + Vector2(lx * cos_a - ly * sin_a, lx * sin_a + ly * cos_a))
	draw_polygon(wing_pts, PackedColorArray([wing_color]))

	# Pico triangular naranja
	var beak_color: Color = GameConstants.COLOR_BIRD_BEAK_DYING if is_dying else GameConstants.COLOR_BIRD_BEAK
	var beak := PackedVector2Array([
		Vector2(body_radius * 0.78, -body_radius * 0.25),
		Vector2(body_radius * 1.45, 0.0),
		Vector2(body_radius * 0.78, body_radius * 0.25),
	])
	draw_polygon(beak, PackedColorArray([beak_color]))

	# Ojo (normal o cerrado al morir)
	var eye_pos := Vector2(body_radius * 0.35, -body_radius * 0.25)
	if is_dying:
		draw_line(
			eye_pos + Vector2(-3.0, -2.0),
			eye_pos + Vector2(3.0, 2.0),
			Color.BLACK,
			2.0
		)
		draw_line(
			eye_pos + Vector2(3.0, -2.0),
			eye_pos + Vector2(-3.0, 2.0),
			Color.BLACK,
			2.0
		)
		if int(death_animation_time * 10.0) % 2 == 0:
			draw_circle(Vector2.ZERO, body_radius * 1.15, GameConstants.COLOR_DEATH_FLASH)
	else:
		draw_circle(eye_pos, body_radius * 0.26, Color.WHITE)
		draw_circle(eye_pos + Vector2(1.0, 0.0), body_radius * 0.14, Color.BLACK)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
