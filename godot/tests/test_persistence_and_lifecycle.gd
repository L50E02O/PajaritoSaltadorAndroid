class_name TestPersistenceAndLifecycle
extends TestSuite
## Pruebas de persistencia multiplataforma (ConfigFile), migración legacy y PipeData (PipeViewModelTest).

const TEST_SAVE_PATH: String = "user://test_pajarito_prefs.cfg"


func _init() -> void:
	suite_name = "TestPersistenceAndLifecycle"


func _cleanup() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func run_all() -> void:
	_run_case("save_and_reload_high_score_and_prefs", func() -> void:
		_cleanup()
		var sm1 := SaveManager.new(TEST_SAVE_PATH)
		assert_eq(sm1.high_score, 0)
		assert_true(sm1.music_enabled)
		assert_true(sm1.sfx_enabled)
		assert_true(sm1.update_high_score(42))
		assert_false(sm1.update_high_score(10))
		sm1.set_music_enabled(false)
		sm1.set_sfx_enabled(false)
		sm1.set_power_bar_center(0.25, 0.75)

		var sm2 := SaveManager.new(TEST_SAVE_PATH)
		assert_eq(sm2.high_score, 42)
		assert_false(sm2.music_enabled)
		assert_false(sm2.sfx_enabled)
		assert_approx(sm2.power_bar_center.x, 0.25)
		assert_approx(sm2.power_bar_center.y, 0.75)
		_cleanup()
	)
	_run_case("corrupted_file_falls_back_to_defaults", func() -> void:
		_cleanup()
		var f: FileAccess = FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
		if f != null:
			f.store_string("[[[corrupted_not_valid_ini====")
			f.close()
		var sm := SaveManager.new(TEST_SAVE_PATH)
		assert_eq(sm.high_score, 0)
		assert_true(sm.music_enabled)
		assert_true(sm.sfx_enabled)
		assert_approx(sm.power_bar_center.x, PowerBarGeometry.DEFAULT_X)
		assert_approx(sm.power_bar_center.y, PowerBarGeometry.DEFAULT_Y)
		_cleanup()
	)
	_run_case("legacy_power_bar_position_migration", func() -> void:
		_cleanup()
		var cfg := ConfigFile.new()
		cfg.set_value("ui", "power_bar_position", "LEFT")
		cfg.save(TEST_SAVE_PATH)
		var sm := SaveManager.new(TEST_SAVE_PATH)
		assert_approx(sm.power_bar_center.x, 0.12)
		assert_approx(sm.power_bar_center.y, 0.50)
		_cleanup()
	)
	_run_case("pipe_data_is_top_pipe_mirrors_pipe_viewmodel", func() -> void:
		var top_pipe := PipeData.new(100.0, 0.0, 54.0, 200.0, false, 1)
		var bottom_pipe := PipeData.new(100.0, 400.0, 54.0, 240.0, false, 1)
		assert_true(top_pipe.is_top_pipe())
		assert_false(bottom_pipe.is_top_pipe())
	)
