class_name WorkbenchView
extends Node3D
## Visual layer of the 7x5 board: backdrop grid, frozen part previews, hover highlight.

var grid: WorkbenchGrid
var preview_root: Node3D
var highlight: MeshInstance3D
var gizmo: Node3D
var _highlight_material: StandardMaterial3D
var _gizmo_material: StandardMaterial3D
var _gizmo_body: Node3D


func setup(width: int, height: int, cell_size: float = 1.0) -> void:
	grid = WorkbenchGrid.new()
	grid.width = width
	grid.height = height
	grid.cell_size = cell_size

	_build_backdrop()

	preview_root = Node3D.new()
	preview_root.name = "PreviewRoot"
	add_child(preview_root)

	highlight = MeshInstance3D.new()
	var highlight_mesh := BoxMesh.new()
	highlight_mesh.size = Vector3(1.0, 1.0, 0.06)
	highlight.mesh = highlight_mesh
	_highlight_material = StandardMaterial3D.new()
	_highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight_material.albedo_color = Color(0.4, 1.0, 0.5, 0.28)
	highlight.material_override = _highlight_material
	highlight.position = Vector3(0.5, 0.5, 0.3)
	highlight.visible = false
	add_child(highlight)

	_build_gizmo()


func _build_gizmo() -> void:
	gizmo = Node3D.new()
	gizmo.name = "RotationGizmo"
	add_child(gizmo)

	_gizmo_material = StandardMaterial3D.new()
	_gizmo_material.albedo_color = Color(1.0, 0.82, 0.25)
	_gizmo_material.emission_enabled = true
	_gizmo_material.emission = Color(1.0, 0.7, 0.15)
	_gizmo_material.emission_energy_multiplier = 1.4
	_gizmo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	_gizmo_body = Node3D.new()
	gizmo.add_child(_gizmo_body)

	var shaft := MeshInstance3D.new()
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.035
	shaft_mesh.bottom_radius = 0.035
	shaft_mesh.height = 0.7
	shaft.mesh = shaft_mesh
	shaft.rotation_degrees = Vector3(0.0, 0.0, -90.0)
	shaft.position = Vector3(0.35, 0.0, 0.0)
	shaft.material_override = _gizmo_material
	_gizmo_body.add_child(shaft)

	var head := MeshInstance3D.new()
	var head_mesh := CylinderMesh.new()
	head_mesh.top_radius = 0.0
	head_mesh.bottom_radius = 0.1
	head_mesh.height = 0.24
	head.mesh = head_mesh
	head.rotation_degrees = Vector3(0.0, 0.0, -90.0)
	head.position = Vector3(0.82, 0.0, 0.0)
	head.material_override = _gizmo_material
	_gizmo_body.add_child(head)

	gizmo.visible = false


func _build_backdrop() -> void:
	var plate := MeshInstance3D.new()
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(grid.width * grid.cell_size, grid.height * grid.cell_size, 0.25)
	plate.mesh = plate_mesh
	var plate_material := StandardMaterial3D.new()
	plate_material.albedo_color = Color(0.14, 0.16, 0.21)
	plate_material.roughness = 0.95
	plate.material_override = plate_material
	plate.position = Vector3(grid.width * 0.5, grid.height * 0.5, -0.35)
	add_child(plate)

	var line_color := Color(0.3, 0.33, 0.4)
	var line_material := StandardMaterial3D.new()
	line_material.albedo_color = line_color
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for i in grid.width + 1:
		var v := MeshInstance3D.new()
		var v_mesh := BoxMesh.new()
		v_mesh.size = Vector3(0.02, grid.height, 0.03)
		v.mesh = v_mesh
		v.material_override = line_material
		v.position = Vector3(i * grid.cell_size, grid.height * 0.5, -0.2)
		add_child(v)

	for j in grid.height + 1:
		var h := MeshInstance3D.new()
		var h_mesh := BoxMesh.new()
		h_mesh.size = Vector3(grid.width, 0.02, 0.03)
		h.mesh = h_mesh
		h.material_override = line_material
		h.position = Vector3(grid.width * 0.5, j * grid.cell_size, -0.2)
		add_child(h)


func refresh_previews() -> void:
	clear_previews()
	for anchor in grid.parts.keys():
		var entry: Dictionary = grid.parts[anchor]
		var node := PartFactory.create(entry["id"], entry["params"])
		if node == null:
			continue
		preview_root.add_child(node)
		node.global_position = cell_center_world(anchor, entry["id"], entry["rot"], entry["params"])
		node.rotation.z = float(entry["rot"]) * PI * 0.5
		_freeze_recursive(node)


func clear_previews() -> void:
	for child in preview_root.get_children():
		child.queue_free()


func _freeze_recursive(node: Node) -> void:
	for child in node.get_children():
		_freeze_recursive(child)
	if node is RigidBody3D:
		var body: RigidBody3D = node
		body.freeze = true
		body.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		body.collision_layer = 0
		body.collision_mask = 0
		body.process_mode = Node.PROCESS_MODE_DISABLED


func set_previews_visible(value: bool) -> void:
	preview_root.visible = value


func world_to_cell(world_pos: Vector3) -> Vector2i:
	var local := to_local(world_pos)
	return Vector2i(floori(local.x / grid.cell_size), floori(local.y / grid.cell_size))


func cell_center_world(anchor: Vector2i, part_id: StringName, rot: int, params: Dictionary) -> Vector3:
	return to_global(grid.cell_center_local(anchor, part_id, rot, params))


func show_highlight(anchor: Vector2i, part_id: StringName, rot: int, params: Dictionary, valid: bool) -> void:
	var size := grid.footprint_size(part_id, rot, params)
	var center := grid.cell_center_local(anchor, part_id, rot, params)
	highlight.position = Vector3(center.x, center.y, 0.28)
	highlight.scale = Vector3(float(size.x) * 0.96, float(size.y) * 0.96, 1.0)
	_highlight_material.albedo_color = Color(0.4, 1.0, 0.5, 0.28) if valid else Color(1.0, 0.3, 0.25, 0.35)
	highlight.visible = true

	gizmo.position = Vector3(center.x, center.y, 0.62)
	gizmo.rotation.z = _axis_base_angle(part_id) + float(rot) * PI * 0.5
	gizmo.visible = true


func _axis_base_angle(part_id: StringName) -> float:
	var axis := PartRegistry.action_axis(part_id)
	if axis.is_equal_approx(Vector3.UP):
		return PI * 0.5
	if axis.is_equal_approx(Vector3.LEFT):
		return PI
	if axis.is_equal_approx(Vector3.DOWN):
		return -PI * 0.5
	return 0.0


func pulse_gizmo() -> void:
	if not gizmo.visible:
		return
	gizmo.scale = Vector3(1.25, 1.25, 1.25)
	var tween := create_tween()
	tween.tween_property(gizmo, "scale", Vector3.ONE, 0.16)


func hide_highlight() -> void:
	highlight.visible = false
	gizmo.visible = false
