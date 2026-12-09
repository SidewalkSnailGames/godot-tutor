@tool
extends RefCounted
## Step "tick-process": the 10-frame run printed tick at least 3 times.

const RunOutput := preload("res://addons/godot_tutor/run_output.gd")


static func run(_scene_root: Node, ctx: Dictionary) -> Dictionary:
	var output: String = ctx.get("output", "")
	var error := RunOutput.error_line(output)
	if error != "":
		return _fail("Your script has an error: %s" % error)
	var ticks := RunOutput.count_lines(output, "tick")
	if ticks >= 3:
		return {"passed": true, "message": "Your scene printed tick %d times. Nicely done." % ticks}
	if ticks == 0:
		return _fail("No tick was printed. Put print(\"tick\") inside _process(delta). Did you save your script (Ctrl+S)?")
	return _fail("tick was printed only %d time(s). A _process function runs every frame, so you should see it at least 3 times. Is the print in _ready() instead? Did you save your script (Ctrl+S)?" % ticks)


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
