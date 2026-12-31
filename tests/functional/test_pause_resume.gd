class_name TestPauseResume
extends TestSuite
## Functional test: Pause, Resume, Settings dialog auto-pause, and Quit to Menu in main.tscn.


func _init() -> void:
	suite_name = "TestPauseResume"
	tier = "functional"


func run_all_async(tree: SceneTree) -> void:
	await _run_case_async("pause_resume_settings_and_quit_to_menu", func() -> void:
		var packed: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
		var main_node: Node = packed.instantiate()
		tree.root.add_child(main_node)
		await tree.process_frame

		var gm := main_node as GameManager
		gm.ui_manager.start_requested.emit()
		await tree.process_frame
		assert_eq(gm.simulation.state, GameSimulation.GameState.PLAYING)

		# Pause and resume
		gm.ui_manager.pause_requested.emit()
		assert_eq(gm.simulation.state, GameSimulation.GameState.PAUSED)
		gm.ui_manager.resume_requested.emit()
		assert_eq(gm.simulation.state, GameSimulation.GameState.PLAYING)

		# Opening settings during PLAYING must auto-pause
		gm.ui_manager.settings_requested.emit()
		assert_true(gm.ui_manager.is_settings_open())
		assert_eq(gm.simulation.state, GameSimulation.GameState.PAUSED)

		# Quit back to menu
		gm.ui_manager.quit_to_menu_requested.emit()
		assert_eq(gm.simulation.state, GameSimulation.GameState.START)

		main_node.queue_free()
		await tree.process_frame
	)
