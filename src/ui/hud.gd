class_name Hud
extends CanvasLayer
## Build-mode HUD + verdict paperwork. Programmatic UI so it stays verifiable headlessly.

signal deliver_requested
signal retry_requested
signal next_requested
signal menu_requested
signal part_selected(part_id: StringName)
signal save_requested
signal load_requested
signal clear_requested
signal rotate_requested

var root: Control
var timer_label: Label
var limit_label: Label
var hits_label: Label
var condition_labels: Array[Label] = []
var part_buttons: Dictionary = {}
var hint_label: Label
var direction_label: Label
var delay_slider: HSlider
var delay_value_label: Label
var toast_label: Label
var verdict_root: Control
var _panels: Array[Control] = []
var _panels_visible: bool = true

var _selected: StringName = &"wood_box"
var _button_group: ButtonGroup
var _level_def: Dictionary = {}
var _toast_tween: Tween


func build(level_def: Dictionary, _level_index: int) -> void:
	_level_def = level_def
	layer = 10
	_button_group = ButtonGroup.new()

	root = Control.new()
	root.name = "HudRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiTheme.make()
	add_child(root)

	_build_brief(level_def)
	_build_status(level_def)
	_build_palette(level_def)
	_build_toast()
	select_part(&"wood_box")


func _build_brief(level_def: Dictionary) -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = 24.0
	panel.offset_top = 24.0
	panel.offset_right = 540.0
	panel.offset_bottom = 222.0
	root.add_child(panel)
	_panels.append(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	vbox.add_child(UiTheme.label(String(level_def.get("client", "甲方")), 14, UiTheme.ACCENT))
	vbox.add_child(UiTheme.label(String(level_def.get("title", "")), 26, UiTheme.TEXT))

	var brief := UiTheme.label(String(level_def.get("brief", "")), 15, UiTheme.MUTED)
	brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	brief.custom_minimum_size = Vector2(480.0, 0.0)
	vbox.add_child(brief)

	var requirement := UiTheme.label("硬指标：" + String(level_def.get("requirement", "")), 15, Color(0.96, 0.86, 0.6))
	requirement.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	requirement.custom_minimum_size = Vector2(480.0, 0.0)
	vbox.add_child(requirement)


func _build_status(level_def: Dictionary) -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -400.0
	panel.offset_right = -24.0
	panel.offset_top = 24.0
	panel.offset_bottom = 270.0
	root.add_child(panel)
	_panels.append(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	vbox.add_child(top_row)
	timer_label = UiTheme.label("0.00 s", 30, UiTheme.TEXT)
	top_row.add_child(timer_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)
	limit_label = UiTheme.label("限时 %.1fs" % float(level_def.get("time_limit", 0.0)), 14, UiTheme.MUTED)
	top_row.add_child(limit_label)

	hits_label = UiTheme.label("假人受击 0 次", 14, UiTheme.MUTED)
	vbox.add_child(hits_label)

	var separator := HSeparator.new()
	vbox.add_child(separator)

	for condition in level_def.get("conditions", []):
		var row := UiTheme.label("○ " + String(condition.get("label", "")), 15, UiTheme.MUTED)
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.custom_minimum_size = Vector2(340.0, 0.0)
		vbox.add_child(row)
		condition_labels.append(row)


func _build_palette(level_def: Dictionary) -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -545.0
	panel.offset_right = 545.0
	panel.offset_top = -206.0
	panel.offset_bottom = -20.0
	root.add_child(panel)
	_panels.append(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	var part_row := HBoxContainer.new()
	part_row.add_theme_constant_override("separation", 6)
	vbox.add_child(part_row)

	for part_id in PartRegistry.ORDER:
		var def := PartRegistry.get_def(part_id)
		var button := Button.new()
		button.text = "%s  %s" % [String(def.get("hotkey", "")), String(def.get("name", ""))]
		button.toggle_mode = true
		button.button_group = _button_group
		button.custom_minimum_size = Vector2(140.0, 46.0)
		button.add_theme_font_size_override("font_size", 13)
		button.pressed.connect(_on_part_button_pressed.bind(part_id))
		part_row.add_child(button)
		part_buttons[part_id] = button

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	vbox.add_child(action_row)

	action_row.add_child(UiTheme.label("窜天猴延时", 13, UiTheme.MUTED))
	delay_slider = HSlider.new()
	delay_slider.min_value = 0.0
	delay_slider.max_value = 3.0
	delay_slider.step = 0.1
	delay_slider.value = 1.0
	delay_slider.custom_minimum_size = Vector2(150.0, 30.0)
	delay_slider.value_changed.connect(_on_delay_changed)
	action_row.add_child(delay_slider)
	delay_value_label = UiTheme.label("1.0s", 13, UiTheme.TEXT)
	delay_value_label.custom_minimum_size = Vector2(42.0, 0.0)
	action_row.add_child(delay_value_label)

	var flex := Control.new()
	flex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_row.add_child(flex)

	direction_label = UiTheme.label("朝向 →", 13, Color(1.0, 0.85, 0.4))
	direction_label.custom_minimum_size = Vector2(150.0, 0.0)
	action_row.add_child(direction_label)

	var rotate_button := Button.new()
	rotate_button.text = "旋转 (R)"
	rotate_button.pressed.connect(func() -> void: rotate_requested.emit())
	action_row.add_child(rotate_button)

	var clear_button := Button.new()
	clear_button.text = "清空 (C)"
	clear_button.pressed.connect(func() -> void: clear_requested.emit())
	action_row.add_child(clear_button)

	var save_button := Button.new()
	save_button.text = "存档"
	save_button.pressed.connect(func() -> void: save_requested.emit())
	action_row.add_child(save_button)

	var load_button := Button.new()
	load_button.text = "读档"
	load_button.pressed.connect(func() -> void: load_requested.emit())
	action_row.add_child(load_button)

	var deliver_button := Button.new()
	deliver_button.text = "交 付 (Space)"
	deliver_button.custom_minimum_size = Vector2(180.0, 48.0)
	deliver_button.add_theme_font_size_override("font_size", 19)
	deliver_button.add_theme_stylebox_override("normal", UiTheme.flat(UiTheme.ACCENT, Color(1, 1, 1, 0.25), 1, 8))
	deliver_button.add_theme_stylebox_override("hover", UiTheme.flat(UiTheme.ACCENT.lightened(0.12), Color(1, 1, 1, 0.35), 1, 8))
	deliver_button.pressed.connect(func() -> void: deliver_requested.emit())
	action_row.add_child(deliver_button)

	hint_label = UiTheme.label(String(PartRegistry.get_def(&"wood_box").get("hint", "")), 12, UiTheme.MUTED)
	vbox.add_child(hint_label)


func _build_toast() -> void:
	toast_label = UiTheme.label("", 18, UiTheme.TEXT)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.anchor_left = 0.5
	toast_label.anchor_right = 0.5
	toast_label.anchor_top = 1.0
	toast_label.anchor_bottom = 1.0
	toast_label.offset_left = -400.0
	toast_label.offset_right = 400.0
	toast_label.offset_top = -258.0
	toast_label.offset_bottom = -220.0
	toast_label.modulate = Color(1, 1, 1, 0)
	root.add_child(toast_label)


func _on_part_button_pressed(part_id: StringName) -> void:
	select_part(part_id)


func select_part(part_id: StringName) -> void:
	_selected = part_id
	if part_buttons.has(part_id):
		var button: Button = part_buttons[part_id]
		button.set_pressed_no_signal(true)
		hint_label.text = String(PartRegistry.get_def(part_id).get("hint", ""))
	part_selected.emit(part_id)


func _on_delay_changed(value: float) -> void:
	delay_value_label.text = "%.1fs" % value


func set_direction(text: String) -> void:
	if is_instance_valid(direction_label):
		direction_label.text = text


func get_delay_value() -> float:
	return delay_slider.value if is_instance_valid(delay_slider) else 1.0


func update_status(judge: ComplianceJudge, elapsed: float, hits: int) -> void:
	if judge == null:
		return
	timer_label.text = "%.2f s" % elapsed
	var limit := float(_level_def.get("time_limit", 0.0))
	if limit > 0.0:
		timer_label.add_theme_color_override("font_color", UiTheme.ACCENT if elapsed > limit else UiTheme.TEXT)
	if hits > 0:
		hits_label.text = "假人受击 %d 次" % hits
	var rows := judge.status_rows()
	for i in condition_labels.size():
		if i >= rows.size():
			continue
		var row: Dictionary = rows[i]
		var ok := bool(row.get("ok", false))
		condition_labels[i].text = ("✓ " if ok else "○ ") + String(row.get("label", ""))
		condition_labels[i].add_theme_color_override("font_color", UiTheme.GOOD if ok else UiTheme.MUTED)


func toggle_panels() -> void:
	_panels_visible = not _panels_visible
	for panel in _panels:
		panel.visible = _panels_visible


func toast(message: String) -> void:
	if not is_instance_valid(toast_label):
		return
	toast_label.text = message
	toast_label.modulate = Color(1, 1, 1, 1)
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.6)
	_toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.6)


func show_verdict(result: Dictionary) -> void:
	if is_instance_valid(verdict_root):
		verdict_root.queue_free()

	var passed := bool(result.get("passed", false))
	var level_def: Dictionary = result.get("level", {})

	verdict_root = Control.new()
	verdict_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	verdict_root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(verdict_root)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	verdict_root.add_child(dim)

	var paper := PanelContainer.new()
	paper.anchor_left = 0.5
	paper.anchor_right = 0.5
	paper.anchor_top = 0.5
	paper.anchor_bottom = 0.5
	paper.offset_left = -430.0
	paper.offset_right = 430.0
	paper.offset_top = -300.0
	paper.offset_bottom = 300.0
	paper.add_theme_stylebox_override("panel", UiTheme.flat(UiTheme.PAPER, Color(0.35, 0.28, 0.22), 3, 4))
	verdict_root.add_child(paper)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	paper.add_child(vbox)

	var header := UiTheme.label("甲方验收单", 30, UiTheme.INK)
	vbox.add_child(header)
	vbox.add_child(UiTheme.label(String(level_def.get("title", "")), 15, Color(0.35, 0.31, 0.27)))

	var separator := HSeparator.new()
	vbox.add_child(separator)

	for row_data in result.get("rows", []):
		var row: Dictionary = row_data
		var ok := bool(row.get("ok", false))
		var text := ("✓  " if ok else "✗  ") + String(row.get("label", ""))
		var label := UiTheme.label(text, 17, Color(0.55, 0.12, 0.1) if ok else Color(0.45, 0.42, 0.38))
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(label)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 8.0)
	vbox.add_child(spacer)

	var comment := UiTheme.label(String(result.get("comment", "")), 16, UiTheme.INK)
	comment.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comment.custom_minimum_size = Vector2(760.0, 0.0)
	vbox.add_child(comment)

	var payment := UiTheme.label("尾款：¥ %d" % int(result.get("payment", 0)), 24, UiTheme.INK)
	vbox.add_child(payment)

	var stamp := PanelContainer.new()
	stamp.add_theme_stylebox_override("panel", UiTheme.flat(Color(0, 0, 0, 0), Color(0.62, 0.08, 0.08), 4, 2))
	stamp.anchor_left = 0.5
	stamp.anchor_right = 0.5
	stamp.anchor_top = 0.5
	stamp.anchor_bottom = 0.5
	stamp.offset_left = 170.0
	stamp.offset_right = 410.0
	stamp.offset_top = -255.0
	stamp.offset_bottom = -145.0
	stamp.pivot_offset = Vector2(120.0, 55.0)
	stamp.rotation = deg_to_rad(-11.0)
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	verdict_root.add_child(stamp)
	var stamp_label := UiTheme.label("勉强合规" if passed else "验收不通过", 34, Color(0.62, 0.08, 0.08))
	stamp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stamp.add_child(stamp_label)

	var button_row := HBoxContainer.new()
	button_row.add_theme_constant_override("separation", 12)
	vbox.add_child(button_row)

	var retry := _paper_button("再来一次")
	retry.pressed.connect(func() -> void: retry_requested.emit())
	button_row.add_child(retry)

	if passed and bool(result.get("has_next", false)):
		var next_button := _paper_button("下一关")
		next_button.pressed.connect(func() -> void: next_requested.emit())
		button_row.add_child(next_button)

	var menu := _paper_button("返回主菜单")
	menu.pressed.connect(func() -> void: menu_requested.emit())
	button_row.add_child(menu)


func _paper_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(150.0, 44.0)
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_stylebox_override("normal", UiTheme.flat(Color(0.85, 0.81, 0.7), Color(0.45, 0.38, 0.3), 1, 6))
	button.add_theme_stylebox_override("hover", UiTheme.flat(Color(0.92, 0.88, 0.77), Color(0.45, 0.38, 0.3), 1, 6))
	button.add_theme_color_override("font_color", UiTheme.INK)
	button.add_theme_color_override("font_hover_color", UiTheme.INK)
	return button


func hide_verdict() -> void:
	if is_instance_valid(verdict_root):
		verdict_root.queue_free()
