class_name BlueprintSerializer
extends RefCounted
## Lightweight (<1KB) JSON serializer/deserializer for 7x5 workbench contraptions.

const FORMAT_VERSION: int = 1


static func serialize(level_id: String, placements: Array[Dictionary]) -> String:
	var payload := {
		"v": FORMAT_VERSION,
		"lvl": level_id,
		"parts": placements
	}
	return JSON.stringify(payload)


static func deserialize(json_text: String) -> Dictionary:
	var parsed = JSON.parse_string(json_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("BlueprintSerializer: Invalid JSON blueprint.")
		return {}
	return parsed
