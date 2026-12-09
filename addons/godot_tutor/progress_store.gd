@tool
extends RefCounted
## Local progress: {"lesson_id": {"step_id": "<ISO time>"}} saved as JSON.

const DEFAULT_PATH := "user://godot_tutor_progress.json"

var path: String
var data: Dictionary = {}


func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path
	load_data()


func load_data() -> void:
	data = {}
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		data = parsed


func save() -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	return true


func is_passed(lesson_id: String, step_id: String) -> bool:
	return data.has(lesson_id) and data[lesson_id] is Dictionary and data[lesson_id].has(step_id)


func mark_passed(lesson_id: String, step_id: String) -> void:
	if not (data.get(lesson_id) is Dictionary):
		data[lesson_id] = {}
	data[lesson_id][step_id] = Time.get_datetime_string_from_system(true) + "Z"
	save()


func reset_lesson(lesson_id: String) -> void:
	data.erase(lesson_id)
	save()


## Index of the first step not yet passed (the last step if all are passed).
func first_unpassed(lesson_id: String, step_ids: Array) -> int:
	for i in step_ids.size():
		if not is_passed(lesson_id, step_ids[i]):
			return i
	return maxi(step_ids.size() - 1, 0)


## Which lesson to open at start-up: the remembered one if it still exists, else the first unfinished.
static func pick_start_lesson(lesson_ids: Array, last_id: String, first_unfinished: int) -> int:
	if last_id != "":
		var idx := lesson_ids.find(last_id)
		if idx >= 0:
			return idx
	return first_unfinished
