class_name DifficultyManager
extends RefCounted
## Gestiona la progresión de dificultad cada 25 puntos equivalente a GameLogic.increaseDifficulty().

var viewport_width: float
var viewport_height: float

var base_gravity: float
var base_jump_force: float
var base_max_velocity: float
var base_pipe_speed: float

var difficulty_level: int = 0
var gravity: float
var jump_force: float
var max_velocity: float
var pipe_speed: float
var pipe_spawn_interval: float = GameConstants.PIPE_SPAWN_INTERVAL_BASE


func _init(
	p_viewport_width: float = GameConstants.VIEWPORT_WIDTH,
	p_viewport_height: float = GameConstants.VIEWPORT_HEIGHT
) -> void:
	viewport_width = p_viewport_width
	viewport_height = p_viewport_height
	base_gravity = viewport_height * GameConstants.GRAVITY_FACTOR
	base_jump_force = viewport_height * GameConstants.JUMP_FORCE_FACTOR
	base_max_velocity = viewport_height * GameConstants.MAX_VELOCITY_FACTOR
	base_pipe_speed = viewport_width * GameConstants.PIPE_SPEED_FACTOR
	reset()


func reset() -> void:
	difficulty_level = 0
	gravity = base_gravity
	jump_force = base_jump_force
	max_velocity = base_max_velocity
	pipe_speed = base_pipe_speed
	pipe_spawn_interval = GameConstants.PIPE_SPAWN_INTERVAL_BASE


func update_for_score(score: int) -> bool:
	var new_level: int = int(score / GameConstants.DIFFICULTY_SCORE_STEP)
	if new_level > difficulty_level:
		difficulty_level = new_level
		_apply_level()
		return true
	return false


func _apply_level() -> void:
	gravity = base_gravity * (1.0 + float(difficulty_level) * GameConstants.DIFFICULTY_GRAVITY_STEP)
	pipe_speed = base_pipe_speed * (1.0 + float(difficulty_level) * GameConstants.DIFFICULTY_SPEED_STEP)
	pipe_spawn_interval = maxf(
		GameConstants.PIPE_SPAWN_INTERVAL_MIN,
		GameConstants.PIPE_SPAWN_INTERVAL_BASE / (1.0 + float(difficulty_level) * GameConstants.DIFFICULTY_SPAWN_STEP)
	)
