@tool
extends RefCounted
## Names, numbering and locking for the step and lesson pickers. Static only, so tests can run it.


## The step's "title:" if it has one, else its id in plain words ("what-is-a-frame" -> "What is a frame").
static func step_name(step: Dictionary) -> String:
	var title := str(step.get("title", ""))
	if title != "":
		return title
	var words := str(step.get("id", "")).replace("-", " ").replace("_", " ").strip_edges()
	return words.substr(0, 1).to_upper() + words.substr(1)


## "4.0 Introduction" for lesson index 3.
static func intro_heading(lesson_index: int) -> String:
	return "%d.0 Introduction" % (lesson_index + 1)


## "4.2 Down path" for lesson index 3, step index 1.
static func step_heading(lesson_index: int, index: int, step: Dictionary) -> String:
	return "%d.%d %s" % [lesson_index + 1, index + 1, step_name(step)]


## How many steps can be opened: 1 plus the passed steps at the start, at most the step count.
static func unlocked_steps(step_ids: Array, is_passed: Callable) -> int:
	var count := 0
	for id in step_ids:
		if not is_passed.call(id):
			break
		count += 1
	return mini(count + 1, step_ids.size())


## Items for the step picker: "4.0 Introduction", then one per step. Locked steps are disabled.
static func picker_items(lesson_index: int, lesson: Dictionary, is_passed: Callable) -> Array:
	var steps: Array = lesson["steps"]
	var ids: Array = steps.map(func(s: Dictionary) -> String: return s["id"])
	var open := unlocked_steps(ids, is_passed)
	var items: Array = [{"text": intro_heading(lesson_index), "disabled": false}]
	for i in steps.size():
		items.append({"text": step_heading(lesson_index, i, steps[i]), "disabled": i >= open})
	return items


## "3. Nodes and scenes" for index 2 (the id stands in for an empty title).
static func lesson_label(index: int, title: String, id: String) -> String:
	return "%d. %s" % [index + 1, title if title != "" else id]
