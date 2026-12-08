extends Node3D
## Gameplay scene: staged whitebox set + 7x5 workbench + malicious-compliance judge.

const GRID_WIDTH := 7
const GRID_HEIGHT := 5
const SETTLE_SPEED := 0.35
const SETTLE_SECONDS := 1.2

var level_def: Dictionary = {}
var workbench: WorkbenchView
var hud: Hud
var judge: ComplianceJudge
var dummy: RagdollDummy
var contraption_root: Node3D

var selected_part: StringName = &"wood_box"
var rotation_steps: int = 0
var plank_mode: bool = false
var prop_watermelon: bool = false

var elapsed: float = 0.0
var bodies: Dictionary = {}
var hovered_cell: Vector2i = Vector2i(-1, -1)

var _zone_ids: Dictionary = {}
var _used_part_ids: Array = []
var _finished: bool = false
var _settle_time: float = 0.0
var _punch_hits: int = 0
var _approve_timer: float = -1.0

const APPROVE_DELAY := 0.6

var _camera: Camera3D
var _camera_base: Vector3 = Vector3.ZERO
var _follow_enabled: bool = false
var _follow_min: float = -8.0
var _follow_max: float = 8.0
var _shake: float = 0.0
var _last_hit_fx_ms: int = 0


func _ready() -> void:
	level_def = LevelDefinitions.get_level(GameManager.current_level_index)
	if level_def.is_empty():
		GameManager.current_level_index = 0
		level_def = LevelDefinitions.get_level(0)

	_build_environment()
	_build_world()
	_build_ui()
	GameManager.reset_run()


# --- Environment ------------------------------------------------------------

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.03, 0.05, 0.1)
	sky_material.sky_horizon_color = Color(0.16, 0.19, 0.28)
	sky_material.ground_bottom_color = Color(0.02, 0.03, 0.04)
	sky_material.ground_horizon_color = Color(0.1, 0.11, 0.14)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.glow_enabled = true
	environment.glow_intensity = 0.55
	environment.glow_bloom = 0.08
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.12, 0.15, 0.22)
	environment.fog_density = 0.006
	world_env.environment = environment
	add_child(world_env)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-42.0, -38.0, 0.0)
	light.light_energy = 1.2
	light.shadow_enabled = true
	add_child(light)

	var camera_def: Dictionary = level_def.get("camera", {})
	_camera = Camera3D.new()
	_camera.fov = float(camera_def.get("fov", 30.0))
	_camera_base = camera_def.get("position", Vector3(0.0, 6.0, 22.0))
	_camera.position = _camera_base
	_camera.rotation_degrees.x = float(camera_def.get("pitch", -6.0))
	_camera.current = true
	add_child(_camera)
	_follow_enabled = bool(camera_def.get("follow", false))
	_follow_min = float(camera_def.get("follow_min", _camera_base.x - 8.0))
	_follow_max = float(camera_def.get("follow_max", _camera_base.x + 8.0))


func _process(delta: float) -> void:
	if _camera == null:
		return
	var target := _camera_base
	if GameManager.phase == GameState.Phase.SIMULATE and _follow_enabled and is_instance_valid(dummy):
		var torso := dummy.get_torso()
		if torso != null:
			target.x = clampf(torso.global_position.x, _follow_min, _follow_max)
	var weight := 1.0 - exp(-3.2 * delta)
	_camera.position = _camera.position.lerp(target, weight)
	if _shake > 0.002:
		_camera.position += Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * _shake
		_shake = maxf(0.0, _shake - delta * 2.4)


func add_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


# --- World ------------------------------------------------------------------

func _build_world() -> void:
	_build_floor()
	_build_platform()
	_build_fixtures()
	_build_goal()
	_build_workbench()
	_build_stage()


func _build_floor() -> void:
	var floor_body := StaticBody3D.new()
	floor_body.name = "Floor"
	add_child(floor_body)

	var shape := BoxShape3D.new()
	shape.size = Vector3(48.0, 1.0, 8.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0.0, -0.5, 0.0)
	floor_body.add_child(collider)

	var mesh := BoxMesh.new()
	mesh.size = shape.size
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.position = Vector3(0.0, -0.5, 0.0)
	mesh_instance.material_override = PartBase.make_material(Color(0.11, 0.12, 0.15))
	floor_body.add_child(mesh_instance)

	# street lane dashes
	for i in 12:
		var dash := MeshInstance3D.new()
		var dash_mesh := BoxMesh.new()
		dash_mesh.size = Vector3(1.6, 0.02, 0.16)
		dash.mesh = dash_mesh
		dash.position = Vector3(-20.0 + i * 3.6, 0.02, 2.4)
		dash.material_override = PartBase.make_material(Color(0.75, 0.72, 0.55), 0.4)
		add_child(dash)


func _build_platform() -> void:
	var platform: Dictionary = level_def.get("platform", {})
	var x0 := float(platform.get("x0", -10.0))
	var x1 := float(platform.get("x1", -3.0))
	var top := float(platform.get("top", 6.0))
	var depth := float(platform.get("depth", 3.2))
	var width := x1 - x0

	var platform_body := StaticBody3D.new()
	platform_body.name = "Platform"
	add_child(platform_body)

	var shape := BoxShape3D.new()
	shape.size = Vector3(width, 1.0, depth)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3((x0 + x1) * 0.5, top - 0.5, 0.0)
	platform_body.add_child(collider)

	var mesh := BoxMesh.new()
	mesh.size = shape.size
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.position = collider.position
	mesh_instance.material_override = PartBase.make_material(Color(0.26, 0.28, 0.34))
	platform_body.add_child(mesh_instance)

	var strip := MeshInstance3D.new()
	var strip_mesh := BoxMesh.new()
	strip_mesh.size = Vector3(width, 0.07, 0.12)
	strip.mesh = strip_mesh
	strip.position = Vector3((x0 + x1) * 0.5, top + 0.02, depth * 0.5)
	strip.material_override = PartBase.make_material(Color(0.85, 0.25, 0.2), 0.5)
	platform_body.add_child(strip)


func _build_fixtures() -> void:
	for fixture in level_def.get("fixtures", []):
		var fixture_body := StaticBody3D.new()
		fixture_body.name = "Fixture"
		add_child(fixture_body)
		var fixture_size: Vector3 = fixture.get("size", Vector3.ONE)
		var shape := BoxShape3D.new()
		shape.size = fixture_size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		fixture_body.add_child(collider)
		var mesh := BoxMesh.new()
		mesh.size = fixture_size
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.mesh = mesh
		mesh_instance.material_override = PartBase.make_material(fixture.get("color", Color(0.22, 0.24, 0.3)))
		fixture_body.add_child(mesh_instance)
		fixture_body.position = fixture.get("position", Vector3.ZERO)


func _build_goal() -> void:
	var goal: Dictionary = level_def.get("goal", {})
	if goal.is_empty():
		return
	var goal_pos: Vector3 = goal.get("position", Vector3.ZERO)
	var goal_size: Vector3 = goal.get("size", Vector3.ONE * 1.5)

	var machine := StaticBody3D.new()
	machine.name = "PunchClock"
	machine.position = goal_pos
	machine.add_to_group("goal_structure")
	add_child(machine)

	var shape := BoxShape3D.new()
	shape.size = Vector3(0.9, 2.2, 1.1)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	machine.add_child(collider)

	var mesh := BoxMesh.new()
	mesh.size = shape.size
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.material_override = PartBase.make_material(Color(0.9, 0.88, 0.8), 0.15)
	machine.add_child(mesh_instance)

	var dial := CylinderMesh.new()
	dial.top_radius = 0.5
	dial.bottom_radius = 0.5
	dial.height = 0.12
	dial.radial_segments = 22
	var dial_instance := MeshInstance3D.new()
	dial_instance.mesh = dial
	dial_instance.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	dial_instance.position = Vector3(0.0, 0.35, 0.62)
	dial_instance.material_override = PartBase.make_material(Color(0.98, 0.94, 0.7), 0.8)
	machine.add_child(dial_instance)

	var label := Label3D.new()
	label.text = String(goal.get("label", "目标"))
	label.font = UiTheme.system_font()
	label.font_size = 96
	label.pixel_size = 0.004
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.85, 0.4)
	label.outline_size = 14
	label.position = goal_pos + Vector3(0.0, 2.2, 0.0)
	add_child(label)

	var zone := Area3D.new()
	zone.name = "GoalZone"
	zone.position = goal_pos
	add_child(zone)
	var zone_shape := BoxShape3D.new()
	zone_shape.size = goal_size
	var zone_collider := CollisionShape3D.new()
	zone_collider.shape = zone_shape
	zone.add_child(zone_collider)
	zone.body_entered.connect(_on_zone_entered)
	zone.body_exited.connect(_on_zone_exited)

	var zone_mesh := BoxMesh.new()
	zone_mesh.size = goal_size
	var zone_instance := MeshInstance3D.new()
	zone_instance.mesh = zone_mesh
	var zone_material := StandardMaterial3D.new()
	zone_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	zone_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	zone_material.albedo_color = Color(0.35, 0.95, 0.45, 0.045)
	zone_instance.material_override = zone_material
	zone.add_child(zone_instance)


func _build_workbench() -> void:
	var workbench_def: Dictionary = level_def.get("workbench", {})
	workbench = WorkbenchView.new()
	workbench.name = "Workbench"
	add_child(workbench)
	workbench.position = workbench_def.get("origin", Vector3(-10.0, 6.0, 0.0))
	workbench.setup(GRID_WIDTH, GRID_HEIGHT, 1.0)
	workbench.refresh_previews()


# --- Stage dressing ---------------------------------------------------------

func _build_stage() -> void:
	var stage := String(level_def.get("stage", "city"))
	if stage == "spa":
		_build_spa_stage()
	else:
		_build_city_stage()


func _build_city_stage() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261207
	for i in 9:
		var height := rng.randf_range(7.0, 19.0)
		var width := rng.randf_range(2.6, 4.6)
		var x := -24.0 + i * 5.6
		var building := MeshInstance3D.new()
		var building_mesh := BoxMesh.new()
		building_mesh.size = Vector3(width, height, 1.4)
		building.mesh = building_mesh
		building.position = Vector3(x, height * 0.5 - 1.0, -10.5)
		building.material_override = PartBase.make_material(Color(0.07, 0.09, 0.14))
		add_child(building)

		var window_material := PartBase.make_material(Color(1.0, 0.82, 0.45), 1.6)
		var rows := int(height / 1.7)
		for row in rows:
			for col in 3:
				if rng.randf() < 0.35:
					continue
				var window := MeshInstance3D.new()
				var window_mesh := BoxMesh.new()
				window_mesh.size = Vector3(0.34, 0.5, 0.06)
				window.mesh = window_mesh
				window.position = Vector3(x - width * 0.3 + col * width * 0.3, 0.6 + row * 1.7, -9.75)
				window.material_override = window_material
				add_child(window)

	var moon := MeshInstance3D.new()
	var moon_mesh := SphereMesh.new()
	moon_mesh.radius = 2.4
	moon_mesh.height = 4.8
	moon.mesh = moon_mesh
	moon.position = Vector3(17.0, 16.0, -16.0)
	moon.material_override = PartBase.make_material(Color(0.95, 0.93, 0.82), 1.2)
	add_child(moon)

	var moon_light := OmniLight3D.new()
	moon_light.position = Vector3(17.0, 16.0, -14.0)
	moon_light.light_color = Color(0.6, 0.7, 1.0)
	moon_light.light_energy = 1.2
	moon_light.omni_range = 30.0
	add_child(moon_light)

	# office facade behind the workbench
	var platform: Dictionary = level_def.get("platform", {})
	var x0 := float(platform.get("x0", -10.0))
	var x1 := float(platform.get("x1", -3.0))
	var top := float(platform.get("top", 6.0))
	var facade_width := (x1 - x0) + 1.2
	var facade := MeshInstance3D.new()
	var facade_mesh := BoxMesh.new()
	facade_mesh.size = Vector3(facade_width, 6.4, 0.5)
	facade.mesh = facade_mesh
	facade.position = Vector3((x0 + x1) * 0.5, top + 2.6, -1.55)
	facade.material_override = PartBase.make_material(Color(0.16, 0.18, 0.23))
	add_child(facade)

	var office_window := PartBase.make_material(Color(0.55, 0.7, 0.9), 0.5)
	for row in 3:
		for col in 5:
			var window := MeshInstance3D.new()
			var window_mesh := BoxMesh.new()
			window_mesh.size = Vector3(0.8, 0.9, 0.06)
			window.mesh = window_mesh
			window.position = Vector3(
				x0 + 0.9 + col * 1.25,
				top + 1.1 + row * 1.5,
				-1.28
			)
			window.material_override = office_window
			add_child(window)


func _build_spa_stage() -> void:
	for i in 3:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-9.0 + i * 2.6, 8.2, 0.6)
		lamp.light_color = Color(1.0, 0.72, 0.45)
		lamp.light_energy = 2.2
		lamp.omni_range = 7.0
		add_child(lamp)

		var bulb := MeshInstance3D.new()
		var bulb_mesh := SphereMesh.new()
		bulb_mesh.radius = 0.22
		bulb_mesh.height = 0.44
		bulb.mesh = bulb_mesh
		bulb.position = lamp.position
		bulb.material_override = PartBase.make_material(Color(1.0, 0.85, 0.6), 2.0)
		add_child(bulb)

	var sign := Label3D.new()
	sign.text = "深层 SPA · 纯手工"
	sign.font = UiTheme.system_font()
	sign.font_size = 96
	sign.pixel_size = 0.005
	sign.modulate = Color(1.0, 0.7, 0.75)
	sign.outline_size = 12
	sign.position = Vector3(-7.0, 8.6, 1.2)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)


# --- UI ---------------------------------------------------------------------

func _build_ui() -> void:
	hud = Hud.new()
	add_child(hud)
	hud.build(level_def, GameManager.current_level_index)
	hud.part_selected.connect(_on_part_selected)
	hud.rotate_requested.connect(_rotate_selection)
	hud.clear_requested.connect(_clear_board)
	hud.deliver_requested.connect(_on_deliver)
	hud.save_requested.connect(_save_blueprint)
	hud.load_requested.connect(_load_blueprint)
	hud.retry_requested.connect(_on_retry)
	hud.next_requested.connect(_on_next)
	hud.menu_requested.connect(_on_menu)
	_update_direction_label()


func _on_part_selected(part_id: StringName) -> void:
	selected_part = part_id
	_update_direction_label()
	_refresh_hover()


func _rotate_selection() -> void:
	rotation_steps = (rotation_steps + 1) % 4
	workbench.pulse_gizmo()
	_update_direction_label()
	_refresh_hover()
	Audio.play("rotate")


func _update_direction_label() -> void:
	if not is_instance_valid(hud):
		return
	var axis := PartRegistry.action_axis(selected_part)
	var direction := axis.rotated(Vector3(0.0, 0.0, 1.0), float(rotation_steps) * PI * 0.5)
	var glyph := "→"
	if direction.y > 0.9:
		glyph = "↑"
	elif direction.y < -0.9:
		glyph = "↓"
	elif direction.x < -0.9:
		glyph = "←"
	hud.set_direction("朝向 %s   (%d°)" % [glyph, rotation_steps * 90])


func _clear_board() -> void:
	if GameManager.phase != GameState.Phase.BUILD:
		return
	workbench.grid.clear_all()
	workbench.refresh_previews()
	hud.toast("工作台已清空，甲方损失评估中。")


func _on_retry() -> void:
	GameManager.start_level(GameManager.current_level_index)


func _on_next() -> void:
	if LevelDefinitions.has_next(GameManager.current_level_index):
		GameManager.next_level()
	else:
		GameManager.back_to_menu()


func _on_menu() -> void:
	GameManager.back_to_menu()


func _current_params() -> Dictionary:
	var params: Dictionary = {}
	match selected_part:
		&"rocket":
			params["delay"] = hud.get_delay_value() if is_instance_valid(hud) else 1.0
		&"spring_punch":
			params["interval"] = 0.3
			params["delay"] = 0.0
		&"wood_box":
			params["long"] = plank_mode
		&"screaming_prop":
			params["variant"] = "watermelon" if prop_watermelon else "chicken"
	return params


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			_handle_key(key_event.keycode)

	if GameManager.phase != GameState.Phase.BUILD:
		return

	if event is InputEventMouseMotion:
		_update_hover_from_mouse()

	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed:
			if mouse_event.button_index == MOUSE_BUTTON_LEFT:
				_try_place()
			elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
				_try_remove()


func _handle_key(keycode: int) -> void:
	if keycode == KEY_ESCAPE:
		_on_menu()
		return
	if keycode == KEY_SPACE and GameManager.phase == GameState.Phase.BUILD:
		_on_deliver()
		return
	if keycode == KEY_R and GameManager.phase == GameState.Phase.BUILD:
		_rotate_selection()
		return
	if keycode == KEY_C and GameManager.phase == GameState.Phase.BUILD:
		_clear_board()
		return
	if keycode == KEY_H:
		hud.toggle_panels()
		return
	if keycode == KEY_L and GameManager.phase == GameState.Phase.BUILD:
		if selected_part == &"wood_box":
			plank_mode = not plank_mode
			hud.toast("木箱 -> 木板" if plank_mode else "木板 -> 木箱")
		elif selected_part == &"screaming_prop":
			prop_watermelon = not prop_watermelon
			hud.toast("尖叫鸡 -> 西瓜" if prop_watermelon else "西瓜 -> 尖叫鸡")
		_refresh_hover()
		return

	var index := keycode - KEY_1
	if index >= 0 and index < PartRegistry.ORDER.size():
		hud.select_part(PartRegistry.ORDER[index])
		selected_part = PartRegistry.ORDER[index]
		_update_direction_label()
		_refresh_hover()


func _update_hover_from_mouse() -> void:
	var cell := _cell_under_mouse()
	hovered_cell = cell
	_refresh_hover()


func _cell_under_mouse() -> Vector2i:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector2i(-1, -1)
	var mouse_position := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(mouse_position)
	var direction := camera.project_ray_normal(mouse_position)
	var plane := Plane(Vector3(0.0, 0.0, 1.0), 0.0)
	var point: Variant = plane.intersects_ray(from, direction)
	if point == null:
		return Vector2i(-1, -1)
	var hit: Vector3 = point
	return workbench.world_to_cell(hit)


func _anchor_for_cell(cell: Vector2i) -> Vector2i:
	var size := workbench.grid.footprint_size(selected_part, rotation_steps, _current_params())
	var anchor := cell
	anchor.x = clampi(anchor.x, 0, maxi(0, workbench.grid.width - size.x))
	anchor.y = clampi(anchor.y, 0, maxi(0, workbench.grid.height - size.y))
	return anchor


func _refresh_hover() -> void:
	if GameManager.phase != GameState.Phase.BUILD:
		workbench.hide_highlight()
		return
	if not workbench.grid.is_within_bounds(hovered_cell):
		workbench.hide_highlight()
		return
	var anchor := _anchor_for_cell(hovered_cell)
	var params := _current_params()
	var valid := workbench.grid.can_place(anchor, selected_part, rotation_steps, params)
	workbench.show_highlight(anchor, selected_part, rotation_steps, params, valid)


func _try_place() -> void:
	if not workbench.grid.is_within_bounds(hovered_cell):
		return
	var anchor := _anchor_for_cell(hovered_cell)
	var params := _current_params()
	if workbench.grid.place(anchor, selected_part, rotation_steps, params):
		workbench.refresh_previews()
		_refresh_hover()
		Audio.play("place")
	else:
		hud.toast("放不下：这个位置已经被占了。")


func _try_remove() -> void:
	if not workbench.grid.is_within_bounds(hovered_cell):
		return
	if workbench.grid.remove_at_cell(hovered_cell):
		workbench.refresh_previews()
		_refresh_hover()


func _on_deliver() -> void:
	if GameManager.phase != GameState.Phase.BUILD:
		return
	if workbench.grid.is_empty():
		hud.toast("工作台空空如也，甲方已经开始催了。")
		return

	_used_part_ids = workbench.grid.get_used_part_ids()
	_build_contraption()
	workbench.set_previews_visible(false)
	workbench.hide_highlight()

	judge = ComplianceJudge.new()
	judge.setup(level_def.get("conditions", []))
	judge.evaluate_parts(_used_part_ids)

	elapsed = 0.0
	_finished = false
	_settle_time = 0.0
	_punch_hits = 0
	_approve_timer = -1.0
	GameManager.begin_simulation()
	Audio.play("deliver")
	hud.toast("已交付！双手离开键盘，看物理表演。")


func _build_contraption() -> void:
	contraption_root = Node3D.new()
	contraption_root.name = "Contraption"
	add_child(contraption_root)
	bodies.clear()
	dummy = null

	for anchor in workbench.grid.parts.keys():
		var entry: Dictionary = workbench.grid.parts[anchor]
		var node := PartFactory.create(entry["id"], entry["params"])
		if node == null:
			continue
		contraption_root.add_child(node)
		node.global_position = workbench.cell_center_world(anchor, entry["id"], entry["rot"], entry["params"])
		node.rotation.z = float(entry["rot"]) * PI * 0.5
		bodies[anchor] = node
		if node is PartBase:
			node.on_delivered()
		if node is RagdollDummy:
			dummy = node
			_detach_dummy_bodies(node)
		if node is SpringPunchPart:
			node.punch_landed.connect(_on_punch_landed)

	if is_instance_valid(dummy):
		dummy.core_collided.connect(_on_dummy_collided)

	for pair in workbench.grid.get_weld_pairs():
		var node_a: Node3D = bodies.get(pair[0], null)
		var node_b: Node3D = bodies.get(pair[1], null)
		var body_a := _weld_body(node_a)
		var body_b := _weld_body(node_b)
		if body_a == null or body_b == null:
			continue
		var joint := BreakableWeldJoint3D.new()
		contraption_root.add_child(joint)
		joint.configure(body_a, body_b)
		joint.global_position = (body_a.global_position + body_b.global_position) * 0.5
		joint.joint_broken.connect(_on_joint_broken.bind(joint.global_position))
		_add_weld_bolt(joint.global_position)

	for body in contraption_root.find_children("*", "RigidBody3D", true, false):
		var rigid := body as RigidBody3D
		rigid.add_to_group("contraption")
	var assembly := contraption_root.find_children("*", "RigidBody3D", true, false)
	for i in assembly.size():
		for j in range(i + 1, assembly.size()):
			(assembly[i] as RigidBody3D).add_collision_exception_with(assembly[j] as RigidBody3D)


func _detach_dummy_bodies(dummy_node: RagdollDummy) -> void:
	# Joint3D binds bodies that are direct children of the joint parent;
	# reparent dummy parts next to every other part so welds and ragdoll joints bind.
	var children := dummy_node.get_children()
	for child in children:
		if not (child is Node3D):
			continue
		var node_3d := child as Node3D
		var saved := node_3d.global_transform
		dummy_node.remove_child(node_3d)
		contraption_root.add_child(node_3d)
		node_3d.global_transform = saved


func _add_weld_bolt(position: Vector3) -> void:
	var bolt := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.08
	mesh.bottom_radius = 0.08
	mesh.height = 0.16
	mesh.radial_segments = 10
	bolt.mesh = mesh
	bolt.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	bolt.position = position
	bolt.material_override = PartBase.make_material(Color(1.0, 0.72, 0.25), 1.2)
	contraption_root.add_child(bolt)


func _on_joint_broken(_a: Node, _b: Node, position: Vector3) -> void:
	_spawn_sparks(position, Color(1.0, 0.55, 0.2))
	Audio.play("break")
	add_shake(0.08)


func _weld_body(node: Node3D) -> RigidBody3D:
	if node == null:
		return null
	if node is RagdollDummy:
		return node.get_weld_body()
	if node is RigidBody3D:
		return node
	return null


func _on_dummy_collided(_other: Node, impact_speed: float) -> void:
	add_shake(clampf(impact_speed * 0.018, 0.0, 0.34))
	var now := Time.get_ticks_msec()
	if impact_speed > 3.0 and now - _last_hit_fx_ms > 90:
		_last_hit_fx_ms = now
		if is_instance_valid(dummy) and dummy.get_torso() != null:
			_spawn_sparks(dummy.get_torso().global_position, Color(1.0, 0.4, 0.3))
		Audio.play("hit")


func _spawn_sparks(origin: Vector3, color: Color) -> void:
	var particles := CPUParticles3D.new()
	particles.one_shot = true
	particles.amount = 14
	particles.lifetime = 0.5
	particles.explosiveness = 0.9
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.initial_velocity_min = 2.5
	particles.initial_velocity_max = 6.5
	particles.gravity = Vector3(0.0, -9.0, 0.0)
	particles.scale_amount_min = 0.04
	particles.scale_amount_max = 0.1
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.08, 0.08, 0.08)
	particles.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 2.0
	particles.material_override = material
	add_child(particles)
	particles.global_position = origin
	particles.emitting = true
	get_tree().create_timer(1.2).timeout.connect(particles.queue_free)


# --- Simulation loop --------------------------------------------------------

func _physics_process(delta: float) -> void:
	if GameManager.phase != GameState.Phase.SIMULATE or judge == null or _finished:
		return

	elapsed += delta
	GameManager.elapsed_sim_time = elapsed

	var hits := 0
	var peak := 0.0
	if is_instance_valid(dummy):
		for body in dummy.get_all_bodies():
			hits += body.hit_count
			peak = maxf(peak, body.peak_linear_speed)

	hits += _punch_hits
	judge.update(delta, elapsed, {
		"zone_inside": not _zone_ids.is_empty(),
		"hits": hits,
		"peak_speed": peak,
	})
	hud.update_status(judge, elapsed, hits)

	if judge.all_met():
		if _approve_timer < 0.0:
			_approve_timer = APPROVE_DELAY
		else:
			_approve_timer -= delta
			if _approve_timer <= 0.0:
				_finish(true)
		return
	_approve_timer = -1.0
	if elapsed >= float(level_def.get("fail_after", 8.0)):
		_finish(false)
		return

	# 躺平保护：假人已静止、指标还没凑够 → 直接重开本关（保留蓝图）
	if elapsed > 1.0:
		var max_speed := 0.0
		if is_instance_valid(dummy):
			for body in dummy.get_all_bodies():
				max_speed = maxf(max_speed, body.linear_velocity.length())
		if max_speed < SETTLE_SPEED:
			_settle_time += delta
		else:
			_settle_time = 0.0
		if _settle_time >= SETTLE_SECONDS:
			_restart_to_build()


func _restart_to_build() -> void:
	if is_instance_valid(contraption_root):
		contraption_root.queue_free()
	contraption_root = null
	bodies.clear()
	dummy = null
	judge = null
	elapsed = 0.0
	_settle_time = 0.0
	_approve_timer = -1.0
	_finished = false
	_zone_ids.clear()
	_punch_hits = 0
	workbench.set_previews_visible(true)
	workbench.refresh_previews()
	GameManager.reset_run()
	hud.toast("假人已躺平，凑不满硬指标，重新开始本关（蓝图保留）。")


func _finish(passed: bool) -> void:
	_finished = true
	var comment := String(level_def.get("comment", "")) if passed else "超时。甲方已经把你拉黑，并顺手点了差评。"
	var result := {
		"passed": passed,
		"level": level_def,
		"elapsed": elapsed,
		"rows": judge.status_rows(),
		"comment": comment,
		"payment": int(level_def.get("payment", 0)) if passed else 0,
		"has_next": LevelDefinitions.has_next(GameManager.current_level_index),
	}
	GameManager.finish_run(result)
	Audio.play("stamp")
	hud.show_verdict(result)


func _on_punch_landed() -> void:
	_punch_hits += 1


func _on_zone_entered(body: Node) -> void:
	if body.is_in_group("dummy_core"):
		_zone_ids[body.get_instance_id()] = true


func _on_zone_exited(body: Node) -> void:
	if body.is_in_group("dummy_core"):
		_zone_ids.erase(body.get_instance_id())


func _save_blueprint() -> void:
	var path := "user://blueprint_%s.json" % String(level_def.get("id", "level"))
	var error := BlueprintSerializer.save_to_file(path, String(level_def.get("id", "")), workbench.grid.export_placements())
	if error == OK:
		hud.toast("蓝图已存档：" + path)
	else:
		hud.toast("存档失败，错误码 %d" % error)


func _load_blueprint() -> void:
	var path := "user://blueprint_%s.json" % String(level_def.get("id", "level"))
	var data := BlueprintSerializer.load_from_file(path)
	if data.is_empty():
		hud.toast("没有找到蓝图存档。")
		return
	workbench.grid.import_placements(data.get("placements", []))
	workbench.refresh_previews()
	hud.toast("蓝图已载入。")


# --- Headless / debug hooks -------------------------------------------------

func debug_apply_placements(placements: Array) -> void:
	workbench.grid.clear_all()
	workbench.grid.import_placements(placements)
	workbench.refresh_previews()


func debug_deliver() -> void:
	_on_deliver()


func get_level_def() -> Dictionary:
	return level_def


func get_judge() -> ComplianceJudge:
	return judge


func get_dummy() -> RagdollDummy:
	return dummy


func get_workbench() -> WorkbenchView:
	return workbench


func is_finished() -> bool:
	return _finished


func is_approved() -> bool:
	return _finished and GameManager.phase == GameState.Phase.VERDICT and bool(GameManager.last_result.get("passed", false))