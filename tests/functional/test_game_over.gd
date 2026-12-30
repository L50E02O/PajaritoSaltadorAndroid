class_name TestGameOver
extends TestSuite
## Functional end-to-end test: Start -> Play -> Score -> PowerUp -> Pause -> Resume -> Game Over -> Restart.


func _init() -> void:
	suite_name = "TestGameOver"
	tier = "functional"


func run_all_async(tree: SceneTree) -> void:
	await _run_case_async("complete_end_to_end_gameplay_lifecycle", func() -> void:
		var packed: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
		var main_node: Node = packed.instantiate()
		tree.root.add_child(main_node)
		await tree.process_frame

		var gm := main_node as GameManager

		# 1. Start
		gm.ui_manager.start_requested.emit()
		assert_eq(gm.simulation.state, GameSimulation.GameState.PLAYING)

		# 2. Play & spawn pipes deterministically
		for _i: int in range(100):
			gm.simulation.update(1.0 / 60.0, true)
		assert_false(gm.simulation.obstacles.pipes.is_empty())

		# 3. Activate all 3 power-ups via UI signals
		gm.ui_manager.invincibility_requested.emit()
		assert_true(gm.simulation.power_up_manager.invincibility.is_active)
		gm.ui_manager.speed_requested.emit()
		assert_true(gm.simulation.power_up_manager.speed_x2.is_active)
		var count_before: int = gm.simulation.obstacles.pipes.size()
		gm.ui_manager.break_pipe_requested.emit()
		assert_eq(gm.simulation.obstacles.pipes.size(), count_before - 2)

		# 4. Pause & Resume
		gm.ui_manager.pause_requested.emit()
		assert_eq(gm.simulation.state, GameSimulation.GameState.PAUSED)
		gm.ui_manager.resume_requested.emit()
		assert_eq(gm.simulation.state, GameSimulation.GameState.PLAYING)

		# 5. Score & Game Over
		gm.simulation.score_manager.add_point()
		gm.simulation.trigger_game_over()
		assert_eq(gm.simulation.state, GameSimulation.GameState.GAME_OVER)
		assert_eq(gm.simulation.get_score(), 1)

		# 6. Restart cleanly
		gm.ui_manager.restart_requested.emit()
		assert_eq(gm.simulation.state, GameSimulation.GameState.PLAYING)
		assert_eq(gm.simulation.get_score(), 0)
		assert_true(gm.simulation.power_up_manager.invincibility.is_ready())

		main_node.queue_free()
		await tree.process_frame
	)
