class_name TestSaveLoad
extends TestSuite
## Integration tests: GameSimulation + SaveManager high-score persistence across sessions.

const TMP_PATH: String = "user://test_qa_integration_prefs.cfg"


func _init() -> void:
	suite_name = "TestSaveLoad"
	tier = "integration"


func _cleanup() -> void:
	if FileAccess.file_exists(TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_PATH))


func run_all() -> void:
	_run_case("game_over_commits_new_high_score_to_disk_and_survives_new_session", func() -> void:
		_cleanup()
		var sm1 := SaveManager.new(TMP_PATH)
		var g1 := GameSimulation.new(360.0, 640.0)
		g1.set_high_score(sm1.high_score)
		g1.high_score_changed.connect(func(h: int) -> void: sm1.update_high_score(h))

		g1.start_game()
		for _i: int in range(12):
			g1.score_manager.add_point()
		g1.trigger_game_over()

		# Simulate fresh app restart
		var sm2 := SaveManager.new(TMP_PATH)
		var g2 := GameSimulation.new(360.0, 640.0)
		g2.set_high_score(sm2.high_score)
		assert_eq(g2.get_high_score(), 12)

		# Lower score run must NOT overwrite persisted high score
		g2.high_score_changed.connect(func(h: int) -> void: sm2.update_high_score(h))
		g2.start_game()
		for _j: int in range(4):
			g2.score_manager.add_point()
		g2.trigger_game_over()

		var sm3 := SaveManager.new(TMP_PATH)
		assert_eq(sm3.high_score, 12)
		_cleanup()
	)
