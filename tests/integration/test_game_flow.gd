class_name TestGameFlow
extends TestSuite
## Integration tests: Player + Obstacles + Collisions + Score + PowerUps + Collectibles.


func _init() -> void:
	suite_name = "TestGameFlow"
	tier = "integration"


func _new_game(seed_val: int = 2026) -> GameSimulation:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	return GameSimulation.new(360.0, 640.0, rng)


func run_all() -> void:
	_run_case("pipe_collision_triggers_game_over_without_invincibility", func() -> void:
		var g := _new_game()
		g.start_game()
		g.obstacles.pipes.append(PipeData.new(g.player.bird.x, 0.0, 54.0, 640.0, false, 10))
		g.update(0.016, true)
		assert_eq(g.state, GameSimulation.GameState.GAME_OVER)
		assert_true(g.player.is_dying)
	)
	_run_case("invincibility_bypasses_pipes_and_still_awards_score_but_floor_is_lethal", func() -> void:
		var g := _new_game()
		g.start_game()
		assert_true(g.activate_invincibility())
		# Place a pipe pair overlapping bird, then move past bird to verify score
		g.obstacles.pipes.append(PipeData.new(g.player.bird.x, 0.0, 54.0, 300.0, false, 1))
		g.obstacles.pipes.append(PipeData.new(g.player.bird.x, 300.0, 54.0, 340.0, false, 1))
		g.update(0.016, true)
		assert_eq(g.state, GameSimulation.GameState.PLAYING)
		for p: PipeData in g.obstacles.pipes:
			p.x = 0.0
		g.update(0.016, true)
		assert_eq(g.get_score(), 1)
		# Floor must still kill even while invincible
		g.player.bird.y = 635.0
		g.player.bird.velocity = 300.0
		g.update(0.05, false)
		assert_eq(g.state, GameSimulation.GameState.GAME_OVER)
	)
	_run_case("break_pipe_removes_nearest_pair_spawns_tumble_and_does_not_award_score", func() -> void:
		var g := _new_game()
		g.start_game()
		assert_false(g.destroy_nearest_pipe(), "No pipes ahead should not consume cooldown")
		assert_true(g.power_up_manager.break_pipe.is_ready())
		g.obstacles.spawn_pipe()
		assert_eq(g.obstacles.pipes.size(), 2)
		assert_true(g.destroy_nearest_pipe())
		assert_eq(g.obstacles.pipes.size(), 0)
		assert_eq(g.obstacles.pipe_tumble_animations.size(), 1)
		assert_true(g.power_up_manager.break_pipe.is_on_cooldown())
		assert_eq(g.get_score(), 0)
	)
	_run_case("collectible_pickup_emits_signal_and_reduces_active_cooldowns", func() -> void:
		var g := _new_game()
		g.start_game()
		g.power_up_manager.activate(g.power_up_manager.break_pipe)
		var c := CollectibleData.new(
			g.player.bird.x + g.player.bird.width * 0.5,
			g.player.bird.y + g.player.bird.height * 0.5,
			10.8
		)
		g.obstacles.collectibles.append(c)
		var picked: Array[int] = [0]
		g.collectible_picked.connect(func() -> void: picked[0] += 1)
		g.update(0.016, true)
		assert_eq(picked[0], 1)
		assert_true(c.collected)
		assert_true(g.power_up_manager.break_pipe.cooldown_timer < 22.0)
	)
	_run_case("speed_x2_accelerates_pipe_scroll_and_powerup_timers", func() -> void:
		var g_norm := _new_game(555)
		var g_fast := _new_game(555)
		g_norm.start_game()
		g_fast.start_game()
		g_norm.obstacles.spawn_pipe()
		g_fast.obstacles.spawn_pipe()
		g_fast.activate_speed_x2()
		g_norm.update(0.05, true)
		g_fast.update(0.05, true)
		assert_true(g_fast.obstacles.pipes[0].x < g_norm.obstacles.pipes[0].x)
		assert_approx(g_fast.power_up_manager.speed_x2.active_timer, 30.0 - 0.05 * 1.50, 0.001)
	)
