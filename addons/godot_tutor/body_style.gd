@tool
extends RefCounted
## Shared font setup for every RichTextLabel in the dock, so all text is one size
## (code is a little smaller, because monospace fonts look bigger at the same size).

const LINE_SPACING := 6  # extra pixels between lines, at editor scale 1.0
const CODE_FONT_SHRINK := 2  # points taken off the code size

# Every text box in the lesson body (plain text and "Confused?" sections) shares this shape.
const TEXT_BOX_BG := Color(1, 1, 1, 0.04)  # faint tint behind plain text blocks
const CORNER_RADIUS := 8
const MARGIN_SIDE := 20  # padding inside a box, left and right
const MARGIN_VERTICAL := 16  # padding inside a box, top and bottom


## scale is the editor scale (EditorInterface.get_editor_scale()); 1.0 outside the editor.
static func apply(label: RichTextLabel, size: int, mono: Font, scale: float = 1.0) -> void:
	for key in ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size"]:
		label.add_theme_font_size_override(key, size)
	label.add_theme_font_size_override("mono_font_size", size - CODE_FONT_SHRINK)
	label.add_theme_constant_override("line_separation", int(round(LINE_SPACING * scale)))
	if mono != null:
		label.add_theme_font_override("mono_font", mono)
	label.add_theme_stylebox_override("normal", StyleBoxEmpty.new())  # drop the editor theme's dark label background


## A rounded box style with the shared padding, filled with bg.
static func box_style(bg: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(CORNER_RADIUS)
	style.content_margin_left = MARGIN_SIDE
	style.content_margin_right = MARGIN_SIDE
	style.content_margin_top = MARGIN_VERTICAL
	style.content_margin_bottom = MARGIN_VERTICAL
	return style


const CHOICE_ACCENT := Color(0.44, 0.73, 1.0)


## Style for a choice button. The selected one has an accent border and tint; the other has a faint
## border of the same width, so the button does not change size when picked.
static func choice_style(selected: bool, scale: float = 1.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var border := maxi(2, int(round(2 * scale)))
	style.set_border_width_all(border)
	style.set_corner_radius_all(4)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	if selected:
		style.bg_color = Color(CHOICE_ACCENT, 0.18)
		style.border_color = CHOICE_ACCENT
	else:
		style.bg_color = Color(1, 1, 1, 0.06)
		style.border_color = Color(1, 1, 1, 0.12)
	return style


## A selectable, word-wrapping label that grows to fit its text.
static func new_label(bbcode: String, size: int, mono: Font, scale: float = 1.0) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.selection_enabled = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND
	apply(label, size, mono, scale)
	label.text = bbcode
	return label


## A plain text block: the label inside a faintly tinted rounded box.
static func text_box(bbcode: String, size: int, mono: Font, scale: float = 1.0) -> PanelContainer:
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", box_style(TEXT_BOX_BG))
	box.size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND
	box.add_child(new_label(bbcode, size, mono, scale))
	return box
