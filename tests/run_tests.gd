extends SceneTree
## Unified headless QA test runner for Pajarito Saltador (Unit, Integration, Functional + JUnit XML).
## Usage:
##   godot --headless --path . -s res://tests/run_tests.gd
##   godot --headless --path . -s res://tests/run_tests.gd -- --suite=unit --junit-xml=test-results/junit.xml

func _init() -> void:
	call_deferred("_execute")


func _execute() -> void:
	var selected_tier: String = "all"
	var junit_path: String = ""

	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--suite="):
			selected_tier = arg.substr("--suite=".length()).to_lower()
		elif arg.begins_with("--junit-xml="):
			junit_path = arg.substr("--junit-xml=".length())

	var suites: Array[TestSuite] = []
	if selected_tier == "all" or selected_tier == "unit":
		suites.append(TestPhysics.new())
		suites.append(TestCollisions.new())
		suites.append(TestPlayer.new())
		suites.append(TestScoreAndDifficulty.new())
		suites.append(TestPowerUps.new())
		suites.append(TestGameLogic.new())
		suites.append(TestPowerBarGeometry.new())
		suites.append(TestPersistence.new())
	if selected_tier == "all" or selected_tier == "integration":
		suites.append(TestGameFlow.new())
		suites.append(TestGameReset.new())
		suites.append(TestSaveLoad.new())
	if selected_tier == "all" or selected_tier == "functional":
		suites.append(TestStartGame.new())
		suites.append(TestPauseResume.new())
		suites.append(TestGameOver.new())

	var start_usec: int = Time.get_ticks_usec()
	var total_passed: int = 0
	var total_failed: int = 0

	print("==============================================================")
	print(" Pajarito Saltador - QA Automation Suite (tier: %s)" % selected_tier)
	print("==============================================================")

	for suite: TestSuite in suites:
		if suite.tier == "functional":
			await suite.run_all_async(self)
		else:
			suite.run_all()
		total_passed += suite.passed
		total_failed += suite.failed
		print(
			"  [%-11s] %-26s PASS: %2d  FAIL: %2d  (%.3fs)"
			% [suite.tier.to_upper(), suite.suite_name, suite.passed, suite.failed, suite.duration_sec]
		)
		for err: String in suite.failures:
			printerr("    FAIL -> " + err)

	var total_sec: float = float(Time.get_ticks_usec() - start_usec) / 1_000_000.0
	print("--------------------------------------------------------------")
	print(" TOTAL: %d passed, %d failed (%.3fs)" % [total_passed, total_failed, total_sec])
	print("==============================================================")

	if not junit_path.is_empty():
		var err: Error = JUnitReporter.write_report(junit_path, suites)
		if err == OK:
			print(" JUnit XML report written to: %s" % junit_path)
		else:
			printerr(" Failed to write JUnit XML report to %s (err=%d)" % [junit_path, err])

	quit(0 if total_failed == 0 else 1)
