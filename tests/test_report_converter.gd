extends GutTest

const CONVERTER: Script = preload("res://tools/gut_report_converter.gd")
const SAMPLE_JUNIT: String = """
<testsuites>
  <testsuite name="tests/test_player.gd">
    <testcase name="passes" time="0.125" status="pass"></testcase>
    <testcase name="fails" time="0.25" status="fail">
      <failure message="failed"><![CDATA[expected a reachable platform]]></failure>
    </testcase>
    <testcase name="also fails" time="0.5" status="fail">
      <failure message="failed"><![CDATA[Unicode failure: área de teste]]></failure>
    </testcase>
    <testcase name="is pending" time="0" status="pending">
      <skipped message="pending"></skipped>
    </testcase>
  </testsuite>
</testsuites>
"""


func test_converts_pass_fail_and_pending_scenarios() -> void:
	var converter: GutReportConverter = CONVERTER.new() as GutReportConverter
	var conversion: Dictionary = converter.convert_xml(SAMPLE_JUNIT)
	var features: Array = conversion["features"]
	var scenarios: Array = features[0]["elements"]
	var passed_result: Dictionary = scenarios[0]["steps"][0]["result"]
	var failed_result: Dictionary = scenarios[1]["steps"][0]["result"]
	var second_failed_result: Dictionary = scenarios[2]["steps"][0]["result"]
	var pending_result: Dictionary = scenarios[3]["steps"][0]["result"]

	assert_eq(conversion["error"], "")
	assert_eq(features.size(), 1)
	assert_eq(scenarios.size(), 4)
	assert_eq(passed_result["status"], "passed")
	assert_eq(passed_result["duration"], 125_000_000)
	assert_eq(failed_result["status"], "failed")
	assert_eq(failed_result["error_message"], "expected a reachable platform")
	assert_eq(second_failed_result["error_message"], "Unicode failure: área de teste")
	assert_eq(pending_result["status"], "skipped")


func test_rejects_malformed_or_empty_junit_reports() -> void:
	var converter: GutReportConverter = CONVERTER.new() as GutReportConverter
	var malformed: Dictionary = converter.convert_xml("<testsuites>")
	var empty: Dictionary = converter.convert_xml("<testsuites></testsuites>")

	assert_false(str(malformed["error"]).is_empty())
	assert_false(str(empty["error"]).is_empty())
