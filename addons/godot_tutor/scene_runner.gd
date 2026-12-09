@tool
extends RefCounted
## Runs a scene in a separate headless Godot process and returns what it printed.


## Returns {"ok": bool, "exit_code": int, "output": String}.
## stderr is merged into the output, so script errors appear in it.
## --quit-after makes the process stop by itself after `frames` frames.
static func run_scene(scene_path: String, frames: int = 10) -> Dictionary:
	var out: Array = []
	var args: PackedStringArray = ["--headless", "--path", ProjectSettings.globalize_path("res://"),
		"--quit-after", str(frames), scene_path]
	var code := OS.execute(OS.get_executable_path(), args, out, true)
	var text := ""
	for chunk in out:
		text += str(chunk)
	return {"ok": code == 0, "exit_code": code, "output": text.replace("\r\n", "\n")}
