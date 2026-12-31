class_name JUnitReporter
extends RefCounted
## Serializes real TestSuite results into standard JUnit XML for GitHub Actions & CI tools.


static func write_report(output_path: String, suites: Array[TestSuite]) -> Error:
	var dir_path: String = output_path.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(dir_path)

	var total_tests: int = 0
	var total_failures: int = 0
	var total_time: float = 0.0
	for s: TestSuite in suites:
		total_tests += s.passed + s.failed
		total_failures += s.failed
		total_time += s.duration_sec

	var lines: PackedStringArray = PackedStringArray()
	lines.append('<?xml version="1.0" encoding="UTF-8"?>')
	lines.append(
		'<testsuites name="PajaritoSaltadorQA" tests="%d" failures="%d" time="%.6f">'
		% [total_tests, total_failures, total_time]
	)

	for s: TestSuite in suites:
		var suite_tests: int = s.passed + s.failed
		lines.append(
			'  <testsuite name="%s" tests="%d" failures="%d" time="%.6f">'
			% [_escape(s.suite_name), suite_tests, s.failed, s.duration_sec]
		)
		for tc: Dictionary in s.case_results:
			var tc_name: String = _escape(str(tc["name"]))
			var tc_class: String = _escape(str(tc["classname"]))
			var tc_time: float = float(tc["time"])
			if bool(tc["passed"]):
				lines.append(
					'    <testcase classname="%s" name="%s" time="%.6f" />'
					% [tc_class, tc_name, tc_time]
				)
			else:
				var msg: String = _escape(str(tc["message"]))
				lines.append(
					'    <testcase classname="%s" name="%s" time="%.6f">'
					% [tc_class, tc_name, tc_time]
				)
				lines.append('      <failure message="%s">%s</failure>' % [msg, msg])
				lines.append('    </testcase>')
		lines.append('  </testsuite>')

	lines.append('</testsuites>')

	var file: FileAccess = FileAccess.open(output_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string("\n".join(lines) + "\n")
	file.close()
	return OK


static func _escape(text: String) -> String:
	return (
		text.replace("&", "&amp;")
		.replace("<", "&lt;")
		.replace(">", "&gt;")
		.replace('"', "&quot;")
		.replace("'", "&apos;")
	)
