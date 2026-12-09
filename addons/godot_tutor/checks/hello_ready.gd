@tool
extends RefCounted
## Step "hello-ready": the run printed the line Hello, Beetle!

const RunOutput := preload("res://addons/godot_tutor/run_output.gd")
const WANTED := "Hello, Beetle!"


static func run(_scene_root: Node, ctx: Dictionary) -> Dictionary:
	var output: String = ctx.get("output", "")
	var error := RunOutput.error_line(output)
	if error != "":
		return _fail("Your script has an error: %s" % error)
	if RunOutput.count_lines(output, WANTED) > 0:
		return {"passed": true, "message": "Your scene printed Hello, Beetle! Nicely done."}
	var wanted_squashed := RunOutput.squash(WANTED)
	for line in RunOutput.lines(output):
		if RunOutput.squash(line) == wanted_squashed:
			return _fail("Almost: the scene printed '%s'. Check the spelling and capitals." % line)
	return _fail("Nothing printed Hello, Beetle! Put print(\"Hello, Beetle!\") inside _ready(). Did you save your script (Ctrl+S)?")


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
