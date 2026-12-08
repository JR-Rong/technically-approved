class_name BlueprintSerializer
extends RefCounted
## Lightweight (<1KB) JSON serializer / validator for 7x5 workbench contraptions.

const FORMAT_VERSION: int = 1


static func serialize(level_id: String, placements: Array) -> String:
	var parts: Array = []
	for item in placements:
		var entry: Dictionary = item
		parts.append({
			"x": int(entry.get("x", 0)),
			"y": int(entry.get("y", 0)),
			"id": String(entry.get("id", "")),
			"r": int(entry.get("r", 0)) % 4,
			"p": entry.get("p", {}),
		})
	var payload := {"v": FORMAT_VERSION, "lvl": level_id, "parts": parts}
	return JSON.stringify(payload, "", false)


static func deserialize(text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("BlueprintSerializer: invalid JSON blueprint.")
		return {}
	var data: Dictionary = parsed
	if int(data.get("v", 0)) != FORMAT_VERSION:
		push_warning("BlueprintSerializer: unsupported blueprint version.")
		return {}
	var raw_parts: Variant = data.get("parts", [])
	if typeof(raw_parts) != TYPE_ARRAY:
		return {}

	var clean: Array = []
	for item in raw_parts:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = item
		var id := String(entry.get("id", ""))
		if id.is_empty():
			continue
		var params: Variant = entry.get("p", {})
		clean.append({
			"x": int(entry.get("x", 0)),
			"y": int(entry.get("y", 0)),
			"id": id,
			"r": posmod(int(entry.get("r", 0)), 4),
			"p": params if typeof(params) == TYPE_DICTIONARY else {},
		})
	return {"level_id": String(data.get("lvl", "")), "placements": clean}


static func save_to_file(path: String, level_id: String, placements: Array) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(serialize(level_id, placements))
	file.close()
	return OK


static func load_from_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	return deserialize(FileAccess.get_file_as_string(path))
