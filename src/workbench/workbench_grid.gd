class_name WorkbenchGrid
extends RefCounted
## Pure data layer for the 7x5 construction workbench: placement, rotation,
## multi-cell footprints, neighbour auto-weld graph and blueprint IO.

const GRID_WIDTH: int = 7
const GRID_HEIGHT: int = 5
const CELL_SIZE: float = 1.0

var width: int = GRID_WIDTH
var height: int = GRID_HEIGHT
var cell_size: float = CELL_SIZE

# anchor cell (bottom-left of footprint) -> {"id": StringName, "rot": int, "params": Dictionary}
var parts: Dictionary = {}
# every covered cell -> anchor cell
var owner_map: Dictionary = {}


func is_within_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < width and cell.y >= 0 and cell.y < height


func footprint_size(part_id: StringName, rot: int, params: Dictionary = {}) -> Vector2i:
	var base := PartRegistry.get_size(part_id, params)
	if posmod(rot, 2) == 1:
		return Vector2i(base.y, base.x)
	return base


func footprint_cells(anchor: Vector2i, part_id: StringName, rot: int, params: Dictionary = {}) -> Array:
	var size := footprint_size(part_id, rot, params)
	var cells: Array = []
	for dx in size.x:
		for dy in size.y:
			cells.append(anchor + Vector2i(dx, dy))
	return cells


func can_place(anchor: Vector2i, part_id: StringName, rot: int = 0, params: Dictionary = {}) -> bool:
	if not PartRegistry.has_part(part_id):
		return false
	for cell in footprint_cells(anchor, part_id, rot, params):
		if not is_within_bounds(cell):
			return false
		if owner_map.has(cell):
			return false
	return true


func place(anchor: Vector2i, part_id: StringName, rot: int = 0, params: Dictionary = {}) -> bool:
	if not can_place(anchor, part_id, rot, params):
		return false
	parts[anchor] = {"id": part_id, "rot": posmod(rot, 4), "params": params.duplicate(true)}
	for cell in footprint_cells(anchor, part_id, rot, params):
		owner_map[cell] = anchor
	return true


func remove_at_cell(cell: Vector2i) -> bool:
	if not owner_map.has(cell):
		return false
	var anchor: Vector2i = owner_map[cell]
	remove_anchor(anchor)
	return true


func remove_anchor(anchor: Vector2i) -> void:
	if not parts.has(anchor):
		return
	var entry: Dictionary = parts[anchor]
	for cell in footprint_cells(anchor, entry["id"], entry["rot"], entry["params"]):
		owner_map.erase(cell)
	parts.erase(anchor)


func clear_all() -> void:
	parts.clear()
	owner_map.clear()


func part_at_cell(cell: Vector2i) -> Dictionary:
	if not owner_map.has(cell):
		return {}
	var anchor: Vector2i = owner_map[cell]
	return parts.get(anchor, {})


func anchor_at_cell(cell: Vector2i) -> Vector2i:
	return owner_map.get(cell, Vector2i(-1, -1))


func get_weld_pairs() -> Array:
	var pairs: Array = []
	var seen: Dictionary = {}
	for cell in owner_map.keys():
		var anchor: Vector2i = owner_map[cell]
		for dir in [Vector2i.RIGHT, Vector2i.UP]:
			var neighbour: Vector2i = cell + dir
			if not owner_map.has(neighbour):
				continue
			var other: Vector2i = owner_map[neighbour]
			if other == anchor:
				continue
			var key := "%d,%d|%d,%d" % [anchor.x, anchor.y, other.x, other.y]
			var reverse := "%d,%d|%d,%d" % [other.x, other.y, anchor.x, anchor.y]
			if seen.has(key) or seen.has(reverse):
				continue
			seen[key] = true
			pairs.append([anchor, other])
	return pairs


func get_used_part_ids() -> Array:
	var ids: Array = []
	for entry in parts.values():
		if not ids.has(entry["id"]):
			ids.append(entry["id"])
	return ids


func cell_center_local(anchor: Vector2i, part_id: StringName, rot: int, params: Dictionary = {}) -> Vector3:
	var size := footprint_size(part_id, rot, params)
	return Vector3(
		(float(anchor.x) + float(size.x) * 0.5) * cell_size,
		(float(anchor.y) + float(size.y) * 0.5) * cell_size,
		0.0
	)


func export_placements() -> Array:
	var list: Array = []
	var anchors: Array = parts.keys()
	anchors.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y == b.y:
			return a.x < b.x
		return a.y > b.y
	)
	for anchor: Vector2i in anchors:
		var entry: Dictionary = parts[anchor]
		list.append({
			"x": anchor.x,
			"y": anchor.y,
			"id": String(entry["id"]),
			"r": int(entry["rot"]),
			"p": entry["params"],
		})
	return list


func import_placements(placements: Array) -> bool:
	clear_all()
	var ok := true
	for item in placements:
		if typeof(item) != TYPE_DICTIONARY:
			ok = false
			continue
		var entry: Dictionary = item
		var anchor := Vector2i(int(entry.get("x", 0)), int(entry.get("y", 0)))
		var part_id := StringName(String(entry.get("id", "")))
		var rot := posmod(int(entry.get("r", 0)), 4)
		var params: Dictionary = entry.get("p", {}) if typeof(entry.get("p", {})) == TYPE_DICTIONARY else {}
		if not place(anchor, part_id, rot, params):
			ok = false
	return ok


func is_empty() -> bool:
	return parts.is_empty()


func to_blueprint(level_id: String) -> String:
	return BlueprintSerializer.serialize(level_id, export_placements())
