class_name TestGameLogic
extends TestSuite
## Port de los 27 tests de GameLogicTest.kt + pruebas de puntuación, dificultad, colisiones y casos límite.


func _init() -> void:
	suite_name = "TestGameLogic"


func _new_game() -> GameSimulation:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	return GameSimulation.new(360.0, 640.0, rng)


func _step(game: GameSimulation, seconds: float, jump_every_frame: bool = false) -> void:
	var dt: float = 1.0 / 60.0
	var steps: int = int(ceil(seconds / dt))
	for _i: int in range(steps):
		game.update(dt, jump_every_frame)


func run_all() -> void:
	_run_case("initial_state_is_start", func() -> void:
		var g := _new_game()
		assert_eq(g.state, GameSimulation.GameState.START)
	)
	_run_case("initial_score_is_zero", func() -> void:
		var g := _new_game()
		assert_eq(g.get_score(), 0)
	)
	_run_case("initial_no_pipes_or_collectibles", func() -> void:
		var g := _new_game()
		assert_true(g.obstacles.pipes.is_empty())
		assert_true(g.obstacles.collectibles.is_empty())
	)
	_run_case("start_game_sets_playing", func() -> void:
		var g := _new_game()
		g.start_game()
		assert_eq(g.state, GameSimulation.GameState.PLAYING)
	)
	_run_case("start_game_resets_score", func() -> void:
		var g := _new_game()
		g.start_game()
		g.score_manager.add_point()
		g.start_game()
		assert_eq(g.get_score(), 0)
	)
	_run_case("start_game_clears_pipes_and_collectibles", func() -> void:
		var g := _new_game()
		g.start_game()
		_step(g, 2.0, true)
		assert_false(g.obstacles.pipes.is_empty())
		g.start_game()
		assert_true(g.obstacles.pipes.is_empty())
		assert_true(g.obstacles.collectibles.is_empty())
	)
	_run_case("start_game_resets_powers", func() -> void:
		var g := _new_game()
		g.start_game()
		g.power_up_manager.activate(g.power_up_manager.break_pipe)
		assert_true(g.power_up_manager.break_pipe.is_on_cooldown())
		g.start_game()
		assert_true(g.power_up_manager.break_pipe.is_ready())
	)
	_run_case("gravity_pulls_bird_down", func() -> void:
		var g := _new_game()
		g.start_game()
		var initial_y: float = g.player.bird.y
		g.update(0.05, false)
		g.update(0.05, false)
		assert_true(g.player.bird.y > initial_y)
	)
	_run_case("jump_pushes_bird_up", func() -> void:
		var g := _new_game()
		g.start_game()
		g.update(0.05, false)
		g.update(0.016, true)
		assert_true(g.player.bird.velocity < 0.0)
	)
	_run_case("ceiling_clamps_bird_y", func() -> void:
		var g := _new_game()
		g.start_game()
		for _i: int in range(30):
			g.update(0.016, true)
		assert_true(g.player.bird.y >= 0.0)
	)
	_run_case("background_scroll_monotonic", func() -> void:
		var g := _new_game()
		g.start_game()
		var prev: float = g.background_scroll_x
		for _i: int in range(200):
			g.update(1.0 / 60.0, true)
			if g.state == GameSimulation.GameState.PLAYING:
				assert_true(g.background_scroll_x >= prev - 0.001)
				prev = g.background_scroll_x
	)
	_run_case("spawns_pipes_after_interval", func() -> void:
		var g := _new_game()
		g.start_game()
		_step(g, 1.6, true)
		assert_false(g.obstacles.pipes.is_empty())
	)
	_run_case("pipes_spawn_in_pairs_with_same_pair_id", func() -> void:
		var g := _new_game()
		g.start_game()
		_step(g, 1.6, true)
		assert_eq(g.obstacles.pipes.size() % 2, 0)
		var first_id: int = g.obstacles.pipes[0].pair_id
		var count: int = 0
		for p: PipeData in g.obstacles.pipes:
			if p.pair_id == first_id:
				count += 1
		assert_eq(count, 2)
	)
	_run_case("pipes_move_left", func() -> void:
		var g := _new_game()
		g.start_game()
		_step(g, 1.6, true)
		var initial_x: float = g.obstacles.pipes[0].x
		g.update(1.0 / 60.0, true)
		assert_true(g.obstacles.pipes[0].x < initial_x)
	)
	_run_case("pause_and_resume_transitions", func() -> void:
		var g := _new_game()
		g.pause_game()
		assert_eq(g.state, GameSimulation.GameState.START)
		g.start_game()
		g.pause_game()
		assert_eq(g.state, GameSimulation.GameState.PAUSED)
		g.resume_game()
		assert_eq(g.state, GameSimulation.GameState.PLAYING)
	)
	_run_case("paused_freezes_pipes_and_powerups", func() -> void:
		var g := _new_game()
		g.start_game()
		g.activate_invincibility()
		_step(g, 1.6, true)
		var px: float = g.obstacles.pipes[0].x
		var timer_before: float = g.power_up_manager.invincibility.active_timer
		g.pause_game()
		_step(g, 1.0, false)
		assert_approx(g.obstacles.pipes[0].x, px)
		assert_approx(g.power_up_manager.invincibility.active_timer, timer_before)
	)
	_run_case("return_to_start_clears_world", func() -> void:
		var g := _new_game()
		g.start_game()
		_step(g, 1.6, true)
		g.return_to_start()
		assert_eq(g.state, GameSimulation.GameState.START)
		assert_true(g.obstacles.pipes.is_empty())
		assert_true(g.obstacles.collectibles.is_empty())
	)
	_run_case("destroy_nearest_pipe_removes_pair_and_triggers_cooldown", func() -> void:
		var g := _new_game()
		g.start_game()
		assert_false(g.destroy_nearest_pipe(), "No pipes ahead should return false without cooldown")
		assert_true(g.power_up_manager.break_pipe.is_ready())
		_step(g, 1.6, true)
		var before_count: int = g.obstacles.pipes.size()
		assert_true(g.destroy_nearest_pipe())
		assert_eq(g.obstacles.pipes.size(), before_count - 2)
		assert_true(g.power_up_manager.break_pipe.is_on_cooldown())
		assert_false(g.obstacles.pipe_tumble_animations.is_empty())
		assert_false(g.destroy_nearest_pipe())
	)
	_run_case("speed_multiplier_values", func() -> void:
		var g := _new_game()
		g.start_game()
		assert_approx(g.get_speed_multiplier(), 1.0)
		assert_true(g.activate_speed_x2())
		assert_approx(g.get_speed_multiplier(), 1.50)
	)
	_run_case("signals_pause_and_score", func() -> void:
		var g := _new_game()
		var pause_events: Array[bool] = []
		var score_events: Array[int] = []
		g.pause_changed.connect(func(p: bool) -> void: pause_events.append(p))
		g.score_changed.connect(func(s: int) -> void: score_events.append(s))
		g.start_game()
		g.pause_game()
		g.resume_game()
		assert_eq(pause_events, [true, false])
		assert_eq(score_events[0], 0)
	)
	_run_case("scoring_and_difficulty_progression_and_reset", func() -> void:
		var g := _new_game()
		g.start_game()
		for _i: int in range(25):
			var s: int = g.score_manager.add_point()
			g.difficulty_manager.update_for_score(s)
		assert_eq(g.difficulty_manager.difficulty_level, 1)
		assert_approx(g.difficulty_manager.gravity, g.difficulty_manager.base_gravity * 1.1, 0.1)
		assert_approx(g.difficulty_manager.pipe_speed, g.difficulty_manager.base_pipe_speed * 1.15, 0.1)
		assert_approx(g.difficulty_manager.pipe_spawn_interval, 1.5 / 1.1, 0.01)
		# Verifica corrección del bug de Android: start_game() resetea pipe_spawn_interval a 1.5
		g.start_game()
		assert_eq(g.difficulty_manager.difficulty_level, 0)
		assert_approx(g.difficulty_manager.pipe_spawn_interval, 1.5, 0.001)
	)
	_run_case("invincibility_bypasses_pipes_but_not_floor", func() -> void:
		var g := _new_game()
		g.start_game()
		g.activate_invincibility()
		# Colocar tubería exactamente sobre el pájaro
		g.obstacles.pipes.append(PipeData.new(g.player.bird.x, 0.0, 54.0, 640.0, false, 99))
		g.update(0.016, true)
		assert_eq(g.state, GameSimulation.GameState.PLAYING)
		# Caer al suelo sigue siendo letal con invencibilidad
		g.player.bird.y = 635.0
		g.player.bird.velocity = 300.0
		g.update(0.05, false)
		assert_eq(g.state, GameSimulation.GameState.GAME_OVER)
	)
	_run_case("collectible_pickup_reduces_cooldown_15_percent", func() -> void:
		var g := _new_game()
		g.start_game()
		g.power_up_manager.activate(g.power_up_manager.break_pipe)
		var c := CollectibleData.new(
			g.player.bird.x + g.player.bird.width * 0.5,
			g.player.bird.y + g.player.bird.height * 0.5,
			10.8
		)
		g.obstacles.collectibles.append(c)
		var picked_flag: Array[bool] = [false]
		g.collectible_picked.connect(func() -> void: picked_flag[0] = true)
		g.update(0.016, true)
		assert_true(picked_flag[0])
		assert_true(g.power_up_manager.break_pipe.cooldown_timer < 22.0)
	)
