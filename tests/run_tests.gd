extends SceneTree
## Headless tests. Run: godot --headless --path . -s tests/run_tests.gd

const Loader := preload("res://addons/godot_tutor/lesson_loader.gd")
const AnswerCheck := preload("res://addons/godot_tutor/answer_check.gd")
const ProgressStore := preload("res://addons/godot_tutor/progress_store.gd")
const AddFlashlight := preload("res://addons/godot_tutor/checks/add_flashlight.gd")
const SceneRunner := preload("res://addons/godot_tutor/scene_runner.gd")
const SceneTreeText := preload("res://addons/godot_tutor/scene_tree_text.gd")
const LessonReset := preload("res://addons/godot_tutor/lesson_reset.gd")
const Highlight := preload("res://addons/godot_tutor/gdscript_highlight.gd")
const BodyStyle := preload("res://addons/godot_tutor/body_style.gd")
const DetailsSection :=preload("res://addons/godot_tutor/details_section.gd")
const StepNav := preload("res://addons/godot_tutor/step_nav.gd")
const MovePlayer := preload("res://addons/godot_tutor/checks/move_player.gd")
const RenameGhost := preload("res://addons/godot_tutor/checks/rename_ghost.gd")
const OpenTour := preload("res://addons/godot_tutor/checks/open_tour.gd")
const SelectLantern := preload("res://addons/godot_tutor/checks/select_lantern.gd")
const LanternEnergy := preload("res://addons/godot_tutor/checks/lantern_energy.gd")
const RunTour := preload("res://addons/godot_tutor/checks/run_tour.gd")
const SaveGhostScene := preload("res://addons/godot_tutor/checks/save_ghost_scene.gd")
const ReuseGhost := preload("res://addons/godot_tutor/checks/reuse_ghost.gd")
const AttachScript := preload("res://addons/godot_tutor/checks/attach_script.gd")
const HelloReady := preload("res://addons/godot_tutor/checks/hello_ready.gd")
const TickProcess := preload("res://addons/godot_tutor/checks/tick_process.gd")
const MakeUnique := preload("res://addons/godot_tutor/checks/make_unique.gd")
const PATHS_SCENE := "res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn"
const SCENES_REL := "/addons/godot_tutor/lessons/core/scenes"  # inside a fake res:// base folder
const SCENE_PATH := "res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn"

var _failures := 0
var _count := 0


func _init() -> void:
	_test_loader()
	_test_markdown()
	_test_answers()
	_test_flashlight()
	_test_ghost()
	_test_pick_start_lesson()
	_test_move_player()
	_test_progress()
	_test_choice_loader()
	_test_path_answers()
	_test_scene_runner()
	_test_tree_text()
	_test_lesson_reset()
	_test_step_nav()
	_test_dock_loads()
	_test_all_lessons()
	_test_path_puzzles()
	_test_tour_checks()
	_test_ghost_scene_checks()
	_test_script_checks()
	_test_unique_check()
	_test_runner_solved()
	_test_tree_text_paths()
	_test_lesson_sets()
	_test_start_copy_rule()
	if _failures == 0:
		print("All tests passed. (%d checks)" % _count)
		quit(0)
	else:
		print("%d of %d checks FAILED." % [_failures, _count])
		quit(1)


func expect(cond: bool, label: String) -> void:
	_count += 1
	if not cond:
		_failures += 1
		printerr("FAIL: " + label)


func expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	_count += 1
	if actual != expected:
		_failures += 1
		printerr("FAIL: %s (got %s, expected %s)" % [label, str(actual), str(expected)])


func _fresh_scene() -> Node:
	return (load(SCENE_PATH) as PackedScene).instantiate()


func _test_loader() -> void:
	var lesson := Loader.load_file("res://addons/godot_tutor/lessons/core/03_nodes_and_scenes.md")
	expect(lesson["ok"], "lesson parses: " + str(lesson["error"]))
	expect_eq(lesson["title"], "Nodes and scenes", "title")
	expect(lesson["intro"].contains("nodes"), "intro captured")
	var steps: Array = lesson["steps"]
	expect_eq(steps.size(), 9, "nine steps")
	if steps.size() == 9:
		expect_eq(steps[0]["id"], "add-flashlight", "step 1 id")
		expect_eq(steps[0]["type"], "task", "step 1 type")
		expect_eq(steps[0]["check"], "res://addons/godot_tutor/checks/add_flashlight.gd", "step 1 check")
		expect_eq(steps[0]["scene"], "", "step 1 has no Open scene button")
		expect(steps[0]["body"].contains("03_nodes.tscn"), "step 1 body")
		expect_eq(steps[1]["id"], "move-player", "step 2 id")
		expect_eq(steps[1]["type"], "task", "step 2 type")
		expect_eq(steps[1]["scene"], "res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn", "step 2 scene")
		expect_eq(steps[3]["type"], "choice", "step 4 type")
		expect_eq(steps[3]["answer"], "NavAgent is deleted too", "step 4 answer")
		expect(steps[3]["explain"] != "", "step 4 explain")
		expect(steps[3]["body"].contains("NavAgent"), "step 4 body")
	for path in [steps[0]["check"], steps[1]["check"]]:
		expect(load(path) != null, "check script loads: " + path)
	var bad := Loader.parse("# T\n\n## Step: a\ntype: task\n\nBody\n", "bad.md")
	expect(not bad["ok"], "task without check is an error")
	expect(bad["error"].contains("check:"), "error mentions check:")
	var bad2 := Loader.parse("# T\n\n## Step: q\ntype: question\n\nBody\n", "bad.md")
	expect(not bad2["ok"], "question without answers is an error")
	var bad3 := Loader.parse("just text", "bad.md")
	expect(not bad3["ok"], "no title/steps is an error")
	var ignored := Loader.parse("# T\n\n## Step: q\ntype: question\nanswers: x\nweird: 1\n\nBody\n")
	expect(ignored["ok"], "unknown keys ignored")
	expect(Loader.load_sets().size() >= 1, "load_all finds lessons")


func _test_markdown() -> void:
	var out := Loader.markdown_to_bbcode("Hi **bold** and `code` [x]\n- item")
	expect(out.contains("[b]bold[/b]"), "bold converted")
	expect(out.contains("[code]code[/code]"), "code converted")
	expect(out.contains("[lb]x]"), "brackets escaped")
	expect(out.contains("[ul]item\n[/ul]"), "bullet converted")
	expect_eq(Loader.markdown_to_bbcode("- a\n    - b\n    - c\n- d\nend"),
		"[ul]a\n[ul]b\nc\n[/ul]d\n[/ul]end", "nested bullets")
	expect_eq(Loader.markdown_to_bbcode("1. a\n2. b"), "[ol type=1]a\nb\n[/ol]", "numbered list")
	expect_eq(Loader.markdown_to_bbcode("- a\n\nend"), "[ul]a\n[/ul]\n\nend", "blank line after a list")
	expect_eq(Loader.markdown_to_bbcode("### Head"), "[b]Head[/b]", "heading")
	expect_eq(Loader.markdown_to_bbcode("*it* `a * b * c` 2 * 3 * 4"),
		"[i]it[/i] [bgcolor=#ffffff1a][code]a * b * c[/code][/bgcolor] 2 * 3 * 4", "italic, but not in code or maths")
	expect(out.contains("[bgcolor=#ffffff1a][code]code[/code][/bgcolor]"), "inline code is tinted")
	var fenced := Loader.markdown_to_bbcode("- a\n```text\nfunc f():\n\tx = a[0] **b**\n    - not a list `c`\n```\nafter")
	expect(fenced.contains("[/ul][table=1]"), "fence closes open lists")
	expect(fenced.contains("[code]func f():\n    x = a[lb]0] **b**\n    - not a list `c`[/code]"),
		"fenced code is raw, brackets escaped, indentation kept, tabs become spaces")
	expect(fenced.ends_with("[/table]\nafter"), "text continues after the fence")
	expect(Loader.markdown_to_bbcode("```\nopen [x]").contains("[code]open [lb]x][/code]"), "unclosed fence runs to the end")
	var untagged := Loader.markdown_to_bbcode("```\nfunc f():\n```")
	expect(untagged.contains("[color=" + Highlight.KEYWORD + "]func[/color]"), "untagged fence is highlighted")
	var tagged := Loader.markdown_to_bbcode("```gdscript\nvar x = 1\n```")
	expect(tagged.contains("[color=" + Highlight.KEYWORD + "]var[/color]"), "gdscript fence is highlighted")
	var plain_fence := Loader.markdown_to_bbcode("```plain\nfunc f()\n```")
	expect(plain_fence.contains("[code]func f()[/code]"), "plain fence is not highlighted")
	expect(not fenced.contains("[color="), "text fence is not highlighted")
	_test_highlight()
	_test_body_style()
	_test_sections()


func _test_highlight() -> void:
	var kw := "[color=%s]func[/color]" % Highlight.KEYWORD
	expect_eq(Highlight.line_to_bbcode("func _ready():"),
		kw + " [color=%s]_ready[/color]():" % Highlight.FUNCTION, "keyword and function name")
	expect_eq(Highlight.line_to_bbcode("print(x)"), "[color=%s]print[/color](x)" % Highlight.FUNCTION, "function call")
	expect_eq(Highlight.line_to_bbcode("until it's"), "until it's", "apostrophe in a word is not a string")
	expect_eq(Highlight.line_to_bbcode("'a'"), "[color=%s]'a'[/color]" % Highlight.STRING, "single-quoted string")
	expect_eq(Highlight.line_to_bbcode("\"a # b\""), "[color=%s]\"a # b\"[/color]" % Highlight.STRING,
		"# inside a string is not a comment")
	expect_eq(Highlight.line_to_bbcode("'it\\'s' x"), "[color=%s]'it\\'s'[/color] x" % Highlight.STRING, "escaped quote")
	expect_eq(Highlight.line_to_bbcode("x # hi [b]"), "x [color=%s]# hi [lb]b][/color]" % Highlight.COMMENT, "comment")
	expect_eq(Highlight.line_to_bbcode("y = 3.5"), "y = [color=%s]3.5[/color]" % Highlight.NUMBER, "number")
	expect_eq(Highlight.line_to_bbcode("a[0]"), "a[lb][color=%s]0[/color]]" % Highlight.NUMBER, "bracket escaped")
	expect_eq(Highlight.line_to_bbcode("@export var n"),
		"[color=%s]@export[/color] [color=%s]var[/color] n" % [Highlight.ANNOTATION, Highlight.KEYWORD], "annotation")
	expect_eq(Highlight.line_to_bbcode("speed"), "speed", "plain identifier has no tag")
	expect_eq(Highlight.line_to_bbcode("if x:"), "[color=%s]if[/color] x:" % Highlight.CONTROL, "control keyword")
	expect_eq(Highlight.line_to_bbcode("var v: Vector3"),
		"[color=%s]var[/color] v: [color=%s]Vector3[/color]" % [Highlight.KEYWORD, Highlight.TYPE], "type name")


func _test_body_style() -> void:
	var label := RichTextLabel.new()
	BodyStyle.apply(label, 16, null, 2.0)
	expect_eq(label.get_theme_constant("line_separation"), BodyStyle.LINE_SPACING * 2, "line spacing scaled")
	var mono := label.get_theme_font_size("mono_font_size")
	expect_eq(mono, 16 - BodyStyle.CODE_FONT_SHRINK, "code font is smaller")
	expect(mono < label.get_theme_font_size("normal_font_size"), "mono smaller than normal")
	label.free()
	var box := BodyStyle.text_box("hi", 16, null)
	var style := box.get_theme_stylebox("panel") as StyleBoxFlat
	expect(style != null and style.content_margin_left == BodyStyle.MARGIN_SIDE, "text box has padding")
	expect(style != null and style.corner_radius_top_left == BodyStyle.CORNER_RADIUS, "text box is rounded")
	var inner := box.get_child(0) as RichTextLabel
	expect(inner != null and inner.text == "hi", "text box holds the text")
	box.free()


func _test_sections() -> void:
	var plain := Loader.split_sections("Just text\nmore")
	expect_eq(plain.size(), 1, "plain text is one segment")
	expect_eq(plain[0]["kind"], "text", "plain segment is text")
	var det := "before\n<details>\n<summary>Why **so**?</summary>\n\nHidden `text`.\n\n</details>\nafter"
	var parts := Loader.split_sections(det)
	expect_eq(parts.size(), 3, "text, details, text")
	if parts.size() == 3:
		expect_eq(parts[0], {"kind": "text", "md": "before"}, "first text segment")
		expect_eq(parts[1], {"kind": "details", "summary": "Why **so**?", "md": "Hidden `text`."}, "details segment")
		expect_eq(parts[2], {"kind": "text", "md": "after"}, "last text segment")
	var nosum := Loader.split_sections("<details>\nx\n</details>")
	expect_eq(nosum.size(), 1, "details only: no empty text segments")
	expect_eq(nosum[0]["summary"], "More", "missing summary says More")
	expect_eq(nosum[0]["md"], "x", "missing summary keeps content")
	var fenced := Loader.split_sections("```\n<details>\nx\n</details>\n```\nend")
	expect_eq(fenced.size(), 1, "details inside a fence stays text")
	expect_eq(fenced[0]["kind"], "text", "fenced details is a text segment")
	var unclosed := Loader.split_sections("a\n<details>\n<summary>T</summary>\nb\nc")
	expect_eq(unclosed.size(), 2, "unclosed details: two segments")
	expect_eq(unclosed[1], {"kind": "details", "summary": "T", "md": "b\nc"}, "unclosed details runs to the end")
	# The details panel starts closed and opens when the header is toggled.
	var section = DetailsSection.new()
	section.setup("Why?", "Body text", 16, null)
	var labels := section.find_children("*", "RichTextLabel", true, false)
	expect_eq(labels.size(), 1, "details has one body label")
	expect(not (labels[0] as RichTextLabel).visible, "details starts closed")
	var header := section.find_children("*", "Button", true, false)[0] as Button
	expect(header.text.begins_with("▶ ") and header.text.ends_with("Why?"), "closed header: " + header.text)
	header.pressed.emit()
	expect((labels[0] as RichTextLabel).visible, "toggling shows the body")
	expect(header.text.begins_with("▼ "), "open header: " + header.text)
	header.pressed.emit()
	expect(not (labels[0] as RichTextLabel).visible, "toggling again hides the body")
	section.free()


func _test_answers() -> void:
	# An old-style answer list, with every spelling written out.
	var accepted: Array = ["$\"../../Ghost/NavAgent\"", "$../../Ghost/NavAgent", "get_node(\"../../Ghost/NavAgent\")"]
	for good in ["$\"../../Ghost/NavAgent\"", "$../../Ghost/NavAgent", "get_node(\"../../Ghost/NavAgent\")",
			"  get_node('../../Ghost/NavAgent') ", "$'../../Ghost/NavAgent'"]:
		expect(AnswerCheck.matches(good, accepted), "accepts " + good)
	for bad in ["$\"../Ghost/NavAgent\"", "$\"../../Enemy/NavAgent\"", "", "get_node(\"Ghost/NavAgent\")"]:
		expect(not AnswerCheck.matches(bad, accepted), "rejects '%s'" % bad)


func _test_flashlight() -> void:
	var root := _fresh_scene()
	var r: Dictionary = AddFlashlight.run(root, {})
	expect(not r["passed"] and r["message"].contains("no node named Flashlight"), "flashlight missing: " + r["message"])
	root.free()

	root = _fresh_scene()
	_add(root.get_node("Player"), OmniLight3D.new(), "Flashlight")
	r = AddFlashlight.run(root, {})
	expect(r["passed"], "flashlight passes: " + r["message"])
	root.free()

	root = _fresh_scene()
	_add(root.get_node("Player"), SpotLight3D.new(), "Flashlight")
	r = AddFlashlight.run(root, {})
	expect(not r["passed"] and r["message"].contains("not an OmniLight3D"), "wrong type: " + r["message"])
	root.free()

	root = _fresh_scene()
	_add(root, OmniLight3D.new(), "Flashlight")
	r = AddFlashlight.run(root, {})
	expect(not r["passed"] and r["message"].contains("parent is Level, not Player"), "wrong parent: " + r["message"])
	root.free()

	root = _fresh_scene()
	_add(root.get_node("Player"), OmniLight3D.new(), "flashlight")
	r = AddFlashlight.run(root, {})
	expect(not r["passed"] and r["message"].contains("exactly 'Flashlight'"), "casing: " + r["message"])
	root.free()

	r = AddFlashlight.run(null, {})
	expect(not r["passed"] and r["message"].contains("No scene is open"), "no scene: " + r["message"])
	root = _fresh_scene()
	root.scene_file_path = "res://addons/godot_tutor/lessons/core/scenes/02_tour.tscn"
	r = AddFlashlight.run(root, {})
	expect(not r["passed"] and r["message"].contains("02_tour.tscn is open"), "other scene: " + r["message"])
	root.free()


func _test_move_player() -> void:
	var root := _fresh_scene()
	var r: Dictionary = MovePlayer.run(root, {})
	_fail_with(r, "has not moved yet (position x = 0.0, y = 0.0, z = 0.0)", "player not moved")
	_fail_with(r, "at least 1 unit", "player not moved hint")
	var player := root.get_node("Player") as Node3D
	player.position = Vector3(0.5, 0, 0.5)
	_fail_with(MovePlayer.run(root, {}), "has not moved yet (position x = 0.5", "player moved too little")
	player.position = Vector3(2, 0, 0)
	r = MovePlayer.run(root, {})
	expect(r["passed"] and r["message"].contains("x = 2.0"), "player moved passes: " + r["message"])
	player.position = Vector3(0, 0, 0)
	(root.get_node("Player/MeshInstance3D") as Node3D).position = Vector3(2, 1, 0)
	_fail_with(MovePlayer.run(root, {}), "You moved MeshInstance3D, not Player", "moved the mesh")
	player.position = Vector3(2, 0, 0)
	_fail_with(MovePlayer.run(root, {}), "You moved MeshInstance3D", "mesh moved even if player moved")
	root.free()
	root = _fresh_scene()
	root.get_node("Player").free()
	_fail_with(MovePlayer.run(root, {}), "no node named Player", "player missing")
	root.free()
	_fail_with(MovePlayer.run(null, {}), "No scene is open", "move no scene")
	# The practice scene shows something to move.
	root = _fresh_scene()
	expect((root.get_node("Player/MeshInstance3D") as MeshInstance3D).mesh is CapsuleMesh, "player has capsule")
	expect((root.get_node("Enemy/Body") as MeshInstance3D).mesh is SphereMesh, "enemy has sphere")
	expect_eq((root.get_node("Enemy") as Node3D).position, Vector3(3, 0, 0), "enemy at x=3")
	expect(root.get_node("Floor") is MeshInstance3D, "floor exists")
	root.free()


func _test_pick_start_lesson() -> void:
	var ids := ["01_a", "02_b", "03_c"]
	expect_eq(ProgressStore.pick_start_lesson(ids, "03_c", 0), 2, "known last lesson wins")
	expect_eq(ProgressStore.pick_start_lesson(ids, "99_gone", 1), 1, "unknown id falls back")
	expect_eq(ProgressStore.pick_start_lesson(ids, "", 1), 1, "empty id falls back")
	expect_eq(ProgressStore.pick_start_lesson([], "03_c", 0), 0, "no lessons falls back")


func _test_ghost() -> void:
	var root := _fresh_scene()
	var r: Dictionary = RenameGhost.run(root, {})
	expect(not r["passed"] and r["message"].contains("still called Enemy"), "ghost not renamed: " + r["message"])
	root.get_node("Enemy").name = "Ghost"
	r = RenameGhost.run(root, {})
	expect(r["passed"], "ghost passes: " + r["message"])
	root.free()

	root = _fresh_scene()
	root.get_node("Enemy").name = "Ghost"
	_add(root, Node3D.new(), "Enemy")
	r = RenameGhost.run(root, {})
	expect(not r["passed"] and r["message"].contains("Enemy node still exists"), "enemy remains: " + r["message"])
	root.free()

	root = _fresh_scene()
	root.get_node("Enemy").name = "Ghost"
	root.get_node("Ghost/NavAgent").free()
	r = RenameGhost.run(root, {})
	expect(not r["passed"] and r["message"].contains("no child named NavAgent"), "navagent lost: " + r["message"])
	root.free()

	root = _fresh_scene()
	root.get_node("Enemy").free()
	r = RenameGhost.run(root, {})
	expect(not r["passed"] and r["message"].contains("no node named Ghost"), "ghost missing: " + r["message"])
	root.free()


func _test_progress() -> void:
	var path := "user://test_progress_%d.json" % Time.get_ticks_usec()
	var store := ProgressStore.new(path)
	expect(not store.is_passed("L", "a"), "starts empty")
	expect_eq(store.first_unpassed("L", ["a", "b"]), 0, "first unpassed = 0")
	store.mark_passed("L", "a")
	var again := ProgressStore.new(path)
	expect(again.is_passed("L", "a"), "round trip persists")
	expect(not again.is_passed("L", "b"), "other step not passed")
	expect_eq(again.first_unpassed("L", ["a", "b"]), 1, "resumes at step 2")
	expect(String(again.data["L"]["a"]).contains("T"), "ISO time stored")
	again.reset_lesson("L")
	expect(not ProgressStore.new(path).is_passed("L", "a"), "reset clears")
	DirAccess.remove_absolute(path)


func _test_dock_loads() -> void:
	var tscn := FileAccess.get_file_as_string("res://addons/godot_tutor/dock.tscn")
	expect(tscn.length() < 20000, "dock.tscn has no baked editor fonts (%d bytes)" % tscn.length())
	expect(not tscn.contains("popup/item"), "dock.tscn has no saved picker items")
	var scene := load("res://addons/godot_tutor/dock.tscn") as PackedScene
	expect(scene != null, "dock.tscn loads")
	if scene:
		var dock := scene.instantiate()
		expect(dock != null, "dock instantiates")
		if dock:
			for path in ["Title", "NavDivider/Line", "StepRow/Back", "StepRow/StepPicker", "StepRow/Next",
					"LessonRow/PrevLesson", "LessonRow/LessonPicker", "LessonRow/NextLesson", "Reset"]:
				expect(dock.get_node_or_null(path) != null, "dock has " + path)
			expect(dock.get_node_or_null("StepRow/StepPicker") is OptionButton, "StepPicker is an OptionButton")
			expect_eq(dock.get_child(dock.get_child_count() - 1).name, &"Reset", "Reset is last")
			expect(dock.get_node_or_null("NavRow") == null, "old NavRow is gone")
		dock.free()


func _test_step_nav() -> void:
	expect_eq(StepNav.step_name({"id": "what-is-a-frame"}), "What is a frame", "name from id")
	expect_eq(StepNav.step_name({"id": "down_one", "title": ""}), "Down one", "name from id with underscore")
	expect_eq(StepNav.step_name({"id": "x", "title": "Go down"}), "Go down", "title overrides id")
	expect_eq(StepNav.step_heading(3, 1, {"id": "down-path"}), "4.2 Down path", "heading numbering")
	var ids := ["a", "b", "c"]
	var none := func(_id: String) -> bool: return false
	var first_two := func(id: String) -> bool: return id != "c"
	var all := func(_id: String) -> bool: return true
	var gap := func(id: String) -> bool: return id != "b"
	expect_eq(StepNav.unlocked_steps(ids, none), 1, "nothing passed: one unlocked")
	expect_eq(StepNav.unlocked_steps(ids, first_two), 3, "two passed: three unlocked")
	expect_eq(StepNav.unlocked_steps(ids, all), 3, "all passed: capped at count")
	expect_eq(StepNav.unlocked_steps(ids, gap), 2, "a gap stops the unlocking")
	expect_eq(StepNav.unlocked_steps([], all), 0, "no steps")
	var lesson := {"steps": [{"id": "a"}, {"id": "b", "title": "Bee"}, {"id": "c"}]}
	var items := StepNav.picker_items(3, lesson, func(id: String) -> bool: return id == "a")
	expect_eq(items.size(), 4, "picker has intro plus steps")
	expect_eq(items[0], {"text": "4.0 Introduction", "disabled": false}, "Introduction first and enabled")
	expect_eq(StepNav.intro_heading(0), "1.0 Introduction", "intro heading")
	expect_eq(items[1], {"text": "4.1 A", "disabled": false}, "first step open")
	expect_eq(items[2], {"text": "4.2 Bee", "disabled": false}, "next step open after a pass")
	expect_eq(items[3], {"text": "4.3 C", "disabled": true}, "later step locked")
	expect_eq(StepNav.lesson_label(2, "Nodes", "03_x"), "3. Nodes", "lesson label")
	expect_eq(StepNav.lesson_label(0, "", "01_x"), "1. 01_x", "lesson label falls back to id")
	var on := BodyStyle.choice_style(true, 1.0)
	var off := BodyStyle.choice_style(false, 1.0)
	expect(on.border_width_left > 0, "selected choice has a border")
	expect_eq(on.border_color, BodyStyle.CHOICE_ACCENT, "selected border is the accent colour")
	expect_eq(off.border_width_left, on.border_width_left, "same border width, so no size jump")
	expect_eq(off.content_margin_left, on.content_margin_left, "same left margin")
	expect_eq(off.content_margin_top, on.content_margin_top, "same top margin")
	expect(BodyStyle.choice_style(true, 3.0).border_width_left >= 6, "border scales")
	var parsed := Loader.parse("# T

## Step: s
type: question
answers: x
title: Nice name

B", "t.md")
	expect_eq(parsed["steps"][0]["title"], "Nice name", "step title: parsed")
	expect_eq(Loader.parse("# T

## Step: s
type: question
answers: x

B", "t.md")["steps"][0]["title"], "", "step title defaults empty")


func _add(parent: Node, node: Node, node_name: String) -> void:
	node.name = node_name
	parent.add_child(node)
	node.owner = parent.owner if parent.owner else parent


const CHOICE_OK := "# T\ncleanup: res://a.gd | res://b.gd\n\nIntro\n\n## Step: c\ntype: choice\nchoices: One | Two | Three\nanswer: Two\nexplain: E\n\nBody\n"


func _choice_lesson(meta: String) -> Dictionary:
	return Loader.parse("# T\n\n## Step: c\ntype: choice\n%s\n\nBody\n" % meta, "c.md")


func _test_choice_loader() -> void:
	var lesson := Loader.parse(CHOICE_OK, "c.md")
	expect(lesson["ok"], "choice lesson parses: " + str(lesson["error"]))
	expect_eq(lesson["cleanup"], ["res://a.gd", "res://b.gd"], "lesson cleanup parsed")
	expect_eq(lesson["intro"], "Intro", "intro unaffected by lesson meta")
	var step: Dictionary = lesson["steps"][0]
	expect_eq(step["type"], "choice", "choice type")
	expect_eq(step["choices"], ["One", "Two", "Three"], "choices in order")
	expect_eq(step["answer"], "Two", "choice answer")
	expect_eq(Loader.parse("# T\n\nIntro\n\n## Step: c\ntype: question\nanswers: x\n\nB", "c.md")["cleanup"], [], "no cleanup by default")
	var missing := _choice_lesson("choices: A | B")
	expect(not missing["ok"] and missing["error"].contains("answer:"), "missing answer error")
	var not_in := _choice_lesson("choices: A | B\nanswer: C")
	expect(not not_in["ok"] and not_in["error"].contains("not one of the choices"), "answer not in choices error")
	var few := _choice_lesson("choices: A\nanswer: A")
	expect(not few["ok"] and few["error"].contains("at least 2"), "fewer than 2 choices error")
	var none := _choice_lesson("answer: A")
	expect(not none["ok"], "no choices error")
	var run_step: Dictionary = Loader.parse("# T\n\n## Step: r\ntype: task\ncheck: x\nrun: true\ntree: res://t.tscn\nfrom: Player\n\nB", "r.md")["steps"][0]
	expect(run_step["run"] and run_step["tree"] == "res://t.tscn" and run_step["from"] == "Player", "run/tree/from parsed")
	expect_eq(run_step["scene"], "", "scene optional for tasks")


func _test_path_answers() -> void:
	var accepted: Array = ["$Head/Camera3D"]
	for good in ["$Head/Camera3D", "$\"Head/Camera3D\"", "$'Head/Camera3D'", "get_node(\"Head/Camera3D\")",
			"get_node('Head/Camera3D')", "$Head/Camera3D;", "  $\"Head/Camera3D\" ;", "get_node('Head/Camera3D');"]:
		expect(AnswerCheck.matches(good, accepted), "path form accepted: " + good)
	for bad in ["$Head/Camera", "$Head", "get_node(\"Head\")", "Head/Camera3D", "$$Head/Camera3D"]:
		expect(not AnswerCheck.matches(bad, accepted), "path form rejected: " + bad)
	var unique: Array = ["%ScoreLabel"]
	for good in ["%ScoreLabel", "$%ScoreLabel", "$\"%ScoreLabel\"", "$'%ScoreLabel'", "get_node(\"%ScoreLabel\")",
			"get_node('%ScoreLabel');"]:
		expect(AnswerCheck.matches(good, unique), "unique form accepted: " + good)
	expect(not AnswerCheck.matches("%Score", unique), "wrong unique name rejected")
	expect(not AnswerCheck.matches("$ScoreLabel", unique), "$ without % rejected for unique")
	expect(AnswerCheck.matches("5;", ["5"]), "trailing ; stripped for plain answers")


func _test_scene_runner() -> void:
	var ok := SceneRunner.run_scene("res://tests/fixtures/runner_ok.tscn", 10)
	expect(ok["ok"], "runner ok exit: %s" % str(ok["exit_code"]))
	var lines: PackedStringArray = String(ok["output"]).split("\n")
	expect(lines.has("Hello, Beetle!"), "runner output has hello: " + str(ok["output"]))
	var ticks := 0
	for l in lines:
		if l.strip_edges() == "tick":
			ticks += 1
	expect(ticks >= 3, "runner output has ticks (%d)" % ticks)
	var bad := SceneRunner.run_scene("res://tests/fixtures/runner_error.tscn", 10)
	expect(String(bad["output"]).contains("SCRIPT ERROR") or String(bad["output"]).contains("Parse Error"),
		"runner output shows script error: " + str(bad["output"]))


func _test_tree_text() -> void:
	var expected := "Level (Node3D)\n  Player (CharacterBody3D)\n    Head (Node3D)\n      Camera3D (Camera3D)\n  %ScoreLabel (Label)"
	expect_eq(SceneTreeText.tree_text("res://tests/fixtures/tree.tscn"), expected, "tree text")


func _test_lesson_reset() -> void:
	var base := "user://reset_test_%d" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(base + SCENES_REL + "/start")
	var start_bytes := FileAccess.get_file_as_bytes("res://addons/godot_tutor/lessons/core/scenes/start/03_nodes.tscn")
	_write(base + SCENES_REL + "/start/03_nodes.tscn", start_bytes)
	_write(base + SCENES_REL + "/03_nodes.tscn", "changed by member".to_utf8_buffer())
	_write(base + SCENES_REL + "/ghost.tscn", "x".to_utf8_buffer())
	_write(base + SCENES_REL + "/ghost.tscn.uid", "x".to_utf8_buffer())
	_write(base + SCENES_REL + "/nostart.tscn", "keep me".to_utf8_buffer())
	var lesson := {"cleanup": ["res://addons/godot_tutor/lessons/core/scenes/ghost.tscn", "res://addons/godot_tutor/lessons/core/scenes/never_made.gd"], "steps": [
		{"scene": "res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn"}, {"scene": "res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn"},
		{"scene": ""}, {"scene": "res://addons/godot_tutor/lessons/core/scenes/nostart.tscn"}]}
	var result := LessonReset.reset_files(lesson, base)
	expect_eq(FileAccess.get_file_as_bytes(base + SCENES_REL + "/03_nodes.tscn"), start_bytes, "scene restored byte for byte")
	expect(not FileAccess.file_exists(base + SCENES_REL + "/ghost.tscn"), "cleanup file deleted")
	expect(not FileAccess.file_exists(base + SCENES_REL + "/ghost.tscn.uid"), "cleanup .uid deleted")
	expect_eq(FileAccess.get_file_as_string(base + SCENES_REL + "/nostart.tscn"), "keep me", "scene without start copy untouched")
	expect_eq(result["restored"], ["res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn"], "restored list")
	expect_eq(LessonReset.start_copy_path("res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn"), "res://addons/godot_tutor/lessons/core/scenes/start/03_nodes.tscn", "start copy path")
	OS.move_to_trash(ProjectSettings.globalize_path(base))


func _write(path: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()


# ---- Step 2: lesson content ----

func _test_all_lessons() -> void:
	var all := Loader.load_sets()
	expect_eq(all.size(), 5, "five lessons")
	for entry: Dictionary in all:
		var lesson: Dictionary = entry["lesson"]
		expect(lesson["ok"], "lesson loads: %s %s" % [entry["id"], str(lesson["error"])])
		for step: Dictionary in lesson["steps"]:
			var label := "%s/%s" % [entry["id"], step["id"]]
			if step["check"] != "":
				var script := load(step["check"]) as Script
				expect(script != null and script.has_method("run"), "check loads and has run: " + label)
			for key in ["scene", "tree"]:
				var path: String = step[key]
				if path == "":
					continue
				expect(FileAccess.file_exists(path), "%s file exists: %s" % [key, label])
				if key == "scene" or path.begins_with("res://addons/godot_tutor/lessons/core/scenes/"):
					expect(FileAccess.file_exists(LessonReset.start_copy_path(path)), "start copy exists: " + label)
			if step["type"] == "choice":
				expect(step["choices"].has(step["answer"]), "choice answer among choices: " + label)
		for path: String in lesson["cleanup"]:
			expect(not FileAccess.file_exists(path), "cleanup file not shipped: " + path)
	# Every practice scene loads and equals its start copy.
	for name in ["02_tour", "03_nodes", "04_script", "05_paths"]:
		var path := "res://addons/godot_tutor/lessons/core/scenes/%s.tscn" % name
		var packed := load(path) as PackedScene
		expect(packed != null, "scene loads: " + name)
		if packed:
			var inst := packed.instantiate()
			expect(inst.find_children("*", "Camera3D").size() + (1 if inst is Camera3D else 0) >= 1, "has camera: " + name)
			expect(inst.find_children("*", "DirectionalLight3D").size() >= 1, "has sun: " + name)
			inst.free()
		expect_eq(FileAccess.get_file_as_bytes(path), FileAccess.get_file_as_bytes(LessonReset.start_copy_path(path)), "start copy identical: " + name)
	var lesson3 := Loader.load_file("res://addons/godot_tutor/lessons/core/03_nodes_and_scenes.md")
	expect_eq(lesson3["cleanup"], ["res://addons/godot_tutor/lessons/core/scenes/ghost.tscn"], "03 cleanup")
	var ids: Array = []
	for step: Dictionary in lesson3["steps"]:
		ids.append(step["id"])
	expect_eq(ids, ["add-flashlight", "move-player", "rename-ghost", "children-follow", "save-ghost-scene", "reuse-ghost", "use-children", "use-position", "use-branch-scene"], "03 step ids")
	expect_eq(Loader.load_file("res://addons/godot_tutor/lessons/core/04_first_script.md")["cleanup"], ["res://addons/godot_tutor/lessons/core/scenes/beetle.gd"], "04 cleanup")


func _lesson_step(file: String, id: String) -> Dictionary:
	for step: Dictionary in Loader.load_file("res://addons/godot_tutor/lessons/core/" + file)["steps"]:
		if step["id"] == id:
			return step
	return {}


func _test_path_puzzles() -> void:
	var lesson := Loader.load_file("res://addons/godot_tutor/lessons/core/05_node_paths.md")
	var targets := {"down-one": "Head", "down-path": "Camera3D", "up-and-over": "Flashlight", "unique-path": "ScoreLabel"}
	var root := (load(PATHS_SCENE) as PackedScene).instantiate()
	var label := root.get_node("UI/ScoreLabel")
	expect(not label.unique_name_in_owner, "ScoreLabel not unique at the start")
	label.unique_name_in_owner = true
	for step: Dictionary in lesson["steps"]:
		if step["from"] == "":
			continue
		var from_node := root.get_node_or_null(step["from"])
		expect(from_node != null, "from node exists: " + step["id"])
		if from_node == null:
			continue
		if step["type"] == "choice":
			expect_eq(step["answer"], str(from_node.get_parent().name), "get-parent answer is the parent's name")
			continue
		var reached: Array = []
		for answer: String in step["answers"]:
			var plain := AnswerCheck.normalize(answer)
			plain = plain.substr(1) if plain.begins_with("$") else plain
			reached.append(from_node.get_node_or_null(plain))
		for node in reached:
			expect(node != null and node == reached[0], "all answers reach one node: " + step["id"])
		if reached[0] != null:
			expect_eq(str(reached[0].name), targets[step["id"]], "target of " + step["id"])
	root.free()
	# A wrong "from" would break the puzzle: also confirm the plain unique form really needs unique_name.
	root = (load(PATHS_SCENE) as PackedScene).instantiate()
	expect(root.get_node("Ghosts/Ghost1").get_node_or_null("%ScoreLabel") == null, "% path fails before unique name is set")
	root.free()


func _ctx(output: String = "") -> Dictionary:
	return {"selected": [], "playing_scene": "", "output": output}


func _fail_with(result: Dictionary, text: String, label: String) -> void:
	expect(not result["passed"] and result["message"].contains(text), "%s: %s" % [label, result["message"]])


func _test_tour_checks() -> void:
	var tour := (load("res://addons/godot_tutor/lessons/core/scenes/02_tour.tscn") as PackedScene).instantiate()
	tour.scene_file_path = "res://addons/godot_tutor/lessons/core/scenes/02_tour.tscn"
	_fail_with(OpenTour.run(null, _ctx()), "No scene is open", "open-tour null")
	var other := Node3D.new()
	other.scene_file_path = "res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn"
	_fail_with(OpenTour.run(other, _ctx()), "03_nodes.tscn is open", "open-tour other")
	expect(OpenTour.run(tour, _ctx())["passed"], "open-tour passes")
	other.free()

	var ctx := _ctx()
	_fail_with(SelectLantern.run(tour, ctx), "Nothing is selected", "select none")
	ctx["selected"] = [tour.get_node("Crate")]
	_fail_with(SelectLantern.run(tour, ctx), "Crate is selected", "select other")
	ctx["selected"] = [tour.get_node("Crate"), tour.get_node("Lantern")]
	_fail_with(SelectLantern.run(tour, ctx), "2 nodes are selected", "select several")
	ctx["selected"] = [tour.get_node("Lantern")]
	expect(SelectLantern.run(tour, ctx)["passed"], "select passes")

	_fail_with(LanternEnergy.run(tour, _ctx()), "Energy is 1", "energy default")
	tour.get_node("Lantern").light_energy = 3.005
	expect(LanternEnergy.run(tour, _ctx())["passed"], "energy passes within 0.01")
	tour.get_node("Lantern").free()
	_fail_with(LanternEnergy.run(tour, _ctx()), "no node named Lantern", "energy missing")
	_fail_with(LanternEnergy.run(null, _ctx()), "no node named Lantern", "energy null scene")
	tour.free()

	ctx = _ctx()
	_fail_with(RunTour.run(null, ctx), "No game is running", "run nothing")
	ctx["playing_scene"] = "res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn"
	_fail_with(RunTour.run(null, ctx), "03_nodes.tscn is running", "run other")
	ctx["playing_scene"] = "res://addons/godot_tutor/lessons/core/scenes/02_tour.tscn"
	expect(RunTour.run(null, ctx)["passed"], "run passes")


func _test_ghost_scene_checks() -> void:
	var path := "res://addons/godot_tutor/lessons/core/scenes/ghost.tscn"
	var root := _fresh_scene()
	root.get_node("Enemy").name = "Ghost"
	_fail_with(SaveGhostScene.run(root, {}), "not saved as a scene yet", "save: not saved")
	root.get_node("Ghost").scene_file_path = "res://addons/godot_tutor/lessons/core/scenes/monster.tscn"
	_fail_with(SaveGhostScene.run(root, {}), "monster.tscn", "save: other name")
	root.get_node("Ghost").scene_file_path = path
	expect(SaveGhostScene.run(root, {})["passed"], "save passes")
	root.get_node("Ghost/NavAgent").free()
	_fail_with(SaveGhostScene.run(root, {}), "NavAgent child is missing", "save: navagent lost")
	_fail_with(SaveGhostScene.run(null, {}), "no node named Ghost", "save: null scene")
	root.free()

	root = _fresh_scene()
	_fail_with(ReuseGhost.run(root, {}), "no node named Ghost2", "reuse missing")
	var ghost2 := Node3D.new()
	_add(root.get_node("Player"), ghost2, "Ghost2")
	ghost2.scene_file_path = path
	_fail_with(ReuseGhost.run(root, {}), "parent is Player, not Level", "reuse wrong parent")
	ghost2.scene_file_path = ""
	_fail_with(ReuseGhost.run(root, {}), "not made from ghost.tscn", "reuse not instance")
	root.free()

	root = _fresh_scene()
	_add(root, Node3D.new(), "Ghost2")
	root.get_node("Ghost2").scene_file_path = path
	expect(ReuseGhost.run(root, {})["passed"], "reuse passes")
	root.free()


func _test_script_checks() -> void:
	var garden := (load("res://addons/godot_tutor/lessons/core/scenes/04_script.tscn") as PackedScene).instantiate()
	_fail_with(AttachScript.run(garden, {}), "no script yet", "attach none")
	var script := GDScript.new()
	script.source_code = "extends Node3D\n"
	script.reload()
	garden.get_node("Beetle/Shell").set_script(script)
	_fail_with(AttachScript.run(garden, {}), "script is on Shell", "attach wrong node")
	garden.get_node("Beetle/Shell").set_script(null)
	garden.get_node("Beetle").set_script(script)
	expect(AttachScript.run(garden, {})["passed"], "attach passes")
	_fail_with(AttachScript.run(null, {}), "no node named Beetle", "attach null scene")
	garden.free()

	expect(HelloReady.run(null, _ctx("Godot Engine v4\nHello, Beetle!\n"))["passed"], "hello passes")
	expect(HelloReady.run(null, _ctx("  Hello, Beetle!  \r\n"))["passed"], "hello passes trimmed")
	var r := HelloReady.run(null, _ctx("hello beetle\n"))
	_fail_with(r, "Check the spelling and capitals", "hello close")
	_fail_with(HelloReady.run(null, _ctx("tick\n")), "Did you save your script (Ctrl+S)?", "hello nothing")
	_fail_with(HelloReady.run(null, _ctx("")), "Nothing printed Hello, Beetle!", "hello empty")
	_fail_with(HelloReady.run(null, _ctx("ok\nSCRIPT ERROR: Parse Error: oops\n   at: x\nHello, Beetle!")), "SCRIPT ERROR: Parse Error: oops", "hello script error")
	_fail_with(HelloReady.run(null, _ctx("Parse Error: Expected \")\"\n")), "Parse Error: Expected", "hello parse error")

	expect(TickProcess.run(null, _ctx("tick\ntick\ntick\n"))["passed"], "tick passes with 3")
	expect(TickProcess.run(null, _ctx("x\n" + "tick\n".repeat(9)))["passed"], "tick passes with 9")
	_fail_with(TickProcess.run(null, _ctx("Hello, Beetle!\n")), "No tick was printed", "tick none")
	_fail_with(TickProcess.run(null, _ctx("Hello, Beetle!\n")), "Did you save your script (Ctrl+S)?", "tick none save hint")
	_fail_with(TickProcess.run(null, _ctx("tick\n")), "only 1 time", "tick once")
	_fail_with(TickProcess.run(null, _ctx("tick\n")), "_ready()", "tick once mentions _ready")
	_fail_with(TickProcess.run(null, _ctx("SCRIPT ERROR: bad\ntick\ntick\ntick")), "SCRIPT ERROR: bad", "tick script error")


func _test_unique_check() -> void:
	var root := (load(PATHS_SCENE) as PackedScene).instantiate()
	_fail_with(MakeUnique.run(root, {}), "not unique yet", "unique not set")
	root.get_node("UI/ScoreLabel").unique_name_in_owner = true
	expect(MakeUnique.run(root, {})["passed"], "unique passes")
	root.get_node("UI/ScoreLabel").free()
	_fail_with(MakeUnique.run(root, {}), "no node named ScoreLabel", "unique missing")
	_fail_with(MakeUnique.run(null, {}), "no node named ScoreLabel", "unique null scene")
	root.free()


func _test_runner_solved() -> void:
	var run := SceneRunner.run_scene("res://tests/fixtures/04_solved.tscn", 10)
	expect(run["ok"], "solved scene runs")
	var hello := HelloReady.run(null, _ctx(run["output"]))
	expect(hello["passed"], "hello-ready on real output: " + hello["message"])
	var tick := TickProcess.run(null, _ctx(run["output"]))
	expect(tick["passed"], "tick-process on real output: " + tick["message"])
	var bad := SceneRunner.run_scene("res://tests/fixtures/runner_error.tscn", 10)
	_fail_with(HelloReady.run(null, _ctx(bad["output"])), "Your script has an error", "real script error message")


func _test_tree_text_paths() -> void:
	var lines := [
		"Level (Node3D)", "  Player (CharacterBody3D)", "    Head (Node3D)", "      Camera3D (Camera3D)",
		"    Flashlight (OmniLight3D)", "  Ghosts (Node3D)", "    Ghost1 (Node3D)", "      NavAgent (NavigationAgent3D)",
		"    Ghost2 (Node3D)", "      NavAgent (NavigationAgent3D)", "  UI (CanvasLayer)", "    ScoreLabel (Label)",
		"  DirectionalLight3D (DirectionalLight3D)"]
	var expected := "\n".join(lines)
	expect_eq(SceneTreeText.tree_text(PATHS_SCENE), expected, "05_paths tree text")
	# With a unique name the picture gets a % (use a copy of the scene so the real file stays put).
	var packed := load(PATHS_SCENE) as PackedScene
	var inst := packed.instantiate()
	inst.get_node("UI/ScoreLabel").unique_name_in_owner = true
	var changed := PackedScene.new()
	changed.pack(inst)
	var tmp := "user://paths_unique_%d.tscn" % Time.get_ticks_usec()
	ResourceSaver.save(changed, tmp)
	expect(SceneTreeText.tree_text(tmp).contains("    %ScoreLabel (Label)"), "unique name shows %")
	DirAccess.remove_absolute(tmp)
	inst.free()


# ---- Step 2c: lessons from two places ----

const FIXTURE_OK := "res://tests/fixtures/lessons_ok"
const FIXTURE_DUP := "res://tests/fixtures/lessons_dup"


func _test_lesson_sets() -> void:
	var ids := func(entries: Array) -> Array: return entries.map(func(e: Dictionary) -> String: return e["id"])
	var core := Loader.load_all(Loader.CORE_DIR)
	var both := Loader.load_sets([Loader.CORE_DIR, FIXTURE_OK])
	expect_eq(both.size(), core.size() + 1, "two folders: all lessons listed")
	expect_eq(ids.call(both).slice(0, core.size()), ids.call(core), "core lessons come first, in order")
	expect_eq(both.back()["id"], "90_extra", "project lesson comes after the core ones")
	expect(both.back()["lesson"]["ok"], "project lesson loads")
	expect_eq(both.back()["path"], FIXTURE_OK + "/90_extra.md", "project lesson path")
	expect_eq(Loader.load_sets([Loader.CORE_DIR, "res://no_such_folder"]).size(), core.size(), "missing project folder is fine")
	expect(Loader.load_all("res://no_such_folder").is_empty(), "load_all on a missing folder is empty")
	# Duplicate id: the later file becomes an error that names both files.
	var dup := Loader.load_sets([Loader.CORE_DIR, FIXTURE_DUP])
	expect_eq(dup.size(), core.size() + 1, "duplicate: both entries kept")
	expect(dup[0]["lesson"]["ok"], "duplicate: the first file still loads")
	var bad: Dictionary = dup.back()["lesson"]
	expect(not bad["ok"], "duplicate: later file is an error")
	expect(bad["error"].contains(Loader.CORE_DIR + "/01_game_dev_ideas.md"), "duplicate error names the first file: " + bad["error"])
	expect(bad["error"].contains(FIXTURE_DUP + "/01_game_dev_ideas.md"), "duplicate error names the second file")
	# Start-up rules work across both sets.
	var all_ids: Array = ids.call(both)
	expect_eq(ProgressStore.pick_start_lesson(all_ids, "90_extra", 0), all_ids.size() - 1, "start-up: remembered project lesson")
	expect_eq(ProgressStore.pick_start_lesson(all_ids, "gone", 2), 2, "start-up: unknown id falls back")
	var path := "user://sets_progress_%d.json" % Time.get_ticks_usec()
	var store := ProgressStore.new(path)
	for entry: Dictionary in both.slice(0, core.size()):
		for step: Dictionary in entry["lesson"]["steps"]:
			store.mark_passed(entry["id"], step["id"])
	var first_open := -1
	for i in both.size():
		for step: Dictionary in both[i]["lesson"]["steps"]:
			if first_open < 0 and not store.is_passed(both[i]["id"], step["id"]):
				first_open = i
	expect_eq(first_open, core.size(), "first unfinished lesson is the project one once core is done")
	DirAccess.remove_absolute(path)


func _test_start_copy_rule() -> void:
	expect_eq(LessonReset.start_copy_path("res://lessons/scenes/room.tscn"), "res://lessons/scenes/start/room.tscn", "start copy: project lesson scene")
	expect_eq(LessonReset.start_copy_path("res://lessons/room.tscn"), "res://lessons/start/room.tscn", "start copy: scene next to the lesson")
	expect_eq(LessonReset.start_copy_path("res://a/b/c/room.tscn"), "res://a/b/c/start/room.tscn", "start copy: any folder")
	var base := "user://start_rule_%d" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(base + "/lessons/start")
	_write(base + "/lessons/start/room.tscn", "original".to_utf8_buffer())
	_write(base + "/lessons/room.tscn", "changed".to_utf8_buffer())
	var result := LessonReset.reset_files({"cleanup": [], "steps": [{"scene": "res://lessons/room.tscn"}]}, base)
	expect_eq(FileAccess.get_file_as_string(base + "/lessons/room.tscn"), "original", "project scene restored from <dir>/start/")
	expect_eq(result["restored"], ["res://lessons/room.tscn"], "project scene in restored list")
	OS.move_to_trash(ProjectSettings.globalize_path(base))
