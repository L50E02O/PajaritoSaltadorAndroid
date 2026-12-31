class_name TestStartGame
extends TestSuite
## Functional test: main.tscn scene initialization and START -> PLAYING transition.


func _init() -> void:
	suite_name = "TestStartGame"
	tier = "functional"


func run_all_async(tree: SceneTree) -> void:
	await _run_case_async("main_scene_boots_in_start_and_transitions_to_playing", func() -> void:
		var packed: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
		assert_true(packed != null, "main.tscn must load")
		if packed == null:
			return
		var main_node: Node = packed.instantiate()
		tree.root.add_child(main_node)
		await tree.process_frame

		var gm := main_node as GameManager
		assert_true(gm != null)
		assert_eq(gm.simulation.state, GameSimulation.GameState.START)
		assert_false(gm.ui_manager.is_settings_open())

		gm.ui_manager.start_requested.emit()
		await tree.process_frame
		assert_eq(gm.simulation.state, GameSimulation.GameState.PLAYING)
		assert_eq(gm.simulation.get_score(), 0)

		main_node.queue_free()
		await tree.process_frame
	)
