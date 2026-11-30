extends SceneTree
## Headless test entry point, for CI and the terminal:
##
##   godot --headless --path . --import
##   godot --headless --path . -s res://tools/run_tests.gd
##   godot --headless --path . -s res://tools/run_tests.gd -- --suite=sim --test=burn
##
## Runs the same res://tests/test_*.gd suites (McpTestSuite) that the editor's MCP test
## runner does, so there's one set of tests for both. Exits 1 on any failure.

const TESTS_DIR := "res://tests"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var suite_filter := _arg(args, "--suite=")
	var test_filter := _arg(args, "--test=")

	var problems: PackedStringArray = []
	var suites: Array = []
	for file in ResourceLoader.list_directory(TESTS_DIR):
		if not (file.begins_with("test_") and file.ends_with(".gd")):
			continue
		var script := load(TESTS_DIR.path_join(file)) as GDScript
		if script == null or not script.can_instantiate():
			problems.append("%s: failed to load (parse error?)" % file)
			continue
		var suite: Variant = script.new()
		if suite is McpTestSuite:
			suites.append(suite)
		else:
			problems.append("%s: not an McpTestSuite" % file)
	suites.sort_custom(func(a: McpTestSuite, b: McpTestSuite) -> bool: return a.suite_name() < b.suite_name())

	var runner := McpTestRunner.new()
	var results := runner.run_suites(suites, suite_filter, test_filter, {}, true)

	for r: Dictionary in results.get("results", []):
		var mark := "SKIP" if r.get("skipped", false) else ("ok  " if r.passed else "FAIL")
		var line := "%s %s.%s" % [mark, r.suite, r.test]
		if not r.passed or r.get("skipped", false):
			line += "  -- " + str(r.get("message", ""))
		print(line)
	for p in problems:
		print("FAIL ", p)

	print("\n%d passed, %d failed, %d skipped in %d ms" % [
		results.passed, results.failed, results.skipped, results.duration_ms])
	var ok: bool = results.failed == 0 and problems.is_empty() and results.total > 0
	quit(0 if ok else 1)


static func _arg(args: PackedStringArray, prefix: String) -> String:
	for a in args:
		if a.begins_with(prefix):
			return a.substr(prefix.length())
	return ""
