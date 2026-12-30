class_name TestPowerUps
extends TestSuite
## Unit tests for PowerUpData and PowerUpManager (lifecycles, durations, cooldowns, CDR, guards).


func _init() -> void:
	suite_name = "TestPowerUps"
	tier = "unit"


func run_all() -> void:
	_run_case("power_data_ready_active_cooldown_flags", func() -> void:
		var p := PowerUpData.new("Test", 5000, 10000)
		assert_true(p.is_ready())
		assert_false(p.is_on_cooldown())
		p.is_active = true
		p.active_timer = 5.0
		p.cooldown_timer = 5.0
		assert_false(p.is_ready())
		assert_false(p.is_on_cooldown(), "Active state takes precedence over cooldown flag")
		p.is_active = false
		assert_true(p.is_on_cooldown())
	)
	_run_case("power_data_fractions_and_instant_zero", func() -> void:
		var timed := PowerUpData.new("Timed", 10000, 20000)
		timed.active_timer = 5.0
		timed.cooldown_timer = 10.0
		assert_approx(timed.active_fraction(), 0.5, 0.01)
		assert_approx(timed.cooldown_fraction(), 0.5, 0.01)
		timed.cooldown_timer = 99.0
		assert_approx(timed.cooldown_fraction(), 1.0, 0.001)
		var instant := PowerUpData.new("Instant", 0, 20000)
		assert_approx(instant.active_fraction(), 0.0, 0.001)
	)
	_run_case("manager_initial_configuration_of_all_3_powers", func() -> void:
		var m := PowerUpManager.new()
		assert_eq(m.all_power_ups.size(), 3)
		assert_eq(m.invincibility.duration_ms, 5000)
		assert_eq(m.invincibility.cooldown_ms, 25000)
		assert_eq(m.speed_x2.duration_ms, 30000)
		assert_eq(m.speed_x2.cooldown_ms, 25000)
		assert_eq(m.break_pipe.duration_ms, 0)
		assert_eq(m.break_pipe.cooldown_ms, 25000)
		for p: PowerUpData in m.all_power_ups:
			assert_true(p.is_ready())
	)
	_run_case("invincibility_full_lifecycle_active_to_cooldown_to_ready", func() -> void:
		var m := PowerUpManager.new()
		assert_true(m.activate(m.invincibility))
		assert_false(m.activate(m.invincibility), "Cannot re-activate while active")
		assert_approx(m.invincibility.active_timer, 5.0)
		m.update(2.5)
		assert_true(m.invincibility.is_active)
		assert_approx(m.invincibility.active_fraction(), 0.5, 0.02)
		m.update(2.5)
		assert_false(m.invincibility.is_active)
		assert_true(m.invincibility.is_on_cooldown())
		assert_approx(m.invincibility.cooldown_timer, 25.0)
		m.update(24.9)
		assert_true(m.invincibility.is_on_cooldown(), "Cooldown must not finish early")
		m.update(0.2)
		assert_true(m.invincibility.is_ready())
		assert_false(m.invincibility.is_on_cooldown())
	)
	_run_case("speed_x2_stays_active_for_full_30s_budget", func() -> void:
		var m := PowerUpManager.new()
		assert_true(m.activate(m.speed_x2))
		m.update(29.5)
		assert_true(m.speed_x2.is_active)
		m.update(0.6)
		assert_false(m.speed_x2.is_active)
		assert_true(m.speed_x2.is_on_cooldown())
	)
	_run_case("break_pipe_is_instant_and_rejects_reactivation_on_cooldown", func() -> void:
		var m := PowerUpManager.new()
		assert_true(m.activate(m.break_pipe))
		assert_false(m.break_pipe.is_active)
		assert_true(m.break_pipe.is_on_cooldown())
		assert_approx(m.break_pipe.cooldown_timer, 25.0)
		assert_false(m.activate(m.break_pipe))
	)
	_run_case("reduce_all_cooldowns_15_percent_clamped_and_selective", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.break_pipe)
		m.activate(m.invincibility)
		m.reduce_all_cooldowns(0.15)
		assert_approx(m.break_pipe.cooldown_timer, 21.25, 0.01)
		assert_approx(m.invincibility.active_timer, 5.0, 0.01, "CDR must not alter active duration")
		assert_approx(m.speed_x2.cooldown_timer, 0.0, 0.001, "CDR must ignore ready powers")
		m.update(20.0)
		m.reduce_all_cooldowns(1.0)
		assert_approx(m.break_pipe.cooldown_timer, 0.0, 0.001)
	)
	_run_case("negative_delta_does_not_extend_timers", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		m.update(-5.0)
		assert_approx(m.invincibility.active_timer, 5.0)
	)
	_run_case("reset_restores_all_powers_to_ready", func() -> void:
		var m := PowerUpManager.new()
		m.activate(m.invincibility)
		m.activate(m.speed_x2)
		m.activate(m.break_pipe)
		m.reset()
		for p: PowerUpData in m.all_power_ups:
			assert_true(p.is_ready())
			assert_false(p.is_active)
			assert_approx(p.active_timer, 0.0)
			assert_approx(p.cooldown_timer, 0.0)
	)
