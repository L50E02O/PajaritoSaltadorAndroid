class_name TestGameReset
extends TestSuite
## Integration tests verifying complete state, difficulty, pool, and entity hygiene on restart.


func _init() -> void:
	suite_name = "TestGameReset"
	tier = "integration"


func run_all() -> void:
	_run_case("restart_after_high_difficulty_run_resets_all_subsystems", func() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 303
		var g := GameSimulation.new(360.0, 640.0, rng)
		g.start_game()

		# Simulate reaching difficulty level 2 (score 50), activating powers, and spawning obstacles
		for _i: int in range(50):
			var s: int = g.score_manager.add_point()
			g.difficulty_manager.update_for_score(s)
		g.obstacles.spawn_pipe()
		g.activate_invincibility()
		g.activate_speed_x2()
		g.destroy_nearest_pipe()
		g.trigger_game_over()

		assert_eq(g.difficulty_manager.difficulty_level, 2)
		assert_eq(g.state, GameSimulation.GameState.GAME_OVER)
		assert_eq(g.get_high_score(), 50)

		# Restart a fresh run
		g.start_game()
		assert_eq(g.state, GameSimulation.GameState.PLAYING)
		assert_eq(g.get_score(), 0)
		assert_eq(g.get_high_score(), 50, "High score must survive restart")
		assert_eq(g.difficulty_manager.difficulty_level, 0)
		assert_approx(g.difficulty_manager.pipe_spawn_interval, GameConstants.PIPE_SPAWN_INTERVAL_BASE)
		assert_approx(g.difficulty_manager.pipe_speed, g.difficulty_manager.base_pipe_speed)
		assert_approx(g.difficulty_manager.gravity, g.difficulty_manager.base_gravity)
		assert_true(g.obstacles.pipes.is_empty())
		assert_true(g.obstacles.collectibles.is_empty())
		assert_true(g.obstacles.pipe_tumble_animations.is_empty())
		assert_approx(g.background_scroll_x, 0.0)
		assert_false(g.player.is_dying)
		for p: PowerUpData in g.power_up_manager.all_power_ups:
			assert_true(p.is_ready())
	)
	_run_case("return_to_start_cleans_temporary_world_state", func() -> void:
		var g := GameSimulation.new(360.0, 640.0)
		g.start_game()
		g.obstacles.spawn_pipe()
		g.activate_invincibility()
		g.pause_game()
		g.return_to_start()
		assert_eq(g.state, GameSimulation.GameState.START)
		assert_true(g.obstacles.pipes.is_empty())
		assert_true(g.power_up_manager.invincibility.is_ready())
	)
