@tool
extends RefCounted
## Step "save-ghost-scene": Ghost is saved as the scene res://addons/godot_tutor/lessons/core/scenes/ghost.tscn.

const GHOST_PATH := "res://addons/godot_tutor/lessons/core/scenes/ghost.tscn"


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	var ghost: Node = null
	if scene_root != null:
		ghost = scene_root if scene_root.name == "Ghost" else scene_root.find_child("Ghost", true, false)
	if ghost == null:
		return _fail("There is no node named Ghost. Rename Enemy to Ghost first.")
	if ghost.scene_file_path == "":
		return _fail("Ghost is not saved as a scene yet. Right-click it and choose Save Branch as Scene.")
	if ghost.scene_file_path != GHOST_PATH:
		return _fail("Ghost is saved as %s, but it should be %s. Save it again with that name." % [ghost.scene_file_path, GHOST_PATH])
	if ghost.get_node_or_null("NavAgent") == null:
		return _fail("Ghost is saved as a scene, but its NavAgent child is missing.")
	return {"passed": true, "message": "Ghost is saved as ghost.tscn. Nicely done."}


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
