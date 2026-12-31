class_name TestGameLogic
extends TestSuite
## Unit tests for GameSimulation state machine, obstacle invariants, and seeded RNG determinism.


func _init() -> void:
	suite_name = "TestGameLogic"
	tier = "unit"


func _new_game(seed_val: int = 12345) -> GameSimulation:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	return GameSimulation.new(360.0, 640.0, rng)


func _step(game: GameSimulation, seconds: float, jump: bool = false) -> void:
	var dt: float = 1.0 / 60.0
	var steps: int = int(ceil(seconds / dt))
	for _i: int in range(steps):
		game.update(dt, jump)


func run_all() -> void:
	_run_case("initial_state_and_empty_world", func() -> void:
		var g := _new_game()
		assert_eq(g.state, GameSimulation.GameState.START)
		assert_eq(g.get_score(), 0)
		assert_true(g.obstacles.pipes.is_empty())
		assert_true(g.obstacles.collectibles.is_empty())
	)
	_run_case("invalid_state_transitions_are_guarded", func() -> void:
		var g := _new_game()
		g.pause_game()
		assert_eq(g.state, GameSimulation.GameState.START)
		g.resume_game()
		assert_eq(g.state, GameSimulation.GameState.START)
		assert_false(g.activate_invincibility(), "Powerups blocked in START")
		assert_false(g.activate_speed_x2(), "Powerups blocked in START")
		assert_false(g.destroy_nearest_pipe(), "Powerups blocked in START")
		g.start_game()
		g.resume_game()
		assert_eq(g.state, GameSimulation.GameState.PLAYING)
		g.pause_game()
		assert_false(g.activate_invincibility(), "Powerups blocked in PAUSED")
	)
	_run_case("duplicate_game_over_emits_signal_only_once", func() -> void:
		var g := _new_game()
		var over_count: Array[int] = [0]
		g.game_over_triggered.connect(func(_s: int) -> void: over_count[0] += 1)
		g.start_game()
		g.trigger_game_over()
		g.trigger_game_over()
		assert_eq(over_count[0], 1)
		assert_eq(g.state, GameSimulation.GameState.GAME_OVER)
	)
	_run_case("pipes_spawn_in_pairs_with_valid_gap_and_bounds", func() -> void:
		var g := _new_game(777)
		g.start_game()
		_step(g, 1.6, true)
		assert_eq(g.obstacles.pipes.size(), 2)
		var top_p: PipeData = g.obstacles.pipes[0]
		var bot_p: PipeData = g.obstacles.pipes[1]
		assert_eq(top_p.pair_id, bot_p.pair_id)
		assert_true(top_p.is_top_pipe())
		assert_false(bot_p.is_top_pipe())
		assert_approx(bot_p.y - top_p.height, 160.0, 0.01)
		assert_true(top_p.height >= 96.0 and top_p.height <= 384.0)
	)
	_run_case("paused_state_freezes_pipes_score_and_powerups", func() -> void:
		var g := _new_game()
		g.start_game()
		g.activate_invincibility()
		_step(g, 1.6, true)
		var pipe_x: float = g.obstacles.pipes[0].x
		var timer_before: float = g.power_up_manager.invincibility.active_timer
		var score_before: int = g.get_score()
		g.pause_game()
		_step(g, 2.0, false)
		assert_approx(g.obstacles.pipes[0].x, pipe_x)
		assert_approx(g.power_up_manager.invincibility.active_timer, timer_before)
		assert_eq(g.get_score(), score_before)
	)
	_run_case("seeded_rng_produces_bit_identical_runs", func() -> void:
		var g1 := _new_game(98765)
		var g2 := _new_game(98765)
		g1.start_game()
		g2.start_game()
		_step(g1, 3.2, true)
		_step(g2, 3.2, true)
		assert_eq(g1.obstacles.pipes.size(), g2.obstacles.pipes.size())
		for i: int in range(g1.obstacles.pipes.size()):
			assert_approx(g1.obstacles.pipes[i].x, g2.obstacles.pipes[i].x, 0.0001)
			assert_approx(g1.obstacles.pipes[i].height, g2.obstacles.pipes[i].height, 0.0001)
		assert_eq(g1.obstacles.collectibles.size(), g2.obstacles.collectibles.size())
	)
	_run_case("background_scroll_is_monotonic", func() -> void:
		var g := _new_game()
		g.start_game()
		var prev: float = g.background_scroll_x
		for _i: int in range(180):
			g.update(1.0 / 60.0, true)
			if g.state == GameSimulation.GameState.PLAYING:
				assert_true(g.background_scroll_x >= prev - 0.001)
				prev = g.background_scroll_x
	)
	_run_case("speed_multiplier_reflects_speed_power", func() -> void:
		var g := _new_game()
		g.start_game()
		assert_approx(g.get_speed_multiplier(), 1.0)
		assert_true(g.activate_speed_x2())
		assert_approx(g.get_speed_multiplier(), 1.50)
	)
