@tool
extends VBoxContainer
## The Godot Tutor panel: shows one lesson step at a time and runs its check.

const Loader := preload("res://addons/godot_tutor/lesson_loader.gd")
const AnswerCheck := preload("res://addons/godot_tutor/answer_check.gd")
const ProgressStore := preload("res://addons/godot_tutor/progress_store.gd")
const SceneRunner := preload("res://addons/godot_tutor/scene_runner.gd")
const SceneTreeText := preload("res://addons/godot_tutor/scene_tree_text.gd")
const LessonReset := preload("res://addons/godot_tutor/lesson_reset.gd")
const BodyStyle := preload("res://addons/godot_tutor/body_style.gd")
const DetailsSection := preload("res://addons/godot_tutor/details_section.gd")
const StepNav := preload("res://addons/godot_tutor/step_nav.gd")

const PASS_COLOR := Color(0.35, 0.8, 0.4)
const FAIL_COLOR := Color(1.0, 0.65, 0.2)
const BODY_FONT_BONUS := 3  # points added to the editor font size, for easier reading
const BODY_FONT_SIZE_OUTSIDE_EDITOR := 18
const HEADING_FONT_BONUS := 8  # points the heading is larger than body text
const LOCKED_TIP := "Pass the lessons before this one first."

var _lessons: Array = []
var _lesson_index := 0
var _step_index := 0  # -1 means the intro page
var _passed_now := false
var _progress: RefCounted
var _choice_group: ButtonGroup
var _reset_dialog: ConfirmationDialog
var _busy := false
var _body_md := ""
var _font_size := BODY_FONT_SIZE_OUTSIDE_EDITOR
var _mono_font: Font = null
var _ui_scale := 1.0


func _ready() -> void:
	# Opened in the scene editor (not as the dock): do nothing, or saving dock.tscn would store
	# the editor fonts and the filled-in pickers in it.
	if Engine.is_editor_hint() and is_part_of_edited_scene():
		return
	_progress = ProgressStore.new()
	_lessons = Loader.load_sets()
	%LessonPicker.item_selected.connect(_on_lesson_selected)
	%StepPicker.item_selected.connect(_on_step_picked)
	%PrevLesson.pressed.connect(func() -> void: _open_lesson(_lesson_index - 1))
	%NextLesson.pressed.connect(func() -> void: _open_lesson(_lesson_index + 1))
	%OpenScene.pressed.connect(_on_open_scene)
	%CheckButton.pressed.connect(_on_check)
	%Answer.text_submitted.connect(func(_t: String) -> void: _on_check())
	%Next.pressed.connect(func() -> void: _go(1))
	%Back.pressed.connect(func() -> void: _go(-1))
	%Reset.pressed.connect(_on_reset)
	if Engine.is_editor_hint():
		var theme := EditorInterface.get_editor_theme()
		_font_size = theme.get_font_size("main_size", "EditorFonts") + int(BODY_FONT_BONUS * EditorInterface.get_editor_scale())
		_mono_font = theme.get_font("source", "EditorFonts")
		_ui_scale = EditorInterface.get_editor_scale()
	%Title.add_theme_font_size_override("font_size", _font_size + int(HEADING_FONT_BONUS * _ui_scale))
	if Engine.is_editor_hint():
		%Title.add_theme_font_override("font", EditorInterface.get_editor_theme().get_font("bold", "EditorFonts"))
	_style_reset_button()
	_align_row_labels()
	BodyStyle.apply(%TreePicture, _font_size, _mono_font, _ui_scale)
	_reset_dialog = ConfirmationDialog.new()
	_reset_dialog.dialog_text = "Start this chapter again? Your progress and your changes to its practice scenes will be lost."
	_reset_dialog.confirmed.connect(_do_reset)
	add_child(_reset_dialog)
	%LessonPicker.clear()
	for i in _lessons.size():
		var lesson: Dictionary = _lessons[i]["lesson"]
		%LessonPicker.add_item(StepNav.lesson_label(i, lesson["title"], _lessons[i]["id"]))
	if _lessons.is_empty():
		_show_error("No lessons found.")
		return
	var ids: Array = _lessons.map(func(e: Dictionary) -> String: return e["id"])
	_open_lesson(ProgressStore.pick_start_lesson(ids, _remembered_lesson(), _first_unfinished_lesson()))


## Gives "Chapter:" and "Lesson:" the same width, so both rows line up.
func _align_row_labels() -> void:
	var width := maxf(%ChapterLabel.get_minimum_size().x, %LessonLabel.get_minimum_size().x)
	%ChapterLabel.custom_minimum_size.x = width
	%LessonLabel.custom_minimum_size.x = width


## Light red "Reset chapter" button with dark text.
func _style_reset_button() -> void:
	var colors := {"normal": Color(0.93, 0.55, 0.55), "hover": Color(0.97, 0.66, 0.66),
		"pressed": Color(0.82, 0.43, 0.43), "focus": Color(0.93, 0.55, 0.55)}
	for state: String in colors:
		var style := StyleBoxFlat.new()
		style.bg_color = colors[state]
		style.set_corner_radius_all(4)
		style.set_content_margin_all(6)
		%Reset.add_theme_stylebox_override(state, style)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		%Reset.add_theme_color_override(key, Color(0.15, 0.05, 0.05))


## The lesson id saved in the editor's per-project metadata ("" if none or outside the editor).
func _remembered_lesson() -> String:
	if not Engine.is_editor_hint():
		return ""
	return str(EditorInterface.get_editor_settings().get_project_metadata("godot_tutor", "last_lesson", ""))


func _remember_lesson(id: String) -> void:
	if Engine.is_editor_hint():
		EditorInterface.get_editor_settings().set_project_metadata("godot_tutor", "last_lesson", id)


## Index of the first lesson (in file order) with a step not yet passed; 0 if all are done.
func _first_unfinished_lesson() -> int:
	for i in _lessons.size():
		var lesson: Dictionary = _lessons[i]["lesson"]
		if not lesson["ok"]:
			continue
		for step in lesson["steps"]:
			if not _progress.is_passed(_lessons[i]["id"], step["id"]):
				return i
	return 0


func _lesson() -> Dictionary:
	return _lessons[_lesson_index]["lesson"]


func _lesson_id() -> String:
	return _lessons[_lesson_index]["id"]


func _open_lesson(index: int) -> void:
	_lesson_index = index
	_remember_lesson(_lesson_id())
	%LessonPicker.select(index)
	%PrevLesson.disabled = index <= 0
	%NextLesson.disabled = index >= _lessons.size() - 1
	var lesson := _lesson()
	if not lesson["ok"]:
		_show_error(lesson["error"])
		return
	var ids: Array = lesson["steps"].map(func(s: Dictionary) -> String: return s["id"])
	_step_index = _progress.first_unpassed(_lesson_id(), ids)
	if _step_index == 0 and not _progress.is_passed(_lesson_id(), ids[0]):
		_step_index = -1  # fresh lesson: show the intro first
	_show_step()


func _show_error(message: String) -> void:
	%Title.text = "Chapter problem"
	_body_md = ""
	_render_body()
	_set_visible_controls(false, false, false, false, false)
	%Choices.visible = false
	%TreePicture.visible = false
	_set_result("This chapter cannot be shown. " + message, FAIL_COLOR)


func _show_step() -> void:
	var lesson := _lesson()
	var steps: Array = lesson["steps"]
	_passed_now = false
	%Result.text = ""
	%Answer.text = ""
	_refresh_step_picker()
	_clear_choices()
	%TreePicture.visible = false
	if _step_index < 0:
		%Title.text = StepNav.intro_heading(_lesson_index)
		_body_md = lesson["intro"]
		_render_body()
		_set_visible_controls(false, false, false, true, false)
		%Next.disabled = false
		%Back.disabled = true
		return
	var step: Dictionary = steps[_step_index]
	%Title.text = StepNav.step_heading(_lesson_index, _step_index, step)
	_body_md = step["body"]
	_render_body()
	if step["tree"] != "":
		var picture: String = SceneTreeText.tree_text(step["tree"])
		%TreePicture.text = "[code]" + picture.replace("[", "[lb]") + "[/code]"
		%TreePicture.visible = true
	var is_task: bool = step["type"] == "task"
	var is_choice: bool = step["type"] == "choice"
	_set_visible_controls(is_task and step["scene"] != "", step["type"] == "question", true, true, true)
	if is_choice:
		_build_choices(step["choices"])
	_passed_now = _progress.is_passed(_lesson_id(), step["id"])
	if _passed_now:
		_set_result("Already passed.", PASS_COLOR)
	%Next.disabled = not _passed_now or _step_index >= steps.size() - 1
	%Back.disabled = false


## Rebuilds the step picker (locked steps greyed out) and selects the current page.
func _refresh_step_picker() -> void:
	var picker: OptionButton = %StepPicker
	picker.clear()
	var items := StepNav.picker_items(_lesson_index, _lesson(), func(id: String) -> bool: return _progress.is_passed(_lesson_id(), id))
	for i in items.size():
		picker.add_item(items[i]["text"])
		picker.set_item_disabled(i, items[i]["disabled"])
		if items[i]["disabled"]:
			picker.set_item_tooltip(i, LOCKED_TIP)
	picker.select(_step_index + 1)  # select() does not emit item_selected


func _on_step_picked(index: int) -> void:
	if index - 1 == _step_index:
		return
	_step_index = index - 1
	_show_step()


func _render_body() -> void:
	for child in %BodyStack.get_children():
		%BodyStack.remove_child(child)
		child.queue_free()
	for segment: Dictionary in Loader.split_sections(_body_md):
		var bbcode := Loader.markdown_to_bbcode(segment["md"])
		if segment["kind"] == "details":
			var section := DetailsSection.new()
			%BodyStack.add_child(section)
			section.setup(segment["summary"], bbcode, _font_size, _mono_font, _ui_scale)
		else:
			%BodyStack.add_child(BodyStyle.text_box(bbcode, _font_size, _mono_font, _ui_scale))
	%Body.scroll_vertical = 0


func _clear_choices() -> void:
	for child in %Choices.get_children():
		%Choices.remove_child(child)
		child.queue_free()
	_choice_group = null


func _build_choices(choices: Array) -> void:
	_choice_group = ButtonGroup.new()
	var shuffled := choices.duplicate()
	shuffled.shuffle()  # new order each time, so the answer is not always first
	for text in shuffled:
		var button := Button.new()
		button.text = str(text)
		button.toggle_mode = true
		button.button_group = _choice_group
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		for state in ["normal", "hover"]:
			button.add_theme_stylebox_override(state, BodyStyle.choice_style(false, _ui_scale))
		for state in ["pressed", "hover_pressed"]:
			button.add_theme_stylebox_override(state, BodyStyle.choice_style(true, _ui_scale))
		for key in ["font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(key, Color.WHITE)
		%Choices.add_child(button)


func _set_visible_controls(open_scene: bool, answer: bool, check: bool, nav: bool, reset: bool) -> void:
	%OpenScene.visible = open_scene
	%Answer.visible = answer
	%CheckButton.visible = check
	%Next.get_parent().visible = nav
	%Reset.visible = reset or nav


func _set_result(message: String, color: Color) -> void:
	%Result.text = message
	%Result.add_theme_color_override("font_color", color)


func _go(delta: int) -> void:
	var last: int = _lesson()["steps"].size() - 1
	_step_index = clampi(_step_index + delta, -1, last)
	_show_step()


func _on_lesson_selected(index: int) -> void:
	_open_lesson(index)


func _on_reset() -> void:
	_reset_dialog.popup_centered()


func _do_reset() -> void:
	_progress.reset_lesson(_lesson_id())
	var result := LessonReset.reset_files(_lesson())
	EditorInterface.get_resource_filesystem().scan()
	var open_scenes := EditorInterface.get_open_scenes()
	for scene_path: String in result["restored"]:
		if open_scenes.has(scene_path):
			EditorInterface.reload_scene_from_path(scene_path)
	_step_index = -1
	_show_step()


func _on_open_scene() -> void:
	var step: Dictionary = _lesson()["steps"][_step_index]
	EditorInterface.open_scene_from_path(step["scene"])


func _on_check() -> void:
	if _step_index < 0 or _busy:
		return
	var step: Dictionary = _lesson()["steps"][_step_index]
	var result: Dictionary
	match step["type"]:
		"question":
			result = _check_answer(step)
		"choice":
			result = _check_choice(step)
		_:
			_busy = true
			result = await _check_task(step)
			_busy = false
	_set_result(result["message"], PASS_COLOR if result["passed"] else FAIL_COLOR)
	if result["passed"]:
		_passed_now = true
		_progress.mark_passed(_lesson_id(), step["id"])
		%Next.disabled = _step_index >= _lesson()["steps"].size() - 1
		_refresh_step_picker()


func _check_answer(step: Dictionary) -> Dictionary:
	if AnswerCheck.matches(%Answer.text, step["answers"]):
		return _right(step)
	return _wrong(step)


func _check_choice(step: Dictionary) -> Dictionary:
	var pressed := _choice_group.get_pressed_button() if _choice_group != null else null
	if pressed == null:
		return {"passed": false, "message": "Pick an answer first."}
	if pressed.text == step["answer"]:
		return _right(step)
	return _wrong(step)


func _right(step: Dictionary) -> Dictionary:
	var msg := "Correct!"
	if step["explain"] != "":
		msg += " " + step["explain"].replace("`", "")
	return {"passed": true, "message": msg}


func _wrong(step: Dictionary) -> Dictionary:
	var msg := "Not quite, try again."
	if step["hint"] != "":
		msg += " Hint: " + step["hint"].replace("`", "")
	return {"passed": false, "message": msg}


func _check_task(step: Dictionary) -> Dictionary:
	var root := EditorInterface.get_edited_scene_root()
	if step["scene"] != "":
		if root == null:
			return {"passed": false, "message": "No scene is open. Click Open scene first."}
		if root.scene_file_path != step["scene"]:
			return {"passed": false, "message": "The open scene is not %s. Click Open scene." % step["scene"].get_file()}
	var script: Script = load(step["check"])
	if script == null:
		return {"passed": false, "message": "Check script not found: " + step["check"]}
	var ctx := {
		"selected": EditorInterface.get_selection().get_selected_nodes(),
		"playing_scene": EditorInterface.get_playing_scene(),
	}
	if step["run"]:
		if root == null:
			return {"passed": false, "message": "No scene is open. Click Open scene first."}
		_set_result("Running your scene…", PASS_COLOR)
		await get_tree().process_frame
		EditorInterface.save_scene()
		var unsaved := _unsaved_script_problem(root)
		if unsaved != "":
			return {"passed": false, "message": unsaved}
		ctx["output"] = SceneRunner.run_scene(step["scene"])["output"]
	return script.run(root, ctx)


## Returns a message if a script in the scene differs from its file on disk, else "".
func _unsaved_script_problem(root: Node) -> String:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())
		var script := node.get_script() as Script
		if script == null or script.resource_path == "" or script.resource_path.contains("::"):
			continue
		var on_disk := FileAccess.get_file_as_string(script.resource_path).replace("\r\n", "\n")
		if script.source_code.replace("\r\n", "\n") != on_disk:
			return "Save your script first (Ctrl+S), then click Check again."
	return ""
