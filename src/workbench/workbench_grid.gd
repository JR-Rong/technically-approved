class_name WorkbenchGrid
extends Node3D
## 7x5 construction workbench (1m x 1m cells) with neighbor auto-weld graph detection.

const GRID_WIDTH: int = 7
const GRID_HEIGHT: int = 5
const CELL_SIZE: float = 1.0

@export var draw_debug_markers: bool = true

# Key: Vector2i(x, y) -> Dictionary { "id": StringName, "rot": int, "params": Dictionary }
var cells: Dictionary = {}


func is_within_bounds(coord: Vector2i) -> bool:
	return coord.x >= 0 and coord.x < GRID_WIDTH and coord.y >= 0 and coord.y < GRID_HEIGHT


func grid_to_world(coord: Vector2i) -> Vector3:
	var local_x := (coord.x - (GRID_WIDTH - 1) * 0.5) * CELL_SIZE
	var local_y := (coord.y + 0.5) * CELL_SIZE
	return to_global(Vector3(local_x, local_y, 0.0))


func place_part(coord: Vector2i, part_id: StringName, rotation_steps: int = 0, params: Dictionary = {}) -> bool:
	if not is_within_bounds(coord) or cells.has(coord):
		return false
	cells[coord] = {
		"id": part_id,
		"rot": rotation_steps % 4,
		"params": params
	}
	return true


func remove_part(coord: Vector2i) -> void:
	cells.erase(coord)


func clear_all() -> void:
	cells.clear()


func get_adjacent_weld_pairs() -> Array[Array]:
	## Returns unique neighbor pairs [[coord_a, coord_b], ...] for auto-welding during delivery.
	var pairs: Array[Array] = []
	var directions := [Vector2i.RIGHT, Vector2i.UP]
	for coord: Vector2i in cells.keys():
		for dir: Vector2i in directions:
			var neighbor := coord + dir
			if cells.has(neighbor):
				pairs.append([coord, neighbor])
	return pairs


func export_placements() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for coord: Vector2i in cells.keys():
		var item: Dictionary = cells[coord]
		list.append({
			"x": coord.x,
			"y": coord.y,
			"id": String(item["id"]),
			"r": item["rot"],
			"p": item["params"]
		})
	return list
