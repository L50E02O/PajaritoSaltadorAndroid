class_name TestPowerBarGeometry
extends TestSuite
## Unit tests for PowerBarGeometry clamping and legacy position migration.


func _init() -> void:
	suite_name = "TestPowerBarGeometry"
	tier = "unit"


func run_all() -> void:
	_run_case("clamp_center_enforces_lower_bounds", func() -> void:
		var res: Vector2 = PowerBarGeometry.clamp_center(-0.5, 0.0)
		assert_approx(res.x, PowerBarGeometry.MIN_X)
		assert_approx(res.y, PowerBarGeometry.MIN_Y)
	)
	_run_case("clamp_center_enforces_upper_bounds", func() -> void:
		var res: Vector2 = PowerBarGeometry.clamp_center(1.5, 2.0)
		assert_approx(res.x, PowerBarGeometry.MAX_X)
		assert_approx(res.y, PowerBarGeometry.MAX_Y)
	)
	_run_case("clamp_center_preserves_valid_coordinates", func() -> void:
		var res: Vector2 = PowerBarGeometry.clamp_center(0.5, 0.5)
		assert_approx(res.x, 0.5)
		assert_approx(res.y, 0.5)
	)
	_run_case("legacy_position_maps_left_right_bottom_and_unknown", func() -> void:
		assert_approx(PowerBarGeometry.center_from_legacy_position("LEFT").x, 0.12)
		assert_approx(PowerBarGeometry.center_from_legacy_position("RIGHT").x, 0.88)
		assert_approx(PowerBarGeometry.center_from_legacy_position("BOTTOM").y, 0.90)
		assert_approx(PowerBarGeometry.center_from_legacy_position("INVALID").x, 0.50)
		assert_approx(PowerBarGeometry.center_from_legacy_position("INVALID").y, 0.90)
	)
