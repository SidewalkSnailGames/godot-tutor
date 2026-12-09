@tool
extends RefCounted
## File work for "Reset chapter": restore practice scenes, delete files the member made.


## `res://dir/name.tscn` has its untouched copy at `res://dir/start/name.tscn`.
static func start_copy_path(scene_path: String) -> String:
	return scene_path.get_base_dir().path_join("start").path_join(scene_path.get_file())


## Copies each start copy over every distinct `scene:` of the lesson (skipping scenes with
## no start copy) and deletes every `cleanup:` file that exists (plus its .uid file).
## `base` is the folder that stands in for `res://` (tests pass a temp folder).
## Returns {"restored": Array of res:// scene paths, "deleted": Array of res:// paths}.
static func reset_files(lesson: Dictionary, base: String = "res://") -> Dictionary:
	var restored: Array = []
	var deleted: Array = []
	for step in lesson["steps"]:
		var scene: String = step["scene"]
		if scene == "" or restored.has(scene):
			continue
		var start := _real(start_copy_path(scene), base)
		if not FileAccess.file_exists(start):
			continue
		var out := FileAccess.open(_real(scene, base), FileAccess.WRITE)
		if out == null:
			continue
		out.store_buffer(FileAccess.get_file_as_bytes(start))
		out.close()
		restored.append(scene)
	for path in lesson["cleanup"]:
		for p: String in [path, str(path) + ".uid"]:
			var real := _real(p, base)
			if FileAccess.file_exists(real):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(real))
				deleted.append(p)
	return {"restored": restored, "deleted": deleted}


static func _real(res_path: String, base: String) -> String:
	return base.path_join(res_path.trim_prefix("res://"))
