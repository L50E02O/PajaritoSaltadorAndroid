extends SceneTree
## Ejecutor headless de toda la suite de pruebas de Pajarito Saltador.
## Uso: godot --headless --path godot -s res://tests/test_runner.gd

func _init() -> void:
	var suites: Array[TestSuite] = [
		TestCollisionUtils.new(),
		TestPhysics.new(),
		TestPowerUpData.new(),
		TestPowerUpManager.new(),
		TestGameLogic.new(),
		TestPowerBarGeometry.new(),
		TestPersistenceAndLifecycle.new(),
	]

	var total_passed: int = 0
	var total_failed: int = 0

	print("==============================================")
	print(" Pajarito Saltador - Suite de Pruebas Godot 4 ")
	print("==============================================")

	for suite: TestSuite in suites:
		suite.run_all()
		total_passed += suite.passed
		total_failed += suite.failed
		print("  %-32s  PASS: %3d  FAIL: %3d" % [suite.suite_name, suite.passed, suite.failed])
		for err: String in suite.failures:
			printerr("    FAIL -> " + err)

	print("----------------------------------------------")
	print(" TOTAL: %d pasadas, %d fallidas" % [total_passed, total_failed])
	print("==============================================")
	quit(0 if total_failed == 0 else 1)
