class_name TestSuite
extends RefCounted
## Base test suite with typed assertions, per-case timing, and structured results for JUnit XML.

var suite_name: String = "TestSuite"
var tier: String = "unit"
var passed: int = 0
var failed: int = 0
var failures: Array[String] = []
var case_results: Array[Dictionary] = []
var duration_sec: float = 0.0


func run_all() -> void:
	pass


func run_all_async(_tree: SceneTree) -> void:
	run_all()


func _run_case(case_name: String, fn: Callable) -> void:
	var start_usec: int = Time.get_ticks_usec()
	var before_failures: int = failures.size()
	fn.call()
	var elapsed_sec: float = float(Time.get_ticks_usec() - start_usec) / 1_000_000.0
	duration_sec += elapsed_sec
	if failures.size() == before_failures:
		passed += 1
		case_results.append({
			"name": case_name,
			"classname": "%s.%s" % [tier, suite_name],
			"time": elapsed_sec,
			"passed": true,
			"message": "",
		})
	else:
		failed += 1
		var msg: String = failures[before_failures]
		failures[before_failures] = "[%s :: %s] %s" % [suite_name, case_name, msg]
		case_results.append({
			"name": case_name,
			"classname": "%s.%s" % [tier, suite_name],
			"time": elapsed_sec,
			"passed": false,
			"message": msg,
		})


func _run_case_async(case_name: String, fn: Callable) -> void:
	var start_usec: int = Time.get_ticks_usec()
	var before_failures: int = failures.size()
	await fn.call()
	var elapsed_sec: float = float(Time.get_ticks_usec() - start_usec) / 1_000_000.0
	duration_sec += elapsed_sec
	if failures.size() == before_failures:
		passed += 1
		case_results.append({
			"name": case_name,
			"classname": "%s.%s" % [tier, suite_name],
			"time": elapsed_sec,
			"passed": true,
			"message": "",
		})
	else:
		failed += 1
		var msg: String = failures[before_failures]
		failures[before_failures] = "[%s :: %s] %s" % [suite_name, case_name, msg]
		case_results.append({
			"name": case_name,
			"classname": "%s.%s" % [tier, suite_name],
			"time": elapsed_sec,
			"passed": false,
			"message": msg,
		})


func assert_true(cond: bool, msg: String = "Expected true") -> void:
	if not cond:
		failures.append(msg)


func assert_false(cond: bool, msg: String = "Expected false") -> void:
	if cond:
		failures.append(msg)


func assert_eq(actual: Variant, expected: Variant, msg: String = "") -> void:
	if actual != expected:
		failures.append("%s (expected=%s, actual=%s)" % [msg, str(expected), str(actual)])


func assert_ne(actual: Variant, not_expected: Variant, msg: String = "") -> void:
	if actual == not_expected:
		failures.append("%s (did not expect=%s)" % [msg, str(not_expected)])


func assert_approx(actual: float, expected: float, tol: float = 0.001, msg: String = "") -> void:
	if absf(actual - expected) > tol:
		failures.append("%s (expected=%f +/- %f, actual=%f)" % [msg, expected, tol, actual])
