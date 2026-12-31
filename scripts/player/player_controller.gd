class_name PlayerController
extends RefCounted
## Controla física, salto, rotación, animación de alas y límites del personaje.

var viewport_width: float
var viewport_height: float
var bird: PhysicsHelper.BirdState
var wing_phase: float = 0.0
var is_dying: bool = false
var death_animation_time: float = 0.0


func _init(
	p_viewport_width: float = GameConstants.VIEWPORT_WIDTH,
	p_viewport_height: float = GameConstants.VIEWPORT_HEIGHT
) -> void:
	viewport_width = p_viewport_width
	viewport_height = p_viewport_height
	bird = PhysicsHelper.BirdState.new(
		viewport_width * GameConstants.BIRD_START_X_FACTOR,
		viewport_height * 0.5,
		viewport_width * GameConstants.BIRD_WIDTH_FACTOR,
		viewport_width * GameConstants.BIRD_HEIGHT_FACTOR,
		0.0,
		0.0
	)


func reset() -> void:
	bird.x = viewport_width * GameConstants.BIRD_START_X_FACTOR
	bird.y = viewport_height * 0.5
	bird.velocity = 0.0
	bird.rotation = 0.0
	wing_phase = 0.0
	is_dying = false
	death_animation_time = 0.0


func start_death() -> void:
	if is_dying:
		return
	is_dying = true
	death_animation_time = 0.0
	bird.velocity = maxf(bird.velocity, 200.0)


## Actualiza física del pájaro. Retorna true si tocó el límite inferior (Game Over).
func update(
	delta_time: float,
	should_jump: bool,
	gravity: float,
	jump_force: float,
	max_velocity: float
) -> bool:
	if delta_time < 0.0:
		return false

	if is_dying:
		death_animation_time += delta_time
		PhysicsHelper.apply_gravity(bird, gravity * 1.5, delta_time)
		PhysicsHelper.clamp_velocity(bird, max_velocity * 1.5)
		bird.y += bird.velocity * delta_time
		var death_lerp: float = 1.0 - pow(0.85, delta_time * 60.0)
		bird.rotation += (PI - bird.rotation) * death_lerp
		if bird.y + bird.height > viewport_height:
			bird.y = viewport_height - bird.height
		return false

	if should_jump:
		PhysicsHelper.apply_jump(bird, jump_force)
		wing_phase = 0.0

	PhysicsHelper.apply_gravity(bird, gravity, delta_time)
	PhysicsHelper.clamp_velocity(bird, max_velocity)
	bird.y += bird.velocity * delta_time

	# Rotación suave independiente de la tasa de refresco (equivalente a 0.1 @ 60 FPS)
	var target_rotation: float = minf(bird.velocity * 0.002, PI * 0.5)
	var rot_lerp: float = 1.0 - pow(0.9, delta_time * 60.0)
	bird.rotation += (target_rotation - bird.rotation) * rot_lerp

	var wing_speed: float = 15.0 if bird.velocity < 0.0 else 8.0
	wing_phase = fmod(wing_phase + delta_time * wing_speed, TAU)

	# Límite superior (no letal)
	if bird.y < 0.0:
		bird.y = 0.0
		bird.velocity = 0.0

	# Límite inferior (letal incluso con invencibilidad, fiel al original)
	if bird.y + bird.height > viewport_height:
		bird.y = viewport_height - bird.height
		start_death()
		return true

	return false
