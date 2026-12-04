class_name GutReportConverter
extends RefCounted

const CDATA_START: String = "<![CDATA["
const CDATA_END: String = "]]>"


func convert_xml(xml_text: String) -> Dictionary:
	var parser: XMLParser = XMLParser.new()
	var open_error: Error = parser.open_buffer(xml_text.to_utf8_buffer())
	if open_error != OK:
		return _conversion_error("Could not read JUnit XML: %s" % parser.get_error_message())

	var cdata_sections: Array[String] = _extract_cdata_sections(xml_text)
	var features: Array[Dictionary] = []
	var current_feature: Dictionary = {}
	var current_result: Dictionary = {}
	var failure_element: String = ""
	var test_count: int = 0
	var cdata_index: int = 0

	while true:
		var read_error: Error = parser.read()
		if read_error == ERR_FILE_EOF:
			break
		if read_error != OK:
			return _conversion_error("Could not parse JUnit XML: %s" % parser.get_error_message())

		match parser.get_node_type():
			XMLParser.NODE_ELEMENT:
				var element_name: String = parser.get_node_name()
				match element_name:
					"testsuite":
						var feature_name: String = parser.get_named_attribute_value_safe("name")
						current_feature = {
							"name": feature_name,
							"uri": feature_name,
							"keyword": "Feature",
							"elements": []
						}
						features.append(current_feature)
					"testcase":
						if current_feature.is_empty():
							return _conversion_error("JUnit testcase is not inside a testsuite.")

						var test_name: String = parser.get_named_attribute_value_safe("name")
						var cucumber_status: String = _cucumber_status(
							parser.get_named_attribute_value_safe("status")
						)
						if cucumber_status.is_empty():
							return _conversion_error("JUnit testcase has an unsupported status.")

						var duration_seconds: float = parser.get_named_attribute_value_safe(
							"time"
						).to_float()
						var result: Dictionary = {
							"status": cucumber_status,
							"duration": maxi(0, int(round(duration_seconds * 1_000_000_000.0)))
						}
						var scenario: Dictionary = {
							"id": "%s;%s" % [current_feature["name"], test_name],
							"keyword": "Scenario",
							"name": test_name,
							"start_timestamp": Time.get_datetime_string_from_system(
								true,
								false
							) + "Z",
							"type": "scenario",
							"steps": [{"keyword": "Then ", "name": test_name, "result": result}]
						}
						var elements: Array = current_feature["elements"]
						elements.append(scenario)
						current_result = result
						test_count += 1
					"failure", "error":
						if not current_result.is_empty():
							current_result["status"] = "failed"
							var message: String = parser.get_named_attribute_value_safe("message")
							if not message.is_empty():
								current_result["error_message"] = message
							failure_element = element_name
					"skipped":
						if not current_result.is_empty():
							current_result["status"] = "skipped"
			XMLParser.NODE_TEXT, XMLParser.NODE_CDATA:
				var node_data: String = ""
				if parser.get_node_type() == XMLParser.NODE_CDATA:
					if cdata_index >= cdata_sections.size():
						return _conversion_error("JUnit XML contains an invalid CDATA section.")
					node_data = cdata_sections[cdata_index]
					cdata_index += 1
				else:
					node_data = parser.get_node_data()
				if not failure_element.is_empty() and not current_result.is_empty():
					var failure_text: String = node_data.strip_edges()
					if not failure_text.is_empty():
						var message: String = str(current_result.get("error_message", ""))
						if message.is_empty() or message == "failed":
							current_result["error_message"] = failure_text
						else:
							current_result["error_message"] = message + "\n" + failure_text
			XMLParser.NODE_ELEMENT_END:
				match parser.get_node_name():
					"failure", "error":
						failure_element = ""
					"testcase":
						current_result = {}
					"testsuite":
						current_feature = {}

	if test_count == 0:
		return _conversion_error("JUnit XML contains no testcases.")

	return {"error": "", "features": features}


func write_cucumber_json(junit_path: String, output_path: String) -> Error:
	var junit_file: FileAccess = FileAccess.open(junit_path, FileAccess.READ)
	if junit_file == null:
		var open_error: Error = FileAccess.get_open_error()
		push_error("Could not open JUnit report %s: %s" % [junit_path, open_error])
		return open_error

	var conversion: Dictionary = convert_xml(junit_file.get_as_text())
	junit_file.close()
	var conversion_error: String = str(conversion.get("error", ""))
	if not conversion_error.is_empty():
		push_error(conversion_error)
		return ERR_PARSE_ERROR

	var output_file: FileAccess = FileAccess.open(output_path, FileAccess.WRITE)
	if output_file == null:
		var open_error: Error = FileAccess.get_open_error()
		push_error("Could not create Cucumber report %s: %s" % [output_path, open_error])
		return open_error

	output_file.store_string(JSON.stringify(conversion["features"], "\t") + "\n")
	var write_error: Error = output_file.get_error()
	output_file.close()
	if write_error != OK:
		push_error("Could not write Cucumber report %s: %s" % [output_path, write_error])
	return write_error


func _conversion_error(message: String) -> Dictionary:
	return {"error": message, "features": []}


func _extract_cdata_sections(xml_text: String) -> Array[String]:
	var sections: Array[String] = []
	var search_from: int = 0
	while true:
		var section_start: int = xml_text.find(CDATA_START, search_from)
		if section_start < 0:
			break
		var content_start: int = section_start + CDATA_START.length()
		var section_end: int = xml_text.find(CDATA_END, content_start)
		if section_end < 0:
			return []
		sections.append(xml_text.substr(content_start, section_end - content_start))
		search_from = section_end + CDATA_END.length()
	return sections


func _cucumber_status(junit_status: String) -> String:
	match junit_status:
		"pass":
			return "passed"
		"fail":
			return "failed"
		"pending":
			return "skipped"
		_:
			return ""
