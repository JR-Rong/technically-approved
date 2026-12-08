extends Control
## Title screen + level select, built in code.

func _ready() -> void:
	theme = UiTheme.make()
	_build()


func _build() -> void:
	var background := ColorRect.new()
	background.color = UiTheme.BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var top_stripe := ColorRect.new()
	top_stripe.color = Color(0.55, 0.12, 0.1)
	top_stripe.anchor_left = 0.0
	top_stripe.anchor_right = 1.0
	top_stripe.anchor_top = 0.0
	top_stripe.anchor_bottom = 0.0
	top_stripe.offset_bottom = 10.0
	add_child(top_stripe)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.custom_minimum_size = Vector2(640.0, 0.0)
	center.add_child(vbox)

	var kicker := UiTheme.label("MALICIOUS COMPLIANCE SANDBOX", 14, UiTheme.ACCENT)
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(kicker)

	var title := UiTheme.label("甲方说这很合理", 62, UiTheme.TEXT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var subtitle := UiTheme.label("Technically Approved: The Client Is Always Right", 16, UiTheme.MUTED)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 18.0)
	vbox.add_child(spacer)

	for level in LevelDefinitions.LEVELS:
		var index := int(level.get("index", 0))
		var button := Button.new()
		button.text = String(level.get("title", ""))
		button.custom_minimum_size = Vector2(560.0, 62.0)
		button.add_theme_font_size_override("font_size", 20)
		button.pressed.connect(_on_level_pressed.bind(index))
		vbox.add_child(button)

	var quit_button := Button.new()
	quit_button.text = "退出游戏"
	quit_button.custom_minimum_size = Vector2(560.0, 46.0)
	quit_button.pressed.connect(func() -> void: get_tree().quit())
	vbox.add_child(quit_button)

	var footer := UiTheme.label(
		"1-7 选零件 · R 旋转 · 左键放置 · 右键删除 · L 切换木板/西瓜 · Space 交付 · C 清空 · Esc 菜单",
		13,
		UiTheme.MUTED
	)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.anchor_left = 0.0
	footer.anchor_right = 1.0
	footer.anchor_top = 1.0
	footer.anchor_bottom = 1.0
	footer.offset_top = -54.0
	footer.offset_bottom = -24.0
	add_child(footer)

	var version := UiTheme.label("MVP 垂直切片 · 工单 GD-00041", 12, Color(0.45, 0.48, 0.54))
	version.anchor_left = 1.0
	version.anchor_right = 1.0
	version.anchor_top = 0.0
	version.anchor_bottom = 0.0
	version.offset_left = -260.0
	version.offset_right = -24.0
	version.offset_top = 20.0
	version.offset_bottom = 44.0
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)


func _on_level_pressed(index: int) -> void:
	GameManager.start_level(index)
