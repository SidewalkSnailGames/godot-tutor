@tool
extends RefCounted
## Step "add-flashlight": an OmniLight3D named Flashlight under Player.


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	if scene_root == null:
		return _fail("No scene is open. Double-click 03_nodes.tscn in the FileSystem panel (bottom left).")
	if scene_root.scene_file_path.get_file() != "03_nodes.tscn":
		var open_name := scene_root.scene_file_path.get_file()
		if open_name == "":
			open_name = "an unsaved scene"
		return _fail("%s is open, but you need 03_nodes.tscn. Double-click it in the FileSystem panel." % open_name)
	var flashlight := _find(scene_root, "Flashlight", true)
	if flashlight == null:
		var odd := _find(scene_root, "Flashlight", false)
		if odd != null:
			return _fail("Found a node named '%s', but the name must be exactly 'Flashlight' (capital F, same spelling)." % odd.name)
		return _fail("There is no node named Flashlight yet. Add an OmniLight3D under Player and rename it Flashlight.")
	if not (flashlight is OmniLight3D):
		return _fail("Found Flashlight, but it is a %s, not an OmniLight3D." % flashlight.get_class())
	var parent := flashlight.get_parent()
	if parent == null or parent.name != "Player":
		var parent_name := "nothing" if parent == null else str(parent.name)
		return _fail("Found Flashlight, but its parent is %s, not Player." % parent_name)
	return {"passed": true, "message": "Flashlight is an OmniLight3D under Player. Nicely done."}


static func _find(root: Node, node_name: String, exact: bool) -> Node:
	for node in _all_nodes(root):
		if exact and node.name == node_name:
			return node
		if not exact and str(node.name).to_lower() == node_name.to_lower():
			return node
	return null


static func _all_nodes(root: Node) -> Array[Node]:
	var list: Array[Node] = [root]
	for child in root.get_children():
		list.append_array(_all_nodes(child))
	return list


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
