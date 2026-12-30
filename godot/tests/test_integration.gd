extends SceneTree
## Prueba de integración de la escena principal (main.tscn): UI, GameManager, AudioManager y ciclo completo.
## Uso: godot --headless --path godot -s res://tests/test_integration.gd

var _failures: Array[String] = []


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)


func _init() -> void:
	var packed: PackedScene = load("res://scenes/main/main.tscn") as PackedScene
	_assert(packed != null, "main.tscn debe cargar como PackedScene")
	if packed == null:
		_finish()
		return

	var main_node: Node = packed.instantiate()
	root.add_child(main_node)
	await process_frame

	var gm := main_node as GameManager
	_assert(gm != null, "El nodo raíz debe ser GameManager")
	_assert(gm.simulation != null, "simulation debe inicializarse en _ready")
	_assert(gm.save_manager != null, "save_manager debe inicializarse en _ready")
	_assert(gm.ui_manager != null, "ui_manager debe existir")
	_assert(gm.audio_manager != null, "audio_manager debe existir")
	_assert(gm.simulation.state == GameSimulation.GameState.START, "Estado inicial debe ser START")

	# 1. Iniciar partida mediante señal de UI
	gm.ui_manager.start_requested.emit()
	await process_frame
	_assert(gm.simulation.state == GameSimulation.GameState.PLAYING, "Debe pasar a PLAYING tras start_requested")

	# 2. Simular frames de juego y saltos
	for _i: int in range(100):
		gm.simulation.update(1.0 / 60.0, true)
	_assert(not gm.simulation.obstacles.pipes.is_empty(), "Deben generarse tuberías durante PLAYING")

	# 3. Activar superpoderes desde señales de UI
	gm.ui_manager.invincibility_requested.emit()
	_assert(gm.simulation.power_up_manager.invincibility.is_active, "Invencibilidad debe activarse desde UI")
	gm.ui_manager.speed_requested.emit()
	_assert(gm.simulation.power_up_manager.speed_x2.is_active, "Modo velocidad debe activarse desde UI")
	var pipes_before: int = gm.simulation.obstacles.pipes.size()
	gm.ui_manager.break_pipe_requested.emit()
	_assert(gm.simulation.obstacles.pipes.size() == pipes_before - 2, "Romper tubería debe eliminar 1 par")

	# 4. Pausar y reanudar desde UI
	gm.ui_manager.pause_requested.emit()
	_assert(gm.simulation.state == GameSimulation.GameState.PAUSED, "Debe pasar a PAUSED")
	gm.ui_manager.resume_requested.emit()
	_assert(gm.simulation.state == GameSimulation.GameState.PLAYING, "Debe volver a PLAYING")

	# 5. Ajustes
	gm.ui_manager.settings_requested.emit()
	_assert(gm.ui_manager.is_settings_open(), "El diálogo de ajustes debe abrirse")
	_assert(gm.simulation.state == GameSimulation.GameState.PAUSED, "Abrir ajustes durante partida debe pausar")
	gm.ui_manager.settings_confirmed.emit(true, true)

	# 6. Game Over y reinicio
	gm.simulation.trigger_game_over()
	_assert(gm.simulation.state == GameSimulation.GameState.GAME_OVER, "Debe pasar a GAME_OVER")
	gm.ui_manager.restart_requested.emit()
	_assert(gm.simulation.state == GameSimulation.GameState.PLAYING, "restart_requested debe volver a PLAYING")

	# 7. Salir al menú
	gm.ui_manager.pause_requested.emit()
	gm.ui_manager.quit_to_menu_requested.emit()
	_assert(gm.simulation.state == GameSimulation.GameState.START, "quit_to_menu debe volver a START")

	main_node.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	print("==============================================")
	print(" Prueba de Integración (main.tscn)            ")
	print("==============================================")
	if _failures.is_empty():
		print(" RESULTADO: PASS (todos los flujos verificados)")
		quit(0)
	else:
		for f: String in _failures:
			printerr(" FAIL -> " + f)
		quit(1)
