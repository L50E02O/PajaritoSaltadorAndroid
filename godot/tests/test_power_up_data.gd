class_name TestPowerUpData
extends TestSuite
## Port de los 11 tests de PowerUpDataTest.kt.


func _init() -> void:
	suite_name = "TestPowerUpData"


func run_all() -> void:
	_run_case("is_ready_default_true", func() -> void:
		var p := PowerUpData.new("Test", 5000, 10000)
		assert_true(p.is_ready())
	)
	_run_case("is_ready_false_when_active", func() -> void:
		var p := PowerUpData.new("Test", 5000, 10000)
		p.is_active = true
		p.active_timer = 5.0
		assert_false(p.is_ready())
	)
	_run_case("is_ready_false_when_on_cooldown", func() -> void:
		var p := PowerUpData.new("Test", 5000, 10000)
		p.cooldown_timer = 5.0
		assert_false(p.is_ready())
	)
	_run_case("is_on_cooldown_true", func() -> void:
		var p := PowerUpData.new("Test", 5000, 10000)
		p.cooldown_timer = 5.0
		assert_true(p.is_on_cooldown())
	)
	_run_case("is_on_cooldown_false_when_active", func() -> void:
		var p := PowerUpData.new("Test", 5000, 10000)
		p.is_active = true
		p.cooldown_timer = 5.0
		assert_false(p.is_on_cooldown())
	)
	_run_case("cooldown_fraction_half", func() -> void:
		var p := PowerUpData.new("Test", 5000, 20000)
		p.cooldown_timer = 10.0
		assert_approx(p.cooldown_fraction(), 0.5, 0.01)
	)
	_run_case("cooldown_fraction_zero", func() -> void:
		var p := PowerUpData.new("Test", 5000, 20000)
		assert_approx(p.cooldown_fraction(), 0.0, 0.001)
	)
	_run_case("cooldown_fraction_clamped_to_one", func() -> void:
		var p := PowerUpData.new("Test", 5000, 10000)
		p.cooldown_timer = 15.0
		assert_approx(p.cooldown_fraction(), 1.0, 0.001)
	)
	_run_case("active_fraction_half", func() -> void:
		var p := PowerUpData.new("Test", 10000, 20000)
		p.active_timer = 5.0
		assert_approx(p.active_fraction(), 0.5, 0.01)
	)
	_run_case("active_fraction_instant_zero", func() -> void:
		var p := PowerUpData.new("Test", 0, 20000)
		assert_approx(p.active_fraction(), 0.0, 0.001)
	)
	_run_case("active_fraction_full", func() -> void:
		var p := PowerUpData.new("Test", 5000, 20000)
		p.active_timer = 5.0
		assert_approx(p.active_fraction(), 1.0, 0.01)
	)
