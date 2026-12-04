extends SceneTree

const JUNIT_REPORT_PATH: String = "res://results/junit.xml"
const CUCUMBER_REPORT_PATH: String = "res://results/cucumber.json"


func _initialize() -> void:
	var converter: GutReportConverter = GutReportConverter.new()
	var error: Error = converter.write_cucumber_json(JUNIT_REPORT_PATH, CUCUMBER_REPORT_PATH)
	if error != OK:
		quit(1)
		return

	print("Cucumber JSON report saved to %s" % CUCUMBER_REPORT_PATH)
	quit()
