class_name TestPowerUpManager
extends TestSuite
## Port de los 23 tests de PowerUpManagerTest.kt + casos límite.


func _init() -> void:
	suite_name = "TestPowerUpManager"


func run_all() -> void:
	_run_case("initial_all_ready", func() -> void:
		var m := PowerUpManager.new()
		for p: PowerUpData in m.all_power_ups:
			assert_true(p.is_ready())
			assert_false(p.is_active)
			assert_false(p.is_on_cooldown())
	)
	_run_case("initial_three_powers", func() -> void:
		var m := PowerUpManager.new()
		assert_eq(m.all_power_ups.size(), 3)
	)
	_run_case("initial_invincibility_config", func() -> void:
		var m := PowerUpManager.new()
		assert_eq(m.invincibility.duration_ms, 5000)
		assert_eq(m.invincibility.cooldown_ms, 25000)
	)
	_run_case("initial_speed_config", func() -> void:
		var m := PowerUpManager.new()
		assert_eq(m.speed_x2.duration_ms, 30000)
		assert_eq(m.speed_x2.cooldown_ms, 25000)
	)
	_run_case("initial_break_pipe_config", func() -> void:
		var m := PowerUpManager.new()
		assert_eq(m.break_pipe.duration_ms, 0)
		assert_eq(m.break_pipe.cooldown_ms, 25000)
	)
	_run_case("activate_invincibility_success", func() -> void:
		var m := PowerUpManager.new()
		assert_true(m.activate(m.invincibility))
		assert_true(m.invincibility.is_active)
		assert_approx(m.invincibility.active_timer, 5.0)
	)
	_run_case("activate_invincibility_twice_fails", func() -> void:
		var m := PowerUpManager.new()
		assert_true(m.activate(m.invincibility))
		assert_false(m.activate(m.invincibility))
	)
	_run_case("activate_break_pipe_instant_cooldown", func() -> void:
		var m := PowerUpManager.new()
		assert_true(m.activate(m.break_pipe))
		assert_false(m.break_pipe.is_active)
		assert_true(m.break_pipe.is_on_cooldown())
		assert_approx(m.break_pipe.cooldown_timer, 25.0)
	)
	_run_case("activate_on_cooldown_fails", func() -> void:
		var m := PowerUpManager.new()
		assert_true(m.activate(m.break_pipe))
		assert_false(m.activate(m.break_pipe))
	)
	_run_case("update_decreases_active_timer", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		var initial: float = m.invincibility.active_timer
		m.update(1.0)
		assert_approx(m.invincibility.active_timer, initial - 1.0, 0.01)
	)
	_run_case("update_invincibility_expires_to_cooldown", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		m.update(5.1)
		assert_false(m.invincibility.is_active)
		assert_true(m.invincibility.is_on_cooldown())
	)
	_run_case("update_decreases_cooldown", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.break_pipe)
		var initial: float = m.break_pipe.cooldown_timer
		m.update(5.0)
		assert_approx(m.break_pipe.cooldown_timer, initial - 5.0, 0.01)
	)
	_run_case("update_cooldown_finishes_ready", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.break_pipe)
		m.update(25.1)
		assert_true(m.break_pipe.is_ready())
		assert_false(m.break_pipe.is_on_cooldown())
	)
	_run_case("update_speed_lasts_30s", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.speed_x2)
		m.update(29.0)
		assert_true(m.speed_x2.is_active)
		m.update(2.0)
		assert_false(m.speed_x2.is_active)
	)
	_run_case("reduce_all_cooldowns_15_percent", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.break_pipe)
		m.reduce_all_cooldowns(0.15)
		assert_approx(m.break_pipe.cooldown_timer, 21.25, 0.01)
	)
	_run_case("reduce_all_cooldowns_multiple", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		m.update(5.1)
		m.activate(m.break_pipe)
		var inv_before: float = m.invincibility.cooldown_timer
		var brk_before: float = m.break_pipe.cooldown_timer
		m.reduce_all_cooldowns(0.15)
		assert_true(m.invincibility.cooldown_timer < inv_before)
		assert_true(m.break_pipe.cooldown_timer < brk_before)
	)
	_run_case("reduce_all_cooldowns_clamped_at_zero", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.break_pipe)
		m.update(24.0)
		m.reduce_all_cooldowns(1.0)
		assert_true(m.break_pipe.cooldown_timer >= 0.0)
		assert_approx(m.break_pipe.cooldown_timer, 0.0)
	)
	_run_case("reduce_all_cooldowns_ignores_ready", func() -> void:
		var m := PowerUpManager.new()
		m.reduce_all_cooldowns(0.15)
		assert_approx(m.invincibility.cooldown_timer, 0.0, 0.001)
	)
	_run_case("reset_restores_initial_state", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		m.activate(m.break_pipe)
		m.reset()
		for p: PowerUpData in m.all_power_ups:
			assert_false(p.is_active)
			assert_approx(p.active_timer, 0.0)
			assert_approx(p.cooldown_timer, 0.0)
			assert_true(p.is_ready())
	)
	_run_case("cooldown_fraction_start_is_one", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.break_pipe)
		assert_approx(m.break_pipe.cooldown_fraction(), 1.0, 0.01)
	)
	_run_case("cooldown_fraction_idle_is_zero", func() -> void:
		var m := PowerUpManager.new()
		assert_approx(m.break_pipe.cooldown_fraction(), 0.0, 0.01)
	)
	_run_case("active_fraction_start_is_one", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		assert_approx(m.invincibility.active_fraction(), 1.0, 0.01)
	)
	_run_case("active_fraction_mid_is_half", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		m.update(2.5)
		assert_approx(m.invincibility.active_fraction(), 0.5, 0.05)
	)
