class_name UiTheme
extends RefCounted
## One dark, paper-and-red-in stamp look, all built in code (CJK via SystemFont).

const BG := Color(0.08, 0.09, 0.12)
const PANEL := Color(0.13, 0.15, 0.2, 0.95)
const PANEL_SOFT := Color(0.18, 0.2, 0.26, 0.95)
const TEXT := Color(0.94, 0.93, 0.89)
const MUTED := Color(0.63, 0.66, 0.72)
const ACCENT := Color(0.94, 0.36, 0.28)
const GOOD := Color(0.48, 0.85, 0.55)
const PAPER := Color(0.93, 0.9, 0.8)
const INK := Color(0.16, 0.14, 0.12)


static func system_font() -> SystemFont:
	var font := SystemFont.new()
	font.font_names = PackedStringArray([
		"PingFang SC",
		"Hiragino Sans GB",
		"Microsoft YaHei",
		"Noto Sans CJK SC",
		"Source Han Sans SC",
		"Heiti SC",
		"Arial Unicode MS",
	])
	return font


static func make() -> Theme:
	var theme := Theme.new()
	theme.default_font = system_font()
	theme.default_font_size = 18

	theme.set_stylebox("normal", "Button", flat(PANEL_SOFT, Color(1, 1, 1, 0.08), 1, 8))
	theme.set_stylebox("hover", "Button", flat(Color(0.25, 0.28, 0.35), Color(1, 1, 1, 0.16), 1, 8))
	theme.set_stylebox("pressed", "Button", flat(Color(0.32, 0.16, 0.16), ACCENT, 2, 8))
	theme.set_stylebox("disabled", "Button", flat(Color(0.16, 0.17, 0.2), Color(0, 0, 0, 0), 0, 8))
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_pressed_color", "Button", Color.WHITE)
	theme.set_color("font_disabled_color", "Button", Color(0.5, 0.5, 0.55))
	theme.set_font_size("font_size", "Button", 15)

	theme.set_stylebox("panel", "PanelContainer", flat(PANEL, Color(1, 1, 1, 0.09), 1, 12))
	theme.set_stylebox("panel", "Panel", flat(PANEL, Color(1, 1, 1, 0.09), 1, 12))

	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("font_color", "RichTextLabel", TEXT)
	theme.set_stylebox("panel", "PopupMenu", flat(PANEL, Color(1, 1, 1, 0.1), 1, 8))

	theme.set_stylebox("slider", "HSlider", flat(Color(0.22, 0.24, 0.3), Color(0, 0, 0, 0), 0, 6))
	theme.set_stylebox("grabber_area", "HSlider", flat(ACCENT, Color(0, 0, 0, 0), 0, 6))
	theme.set_stylebox("grabber_area_highlight", "HSlider", flat(ACCENT.lightened(0.15), Color(0, 0, 0, 0), 0, 6))
	return theme


static func flat(color: Color, border: Color = Color(0, 0, 0, 0), border_width: int = 0, radius: int = 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(12)
	if border_width > 0:
		box.border_color = border
		box.set_border_width_all(border_width)
	return box


static func label(text: String, size: int = 18, color: Color = TEXT) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	return node
