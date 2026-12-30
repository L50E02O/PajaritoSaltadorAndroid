class_name TestPersistence
extends TestSuite
## Offline persistence unit tests using isolated temporary ConfigFile paths.

const TMP_PATH: String = "user://test_qa_unit_prefs.cfg"


func _init() -> void:
	suite_name = "TestPersistence"
	tier = "unit"


func _cleanup() -> void:
	if FileAccess.file_exists(TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_PATH))


func run_all() -> void:
	_run_case("first_launch_without_file_uses_defaults", func() -> void:
		_cleanup()
		var sm := SaveManager.new(TMP_PATH)
		assert_eq(sm.high_score, 0)
		assert_true(sm.music_enabled)
		assert_true(sm.sfx_enabled)
		assert_approx(sm.power_bar_center.x, PowerBarGeometry.DEFAULT_X)
		assert_approx(sm.power_bar_center.y, PowerBarGeometry.DEFAULT_Y)
	)
	_run_case("create_update_and_preserve_high_score_across_reloads", func() -> void:
		_cleanup()
		var sm1 := SaveManager.new(TMP_PATH)
		assert_true(sm1.update_high_score(15))
		assert_false(sm1.update_high_score(15), "Equal score should not overwrite")
		assert_false(sm1.update_high_score(5), "Lower score should not overwrite")
		assert_true(sm1.update_high_score(42))

		var sm2 := SaveManager.new(TMP_PATH)
		assert_eq(sm2.high_score, 42)
		_cleanup()
	)
	_run_case("audio_and_power_bar_preferences_persist", func() -> void:
		_cleanup()
		var sm1 := SaveManager.new(TMP_PATH)
		sm1.set_music_enabled(false)
		sm1.set_sfx_enabled(false)
		sm1.set_power_bar_center(0.20, 0.80)

		var sm2 := SaveManager.new(TMP_PATH)
		assert_false(sm2.music_enabled)
		assert_false(sm2.sfx_enabled)
		assert_approx(sm2.power_bar_center.x, 0.20)
		assert_approx(sm2.power_bar_center.y, 0.80)
		_cleanup()
	)
	_run_case("corrupted_file_recovers_safely_to_defaults", func() -> void:
		_cleanup()
		var f: FileAccess = FileAccess.open(TMP_PATH, FileAccess.WRITE)
		f.store_string("[[[corrupted_not_valid_ini====")
		f.close()
		var sm := SaveManager.new(TMP_PATH)
		assert_eq(sm.high_score, 0)
		assert_true(sm.music_enabled)
		assert_true(sm.sfx_enabled)
		_cleanup()
	)
	_run_case("negative_high_score_and_out_of_bounds_bar_are_sanitized", func() -> void:
		_cleanup()
		var cfg := ConfigFile.new()
		cfg.set_value("game", "high_score", -999)
		cfg.set_value("ui", "power_bar_center_x", -5.0)
		cfg.set_value("ui", "power_bar_center_y", 9.0)
		cfg.save(TMP_PATH)
		var sm := SaveManager.new(TMP_PATH)
		assert_eq(sm.high_score, 0)
		assert_approx(sm.power_bar_center.x, PowerBarGeometry.MIN_X)
		assert_approx(sm.power_bar_center.y, PowerBarGeometry.MAX_Y)
		_cleanup()
	)
	_run_case("incomplete_file_fills_missing_keys_with_defaults", func() -> void:
		_cleanup()
		var cfg := ConfigFile.new()
		cfg.set_value("game", "high_score", 77)
		cfg.save(TMP_PATH)
		var sm := SaveManager.new(TMP_PATH)
		assert_eq(sm.high_score, 77)
		assert_true(sm.music_enabled)
		assert_true(sm.sfx_enabled)
		assert_approx(sm.power_bar_center.x, PowerBarGeometry.DEFAULT_X)
		_cleanup()
	)
	_run_case("legacy_power_bar_position_migrates_automatically", func() -> void:
		_cleanup()
		var cfg := ConfigFile.new()
		cfg.set_value("ui", "power_bar_position", "RIGHT")
		cfg.save(TMP_PATH)
		var sm := SaveManager.new(TMP_PATH)
		assert_approx(sm.power_bar_center.x, 0.88)
		assert_approx(sm.power_bar_center.y, 0.50)
		_cleanup()
	)
