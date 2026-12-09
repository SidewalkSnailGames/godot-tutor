@tool
extends RefCounted
## Step "reuse-ghost": a second ghost, named Ghost2, made from ghost.tscn, directly under Level.

const GHOST_PATH := "res://addons/godot_tutor/lessons/core/scenes/ghost.tscn"


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	var ghost2: Node = null
	if scene_root != null:
		ghost2 = scene_root.find_child("Ghost2", true, false)
	if ghost2 == null:
		return _fail("There is no node named Ghost2. Drag ghost.tscn onto Level, then rename the new node Ghost2.")
	if ghost2.scene_file_path != GHOST_PATH:
		return _fail("Ghost2 was not made from ghost.tscn. Delete it, then drag ghost.tscn from the FileSystem panel onto Level.")
	if ghost2.get_parent() != scene_root:
		return _fail("Ghost2's parent is %s, not %s. Drag ghost.tscn onto Level." % [ghost2.get_parent().name, scene_root.name])
	return {"passed": true, "message": "Ghost2 is a second copy of ghost.tscn. Nicely done."}


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
