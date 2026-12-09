@tool
extends RefCounted
## Step "rename-ghost": rename Enemy to Ghost, keeping its NavAgent child.


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	var ghost := _find(scene_root, "Ghost")
	var enemy := _find(scene_root, "Enemy")
	if ghost == null:
		if enemy != null:
			return _fail("The node is still called Enemy. Rename it to Ghost (select it and press F2).")
		return _fail("There is no node named Ghost. Rename the Enemy node to Ghost.")
	if enemy != null:
		return _fail("Found Ghost, but an Enemy node still exists. Rename Enemy, don't add a new node.")
	if ghost.get_node_or_null("NavAgent") == null:
		return _fail("Found Ghost, but it has no child named NavAgent. Keep the original node and just rename it.")
	return {"passed": true, "message": "Enemy is now Ghost and still has its NavAgent. Nicely done."}


static func _find(root: Node, node_name: String) -> Node:
	if root.name == node_name:
		return root
	for child in root.get_children():
		var found := _find(child, node_name)
		if found != null:
			return found
	return null


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
