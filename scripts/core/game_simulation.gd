class_name GameSimulation
extends RefCounted
## Simulación pura del juego (equivalente a GameLogic.kt), desacoplada del SceneTree y de Android.

enum GameState {
	START,
	PLAYING,
	PAUSED,
	GAME_OVER
}

signal state_changed(new_state: GameState)
signal score_changed(new_score: int)
signal high_score_changed(new_high_score: int)
signal game_over_triggered(final_score: int)
signal pause_changed(is_paused: bool)
signal collectible_picked
signal power_up_state_changed

var viewport_width: float
var viewport_height: float
var state: GameState = GameState.START

var player: PlayerController
var obstacles: ObstacleManager
var collisions: CollisionManager
var power_up_manager: PowerUpManager
var score_manager: ScoreManager
var difficulty_manager: DifficultyManager

var background_scroll_x: float = 0.0


func _init(
	p_viewport_width: float = GameConstants.VIEWPORT_WIDTH,
	p_viewport_height: float = GameConstants.VIEWPORT_HEIGHT,
	p_rng: RandomNumberGenerator = null
) -> void:
	viewport_width = p_viewport_width
	viewport_height = p_viewport_height
	player = PlayerController.new(viewport_width, viewport_height)
	obstacles = ObstacleManager.new(viewport_width, viewport_height, p_rng)
	collisions = CollisionManager.new()
	power_up_manager = PowerUpManager.new()
	score_manager = ScoreManager.new()
	difficulty_manager = DifficultyManager.new(viewport_width, viewport_height)

	score_manager.score_changed.connect(func(s: int) -> void: score_changed.emit(s))
	score_manager.high_score_changed.connect(func(h: int) -> void: high_score_changed.emit(h))
	power_up_manager.power_state_changed.connect(func() -> void: power_up_state_changed.emit())


func get_speed_multiplier() -> float:
	return GameConstants.SPEED_POWER_MULTIPLIER if power_up_manager.speed_x2.is_active else 1.0


func get_score() -> int:
	return score_manager.score


func get_high_score() -> int:
	return score_manager.high_score


func set_high_score(value: int) -> void:
	score_manager.set_high_score(value)


func start_game() -> void:
	state = GameState.PLAYING
	player.reset()
	obstacles.reset()
	difficulty_manager.reset()
	power_up_manager.reset()
	background_scroll_x = 0.0
	score_manager.reset_score()
	state_changed.emit(state)


func pause_game() -> void:
	if state == GameState.PLAYING:
		state = GameState.PAUSED
		pause_changed.emit(true)
		state_changed.emit(state)


func resume_game() -> void:
	if state == GameState.PAUSED:
		state = GameState.PLAYING
		pause_changed.emit(false)
		state_changed.emit(state)


func return_to_start() -> void:
	state = GameState.START
	player.reset()
	obstacles.reset()
	difficulty_manager.reset()
	power_up_manager.reset()
	background_scroll_x = 0.0
	state_changed.emit(state)


func trigger_game_over() -> void:
	if state == GameState.GAME_OVER:
		return
	state = GameState.GAME_OVER
	score_manager.commit_high_score()
	game_over_triggered.emit(score_manager.score)
	state_changed.emit(state)


func update(delta_time: float, should_jump: bool = false) -> void:
	var dt: float = clampf(delta_time, 0.0, GameConstants.MAX_DELTA_TIME)
	if dt <= 0.0:
		return

	# Las tuberías rotas continúan su caída incluso en pausa/game over (fiel a GameLogic.kt)
	obstacles.update_tumble_animations(dt)

	if state != GameState.PLAYING:
		return

	var effective_delta: float = dt * get_speed_multiplier()

	var hit_floor: bool = player.update(
		dt,
		should_jump,
		difficulty_manager.gravity,
		difficulty_manager.jump_force,
		difficulty_manager.max_velocity
	)
	if hit_floor:
		trigger_game_over()
		return

	var points: int = obstacles.update_pipes(
		effective_delta,
		difficulty_manager.pipe_speed,
		difficulty_manager.pipe_spawn_interval,
		player.bird.x
	)
	for _i: int in range(points):
		var new_score: int = score_manager.add_point()
		difficulty_manager.update_for_score(new_score)

	obstacles.update_collectibles(effective_delta, difficulty_manager.pipe_speed)
	power_up_manager.update(effective_delta)
	background_scroll_x += difficulty_manager.pipe_speed * effective_delta * 0.3

	# Colisiones con tuberías
	if collisions.check_pipe_collision(
		player.bird,
		obstacles.pipes,
		power_up_manager.invincibility.is_active,
		player.is_dying
	):
		player.start_death()
		trigger_game_over()
		return

	# Colisiones con coleccionables
	var picked: int = collisions.collect_colliding_items(player.bird, obstacles.collectibles)
	for _p: int in range(picked):
		power_up_manager.reduce_all_cooldowns(GameConstants.COLLECTIBLE_COOLDOWN_REDUCTION)
		collectible_picked.emit()


func activate_invincibility() -> bool:
	if state != GameState.PLAYING:
		return false
	return power_up_manager.activate(power_up_manager.invincibility)


func activate_speed_x2() -> bool:
	if state != GameState.PLAYING:
		return false
	return power_up_manager.activate(power_up_manager.speed_x2)


func destroy_nearest_pipe() -> bool:
	if state != GameState.PLAYING:
		return false
	var nearest: PipeData = obstacles.find_nearest_pipe_ahead(player.bird.x)
	if nearest == null:
		return false
	if not power_up_manager.activate(power_up_manager.break_pipe):
		return false
	return obstacles.destroy_pair(nearest.pair_id, difficulty_manager.pipe_speed)
