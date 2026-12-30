class_name TestPhysics
extends TestSuite
## Port de los 11 tests de PhysicsTest.kt + guardas de delta negativo.


func _init() -> void:
	suite_name = "TestPhysics"


func run_all() -> void:
	_run_case("apply_gravity_single_frame", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 0.0)
		PhysicsHelper.apply_gravity(obj, 1000.0, 0.016)
		assert_approx(obj.velocity, 16.0, 0.01)
	)
	_run_case("apply_gravity_accumulates", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 0.0)
		for _i: int in range(3):
			PhysicsHelper.apply_gravity(obj, 1000.0, 0.016)
		assert_approx(obj.velocity, 48.0, 0.1)
	)
	_run_case("apply_gravity_no_side_effects", func() -> void:
		var obj := PhysicsHelper.BirdState.new(10.0, 20.0, 30.0, 40.0, 0.0, 0.5)
		PhysicsHelper.apply_gravity(obj, 1000.0, 0.016)
		assert_approx(obj.x, 10.0)
		assert_approx(obj.y, 20.0)
		assert_approx(obj.width, 30.0)
		assert_approx(obj.height, 40.0)
		assert_approx(obj.rotation, 0.5)
	)
	_run_case("apply_gravity_ignores_negative_delta", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 10.0)
		PhysicsHelper.apply_gravity(obj, 1000.0, -0.5)
		assert_approx(obj.velocity, 10.0)
	)
	_run_case("apply_jump_sets_negative_velocity", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 100.0)
		PhysicsHelper.apply_jump(obj, 250.0)
		assert_approx(obj.velocity, -250.0)
	)
	_run_case("apply_jump_replaces_velocity", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 500.0)
		PhysicsHelper.apply_jump(obj, 200.0)
		assert_approx(obj.velocity, -200.0)
	)
	_run_case("apply_jump_while_ascending", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, -100.0)
		PhysicsHelper.apply_jump(obj, 250.0)
		assert_approx(obj.velocity, -250.0)
	)
	_run_case("clamp_velocity_in_range", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 100.0)
		PhysicsHelper.clamp_velocity(obj, 400.0)
		assert_approx(obj.velocity, 100.0)
	)
	_run_case("clamp_velocity_positive_excess", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 600.0)
		PhysicsHelper.clamp_velocity(obj, 400.0)
		assert_approx(obj.velocity, 400.0)
	)
	_run_case("clamp_velocity_negative_excess", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, -600.0)
		PhysicsHelper.clamp_velocity(obj, 400.0)
		assert_approx(obj.velocity, -400.0)
	)
	_run_case("clamp_velocity_exact_boundary", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 400.0)
		PhysicsHelper.clamp_velocity(obj, 400.0)
		assert_approx(obj.velocity, 400.0)
	)
	_run_case("clamp_velocity_zero", func() -> void:
		var obj := PhysicsHelper.BirdState.new(0, 0, 36, 27, 0.0)
		PhysicsHelper.clamp_velocity(obj, 400.0)
		assert_approx(obj.velocity, 0.0)
	)
