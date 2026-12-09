@tool
extends RefCounted
## Step "select-lantern": exactly one node is selected, and it is Lantern.


static func run(_scene_root: Node, ctx: Dictionary) -> Dictionary:
	var selected: Array = ctx.get("selected", [])
	if selected.is_empty():
		return _fail("Nothing is selected. Click Lantern in the Scene panel.")
	if selected.size() > 1:
		return _fail("%d nodes are selected. Click Lantern once, so only it is selected." % selected.size())
	var node: Node = selected[0]
	if node.name != "Lantern":
		return _fail("%s is selected, but you need Lantern. Click Lantern in the Scene panel." % node.name)
	return {"passed": true, "message": "Lantern is selected. Nicely done."}


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
