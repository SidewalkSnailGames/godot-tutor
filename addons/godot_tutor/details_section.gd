@tool
extends PanelContainer
## A collapsible "Confused?" section: a rounded yellow-orange panel with a clickable header.
## Starts closed. Use setup() once after creating it.

const BodyStyle := preload("res://addons/godot_tutor/body_style.gd")

const BG_YELLOW_ORANGE := Color(1.0, 0.725, 0.365, 0.063)
const ACCENT_YELLOW_ORANGE := Color(0.953, 0.675, 0.239, 1.0)
const ACCENT_WIDTH := 3  # the line down the left side; box shape and padding are in body_style.gd
const HEADER_GAP := 8  # space between the header and the text below it

var _summary := ""
var _header: Button
var _body: RichTextLabel


func setup(summary: String, body_bbcode: String, font_size: int, mono_font: Font, ui_scale: float = 1.0) -> void:
	_summary = summary
	var style := BodyStyle.box_style(BG_YELLOW_ORANGE)
	style.border_width_left = ACCENT_WIDTH
	style.border_color = ACCENT_YELLOW_ORANGE
	add_theme_stylebox_override("panel", style)
	size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", HEADER_GAP)
	add_child(box)

	_header = Button.new()
	_header.flat = true
	_header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_header.add_theme_font_size_override("font_size", font_size)
	_header.pressed.connect(toggle)
	box.add_child(_header)

	_body = BodyStyle.new_label(body_bbcode, font_size, mono_font, ui_scale)
	_body.visible = false
	box.add_child(_body)
	_update_header()


func toggle() -> void:
	_body.visible = not _body.visible
	_update_header()


func is_open() -> bool:
	return _body != null and _body.visible


func _update_header() -> void:
	_header.text = ("▼ " if _body.visible else "▶ ") + _summary
