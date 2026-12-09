@tool
extends RefCounted
## Step "make-unique": ScoreLabel has Access as Unique Name turned on.


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	var label: Node = null
	if scene_root != null:
		label = scene_root.find_child("ScoreLabel", true, false)
	if label == null:
		return _fail("There is no node named ScoreLabel. Open 05_paths.tscn and keep it.")
	if not label.unique_name_in_owner:
		return _fail("ScoreLabel is not unique yet. Right-click it and choose Access as Unique Name.")
	return {"passed": true, "message": "ScoreLabel is now %ScoreLabel. Nicely done."}


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
