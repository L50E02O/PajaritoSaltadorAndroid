class_name TestSuite
extends RefCounted
## Base ligera para pruebas unitarias en Godot 4 sin dependencias externas.

var suite_name: String = "TestSuite"
var passed: int = 0
var failed: int = 0
var failures: Array[String] = []


func run_all() -> void:
	pass


func _run_case(case_name: String, fn: Callable) -> void:
	var before_failures: int = failures.size()
	fn.call()
	if failures.size() == before_failures:
		passed += 1
	else:
		failed += 1
		failures[before_failures] = "[%s :: %s] %s" % [suite_name, case_name, failures[before_failures]]


func assert_true(cond: bool, msg: String = "Expected true") -> void:
	if not cond:
		failures.append(msg)


func assert_false(cond: bool, msg: String = "Expected false") -> void:
	if cond:
		failures.append(msg)


func assert_eq(actual: Variant, expected: Variant, msg: String = "") -> void:
	if actual != expected:
		failures.append("%s (expected=%s, actual=%s)" % [msg, str(expected), str(actual)])


func assert_approx(actual: float, expected: float, tol: float = 0.001, msg: String = "") -> void:
	if absf(actual - expected) > tol:
		failures.append("%s (expected=%f +/- %f, actual=%f)" % [msg, expected, tol, actual])
