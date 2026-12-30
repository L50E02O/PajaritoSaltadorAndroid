class_name TestScoreAndDifficulty
extends TestSuite
## Unit tests for ScoreManager, DifficultyManager, and single-point pipe scoring.


func _init() -> void:
	suite_name = "TestScoreAndDifficulty"
	tier = "unit"


func run_all() -> void:
	_run_case("score_manager_increments_and_emits_signal", func() -> void:
		var sm := ScoreManager.new()
		var events: Array[int] = []
		sm.score_changed.connect(func(s: int) -> void: events.append(s))
		sm.reset_score()
		assert_eq(sm.add_point(), 1)
		assert_eq(sm.add_point(), 2)
		assert_eq(events, [0, 1, 2])
	)
	_run_case("score_manager_commits_high_score_only_when_strictly_greater", func() -> void:
		var sm := ScoreManager.new()
		sm.set_high_score(10)
		for _i: int in range(5):
			sm.add_point()
		assert_false(sm.commit_high_score())
		assert_eq(sm.high_score, 10)
		for _j: int in range(6):
			sm.add_point()
		assert_true(sm.commit_high_score())
		assert_eq(sm.high_score, 11)
	)
	_run_case("pipe_pair_awards_exactly_one_point_not_two", func() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 42
		var om := ObstacleManager.new(360.0, 640.0, rng)
		om.spawn_pipe()
		# Move pipes right behind bird.x = 72
		for p: PipeData in om.pipes:
			p.x = 10.0
		var earned_first: int = om.update_pipes(0.016, 135.0, 10.0, 72.0)
		var earned_second: int = om.update_pipes(0.016, 135.0, 10.0, 72.0)
		assert_eq(earned_first, 1, "Passing a pipe pair must award exactly 1 point")
		assert_eq(earned_second, 0, "Already-passed pipe pair must never double-count")
	)
	_run_case("difficulty_scales_at_every_25_point_threshold", func() -> void:
		var dm := DifficultyManager.new(360.0, 640.0)
		assert_false(dm.update_for_score(24))
		assert_eq(dm.difficulty_level, 0)
		assert_true(dm.update_for_score(25))
		assert_eq(dm.difficulty_level, 1)
		assert_approx(dm.gravity, dm.base_gravity * 1.1, 0.1)
		assert_approx(dm.pipe_speed, dm.base_pipe_speed * 1.15, 0.1)
		assert_approx(dm.pipe_spawn_interval, 1.5 / 1.1, 0.01)
		assert_true(dm.update_for_score(50))
		assert_eq(dm.difficulty_level, 2)
		assert_approx(dm.pipe_speed, dm.base_pipe_speed * 1.30, 0.1)
	)
	_run_case("difficulty_spawn_interval_respects_floor_and_resets", func() -> void:
		var dm := DifficultyManager.new(360.0, 640.0)
		dm.update_for_score(300)
		assert_approx(dm.pipe_spawn_interval, GameConstants.PIPE_SPAWN_INTERVAL_MIN, 0.001)
		dm.reset()
		assert_eq(dm.difficulty_level, 0)
		assert_approx(dm.gravity, dm.base_gravity, 0.001)
		assert_approx(dm.pipe_speed, dm.base_pipe_speed, 0.001)
		assert_approx(dm.pipe_spawn_interval, GameConstants.PIPE_SPAWN_INTERVAL_BASE, 0.001)
	)
