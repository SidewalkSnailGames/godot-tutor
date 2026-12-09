@tool
extends RefCounted
## Step "run-scene": 02_tour.tscn is running in a game window right now.


static func run(_scene_root: Node, ctx: Dictionary) -> Dictionary:
	var playing: String = ctx.get("playing_scene", "")
	if playing == "":
		return _fail("No game is running. Press Run Current Scene (F6), leave the game window open, then click Check.")
	if playing.get_file() != "02_tour.tscn":
		return _fail("%s is running, but you need 02_tour.tscn. Close the game window, open 02_tour.tscn and press F6." % playing.get_file())
	return {"passed": true, "message": "02_tour.tscn is running. You can close the game window now."}


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
