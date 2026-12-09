@tool
extends RefCounted
## Step "open-tour": the scene 02_tour.tscn is open.


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	if scene_root == null:
		return _fail("No scene is open. Double-click 02_tour.tscn in the FileSystem panel (bottom left).")
	if scene_root.scene_file_path.get_file() != "02_tour.tscn":
		var open_name := scene_root.scene_file_path.get_file()
		if open_name == "":
			open_name = "an unsaved scene"
		return _fail("%s is open, but you need 02_tour.tscn. Double-click it in the FileSystem panel." % open_name)
	return {"passed": true, "message": "02_tour.tscn is open. Nicely done."}


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
