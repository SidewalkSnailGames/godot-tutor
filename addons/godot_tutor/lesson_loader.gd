@tool
extends RefCounted
## Parses lesson Markdown files into Dictionaries.
##
## A parsed lesson looks like:
##   {"ok", "error", "title", "intro", "cleanup": Array, "steps": Array}
## Each step: {"id", "title" (optional display name), "type", "body", "check", "scene", "answers": Array, "explain", "hint",
##   "choices": Array, "answer", "run": bool, "tree", "from"}
## Lesson-level metadata (key: value lines right after the "# Title" line): cleanup.

const Highlight := preload("res://addons/godot_tutor/gdscript_highlight.gd")

const CORE_DIR := "res://addons/godot_tutor/lessons/core"  # lessons that ship with the addon
const PROJECT_DIR := "res://lessons"  # a project's own lessons (optional)
const STEP_PREFIX := "## Step:"
const CODE_BG := "#ffffff1a"  # subtle light tint behind code, works on the dark editor theme


static func parse(text: String, source: String = "lesson") -> Dictionary:
	var lesson := {"ok": true, "error": "", "title": "", "intro": "", "cleanup": [], "steps": []}
	var in_lesson_meta := false
	var lines := text.replace("\r\n", "\n").split("\n")
	var intro: PackedStringArray = []
	var current: Dictionary = {}
	var body: PackedStringArray = []
	var in_meta := false

	for line in lines:
		if line.begins_with(STEP_PREFIX):
			_finish_step(lesson, current, body)
			current = {"id": line.substr(STEP_PREFIX.length()).strip_edges(), "title": "", "type": "",
				"check": "", "scene": "", "answers": [], "explain": "", "hint": "",
				"choices": [], "answer": "", "run": false, "tree": "", "from": ""}
			body = []
			in_meta = true
		elif current.is_empty():
			if line.begins_with("# ") and lesson["title"] == "":
				lesson["title"] = line.substr(2).strip_edges()
				in_lesson_meta = true
			elif in_lesson_meta and line.strip_edges() == "":
				in_lesson_meta = false
			elif in_lesson_meta:
				_read_lesson_meta(lesson, line)
			else:
				intro.append(line)
		elif in_meta and line.strip_edges() == "":
			in_meta = false
		elif in_meta:
			_read_meta(current, line)
		else:
			body.append(line)
	_finish_step(lesson, current, body)
	lesson["intro"] = "\n".join(intro).strip_edges()

	if lesson["ok"]:
		if lesson["title"] == "":
			_fail(lesson, "%s: missing a '# Title' line." % source)
		elif lesson["steps"].is_empty():
			_fail(lesson, "%s: has no '## Step:' sections." % source)
	elif not str(lesson["error"]).begins_with(source):
		lesson["error"] = "%s: %s" % [source, lesson["error"]]
	return lesson


static func load_file(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return error_lesson(path, "%s: cannot open file." % path)
	return parse(f.get_as_text(), path.get_file())


## A lesson that cannot be shown: the dock displays `message` instead of steps.
static func error_lesson(title: String, message: String) -> Dictionary:
	return {"ok": false, "error": message, "title": title, "intro": "", "cleanup": [], "steps": []}


## Returns an Array of {"id": file base name, "path": String, "lesson": Dictionary}, sorted by name.
## A folder that does not exist gives an empty list.
static func load_all(dir_path: String) -> Array:
	var result: Array = []
	if not DirAccess.dir_exists_absolute(dir_path):
		return result
	var files := DirAccess.get_files_at(dir_path)
	files.sort()
	for file_name in files:
		if file_name.get_extension() == "md":
			var path := dir_path.path_join(file_name)
			result.append({"id": file_name.get_basename(), "path": path, "lesson": load_file(path)})
	return result


## Loads every folder in `dirs` in order (each in file order) into one list, the core lessons first
## and then the project's own. If an id is used twice, the later lesson becomes an error that names
## both files, so one wrong file name cannot hide or replace a lesson.
static func load_sets(dirs: Array = [CORE_DIR, PROJECT_DIR]) -> Array:
	var result: Array = []
	var first_path_by_id := {}
	for dir_path: String in dirs:
		for entry: Dictionary in load_all(dir_path):
			var id: String = entry["id"]
			if first_path_by_id.has(id):
				entry["lesson"] = error_lesson(entry["path"], "Two chapters use the id '%s': %s and %s. Rename one of the files." % [id, first_path_by_id[id], entry["path"]])
			else:
				first_path_by_id[id] = entry["path"]
			result.append(entry)
	return result


## Splits a step body into segments, in order: {"kind": "text", "md": String} and
## {"kind": "details", "summary": String, "md": String}. A collapsible section is written on its own lines
## (not nested; an unclosed one runs to the end):
##     <details>
##     <summary>Title</summary>
##     ...markdown...
##     </details>
## A missing <summary> gives "More". A <details> line inside a fenced code block is just text.
## Text segments that are empty after strip_edges are skipped.
static func split_sections(md: String) -> Array:
	var summary_re := RegEx.create_from_string("<summary>(.*?)</summary>")
	var segments: Array = []
	var current: PackedStringArray = []
	var in_fence := false
	var in_details := false
	var summary := "More"
	var summary_pending := false
	for raw in md.replace("\r\n", "\n").split("\n"):
		var stripped := raw.strip_edges()
		if in_fence or stripped.begins_with("```"):
			in_fence = stripped != "```" if in_fence else true
			current.append(raw)
			continue
		if in_details:
			if summary_pending and stripped != "":
				summary_pending = false
				var s := summary_re.search(raw)
				if s != null:
					summary = s.get_string(1).strip_edges()
					continue
				if stripped.begins_with("<summary>"):
					continue
			if stripped == "</details>":
				_push_segment(segments, true, summary, current)
				current = []
				in_details = false
			else:
				current.append(raw)
		elif stripped == "<details>":
			_push_segment(segments, false, "", current)
			current = []
			in_details = true
			summary = "More"
			summary_pending = true
		else:
			current.append(raw)
	_push_segment(segments, in_details, summary, current)
	return segments


static func _push_segment(segments: Array, is_details: bool, summary: String, lines: PackedStringArray) -> void:
	var text := "\n".join(lines)
	if is_details:
		segments.append({"kind": "details", "summary": summary, "md": text.strip_edges()})
	elif text.strip_edges() != "":
		segments.append({"kind": "text", "md": text})


## Small Markdown to BBCode: **bold**, *italic*, `code`, "#" headings, and "- " or "1. "
## lists, nested by indentation. Also:
##   - Fenced code blocks: a line starting with ``` up to a line that is exactly ``` (nothing inside
##     is formatted; indentation is kept). An unclosed fence runs to the end. Code is syntax-coloured
##     (GDScript colours, see gdscript_highlight.gd) unless the fence is tagged ```text or ```plain.
## Other Markdown (links, tables, images) shows as typed. Collapsible sections are cut out first
## by split_sections().
static func markdown_to_bbcode(md: String) -> String:
	var item := RegEx.create_from_string("^([ \\t]*)([-*]|\\d+\\.) +(.*)$")
	var heading := RegEx.create_from_string("^#{1,6} +(.*)$")
	var out := ""
	var open_lists: Array = []  # {"indent": int, "close": String}, innermost last
	var in_fence := false
	var fence_lines: PackedStringArray = []
	var fence_lang := ""
	for raw in md.replace("\r\n", "\n").split("\n"):
		var stripped := raw.strip_edges()
		if in_fence:
			if stripped == "```":
				in_fence = false
				out += _code_block(fence_lines, fence_lang)
			else:
				fence_lines.append(raw.replace("\t", "    "))
			continue
		if stripped.begins_with("```"):
			out += _close_lists(open_lists, 0)
			in_fence = true
			fence_lines = []
			fence_lang = stripped.substr(3).strip_edges().to_lower()
			continue
		var found := item.search(raw)
		if found == null:
			if not open_lists.is_empty() and raw.strip_edges() == "":
				out += _close_lists(open_lists, 0) + "\n"  # a list swallows one line break
			out += _close_lists(open_lists, 0)
			var title := heading.search(raw)
			if title != null:
				out += "[b]" + _inline(title.get_string(1)) + "[/b]\n"
			else:
				out += _inline(raw) + "\n"
			continue
		var indent := found.get_string(1).replace("\t", "    ").length()
		out += _close_lists(open_lists, indent + 1)
		if open_lists.is_empty() or indent > open_lists.back()["indent"]:
			var numbered := found.get_string(2).ends_with(".")
			out += "[ol type=1]" if numbered else "[ul]"
			open_lists.append({"indent": indent, "close": "[/ol]" if numbered else "[/ul]"})
		out += _inline(found.get_string(3)) + "\n"
	if in_fence:
		out += _code_block(fence_lines, fence_lang)
	out += _close_lists(open_lists, 0)
	return out.trim_suffix("\n")


## A full-width tinted box holding raw code lines (escaped here, and coloured unless lang is text/plain).
static func _code_block(lines: PackedStringArray, lang: String = "") -> String:
	var plain := lang == "text" or lang == "plain"
	var done: PackedStringArray = []
	for line in lines:
		done.append(line.replace("[", "[lb]") if plain else Highlight.line_to_bbcode(line))
	return "[table=1][cell bg=%s padding=16,12,16,12][code]%s[/code][/cell][/table]\n" % [CODE_BG, "\n".join(done)]


## Closes every open list indented at least min_indent.
static func _close_lists(open_lists: Array, min_indent: int) -> String:
	var tags := ""
	while not open_lists.is_empty() and open_lists.back()["indent"] >= min_indent:
		tags += open_lists.pop_back()["close"]
	return tags


## Bold, italic and code within one line. Nothing inside `code` is formatted.
static func _inline(text: String) -> String:
	var code := RegEx.create_from_string("`([^`]+)`")
	var spans: Array[String] = []
	var line := text.replace("[", "[lb]")
	var found := code.search(line)
	while found != null:
		spans.append(found.get_string(1))
		line = line.substr(0, found.get_start()) + char(1) + line.substr(found.get_end())
		found = code.search(line)
	line = _wrap_pairs(line, "**", "[b]", "[/b]")
	var italic := RegEx.create_from_string("\\*([^*\\s](?:[^*]*[^*\\s])?)\\*")
	line = italic.sub(line, "[i]$1[/i]", true)
	for span in spans:
		var at := line.find(char(1))
		line = line.substr(0, at) + "[bgcolor=%s][code]%s[/code][/bgcolor]" % [CODE_BG, span] + line.substr(at + 1)
	return line


static func _wrap_pairs(text: String, marker: String, open_tag: String, close_tag: String) -> String:
	var parts := text.split(marker)
	if parts.size() < 3:
		return text
	var result := parts[0]
	for i in range(1, parts.size()):
		var is_last := i == parts.size() - 1
		if i % 2 == 1 and not is_last:
			result += open_tag + parts[i]
		elif i % 2 == 0:
			result += close_tag + parts[i]
		else:
			result += marker + parts[i]  # unmatched marker: leave it alone
	return result


static func _read_meta(step: Dictionary, line: String) -> void:
	var idx := line.find(":")
	if idx < 0:
		return
	var key := line.substr(0, idx).strip_edges()
	var value := line.substr(idx + 1).strip_edges()
	match key:
		"type", "title", "check", "scene", "explain", "hint", "answer", "tree", "from":
			step[key] = value
		"run":
			step["run"] = value.to_lower() == "true"
		"answers", "choices":
			step[key] = _split_list(value)
		_:
			pass  # unknown keys are ignored


static func _read_lesson_meta(lesson: Dictionary, line: String) -> void:
	var idx := line.find(":")
	if idx < 0:
		return
	if line.substr(0, idx).strip_edges() == "cleanup":
		lesson["cleanup"] = _split_list(line.substr(idx + 1).strip_edges())


## Splits on " | " and drops empty entries.
static func _split_list(value: String) -> Array:
	var list: Array = []
	for item in value.split(" | "):
		if item.strip_edges() != "":
			list.append(item.strip_edges())
	return list


static func _finish_step(lesson: Dictionary, step: Dictionary, body: PackedStringArray) -> void:
	if step.is_empty():
		return
	step["body"] = "\n".join(body).strip_edges()
	var id: String = step["id"]
	if id == "":
		_fail(lesson, "a step has no id after '## Step:'.")
	elif step["type"] == "task":
		if step["check"] == "":
			_fail(lesson, "task step '%s' needs a 'check:' line." % id)
	elif step["type"] == "question":
		if step["answers"].is_empty():
			_fail(lesson, "question step '%s' needs an 'answers:' line." % id)
	elif step["type"] == "choice":
		if step["choices"].size() < 2:
			_fail(lesson, "choice step '%s' needs a 'choices:' line with at least 2 choices." % id)
		elif step["answer"] == "":
			_fail(lesson, "choice step '%s' needs an 'answer:' line." % id)
		elif not step["choices"].has(step["answer"]):
			_fail(lesson, "choice step '%s': answer '%s' is not one of the choices." % [id, step["answer"]])
	else:
		_fail(lesson, "step '%s' has type '%s' (expected task, question or choice)." % [id, step["type"]])
	lesson["steps"].append(step)


static func _fail(lesson: Dictionary, message: String) -> void:
	if lesson["ok"]:
		lesson["ok"] = false
		lesson["error"] = message
