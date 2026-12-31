class_name TestPlayer
extends TestSuite
## Unit tests for PlayerController (kinematics, bounds, death state, FPS-independent rotation).


func _init() -> void:
	suite_name = "TestPlayer"
	tier = "unit"


func run_all() -> void:
	_run_case("initial_dimensions_and_spawn_position", func() -> void:
		var pc := PlayerController.new(360.0, 640.0)
		assert_approx(pc.bird.x, 72.0)
		assert_approx(pc.bird.y, 320.0)
		assert_approx(pc.bird.width, 36.0)
		assert_approx(pc.bird.height, 27.0)
		assert_false(pc.is_dying)
	)
	_run_case("jump_applies_upward_impulse_and_resets_wing_phase", func() -> void:
		var pc := PlayerController.new(360.0, 640.0)
		pc.wing_phase = 2.5
		pc.update(0.016, true, 1068.8, 268.8, 428.8)
		assert_true(pc.bird.velocity < 0.0)
		assert_true(pc.wing_phase < 1.0)
	)
	_run_case("ceiling_clamps_position_and_zeroes_velocity", func() -> void:
		var pc := PlayerController.new(360.0, 640.0)
		pc.bird.y = 1.0
		var hit_floor: bool = pc.update(0.016, true, 1068.8, 268.8, 428.8)
		assert_false(hit_floor)
		assert_approx(pc.bird.y, 0.0)
		assert_approx(pc.bird.velocity, 0.0)
	)
	_run_case("floor_collision_triggers_death_and_returns_true", func() -> void:
		var pc := PlayerController.new(360.0, 640.0)
		pc.bird.y = 620.0
		pc.bird.velocity = 300.0
		var hit_floor: bool = pc.update(0.05, false, 1068.8, 268.8, 428.8)
		assert_true(hit_floor)
		assert_true(pc.is_dying)
		assert_approx(pc.bird.y, 640.0 - pc.bird.height)
	)
	_run_case("rotation_lerp_is_consistent_across_60hz_and_120hz", func() -> void:
		var pc60 := PlayerController.new(360.0, 640.0)
		var pc120 := PlayerController.new(360.0, 640.0)
		pc60.bird.velocity = 300.0
		pc120.bird.velocity = 300.0
		for _i: int in range(10):
			pc60.update(1.0 / 60.0, false, 0.0, 268.8, 428.8)
		for _j: int in range(20):
			pc120.update(1.0 / 120.0, false, 0.0, 268.8, 428.8)
		assert_approx(pc60.bird.rotation, pc120.bird.rotation, 0.005)
	)
	_run_case("reset_clears_death_velocity_and_rotation", func() -> void:
		var pc := PlayerController.new(360.0, 640.0)
		pc.bird.y = 500.0
		pc.bird.velocity = 300.0
		pc.bird.rotation = 1.2
		pc.start_death()
		pc.reset()
		assert_approx(pc.bird.y, 320.0)
		assert_approx(pc.bird.velocity, 0.0)
		assert_approx(pc.bird.rotation, 0.0)
		assert_false(pc.is_dying)
	)
