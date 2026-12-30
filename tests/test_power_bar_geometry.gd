class_name TestPowerBarGeometry
extends TestSuite
## Port de los 3 tests de PowerBarGeometryTest.kt + límites superiores y fallback.


func _init() -> void:
	suite_name = "TestPowerBarGeometry"


func run_all() -> void:
	_run_case("clamp_center_lower_bounds", func() -> void:
		var res: Vector2 = PowerBarGeometry.clamp_center(0.0, 0.0)
		assert_approx(res.x, PowerBarGeometry.MIN_X)
		assert_approx(res.y, PowerBarGeometry.MIN_Y)
	)
	_run_case("clamp_center_upper_bounds", func() -> void:
		var res: Vector2 = PowerBarGeometry.clamp_center(1.5, 1.5)
		assert_approx(res.x, PowerBarGeometry.MAX_X)
		assert_approx(res.y, PowerBarGeometry.MAX_Y)
	)
	_run_case("clamp_center_preserves_mid", func() -> void:
		var res: Vector2 = PowerBarGeometry.clamp_center(0.5, 0.5)
		assert_approx(res.x, 0.5)
		assert_approx(res.y, 0.5)
	)
	_run_case("center_from_legacy_position_three_cases", func() -> void:
		var bottom: Vector2 = PowerBarGeometry.center_from_legacy_position("BOTTOM")
		assert_approx(bottom.x, 0.50)
		assert_approx(bottom.y, 0.90)
		var left: Vector2 = PowerBarGeometry.center_from_legacy_position("LEFT")
		assert_approx(left.x, 0.12)
		assert_approx(left.y, 0.50)
		var right: Vector2 = PowerBarGeometry.center_from_legacy_position("RIGHT")
		assert_approx(right.x, 0.88)
		assert_approx(right.y, 0.50)
		var unknown: Vector2 = PowerBarGeometry.center_from_legacy_position("UNKNOWN")
		assert_approx(unknown.x, 0.50)
		assert_approx(unknown.y, 0.90)
	)
